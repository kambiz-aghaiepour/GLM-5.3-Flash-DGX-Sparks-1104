#!/usr/bin/env bash
# Serve GLM-5.3-Flash on three DGX Sparks on a switch (TP=3, experimental, not yet run with this engine): this start
# runs the TP=4 machinery with TP=3 and GLM_WORKERS='1 2' (the third Spark is rank 2, WORKER2). The engine itself
# takes worlds 1, 2, 3, 4, 5 and 8 (README); what TP=3 needs that the recipe did not script is this three-rank
# configuration of the proven TP=4 path. The same image, patches, settings and checks as ./start.sh; what differs is
# the fabric, as on TP=4: every pair of Sparks must share a RoCE subnet (their ConnectX-7 ports on one switch),
# WORKER and WORKER2 may be in any order, NCCL picks its own algorithms and devices (no ring graphs, no NCCL_ALGO=Ring,
# no subnet-aware routing), and NCCL carries every exchange (ROCE_RING, the TP=4 ring's RoCE relay, is refused; the
# engine's TP=2 RoCE path does not apply at three). Three Sparks cabled to each other without a switch (a ring) is not
# scripted: TP=4's ring needs four ranks. README: "Sparks".
#
# Usage: ./start-tp3.sh [restart]   (./stop-tp3.sh stops it; DRY_RUN=1 ./start-tp3.sh prints the links it finds and
# every rank's command, and changes nothing)
set -euo pipefail
case "${1:-}" in
  help|-h|--help) awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$0"; exit 0 ;;
esac
export FABRIC_EXPECT=mesh
source "$(dirname -- "$(readlink -f -- "$0")")/scripts/tp3.sh"
export TP=3 GLM_WORKERS='1 2' GLM_TP3=1 GLM_STOP_SCRIPT=stop-tp3.sh GLM_START_NAME=./start-tp3.sh
exec "$(dirname -- "$(readlink -f -- "$0")")/start-tp4-switchless.sh" "$@"
