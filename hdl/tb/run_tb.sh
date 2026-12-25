#!/usr/bin/env bash
# RTL test benches. Run from the hdl/ folder: bash tb/run_tb.sh
set -eu
cd "$(dirname "$0")/.."
# 1. MAC engine against an independent Python reference (1,001 vectors)
python3 tb/gen_vectors.py
iverilog -o tb/tb_mac.out tb/tb_mac.v fk_mac.v && vvp -n tb/tb_mac.out | grep fk_mac
# 2. Power-good controller co-simulated with the pin model (2 x 2,400 cycles)
python3 tb/pg_stimulus.py
for c in genuine injected; do
  iverilog -DSTIM=\"tb/stim_$c.mem\" -DOUT=\"tb/rtl_$c.txt\" -o tb/tb_pg.out tb/tb_pg.v fk_powergood.v
  vvp -n tb/tb_pg.out > /dev/null
done
python3 - <<'PY'
import json
c = json.load(open('tb/pg_cosim.json')); total = match = 0
for name, rows in c.items():
    rtl = [list(map(int, l.split())) for l in open(f'tb/rtl_{name}.txt')]
    for r, (t, p) in zip(rows, rtl):
        total += 1; match += (r['pg'] == p and r['test'] == t)
    first = next((i for i, (t, p) in enumerate(rtl) if p), None)
    print(f"{name}: power-good first high at cycle {first}")
print(f"power-good controller: {match} of {total} cycles match the cycle-exact model")
PY
rm -f tb/*.out
