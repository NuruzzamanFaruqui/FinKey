#!/usr/bin/env bash
# Formal verification of the Fin Domain (Fig. 16 of the paper).
# Proves the seven safety rules in fk_domain.v by k-induction (Yosys + Z3),
# runs a cover check, then injects five faults and checks each is caught.
# Reduced design: L=2, two presses, hold time 4 cycles, test period 6 cycles.
# Requires: yosys, yosys-smtbmc, z3.  Usage: bash run_formal.sh
set -u
cd "$(dirname "$0")"
SRC=../
P="chparam -set L 2 -set NPRESS 2 -set HOLD 4 -set PERIOD 6 -set ON 2 fk_domain"
mkdir -p logs work

build () {   # $1 = source dir, $2 = output smt2
  yosys -q -p "read_verilog -formal $1/fk_powergood.v $1/fk_fsm.v $1/fk_mac.v $1/fk_domain.v; \
    $P; prep -top fk_domain; async2sync; dffunmap; write_smt2 -wires $2"
}
clean () { sed -E 's/[ |\/\\-]{6,}/ /g'; }

echo "== proof (k-induction, depth 40)"
build $SRC work/fk.smt2
yosys-smtbmc -s z3 -i -t 40 work/fk.smt2 2>&1 | clean > logs/proof.log; tail -1 logs/proof.log
echo "== base case (bounded check, depth 40)"
yosys-smtbmc -s z3 -t 40 work/fk.smt2 2>&1 | clean > logs/bmc.log; tail -1 logs/bmc.log
echo "== cover (non-vacuity)"
yosys-smtbmc -s z3 -c -t 40 work/fk.smt2 2>&1 | clean > logs/cover.log; tail -1 logs/cover.log

mutant () {  # $1 = name, $2 = file, $3 = sed expression
  rm -rf work/$1; mkdir -p work/$1; cp $SRC/fk_*.v work/$1/
  sed -i "$3" work/$1/$2
  if cmp -s $SRC/$2 work/$1/$2; then echo "mutant $1 did not change $2"; return; fi
  build work/$1 work/$1/fk.smt2
  yosys-smtbmc -s z3 -t 30 work/$1/fk.smt2 2>&1 | clean > logs/mutant_$1.log
  if grep -q "Status: FAILED" logs/mutant_$1.log; then echo "mutant $1: CAUGHT ($(grep -m1 -o 'Assert failed in [^ ]* [^ ]*' logs/mutant_$1.log))";
  else echo "mutant $1: NOT caught"; fi
}
echo "== fault injection"
mutant no_brownout   fk_powergood.v 's/assign pg = pg_r \& vok;/assign pg = pg_r;/'
mutant no_hold       fk_powergood.v 's/pg_r <= (hold >= HOLD) \& test_passed/pg_r <= test_passed/'
mutant no_pulse_test fk_powergood.v 's/pg_r <= (hold >= HOLD) \& test_passed \& !(test_en \& !iok);/pg_r <= (hold >= HOLD);/'
mutant no_rel_power  fk_fsm.v       's/assign release_keys = (state == SIGN) \& sign_req \& pg;/assign release_keys = (state == SIGN) \& sign_req;/'
mutant no_fsm_off    fk_fsm.v       's/if (rst || !pg \&\& state != OFF \&\& state != PCHK)/if (rst)/'
