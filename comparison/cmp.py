"""Security comparison: five existing authorization methods vs the six FinKey attacker levels.
Real cryptography (HMAC-SHA1 HOTP per RFC 4226, ECDSA P-256, ML-DSA-44 per FIPS 204) and a
64-stage arbiter PUF with a logistic-regression modeling attack (Ruhrmair et al. 2010)."""
import os, hmac, hashlib, struct, json, time, secrets, numpy as np
from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.hazmat.primitives import hashes
from cryptography.exceptions import InvalidSignature
from dilithium_py.ml_dsa import ML_DSA_44
from sklearn.linear_model import LogisticRegression
rng = np.random.default_rng(2026)
N = int(os.environ.get('N', 10000)); N_PQ = int(os.environ.get('NPQ', 1000))

def txn(payee=b'ALICE', amt=100):
    return payee + struct.pack('>Q', amt) + secrets.token_bytes(8)

# ---------------- HOTP (RFC 4226) ----------------
class HOTP:
    name = 'HOTP token'; display = False
    def __init__(s): s.seed = secrets.token_bytes(20); s.c_dev = 0; s.c_srv = 0; s.W = 10
    def otp(s, key, c):
        h = hmac.new(key, struct.pack('>Q', c), hashlib.sha1).digest(); o = h[-1] & 15
        return (struct.unpack('>I', h[o:o+4])[0] & 0x7fffffff) % 10**6
    def gen(s, m): s.c_dev += 1; return s.otp(s.seed, s.c_dev)
    def verify(s, m, a):
        for c in range(s.c_srv + 1, s.c_srv + s.W + 1):
            if s.otp(s.seed, c) == a: s.c_srv = c; return True
        return False
    def forge_random(s, m): return int(rng.integers(0, 10**6))
    def forge_with_secret(s, m): return s.otp(s.seed, s.c_srv + 1)

# ---------------- signature device (FIDO2-style / trusted display / ML-DSA) ----------------
class ECDSADev:
    def __init__(s, display): s.sk = ec.generate_private_key(ec.SECP256R1()); s.pk = s.sk.public_key(); s.display = display
    name = property(lambda s: 'Trusted-display signer' if s.display else 'FIDO2-style key')
    def challenge(s): s.nonce = secrets.token_bytes(16); return s.nonce
    def gen(s, m): return s.sk.sign(s.nonce + m, ec.ECDSA(hashes.SHA256()))
    def verify(s, m, a):
        try: s.pk.verify(a, s.nonce + m, ec.ECDSA(hashes.SHA256())); return True
        except InvalidSignature: return False
    def forge_random(s, m): return secrets.token_bytes(72)
    def forge_with_secret(s, m): return s.sk.sign(s.nonce + m, ec.ECDSA(hashes.SHA256()))

class MLDSADev:
    name = 'ML-DSA signer'; display = False
    def __init__(s): s.pk, s.sk = ML_DSA_44.keygen()
    def challenge(s): s.nonce = secrets.token_bytes(16); return s.nonce
    def gen(s, m): return ML_DSA_44.sign(s.sk, s.nonce + m)
    def verify(s, m, a):
        try: return bool(ML_DSA_44.verify(s.pk, s.nonce + m, a))
        except Exception: return False
    def forge_random(s, m): return secrets.token_bytes(2420)
    def forge_with_secret(s, m): return ML_DSA_44.sign(s.sk, s.nonce + m)

# ---------------- arbiter PUF (64 stages, additive delay model) ----------------
class PUF:
    name = 'PUF authentication'; display = False; K = 128; TH = 13   # 128 challenges, <=10% bit errors accepted
    def __init__(s, k=64, noise=0.05): s.w = rng.normal(0, 1, k + 1); s.k = k; s.noise = noise
    @staticmethod
    def phi(C):
        P = np.cumprod((1 - 2 * C)[:, ::-1], axis=1)[:, ::-1]
        return np.hstack([P, np.ones((len(C), 1))])
    def resp(s, C, noisy=True):
        d = s.phi(C) @ s.w
        if noisy: d = d + rng.normal(0, s.noise * np.linalg.norm(s.w), len(d))
        return (d > 0).astype(int)
    def challenge(s): s.C = rng.integers(0, 2, (s.K, s.k)); s.ref = s.resp(s.C, noisy=False); return s.C
    def gen(s, m): return s.resp(s.C)
    def verify(s, m, a): return int(np.sum(a != s.ref)) <= s.TH
    def forge_random(s, m): return rng.integers(0, 2, s.K)

def cp_ub(k, n):  # 95% Clopper-Pearson upper bound for k=0
    return 1 - 0.05 ** (1 / n) if k == 0 else None

def run(method_factory, n):
    out = {}
    # genuine use -> false rejection rate
    d = method_factory(); rej = 0
    for _ in range(n):
        m = txn()
        if hasattr(d, 'challenge'): d.challenge()
        if not d.verify(m, d.gen(m)): rej += 1
    out['FRR'] = rej / n
    res = {}
    # A1 replay: resubmit a captured genuine authorization in a new session
    d = method_factory(); s = 0
    for _ in range(n):
        m = txn()
        if hasattr(d, 'challenge'): d.challenge()
        a = d.gen(m); d.verify(m, a)                 # genuine transaction accepted
        if hasattr(d, 'challenge'): d.challenge()     # new session
        s += d.verify(m, a)
    res['A1'] = s
    # A2 forger: attacker's own transaction with a guessed authenticator
    d = method_factory(); s = 0; n2 = n * (100 if isinstance(d, HOTP) else 1)
    for _ in range(n2):
        m = txn(b'MALLORY', 9999)
        if hasattr(d, 'challenge'): d.challenge()
        s += d.verify(m, d.forge_random(m))
    res['A2'] = (s, n2)
    # A3 predictor: sees every past authorization, predicts the next one
    d = method_factory(); s = 0
    if isinstance(d, PUF):
        obsC, obsR = [], []
        for _ in range(60):                         # 60 observed sessions = 7,680 CRPs
            C = d.challenge(); obsC.append(C); obsR.append(d.gen(None))
        X = PUF.phi(np.vstack(obsC)); y = np.concatenate(obsR)
        clf = LogisticRegression(max_iter=2000, C=10).fit(X, y)
        for _ in range(n):
            C = d.challenge(); s += d.verify(None, clf.predict(PUF.phi(C)))
    elif isinstance(d, HOTP):
        past = [d.gen(None) for _ in range(200)]; d.c_srv = d.c_dev  # attacker saw 200 OTPs
        vals, cnt = np.unique(past, return_counts=True); guess = int(vals[np.argmax(cnt)])
        for _ in range(n):
            s += d.verify(None, guess)                # best guess from observed history
    else:
        hist = []
        for _ in range(50):
            m = txn(); d.challenge(); hist.append(d.gen(m))
        for _ in range(n):                            # best effort: reuse/mutate a past signature
            m = txn(b'MALLORY', 9999); d.challenge()
            a = bytearray(hist[int(rng.integers(len(hist)))]); a[-1] ^= int(rng.integers(1, 256))
            s += d.verify(m, bytes(a))
    res['A3'] = s
    # A4 host malware: alters payee/amount before the device authorizes
    d = method_factory(); s = 0
    for _ in range(n):
        shown_to_user = txn(); altered = b'MALLORY' + shown_to_user[5:]
        if hasattr(d, 'challenge'): d.challenge()
        user_sees = altered if d.display else shown_to_user   # a display shows the real data
        user_approves = (user_sees == shown_to_user)
        if user_approves: s += d.verify(altered, d.gen(altered))
    res['A4'] = s
    # A5 signal injector: injects the user-presence/approval signal; no physical power check exists
    d = method_factory(); s = 0
    for _ in range(n):
        m = txn(b'MALLORY', 9999)
        if hasattr(d, 'challenge'): d.challenge()
        approval_signal_accepted = True                       # touch/button is read as a logic level
        if approval_signal_accepted: s += d.verify(m, d.gen(m))
    res['A5'] = s
    # A6 omniscient: holds every past secret, including the long-lived seed/key/PUF model
    d = method_factory(); s = 0
    for _ in range(n):
        m = txn(b'MALLORY', 9999)
        if hasattr(d, 'challenge'): d.challenge()
        if isinstance(d, PUF): a = d.ref                       # perfect model of the PUF
        else: a = d.forge_with_secret(m)
        s += d.verify(m, a)
    res['A6'] = s
    out['attacks'] = res; return out

results = {}
for f, n in [(HOTP, N), (lambda: ECDSADev(False), N), (lambda: ECDSADev(True), N), (PUF, N), (MLDSADev, N_PQ)]:
    t = time.time(); r = run(f, n); name = f().name; r['n'] = n
    results[name] = r; print(name, r, f'{time.time()-t:.1f}s', flush=True)
json.dump(results, open('cmp_results.json', 'w'), indent=1)
