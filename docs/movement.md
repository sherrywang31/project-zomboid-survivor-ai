# Movement baseline · v0.1.0

Project Zomboid 42.23.0 (bda9fe80f6), macOS ARM, single-player Sandbox, zero zombie population. Both runs used an idle character on the same stretch of pavement at normal movement speed. The second run followed a full restart with the distance changed in both Lua files.

| Distance | Start (X, Y, Z) | Requested tile | Observed stop (X, Y, Z) | Result |
| --- | --- | --- | --- | --- |
| 5 | 8039.5, 11571.5, 0 | 8044, 11571, 0 | 8044.5, 11571.5, 0 | Pass |
| 10 | 8044.5, 11571.5, 0 | 8054, 11571, 0 | 8054.5, 11571.5, 0 | Pass |

Each run required one F7 press. The second request paused before movement and continued when normal speed resumed. Neither walk received steering input. The saved player coordinates matched each logged arrival. Setup, loading, positioning and triggering were separate steps. These runs do not establish autonomous decision-making.

## What changed

The installed game exports `ISWalkToTimedAction` from `TimedActions/WalkToTimedAction`. The earlier import used the class name for the module and logged a warning. An earlier walk reached its destination but the observer reported a timeout. The corrected observer samples coordinates on `OnTick` and requires displacement followed by 15 stable ticks on the requested tile.

The active version defaults to 10. To reproduce the five-tile variant, close the game and change `local tiles = 10` to `local tiles = 5` in both copies of `DayOneWalk.lua`. Restart and confirm the logged distance.

## Limits

The probe tests square availability but cannot guarantee a clear route. It does not confirm cancellation when the 1,800-tick observation window expires. Confirm the previous action has ended before chaining future walks. The baseline logs identify the distance only. Future runs should also log the loaded revision.

Neither passing run showed a mod Lua exception. The game logged unrelated font, recipe and map warnings and errors. The legacy layout has passed offline checks only.
