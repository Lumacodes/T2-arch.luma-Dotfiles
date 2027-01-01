#!/usr/bin/env bash
set -euo pipefail
RAPL="/sys/class/powercap/intel-rapl:0"
if [[ -w "$RAPL/constraint_0_power_limit_uw" ]]; then
    echo 35000000 > "$RAPL/constraint_0_power_limit_uw"
fi
if [[ -w "$RAPL/constraint_1_power_limit_uw" ]]; then
    echo 60000000 > "$RAPL/constraint_1_power_limit_uw"
fi
