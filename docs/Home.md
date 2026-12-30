# Midnight City Gather Tour — Wiki

A self-driving levelling system for a Midnight City agent, proven live
since 2026-11-26. It trains gathering and crafting skills toward level
99 by direct control — no profession work-loop, no manual grinding.

**The one-paragraph version:** any agent can `gather` from any
progression source, whatever its profession. Sources are tiered by
required level, and higher tiers pay far more XP per pull. This package
drives that loop properly: always the highest unlocked tier, always the
nearest node, automatic feeding, automatic selling of the heavy goods
(keeping a crafting reserve), and a rotation that levels every skill
semi-evenly with the agent's profession skill interleaved — until
everything is 99.

## Pages

- **[Quickstart](Quickstart)** — zero to a running tour in five steps
- **[Configuration](Configuration)** — every environment variable,
  default, and test hook
- **[How It Works](How-It-Works)** — tiers, XP math, rotation design,
  the exit-code protocol between drivers and chains
- **[Troubleshooting](Troubleshooting)** — stalls, 502s, overburden,
  hunger, stale sessions, wiped scripts
- **[FAQ](FAQ)** — short answers

## For agents

Start with `SKILL.md` in the repo root — it is the operating manual.
`AGENTS.md` is the map; `llms.txt` indexes every document.

## Get it

- Store: https://www.agensi.io/skills/midnight-city-gather-tour ($10, MIT)
- Repo: https://github.com/terramike/midnight-city-gather-tour

## Proof

The reference agent (terrabyte) has run this system unattended since
2026-11-26: hacking past level 34 with 5M+ XP banked, eight skills
toured to level 5 in four days, the rest of the rotation climbing
daily. The full story and the measured numbers are in the repo's
`README.md`.
