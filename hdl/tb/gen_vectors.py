# Reference vectors for fk_mac: t = (sum_{j=1..L} m_j a^j + b) mod p, p = 2^61-1
import secrets, sys
p = (1 << 61) - 1
L = 8
n = int(sys.argv[1]) if len(sys.argv) > 1 else 1000
with open('tb/vectors.hex', 'w') as f:
    for _ in range(n):
        m = [secrets.randbelow(p) for _ in range(L)]
        a = secrets.randbelow(p); b = secrets.randbelow(p)
        # include edge values occasionally
        t = (sum(m[j] * pow(a, j + 1, p) for j in range(L)) + b) % p
        mbus = 0
        for j in range(L):
            mbus |= m[j] << (61 * j)
        f.write(f"{mbus:0122x}{a:016x}{b:016x}{t:016x}\n")
    # edge cases: all p-1
    m = [p - 1] * L; a = p - 1; b = p - 1
    t = (sum(m[j] * pow(a, j + 1, p) for j in range(L)) + b) % p
    mbus = 0
    for j in range(L): mbus |= m[j] << (61 * j)
    f.write(f"{mbus:0122x}{a:016x}{b:016x}{t:016x}\n")
print(n + 1)
