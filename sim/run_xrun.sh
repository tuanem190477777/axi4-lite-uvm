#!/usr/bin/env bash
# Usage: ./run_xrun.sh [register|strobe|error|random|full] [seed]
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

TEST="${1:-full}"
SEED="${2:-1}"

xrun -64bit -sv -uvm -access +rwc -coverage all -covoverwrite \
  -seed "$SEED" -f filelist.f -top tb_top \
  +UVM_TESTNAME="axi_lite_${TEST}_test" \
  -l "${TEST}_${SEED}.log"
