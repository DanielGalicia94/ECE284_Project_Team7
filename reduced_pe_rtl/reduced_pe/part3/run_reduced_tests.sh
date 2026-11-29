#!/usr/bin/env bash
# Run from anywhere; no stimulus conversion required.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"
command -v iverilog >/dev/null || { echo 'Install Icarus Verilog (sudo apt install iverilog)' >&2; exit 127; }
command -v vvp >/dev/null || { echo 'vvp not found' >&2; exit 127; }
mkdir -p "$root/reduced_results"
run_case() {
    local rows=$1 cols=$2 im=$3 om=$4
    local name="${rows}x${cols}_${im}_${om}"
    local exe="$root/reduced_results/$name.vvp"
    iverilog -g2012 -Wall -s core_tb -Pcore_tb.row="$rows" -Pcore_tb.col="$cols" \
        -o "$exe" -f filelist part3/core_tb.v
    for dataset in part4 part4_actual; do
        local dest="$root/reduced_results/$dataset/$name"
        mkdir -p "$dest"
        local dump_arg=+NO_VCD
        if [[ ${DUMP_VCD:-0} == 1 ]]; then dump_arg="+VCD_FILE=$dest/core_tb.vcd"; fi
        (cd "$root/$dataset" && vvp "$exe" "$dump_arg" "+INPUT_MASK=$im" "+OUTPUT_MASK=$om") | tee "$dest/run.log"
        grep -q 'errors=0;' "$dest/run.log"
    done
}
run_case 8 8 FF FF
run_case 4 4 55 AA
run_case 4 4 0F F0
run_case 2 2 81 24
run_case 1 1 80 01
run_case 1 1 01 80
run_case 4 2 55 81
run_case 1 8 08 FF
run_case 8 1 FF 40
printf '%s\n' 'All reduced-array regression cases passed.'
