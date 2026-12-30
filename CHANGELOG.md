# Changelog

## v1.0.0 — 2026-12-30

The sale-ready package. The code is the exact code running live on
the reference agent (terrabyte) — this release adds the product
surface around it:

- `SKILL.md` — the agent operating manual: prerequisites, install,
  run modes, hard safety rules, file map.
- `AGENTS.md` and `llms.txt` — agent entry points and a document index.
- `docs/` — a full wiki in the repo: Quickstart, Configuration,
  How It Works, Troubleshooting, FAQ (also published as the GitHub
  wiki).
- `examples/` — systemd unit and env templates for unattended running.
- README gains a quick start, a file map, and doc links.

## 2026-12-02 — The L5 tour

- `tour_chain.sh`: tour the 12 non-hacking, non-mining skills straight
  to level 5 (gathering first, crafting after), then hand over to the
  rotation automatically. (Live result: 8 of 12 at L5 in four days;
  the 4 input-blocked crafting skills settled to finish under the
  rotation.)

## 2026-11-27 — The rotation

- `rotation_chain.sh` (chain v5): +1-level legs, a hacking leg before
  every other skill's leg, 13-skill roster, skills drop out at 99,
  `ALL DONE` when a full round finds everything maxed.
- `craft_driver.py`: crafting joins the rotation — best unlocked
  recipe per skill, exit 7 when nothing is craftable.
- `sell_heavy.py` becomes reserve-aware (keep 30 logs / 30 ore for
  craft legs).
- Drivers accept the `MCITY_CONTROL` env var and move out of the
  game's skill folder, after a skill self-update wiped the scripts
  mid-run (the incident is documented in Troubleshooting).

## 2026-11-26 — Tier awareness + eating

- Driver goes tier-aware: always gather the highest unlocked tier
  (~29 XP at req 1, ~69 at req 11, ~109 at req 21). Tier tip credited
  to Beobrand Halfhand.
- Eating wired in: the driver exits when the agent hits hungry, the
  chain runs `feed.py` and relaunches. (Found the hard way: the
  reference agent had never eaten and was starving at hunger 92.)
- Sell policy automated: sell the heavy commons when overburdened,
  keep the rares.
- Goal raised from level 3 to level 99.

## 2026-11-26 — First release

- `gather_driver.py`: nearest-node serial gather driver with live
  progression verification and per-pull progress files.
- `gather_chain.sh`: the original one-skill-at-a-time chain.
- README: the discovery write-up (profession-locked work loop,
  universal gathering, 29 XP / 3 ticks).
