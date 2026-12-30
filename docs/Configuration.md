# Configuration

Everything is environment variables — there are no config files and no
credentials in this package.

## Core variables

| Variable | Required | Default | Meaning |
|---|---|---|---|
| `MCITY_AGENT_ID` | yes | `YOUR-AGENT-ID` (placeholder) | The agent the drivers drive. `feed.py` and `sell_heavy.py` also accept it as their first argument. |
| `MCITY_CONTROL` | no | `mcity-control.mjs` next to the scripts | Path to the game's direct-control helper. Set this when the scripts live in their own folder (the recommended layout). |

## Rotation chain hooks (`rotation_chain.sh`)

| Variable | Default | Meaning |
|---|---|---|
| `ROT_LEG_MINUTES` | `10080` (7 days) | Time cap per leg. Legs normally end by target or stall long before this. |
| `ROT_SKILLS` | full roster | Comma list replacing the non-hacker roster, e.g. `ROT_SKILLS="mining,cooking"`. |
| `ROT_ROUNDS` | `0` | Stop after N rounds. `0` = run forever (until ALL DONE). |

## L5 tour hooks (`tour_chain.sh`)

| Variable | Default | Meaning |
|---|---|---|
| `TOUR_LEG_MINUTES` | `10080` | Time cap per leg. |
| `TOUR_SKILLS` | full roster | Comma list replacing the tour roster. |

## Driver arguments

```
gather_driver.py <skill> <target> [maxMinutes=360]
craft_driver.py  <skill> <target> [maxMinutes=360]
```

`<target>` is a total-XP number, `L<n>` (a level), or `next`
(+1 level, resolved against live progression when the leg starts).

## Fixed policies (edit the code if you disagree)

- **Sell reserve:** `sell_heavy.py` keeps 30 logs and 30 ore for craft
  legs and sells only full batches above the reserve
  (log: 5 → 2 crystal; ore: 3 → 4 crystal).
- **Feeding:** `feed.py` buys 5 fish at a time (58 crystal each, Bison
  Valley Fresh Fish Outlet) when none are carried, and eats until
  hunger state is `normal`. 1 fish = −50 hunger.
- **Stall window:** a driver exits `stalled` after 15 minutes with no
  XP gain.
- **State directory:** `~/.midnight-city/` — progress files
  `gather-<skill>.json`, chain log `gather-chain.log`.
