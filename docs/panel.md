# Survivor panel · v0.3.0

The live client loaded revision `0.3.0-r1` on Project Zomboid 42.23.0, macOS ARM. The same disposable single-player Sandbox had no zombies or other mods enabled.

## Live results

The overlay showed Ready, Outside and tile (8097, 11567, 0) at the prior saved location. It displayed 100% health, 8% hunger, 7% thirst, 9% fatigue and zero visible zombies. These values came from the game APIs. The screenshots matched the transition logs. The needs were not independently measured.

| Action | Display and observed behavior |
| --- | --- |
| Start once with F7 | The game paused before movement. Normal speed was resumed without another activation. |
| Walk 1 | The first clear visible direction was −Y. The target and arrival were (8097, 11562, 0). |
| Walk 2 | The panel updated the target to (8097, 11557, 0) after the first arrival. The player reached it and remained idle for 60 ticks. |
| Completion | Both destinations reached. The clock and elapsed minutes continued advancing. |
| Interrupt another run | A duplicate F7 was ignored. Manual movement changed the panel to Stopped / Manual control. The queue cleared with no second walk. |

No mod exception appeared in the session log. The game was closed and the mod disabled after testing.

## Offline coverage

The panel tests simulate a midnight crossing, readings, unknown values and zombie filtering by range, floor, visibility, opacity and death. The walking tests cover both layouts, duplicate starts, arrival, timeout and takeover. Nonzero sightings and a midnight crossing still need verification in a live world.
