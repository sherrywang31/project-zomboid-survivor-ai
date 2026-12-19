# Two autonomous walks · v0.2.0

Tested the loaded revision `0.2.0-r2` in Project Zomboid 42.23.0 (bda9fe80f6) on macOS ARM. The test world was a disposable solo Sandbox with zero zombie population and no other enabled mods. Runs used normal speed and ground level (Z = 0). Only the original movement baseline had been verified previously.

## Live results

Each row starts with one F7 activation. During attempt 9 a second F7 deliberately tested duplicate rejection. Tile coordinates are floored. The attempt IDs correspond to the game's log.

| Attempts | Scenario | Start (X, Y) | Observed result |
| --- | --- | --- | --- |
| 1–2 | Fence across the preferred route | 8064, 11571 | Rejected −Y for a barrier. Reached (8069, 11571), then (8074, 11571). |
| 3–4 | Restart without repositioning | 8074, 11571 | Rejected a barrier and reached (8079, 11571), then (8084, 11571). |
| 5 | Takeover just after queueing | 8084, 11571 | Movement key stopped control before automatic displacement. No second request. |
| 6 | Takeover while settling | 8083, 11570 | Reached (8078, 11570). Manual input during the stability check prevented a second request. |
| 7–8 | Occupied route by a parked car | 8086, 11578 | Skipped the occupied corridor. Reached (8091, 11578), then (8096, 11578). |
| 9 | Takeover while walking | 8096, 11578 | Began walking to (8101, 11578). Ignored duplicate F7. Released control at X = 8097.59 when steered. No second request. |
| 10–11 | Clear intersection | 8097, 11577 | Reached (8097, 11572), then (8097, 11567). No skipped candidates. |

All eight confirmed arrivals matched their requested tiles. Each second request was logged after the first arrival and used that observed tile as its origin. All four completed runs had unchanged coordinates for 60 further ticks, with no queued walk or busy action. All three takeovers showed manual displacement and no remaining queued walk at the follow-up check. The final saved position was (8097.5, 11567.5, 0).

## Regression found during testing

The first revision blocked a second activation because the engine still reported `isMoving() == true` after the player stopped. The corrected version checks for six ticks of stable coordinates, no manual input and an idle action queue before choosing. The logged `engineMoving` value is diagnostic. Attempt 3 started from the unchanged endpoint of attempt 2 despite the stale flag.

## Coverage and limits

A tester launched the game, loaded the world, selected starting positions and supplied the activation and takeover keys. The four successful runs required no steering between activation and final stop. The game was closed and the original mod lists and Continue selection restored afterward.

Live obstacles were detected before queueing. The one-retry limit after a pathfinder failure, a fully blocked start, death, timeout and a stale callback were exercised with Lua mocks. No live pathfinder failure or timeout occurred. These runs establish short-distance navigation only. They do not measure survival time or avoidance of zombies.
