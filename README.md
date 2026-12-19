# Project Zomboid Survivor AI

**v0.3.0 · Live survivor panel**

Gameplay development is paused for a local AI feasibility study. See the [project context](docs/README.md), [retrospective](docs/evolution.md), [decision log](docs/decisions.md) and [progress plan](docs/progress.md).

Press **F7** once in a single-player world. The survivor chooses a nearby destination, walks there and checks the actual arrival tile. It then chooses again from that tile and stops after the second arrival. Move manually to interrupt either walk.

The lower-left panel shows the current action, target, reason and player tile. Health measures remaining health. Higher hunger, thirst and fatigue values indicate greater need. The clock shows in-game time. Elapsed time starts at the latest activation and keeps advancing after a stop.

The visible zombie count covers a 12-tile radius on the same floor. It checks visible squares and rendered zombies. Missing data shows as `unknown`. This is a display only. The survivor does not yet avoid threats.

See the [panel test record](docs/panel.md) for the current build. The [previous movement test record](docs/two-walks.md) covers four completed runs and three manual interruptions on Build 42.23.0. The [earlier movement prototype](docs/movement.md) established that single walks worked.

## Try it

1. Close the game. Copy the `DayOneWalk/` directory into your user `Zomboid/mods/` folder. Keep the `42/` and `common/` folders. Back up an existing copy before replacing it.
2. Enable **Project Zomboid Survivor AI (Survivor Panel)** for a disposable solo world. Start on level ground with zombies disabled. This prototype does not assess danger.
3. Stand still at normal speed with a clear view along a street. Press **F7** once. To test takeover, use a movement key during a walk.
4. Look for `[DayOneWalk 0.3.0-r1]` in `Zomboid/console.txt`. Each `SKIP` explains a rejected direction. Each `REQUEST` reports the chosen tile. After two `ARRIVED` events, expect `STOP reason=two-arrivals` followed by an idle `CHECK`.
5. Disable the mod after testing. To roll back, close the game and restore the previous mod folder or remove this test copy.

## How it chooses

The controller looks five tiles along each map direction in order −Y, +X, +Y, −X. It takes the first visible, level corridor that passes checks for barriers, vehicles and occupied squares. It excludes the original tile and all attempted destinations for this activation. Two consecutive walks can go in the same direction.

Only one walk can run at a time. Arrival requires a completion callback, release of the queued action, observed displacement and 15 stable ticks on the target tile. A confirmed path failure allows one alternative per activation. A timeout after 1,800 ticks requests a stop and ends the run without issuing another walk. Manual input, death, loss of the action or an unexpected endpoint also ends the run.

## Development

Run `lua test_walk.lua` and `lua test_panel.lua` from the repository root with Lua 5.2 or newer. These use mocks for both Lua layouts. The live tests cover Build 42.23.0 only. Keep the two Lua layouts identical and use the [run template](docs/run-template.md) for live tests.

The next experiment compares the quality and speed of local decisions with zero paid inference. The first survival target remains 24 elapsed in-game hours with zombies enabled, without manual steering, respawns or supplied resources.
