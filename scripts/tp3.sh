# Three Sparks at TP=3 on a switch (./start-tp3.sh, ./stop-tp3.sh, scripts/tests/tp3.sh): the TP=4 machinery with
# TP=3 and GLM_WORKERS='1 2' (rank 0 is this Spark; ranks 1 and 2 are WORKER and WORKER2). A ring of three cables is
# not scripted - TP=4's ring needs four ranks - so three Sparks must share one switch (FABRIC_EXPECT=mesh).
# Sourced after scripts/prepare.sh (its helpers, config.sh, nodes.sh); start.sh and stop.sh never read it.
[[ "${_GLM_TP3_LOADED:-0}" == 1 ]] && return 0
_GLM_TP3_LOADED=1

# shellcheck source=scripts/tp4.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/tp4.sh"

# TP=3 takes exactly one worker pair; GLM_WORKERS overrides (any order; the fabric probe finds the pairs).
tp3_workers() { echo "${GLM_WORKERS:-1 2}"; }

# Three Sparks need a switch: each pair must share a RoCE subnet before the engine's TP=3 collectives can run.
tp3_validate() {
  [[ "${TP:-}" == 3 ]] || { echo "tp3: TP must be 3 (TP=${TP:-unset})" >&2; return 1; }
  [[ "${FABRIC_EXPECT:-}" == mesh ]] || { echo "tp3: three Sparks need a switch, FABRIC_EXPECT=mesh (ring is TP=4)" >&2; return 1; }
  local n; n=$(tp3_workers | wc -w)
  (( n == 2 )) || { echo "tp3: need two workers, got: $(tp3_workers)" >&2; return 1; }
}
