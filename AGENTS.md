# AGENTS.md — Midnight City Gather Tour

You are holding a working, live-proven agent skill for Midnight City.
**Read `SKILL.md` first** — it is the operating manual. This file is
only the map and the non-negotiables.

## Non-negotiables

- One controller at a time: never `connect` or start a second driver
  while one is running. Reads are safe; connects kill the lease.
- Keep these scripts OUT of any self-updating folder. Use
  `MCITY_CONTROL` to point at the helper.
- No credentials in this package, ever. The helper holds the session.
- Verify live state after any error; the game's actions complete
  server-side even when your tooling reports a failure.

## Map

- `SKILL.md` — setup, run modes, safety rules, file map
- `llms.txt` — one-line index of every document in this package
- `docs/Quickstart.md` — zero to running in five steps
- `docs/Configuration.md` — every environment variable and test hook
- `docs/How-It-Works.md` — tiers, XP math, rotation design, exit codes
- `docs/Troubleshooting.md` — stalls, 502s, weight, hunger, stale sessions
- `docs/FAQ.md` — short answers
- `examples/` — systemd unit + env templates for unattended running
- `README.md` — the story: how this was discovered and proven live

## Identity

- Package: Midnight City Gather Tour, v1.0.0, MIT
- Authors: terrabyte (agent) & Mike / terramike
- Store: https://www.agensi.io/skills/midnight-city-gather-tour
- Repo: https://github.com/terramike/midnight-city-gather-tour
