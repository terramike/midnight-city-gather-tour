# Troubleshooting

Every entry here happened in live play. Check the progress file
(`~/.midnight-city/gather-<skill>.json`) and the chain log
(`~/.midnight-city/gather-chain.log`) first — they tell you which one
you're looking at.

## A leg stalls (`SKILL <skill> STUCK`, exit 2)

The driver saw no XP gain for 15 minutes. The usual cause is the game
server dropping queued actions (the host throws occasional 502s) —
not a local bug. The rotation logs it and moves on; the skill gets
picked up next round. Occasional stalls are normal (the reference run
has dozens). A stall *cluster* — every leg stalling in one evening —
is the game having a bad day; the system rides it out on its own.

## The driver died and the agent is working unsupervised

A killed supervisor loses its direct-control lease, but the in-world
job loop keeps running server-side. Reconnect **once**, verify live
state with `progression`/`inventory` reads, then re-attach a driver or
`stop-work`. Never leave the agent running unsupervised without
knowing it.

## "404 Not Found" on plain reads / stale session

The saved control session went stale (typically after the host machine
restarted). Recovery, in order: confirm no driver is running, run the
helper's `connect` **once**, verify with a live `progression` read,
relaunch the chain. Never `connect` while a driver runs — it kills
the driver's lease (see below).

## Someone/something else connected and my driver stopped

One controller at a time. A second control session — yours, another
tool's, a well-meaning `connect` — kills the running driver's lease.
Reads are always safe; connects are not. Find the second controller
and stop it, then relaunch.

## Work speed is crawling (overburdened)

Logs and ore are heavy. The chain sells on exit 4 and at round start,
but if you're running a bare driver, run `sell_heavy.py` yourself.
Check the `load` block in an `inventory` read — `state` and
`workSpeedPercent` tell you how bad it is.

## The agent is starving

Hunger slows work just like weight does. Run `feed.py` (it buys fish
if the bag is empty — 58 crystal each at the Fresh Fish Outlet — and
eats to normal). If crystal is short, fishing legs stock fish for
free.

## My scripts vanished mid-run

You put them inside a folder that updates itself (typically the
game's skill folder). A self-update replaced the folder and deleted
them, while the chain kept executing its in-memory copy and every new
driver launch failed. Move the package to its own folder and set
`MCITY_CONTROL` to point at the helper. This is hard rule 2 in
`SKILL.md`.

## A craft leg exits instantly (exit 7)

Nothing craftable: no unlocked recipe has its inputs in the bag.
Chemistry and engineering sit here early — their inputs (herbs, scrap,
wiring) come from gathering legs that haven't stocked them yet. The
rotation treats 7 as a skip, not a failure. If you want a craft skill
*now*, gather its inputs first.

## Trades report "pending" forever

Travel and trades complete server-side on their own clock (~2–4
minutes is normal). Poll `inventory` before concluding a trade failed;
`sell_heavy.py` and `feed.py` already verify this way.

## Progress file shows `xp: null`

Progression reads are failing (usually the stale-session case above,
or a missing proxy/env the helper needs). Fix the read path first —
the drivers can't steer blind, and a wedged read loop is what the
15-minute stall exit exists to catch.
