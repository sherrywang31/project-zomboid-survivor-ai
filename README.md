# Project Zomboid Survivor AI

Watch a single-player survivor choose what to do, see why each choice was made, and compare how long different strategies keep the character alive.

**Current version · v0.1.0 · Movement prototype**

Press F7 once to request a walk ten tiles along the map's positive X axis. The mod observes movement and reports where the character stopped. Destination selection and autonomous survival are still in development.

The five- and ten-tile variants [passed live tests on Build 42.23.0](docs/movement.md). The mod still uses the ID `DayOneWalk` so this baseline matches the tested installation.

## Try the prototype

1. Close the game. Copy only `DayOneWalk/` into your user `Zomboid/mods/` directory, keeping `42/` and `common/` in place. Back up an existing copy before replacing it.
2. Enable **Day One Walk Test** in a disposable solo world. For the first run, choose a flat open area with zombies disabled. A free tile can still be behind an obstacle.
3. Stand still at normal speed. Press **F7** once and let the character walk without steering.
4. Check `Zomboid/console.txt` for `[DayOneWalk 10]`. Compare the starting and final tile coordinates. A pass requires movement followed by a stop ten tiles farther along X, with Y and Z unchanged.
5. Disable the mod after the run. To roll back, close the game and restore the previous mod folder or remove the test copy.

A timeout ends observation only. The underlying walk may still be active. Check the character before trying another request.

## Run the offline checks

From the repository root with Lua 5.2 or newer, run `lua test_walk.lua`. The harness checks both file layouts at both distances using simulated inputs. Only the installed Build 42 client has been tested live.

## Next milestone

One activation should produce two decisions. Choose a nearby reachable tile, verify arrival, choose a different destination from the new position, then stop. Record the reason for each choice. Verify an open route, a blocked route and manual takeover in separate live runs.

Later milestones include visible threat and needs tracking, escape, food, water and rest. The first survival target is 24 elapsed in-game hours with zombies enabled and no player steering, respawns or supplied resources.

Use the [run template](docs/run-template.md) to record each experiment and distinguish gameplay input from help launching or loading the game.
