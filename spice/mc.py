"""Monte Carlo of the Fin Pin front end in ngspice over component tolerances
and temperature corners. Genuine keys and injected logic-level signals use the
same ranges as matlab/run_E4.m. Reports the minimum pin voltage under the test
load (t = 1.9 to 6.6 ms) and whether it stays above the comparator threshold."""
import random, subprocess, sys, json, os, tempfile, math
random.seed(int(sys.argv[3]) if len(sys.argv) > 3 else 2026)
N_GEN = int(sys.argv[1]); N_INJ = int(sys.argv[2])
temps = [-40, 25, 85]
base = open('fk_frontend.cir').read()

def run(params, temp):
    ctl = "\n".join([".control", "set noaskquit",
                     f"option temp={temp}",
                     "tran 5u 7m",
                     "meas tran vmin MIN v(pin) from=1.9m to=6.6m",
                     "print vmin", "quit", ".endc"])
    net = base
    for k, v in params.items():
        net = net.replace(f" {k}=", f" {k}=", 1)
    plines = ".param " + " ".join(f"{k}={v}" for k, v in params.items())
    net = net.replace(".tran 5u 7m\n.end", plines + "\n" + ctl + "\n.end")
    with tempfile.NamedTemporaryFile('w', suffix='.cir', delete=False) as f:
        f.write(net); fn = f.name
    out = subprocess.run(["ngspice", "-b", fn], capture_output=True, text=True).stdout
    os.unlink(fn)
    for line in out.splitlines():
        if line.strip().startswith("vmin"):
            try: return float(line.split("=")[1].split()[0])
            except Exception: pass
    raise RuntimeError(out[-800:])

def common():
    return dict(rc=random.uniform(0.05, 0.5), cd=10e-6 * random.uniform(0.8, 1.2),
                rtest=33 * random.uniform(0.99, 1.01), vos=random.uniform(-0.01, 0.01))

res = {}
for T in temps:
    g = []; a = []
    for _ in range(N_GEN):
        p = common(); p.update(vs=random.uniform(3.2, 3.4), rs=random.uniform(0.3, 1.0), ilim=random.uniform(0.3, 0.6), rdom=66)
        g.append((run(p, T), p['vos']))
    for _ in range(N_INJ):
        p = common(); p.update(vs=random.uniform(2.5, 5.0), rs=math.exp(random.uniform(math.log(10), math.log(1e4))),
                               ilim=random.uniform(0.002, 0.040), rdom=1e9)
        a.append((run(p, T), p['vos']))
    gp = sum(v >= 3.0 + o for v, o in g); ap = sum(v >= 3.0 + o for v, o in a)
    res[T + 0] = None
    res[T] = dict(gen_v=[v for v, _ in g], inj_v=[v for v, _ in a], gen_pass=gp, gen_n=N_GEN, inj_pass=ap, inj_n=N_INJ,
                  gen_vmin=min(v for v, _ in g), inj_vmax=max(v for v, _ in a))
    print(T, {k: v for k, v in res[T].items() if not k.endswith('_v')}, flush=True)
json.dump(res, open(f'mc_samples_{N_GEN}_{N_INJ}.json', 'w'))
