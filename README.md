# Project Zomboid Survivor AI

**v0.2.0 · Two autonomous walks**

Press **F7** once in a single-player world. The survivor chooses a nearby destination, walks there and checks the actual arrival tile. It then chooses again from that tile and stops after the second arrival. Move manually to interrupt either walk.

The [live test record](docs/two-walks.md) covers four completed runs and three manual interruptions on Build 42.23.0. The [earlier movement prototype](docs/movement.md) established that single walks worked.

## Try it

1. Close the game. Copy the `DayOneWalk/` directory into your user `Zomboid/mods/` folder. Keep the `42/` and `common/` folders. Back up an existing copy before replacing it.
2. Enable **Project Zomboid Survivor AI (Movement Test)** for a disposable solo world. Start on level ground with zombies disabled. This prototype does not assess danger.
3. Stand still at normal speed with a clear view along a street. Press **F7** once. To test takeover, use a movement key during a walk.
4. Look for `[DayOneWalk 0.2.0-r2]` in `Zomboid/console.txt`. Each `SKIP` explains a rejected direction. Each `REQUEST` reports the chosen tile. After two `ARRIVED` events, expect `STOP reason=two-arrivals` followed by an idle `CHECK`.
5. Disable the mod after testing. To roll back, close the game and restore the previous mod folder or remove this test copy.

## How it chooses

The controller looks five tiles along each map direction in order −Y, +X, +Y, −X. It takes the first visible, level corridor that passes checks for barriers, vehicles and occupied squares. It excludes the original tile and all attempted destinations for this activation. Two consecutive walks can go in the same direction.

Only one walk can run at a time. Arrival requires a completion callback, release of the queued action, observed displacement and 15 stable ticks on the target tile. A confirmed path failure allows one alternative per activation. A timeout after 1,800 ticks requests a stop and ends the run without issuing another walk. Manual input, death, loss of the action or an unexpected endpoint also ends the run.

## Development

Run `lua test_walk.lua` from the repository root with Lua 5.2 or newer. It uses mocks for both Lua layouts. The live tests cover Build 42.23.0 only. Keep both copies of the Lua file identical and use the [run template](docs/run-template.md) for live tests.

Next, display the survivor's current goal, choice and reason in the game. Longer-term work includes threat avoidance, hunger, thirst and rest. The first survival target is 24 elapsed in-game hours with zombies enabled, without manual steering, respawns or supplied resources.
