#!/bin/bash
# ============================================================================
# Breakthrough game runner — adapted for breakthrough.py
#
# Autograder call signature:
#   bash run_game.sh <algorithm> <heuristic_id> <depth>
#   stdin: board (m lines of space-separated B/W/_/o tokens)
#
# breakthrough.py differences that this script bridges:
#   1. Board input  : breakthrough.py reads a FILE (--board), not stdin.
#                     → stdin is saved to a temp file, cleaned up on exit.
#   2. Heuristic IDs: autograder sends "1"/"2"/"3"; breakthrough.py uses names.
#                     → 1=piece  2=advance  3=threat  (4=central  5=combined)
#   3. Algorithm    : breakthrough.py has no --algorithm flag yet.
#                     → passed as BREAKTHROUGH_ALGORITHM env-var.
#                       Add the two lines below near the top of breakthrough.py
#                       main() to honour it (pure minimax = no alpha-beta cuts):
#
#                         import os
#                         _USE_ALPHABETA = os.environ.get(
#                             "BREAKTHROUGH_ALGORITHM", "alphabeta"
#                         ).lower() != "minimax"
#
#                       Then in minimax(), guard the pruning lines:
#                         if _USE_ALPHABETA and alpha >= beta:
#                             break
# ============================================================================

ALGORITHM="${1:-alphabeta}"
HEURISTIC_ID="${2:-1}"
DEPTH="${3:-3}"

# ── Map heuristic ID → name ──────────────────────────────────────────────────
case "$HEURISTIC_ID" in
    1) HEURISTIC="piece"    ;;
    2) HEURISTIC="advance"  ;;
    3) HEURISTIC="threat"   ;;
    4) HEURISTIC="central"  ;;
    5) HEURISTIC="combined" ;;
    *) HEURISTIC="piece"    ;;   # safe fallback
esac

# ── Save stdin board to a temp file ─────────────────────────────────────────
TMPBOARD=$(mktemp /tmp/breakthrough_board_XXXXXX.txt)
trap 'rm -f "$TMPBOARD"' EXIT   # always clean up, even on error
cat > "$TMPBOARD"

# ── Run the solution ─────────────────────────────────────────────────────────
BREAKTHROUGH_ALGORITHM="$ALGORITHM" \
    python3 breakthrough.py \
        --board  "$TMPBOARD" \
        -d       "$DEPTH"    \
        -H       "$HEURISTIC"
