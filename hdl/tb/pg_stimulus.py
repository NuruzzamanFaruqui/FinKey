"""Cycle-level co-simulation input for the RTL power-good controller.
The pin follows Eq. (1) (behavioral, 0.5 us Euler sub-steps). Power-good is
computed by a cycle-exact Python copy of fk_powergood.v so that the Fin Domain
load can be fed back; the RTL is then run on the same vok/iok stream and its
pg output is compared with the Python copy cycle for cycle.
Clock 100 kHz: HOLD=500 (5 ms), PERIOD=200 (2 ms), ON=50 (0.5 ms)."""
import sys, json
dt = 10e-6; n = 2400
Cd, Gpd, GT, GD = 10e-6, 1 / 10e3, 1 / 33, 1 / 66
Vg, Ig = 3.0, 0.050
HOLD, PERIOD, ON = 500, 200, 50

def pg_model():
    st = dict(ph=0, hold=0, pulse_ok=1, test_passed=0, pg_r=0)
    def step(vok, iok):
        s = st; test = s['ph'] < ON
        pg = s['pg_r'] and vok
        nxt = dict(s)
        nxt['ph'] = 0 if s['ph'] == PERIOD - 1 else s['ph'] + 1
        if not vok:
            nxt.update(hold=0, test_passed=0, pg_r=0, pulse_ok=1)
        else:
            if s['hold'] < HOLD: nxt['hold'] = s['hold'] + 1
            tp = s['test_passed']
            if test:
                po = iok if s['ph'] == 0 else (s['pulse_ok'] and iok)
                nxt['pulse_ok'] = po
                if not po: tp = 0
            elif s['ph'] == ON:
                tp = s['pulse_ok']
            nxt['test_passed'] = tp
            nxt['pg_r'] = int(s['hold'] >= HOLD and s['test_passed'] and not (test and not iok))
            if test and not (iok if s['ph'] == 0 else (s['pulse_ok'] and iok)):
                nxt['pg_r'] = 0
        st.update(nxt)
        return int(test), int(pg)
    return step

def run(Vs, Rs, Ilim, t_in, t_out):
    step = pg_model(); V = 0.0; pg = 0; out = []
    sub = 20; h = dt / sub
    test = 1
    for k in range(n):
        t = k * dt
        conn = t_in <= t < t_out
        for _ in range(sub):
            G = Gpd + (GT if test else 0) + (GD if pg else 0)
            Isrc = min(max((Vs - V) / Rs, 0.0), Ilim) if conn else 0.0
            V += h * (Isrc - V * G) / Cd
        nxt_test = 1 if ((k + 1) % PERIOD) < ON else 0
        vok = int(V >= Vg)
        iok = int(V * GT >= Ig) if test else 1
        test_now, pg = step(vok, iok)
        out.append(dict(t=t, V=V, test=test_now, vok=vok, iok=iok, pg=pg))
        test = nxt_test
    return out

cases = {'genuine': run(3.3, 0.5, 0.5, 1e-3, 18e-3),
         'injected': run(3.3, 30.0, 0.025, 1e-3, 18e-3)}
json.dump(cases, open('tb/pg_cosim.json', 'w'))
for name, rows in cases.items():
    with open(f'tb/stim_{name}.mem', 'w') as f:
        for r in rows: f.write(f"{r['vok']}{r['iok']}\n")
print({k: sum(r['pg'] for r in v) for k, v in cases.items()})
