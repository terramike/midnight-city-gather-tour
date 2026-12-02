#!/usr/bin/env bash
# Midnight City L5 tour chain (2026-12-02, Mike's call).
#
# Mike paused the hacker-led rotation: terrabyte tours the OTHER 12
# skills first, each straight to level 5, before coming back to mining
# or hacking. Gathering skills run first (they stock the inputs the
# crafting skills eat), crafting skills after. Each leg drives its
# skill directly at the L5 target. A stalled leg is logged SKILL STUCK
# and retried on the next pass; a crafting leg with nothing craftable
# is input-blocked and settles once every gathering skill is at target
# (no new inputs can arrive after that). When the tour settles, the
# chain execs the normal rotation chain, so the service transitions
# back to hacker-led rotation on its own.
#
# Test hooks (env): TOUR_LEG_MINUTES caps each leg (default 10080),
# TOUR_SKILLS="fishing,cooking" replaces the roster.
set -u
cd "$(dirname "$0")"

STATE_DIR="$HOME/.midnight-city"
CHAIN_LOG="$STATE_DIR/gather-chain.log"
LEG_MINUTES="${TOUR_LEG_MINUTES:-10080}"
TOUR_TARGET=5

GATHER_SKILLS=(woodcutting fishing farming scavenging agility infiltration energy)
CRAFT_SKILLS=(crafting smithing cooking chemistry engineering)
if [ -n "${TOUR_SKILLS:-}" ]; then
  IFS=',' read -ra ROSTER <<< "$TOUR_SKILLS"
else
  ROSTER=("${GATHER_SKILLS[@]}" "${CRAFT_SKILLS[@]}")
fi

log() { echo "[$(date +%H:%M:%S)] chain: $*" >> "$CHAIN_LOG"; }

is_craft() {
  local s
  for s in "${CRAFT_SKILLS[@]}"; do [ "$s" = "$1" ] && return 0; done
  return 1
}

feed_pass() { python3 feed.py >> "$CHAIN_LOG" 2>&1; log "feed pass done"; }
sell_pass() { python3 sell_heavy.py >> "$CHAIN_LOG" 2>&1; log "sell pass done"; }

skill_level() {
  python3 -c 'import json,sys
try:
    d = json.load(open(sys.argv[1])); print(d.get("level") or 0)
except Exception:
    print(0)' "$STATE_DIR/gather-$1.json"
}

all_gather_done() {
  local s lvl
  for s in "${GATHER_SKILLS[@]}"; do
    lvl=$(skill_level "$s")
    [ "$lvl" -ge "$TOUR_TARGET" ] || return 1
  done
  return 0
}

# run one leg straight at the tour target; returns the driver's exit
# code class: 0 reached, 7 nothing craftable, 2 stalled, 3 timeout
leg() {
  local skill="$1" rc
  while true; do
    if is_craft "$skill"; then
      python3 craft_driver.py "$skill" "L${TOUR_TARGET}" "$LEG_MINUTES"
    else
      python3 gather_driver.py "$skill" "L${TOUR_TARGET}" "$LEG_MINUTES"
    fi
    rc=$?
    case $rc in
      0) log "LEG DONE $skill (tour target L${TOUR_TARGET} reached)"; return 0 ;;
      7) log "LEG SKIP $skill (nothing craftable right now)"; return 7 ;;
      4) log "LEG $skill overburdened: sell pass, then resume leg"
         sell_pass ;;
      5) log "LEG $skill hungry: feed pass, then resume leg"
         feed_pass ;;
      2) log "SKILL $skill STUCK (driver stalled; tour moving on)"
         return 2 ;;
      3) log "LEG TIMEOUT $skill (leg cap ${LEG_MINUTES}m; tour moving on)"
         return 3 ;;
      *) log "LEG $skill driver exit $rc (tour moving on)"; return $rc ;;
    esac
  done
}

log "tour chain start (target L${TOUR_TARGET}; roster: ${ROSTER[*]}; leg cap ${LEG_MINUTES}m)"
pass=0
while true; do
  pass=$((pass + 1))
  log "TOUR PASS $pass start"
  feed_pass
  sell_pass
  declare -A blocked=()
  for skill in "${ROSTER[@]}"; do
    lvl=$(skill_level "$skill")
    if [ "$lvl" -ge "$TOUR_TARGET" ]; then
      log "tour: $skill already at L$lvl, skipping"
      continue
    fi
    leg "$skill"; rc=$?
    [ "$rc" -eq 7 ] && blocked["$skill"]=1
  done
  # settled when every skill is at target, or input-blocked with all
  # gathering skills at target (no new inputs can arrive)
  settled=1
  for skill in "${ROSTER[@]}"; do
    lvl=$(skill_level "$skill")
    if [ "$lvl" -ge "$TOUR_TARGET" ]; then continue; fi
    if [ -n "${blocked[$skill]:-}" ] && all_gather_done; then continue; fi
    settled=0
  done
  log "TOUR PASS $pass complete (settled=$settled)"
  if [ "$settled" -eq 1 ]; then
    log "TOUR DONE: every tour skill at L${TOUR_TARGET} or input-blocked; returning to rotation"
    break
  fi
done
exec bash rotation_chain.sh
