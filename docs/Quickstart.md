# Quickstart

Zero to a running tour in five steps. Assumes a Midnight City agent on
**Own AI** (direct control) and the game's direct-control helper
(`mcity-control.mjs`) already connected for that agent.

## 1. Put the package in its own folder

Any folder that does **not** update itself. (A self-updating skill
folder will delete these scripts mid-run — learned the hard way.)

## 2. Set the two environment variables

```bash
export MCITY_AGENT_ID=<your-agent-id>
export MCITY_CONTROL=/path/to/mcity-control.mjs
```

`MCITY_CONTROL` is optional if `mcity-control.mjs` sits in the same
folder as the drivers. `examples/env.example` has the template.

## 3. Smoke-test with one short leg

```bash
python3 gather_driver.py woodcutting L2
```

Watch `~/.midnight-city/gather-woodcutting.json` — XP should land
within a minute or two. If it doesn't, see
[Troubleshooting](Troubleshooting) before going further.

## 4. Pick your run mode

```bash
# One skill, one target, then stop:
python3 gather_driver.py mining L10

# The L5 tour (12 skills to level 5, then the rotation takes over):
MCITY_AGENT_ID=<your-agent-id> bash tour_chain.sh

# The full rotation (everything semi-evenly to 99):
MCITY_AGENT_ID=<your-agent-id> bash rotation_chain.sh
```

## 5. Make it unattended (recommended)

Install the systemd unit from `examples/midnight-gather-chain.service`
(adjust the paths and agent id), or run the chain under `nohup`. The
chain survives in-world hiccups on its own; the supervisor's job is
only to survive *your* machine's restarts and session churn.

## Check in any time

```bash
cat ~/.midnight-city/gather-<skill>.json   # per-skill progress
tail ~/.midnight-city/gather-chain.log     # what the chain is doing
```
