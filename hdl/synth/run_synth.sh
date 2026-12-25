#!/usr/bin/env bash
# Synthesis of the Fin Domain (Table 6 of the paper).
#   1. AMD Artix-7 XC7A35T  -> xc7_stat.txt
#   2. SkyWater 130 nm (sky130_fd_sc_hd, tt_025C_1v80), pre-layout -> sky130_stat.txt
# Usage: bash run_synth.sh [path/to/sky130_fd_sc_hd__tt_025C_1v80.lib]
set -eu
cd "$(dirname "$0")"
SRC="../fk_powergood.v ../fk_fsm.v ../fk_mac.v ../fk_domain.v"
yosys -q -p "read_verilog $SRC; synth_xilinx -family xc7 -top fk_domain -flatten; tee -o xc7_stat.txt stat"
grep -E "LUT|FDRE|DSP48E1|CARRY4" xc7_stat.txt
LIB="${1:-}"
if [ -n "$LIB" ]; then
  yosys -q -p "read_verilog $SRC; synth -top fk_domain -flatten; dfflibmap -liberty $LIB; \
    abc -fast -liberty $LIB; opt_clean; tee -o sky130_stat.txt stat -liberty $LIB"
  grep -E "Number of cells|Chip area" sky130_stat.txt
fi
