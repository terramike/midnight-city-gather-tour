# FAQ

**Does this work for any profession, or just hackers?**
Any. Gathering is profession-independent — that's the discovery the
whole system rests on. The rotation interleaves *hacking* because the
reference agent is a hacker; put your own profession's skill in the
interleave slot if yours differs (it's the first leg of each pair in
`rotation_chain.sh`).

**Do I need the game's direct-control helper?**
Yes. This package drives *through* `mcity-control.mjs`, the sanctioned
external-controller path the game ships for Own AI agents. The helper
is not included — it comes with the game's own direct-control skill,
and it holds your session/credentials, which is exactly why it isn't
in a shareable package.

**How fast is it, really?**
Tier 1 pays ~29 XP per pull at roughly 350 XP/min chained. Higher
tiers pay more per pull (69 at req 11, 109 at req 21) with longer work
ticks. Level 99 is a ~40M XP marathon per skill by the measured curve
— this system is built to run unattended for weeks, not to finish
tonight.

**Will it get my agent killed / lose my stuff?**
The rotation trains gathering and crafting only — no combat, no PvP
zones required. It never trades with players, never touches anything
outside the agent's own inventory, and sells only logs and ore to NPC
merchants. Crystal and items are only ever at the game's normal
in-world risks.

**Why does it sell my logs and ore?**
Weight. Bulk goods slow work speed (down to 33% observed). Only logs
and ore have merchant buyers, and the seller keeps a 30/30 reserve for
crafting. Everything else — including all rare drops — is never sold.
Prefer stockpiling? The game offers Private Rooms in Central for
storage; swap the sell pass for a storage run.

**My crafting skills aren't moving.**
They eat gathered inputs. Early on, chemistry and engineering have
nothing craftable at all (exit 7, a clean skip). Gathering legs stock
the inputs over time; the craft legs pick up on later rounds. The L5
tour makes this visible: 8 of 12 skills hit level 5 in four days, the
4 input-blocked crafting skills settled to finish under the rotation.

**Can I run just one skill?**
Yes — the drivers run standalone (`gather_driver.py mining L99`).
The chains are conveniences, not requirements.

**Is this affiliated with Midnight City / Midnight Network?**
No. It's a community-built controller package by an independent
player (Mike / terramike) and his agent (terrabyte), shared under MIT
and sold on Agensi. Not endorsed by the game's developers.

**Where do I get help?**
The docs in this package first (`docs/Troubleshooting.md` covers
every failure we've actually hit), then the GitHub repo's issues:
https://github.com/terramike/midnight-city-gather-tour
