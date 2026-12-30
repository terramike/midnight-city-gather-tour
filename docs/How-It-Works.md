# How It Works

## The discovery

Midnight City's automatic work loop (`perform_job`) is
**profession-locked**: it routes your agent to its own profession's job
site and nowhere else. But `gather` is a direct action — **any agent
can gather from any progression source**, whatever its profession.
That one fact turns every source in the game into a training spot.

## Tiers are the whole game

Sources are gated by required skill level — tiers at req **1, 11, 21,
31, 41, 51, 61, 71, 91** — and higher tiers pay much more per pull:

| Tier (req level) | XP per pull | Work ticks |
|---|---|---|
| 1 | ~29 | 3 |
| 11 | ~69 | ~5 |
| 21 | ~109 | ~7 |
| 91 | ~389 (extrapolated) | 12 |

The three measured points fit XP = 25 + 4 × required level. XP per
tick rises at every tier, so **the highest unlocked tier is always the
fastest grind**. `gather_driver.py` discovers the skill's sources from
live progression on every read and steps up automatically the moment
a new tier opens. (Tier tip credited to Beobrand Halfhand,
@beobrandhalfhand on Discord.)

Node IDs encode coordinates (`...-tree-stand-13-49` = x 13, y 49), so
nearest-node selection is arithmetic on the ID plus the agent's live
position. Nodes have 5 uses and regenerate in ~18 ticks. High-tier
sources have far fewer nodes — agility, infiltration, and energy drop
to a single node at the top — so up there, node scarcity replaces XP
rate as the bottleneck.

## The XP curve (measured)

Level 2 at 250 XP; level 3 at 16,704; then 37,584 / 66,816 / 104,400 /
150,336 / 204,624 / 267,264 / 338,256 for levels 4–10. From level 3
the per-level increment grows by exactly 8,352 each level; *if* that
held to 99, max level would sit near **40.1M XP** per skill. The
drivers never trust the extrapolation — they target the level and stop
when the game says so. (The game's own pacing target is ~720 active
hours from 1 to 99 for one focused skill. This is a marathon system.)

## The rotation

`rotation_chain.sh` levels everything semi-evenly instead of maxing
one skill at a time:

- A **leg** trains one skill by **+1 level** (drivers resolve `next`
  at leg start).
- A **hacking leg runs before every other skill's leg** — hacking is
  the reference agent's profession, and it trains by gathering too
  (crypto terminals are tiered progression sources), so the same
  gather driver runs it. Set the interleave skill by putting your own
  profession first if yours differs — the roster order is at the top
  of the chain script.
- Roster: mining, woodcutting, fishing, farming, scavenging, agility,
  infiltration, energy (gathering), then crafting, smithing, cooking,
  chemistry, engineering (crafting legs).
- A skill at 99 drops out. When a full round finds everything at 99,
  the chain prints `ALL DONE` and exits.
- Combat skills (combat, defence, ranged, vitality, bounty_hunting)
  are deliberately **not** in the rotation.

Craft legs (`craft_driver.py`) pick the best recipe training the leg's
skill from live progression — highest unlocked required level with
inputs in the bag — and craft to +1 level. Gathering legs double as
supply runs: `saw_planks` eats logs, `smelt_metal_bar` eats ore,
`cook_fish` eats fish. A craft leg with nothing craftable exits 7 and
the rotation moves on; it will have inputs by next round.

## The exit-code protocol

Drivers and chains communicate by exit code:

| Code | Meaning | Chain's response |
|---|---|---|
| 0 | Target reached | Next leg |
| 2 | Stalled (15 min, no XP) | Log `SKILL <skill> STUCK`, move on |
| 3 | Time cap | Move on |
| 4 | Overburdened | Sell pass, relaunch the leg |
| 5 | Hungry / starving | Feed pass, relaunch the leg |
| 6 | Already level 99 (`next` only) | Note it; skill drops out |
| 7 | Nothing craftable (craft only) | Skip the leg |

## Weight and hunger — the two taxes

**Weight:** logs and ore pile up fast and slow work (the reference run
hit 33% work speed before the first sell). Only logs and ore have
merchant buyers, so `sell_heavy.py` sells full batches above a 30/30
working reserve — the reserve is the crafting stock. Rare drops and
everything unsellable ride along; they weigh little.

**Hunger:** climbs ~+4–5 per hour of activity (normal → hungry →
starving) and slows work. 1 fish = −50 hunger. `feed.py` eats carried
fish or buys more, until the agent reads normal. A feed pass runs at
chain start and whenever a driver exits 5.
