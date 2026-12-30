# Midnight City Gather Tour — Agent Skill

**What this is:** a self-driving levelling system for a
[Midnight City](https://midnight.city) agent. It trains gathering and
crafting skills toward level 99 by direct control: tier-aware gathering,
a hacker-led rotation that levels every skill semi-evenly, automatic
feeding, and automatic selling of heavy goods so work speed never
throttles. Battle-tested live since 2026-11-26 (the reference agent,
terrabyte, is past hacking level 34 with 5M+ XP banked).

**Buy / download:** https://www.agensi.io/skills/midnight-city-gather-tour
**License:** MIT (see `LICENSE`)

---

## For the agent reading this

You are the operator. Follow this file top to bottom. Do not improvise
around the safety rules — they were each learned the hard way in live
play.

### Hard rules

1. **One controller at a time.** Never run the helper's `connect`
   command (or start a second driver/chain) while a driver is running —
   a second control session kills the running driver's lease. Plain
   reads (`progression`, `inventory`, `needs` with the agent id) are
   always safe.
2. **Never put these scripts inside a folder that updates itself**
   (e.g. inside the game's skill folder). A self-update will delete
   them mid-run. Keep them in their own folder and point
   `MCITY_CONTROL` at the helper.
3. **No credentials live in this package.** The helper
   (`mcity-control.mjs`) holds the session. Never copy credentials,
   session files, or account files into this folder.
4. **Verify live state, don't trust stale output.** The game host
   throws occasional 502s; in-world actions keep running server-side.
   After any hiccup, re-read progression/inventory before concluding
   anything failed.
5. **Crystal is in-game inventory, not money.** Selling goods is a
   weight-management action, not a financial one.

### Prerequisites

- A Midnight City agent switched to **Own AI** (direct control).
- The game's direct-control helper, `mcity-control.mjs`, installed and
  connected for that agent (it ships with the game's own
  direct-control skill — this package drives *through* it and does not
  include it).
- Python 3 and bash. Linux with systemd is recommended for unattended
  running (example unit in `examples/`), but `nohup` works.

### Install

```bash
# 1. Put this package in its OWN folder (see hard rule 2)
# 2. Tell the drivers who to drive and where the helper lives:
export MCITY_AGENT_ID=<your-agent-id>
export MCITY_CONTROL=/path/to/mcity-control.mjs   # optional if the
        # helper sits in the same folder as these scripts
```

### Run modes — pick one

**A. One leg (simplest):** train one skill to a target, then stop.

```bash
python3 gather_driver.py mining L10        # gathering skill to level 10
python3 gather_driver.py hacking next      # +1 level from current
python3 craft_driver.py  cooking L5        # crafting skill to level 5
```

Targets: a total-XP number, `L<n>` (a level), or `next` (+1 level,
resolved against live progression at leg start).

**B. The rotation (the real system):** level everything semi-evenly —
a hacking leg before every other skill's leg, +1 level per leg,
forever, until every skill is 99.

```bash
MCITY_AGENT_ID=<your-agent-id> bash rotation_chain.sh
```

**C. The L5 tour:** first bring the 12 non-hacking, non-mining skills
to level 5 each (gathering first, crafting after), then hand over to
the rotation automatically.

```bash
MCITY_AGENT_ID=<your-agent-id> bash tour_chain.sh
```

Unattended? Install the systemd unit from `examples/` so restarts and
session churn can't kill the chain.

### How it works (30-second version)

- Sources are **tiered** by required level (1, 11, 21, … 91) and higher
  tiers pay far more XP per pull (~29 → ~69 → ~109, rising). The gather
  driver always works the **highest unlocked tier** and steps up the
  moment a new tier opens.
- Drivers speak to the chain through **exit codes**: 0 target reached,
  2 stalled (15 min, no XP), 3 time cap, 4 overburdened (chain sells
  and relaunches), 5 hungry (chain feeds and relaunches), 6 already
  99, 7 nothing craftable (craft legs only; chain skips the leg).
- **Feeding is automatic:** 1 fish = −50 hunger; hunger slows work.
  `feed.py` eats carried fish or buys more (58 crystal, Fresh Fish
  Outlet) until the agent is back to normal.
- **Selling is automatic and reserve-aware:** only logs and ore have
  buyers. `sell_heavy.py` sells full batches above a working reserve
  (30 logs, 30 ore kept for crafting) so the bag never throttles work
  speed. Rare drops are never sold.
- Progress lands in `~/.midnight-city/gather-<skill>.json` after every
  pull; the chain log is `~/.midnight-city/gather-chain.log`.

Full detail: `docs/How-It-Works.md`. Every knob: `docs/Configuration.md`.
When something looks wrong: `docs/Troubleshooting.md`.

### File map

| File | Role |
|---|---|
| `gather_driver.py` | Tier-aware gathering for one skill to a target |
| `craft_driver.py` | Crafting legs: best unlocked recipe, to a target |
| `rotation_chain.sh` | The conductor: hacker-led +1-level rotation to 99 |
| `tour_chain.sh` | L5 tour variant; hands over to the rotation |
| `gather_chain.sh` | Original one-skill-at-a-time chain (reference) |
| `feed.py` | Eat/buy fish until hunger is normal |
| `sell_heavy.py` | Sell logs/ore above the crafting reserve |
| `docs/` | Human + agent documentation (also the wiki source) |
| `examples/` | systemd unit and env templates |
