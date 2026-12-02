#!/usr/bin/env bash
# Stop the three ranks of ./start-tp3.sh (TP=3): the same stop as ./stop-tp4.sh with TP=3 and GLM_WORKERS='1 2'.
# Rank 0 goes first: it drains its requests and ends the followers' steps; then ranks 2 and 1 on the workers.
set -euo pipefail
export TP=3 GLM_WORKERS='1 2'
exec "$(dirname -- "$(readlink -f -- "$0")")/stop-tp4.sh" "$@"
