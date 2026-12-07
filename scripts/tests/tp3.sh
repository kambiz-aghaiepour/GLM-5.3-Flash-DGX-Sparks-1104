#!/usr/bin/env bash
# TP=3 (./start-tp3.sh, ./stop-tp3.sh) reuses the TP=4 machinery with TP=3 and GLM_WORKERS='1 2': the worker-rank
# helpers, the rank loops and the stop path must follow the worker list, never a hardcoded 1 2 3. No Spark, no
# runtime and no network: it sources scripts/tp4.sh for the functions and greps the scripts.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.."
status=0
check() { if eval "$2"; then echo "ok: $1"; else echo "FAIL: $1" >&2; status=1; fi; }

# shellcheck source=scripts/tp4.sh
source scripts/tp4.sh
check 'worker_ids defaults to 1 2 3 (TP=4)' '[[ "$(worker_ids)" == "1 2 3" ]]'
check 'wvar names WORKER2 and WORKER3' '[[ "$(wvar WORKER 2)" == WORKER2 && "$(wvar WORKER 3)" == WORKER3 ]]'
GLM_WORKERS='1 2'
check 'TP=3 worker_ids are 1 2 with GLM_WORKERS' '[[ "$(worker_ids)" == "1 2" ]]'
check 'all_rank_ids at TP=3 is 0 1 2' '[[ "$(all_rank_ids)" == "0 1 2" ]]'
check 'worker_stop_order at TP=3 is 2 1' '[[ "$(worker_stop_order)" == "2 1" ]]'
check 'all_rank_ids at TP=4 is 0 1 2 3' 'GLM_WORKERS=; [[ "$(all_rank_ids)" == "0 1 2 3" ]]'
check 'worker_stop_order at TP=4 is 3 2 1' 'GLM_WORKERS=; [[ "$(worker_stop_order)" == "3 2 1" ]]'

check 'start-tp3.sh sets TP=3 and GLM_WORKERS' 'grep -q "export TP=3 GLM_WORKERS=.1 2." start-tp3.sh'
check 'start-tp3.sh runs the TP4 start' 'grep -q "exec .*start-tp4-switchless.sh" start-tp3.sh'
check 'start-tp3.sh expects a switch' 'grep -q "export FABRIC_EXPECT=mesh" start-tp3.sh'
check 'start-tp3.sh names its own stop and help text' 'grep -q "GLM_STOP_SCRIPT=stop-tp3.sh" start-tp3.sh && grep -q "GLM_START_NAME=./start-tp3.sh" start-tp3.sh'
check 'stop-tp3.sh delegates with TP=3' 'grep -q "export TP=3 GLM_WORKERS=.1 2." stop-tp3.sh && grep -q "stop-tp4.sh" stop-tp3.sh'
check 'the rank loop in the start follows the worker list' 'grep -q "for i in \$(worker_stop_order)" start-tp4-switchless.sh'
check 'the ranks banner is TP-driven' 'grep -q "ranks 1-%s on %s" start-tp4-switchless.sh'
check 'the TP start accepts TP=3 in validate_config' 'grep -Fq "[[ \"\$TP\" == 3 || \"\$TP\" == 4 ]]" scripts/prepare.sh'
check 'the stop keeps only the WORKER targets it needs' 'grep -q "for i in \$(worker_ids); do" stop-tp4.sh'
check 'the memory guard samples the workers it is given' 'grep -q "WK=(0 \$(worker_ids))" scripts/tp4.sh'
check 'the TP=4 start still defaults to TP=4' 'grep -q "export TP=\"\${TP:-4}\" GLM_TP4=1" start-tp4-switchless.sh'
exit "$status"

check 'scripts/tp3.sh exists and sources tp4.sh' '[[ -f scripts/tp3.sh ]] && grep -q "source .*tp4.sh" scripts/tp3.sh'
check 'tp3_validate needs TP=3 and a switch' 'grep -q "FABRIC_EXPECT=mesh" scripts/tp3.sh && grep -q "TP must be 3" scripts/tp3.sh'
check 'start-tp3.sh sources scripts/tp3.sh' 'grep -q "scripts/tp3.sh" start-tp3.sh'
