# Project Zomboid Survivor AI · Project context

We want to watch a survivor play Project Zomboid, understand its decisions and discover which strategies help it stay alive. The interesting moment is when a plan fails. If the survivor needs water but spots zombies at the shop, can it choose another source and explain why?

**Current position** — Keep [v0.3.0](https://github.com/sherrywang31/project-zomboid-survivor-ai/tree/e8dabcc265fb9740609b9fcf5fc2f402e6f58b67) as the working baseline while we evaluate local decision-making. The next experiment is a benchmark. No model or external framework has been selected.

| Where to go | What it answers |
| --- | --- |
| [How the project evolved](evolution.md) | What surprised us, where we went wrong and which lessons changed our approach |
| [Progress and plan](progress.md) | What works, what remains unverified and what to do next |
| [Decision log](decisions.md) | Why we built the movement prototype and why we paused feature development |
| [Installation and controls](../README.md) | How to run the current version and regain manual control |
| [Run template](run-template.md) | How to record a repeatable experiment |

## What success means

The first survival demonstration is **24 elapsed in-game hours** in a fresh single-player world with zombies enabled. The same character must survive without steering after activation, respawning, invulnerability or extra supplies. Record the starting conditions, interventions and outcome. One successful day demonstrates possibility. Comparing strategies requires repeated runs across varied starts.

Track two kinds of autonomy separately. A character can play without help even if a person launches the game and loads a save. We also want the development tools to handle routine setup, testing and reporting with minimal supervision.

## What exists today

The Lua mod retains its original ID, `DayOneWalk`. One F7 activation chooses two short walks. The controller checks visible terrain, uses the game's timed actions, verifies arrival, and yields to manual input. The panel shows what the controller chose and why, along with the survivor's condition.

The choice follows a fixed direction order. The survivor cannot yet judge the danger of a route, obtain supplies, remember past runs or learn from experience. Its visible zombie count is informational. Live testing has so far used Build 42.23.0 with zombies disabled.

## Constraints that shape the design

- **No paid gameplay inference.** Play must work locally without a paid API, subscription, cloud fallback or an active coding assistant.
- **Control stays responsive.** Manual takeover and urgent reactions must work even when a model is slow, unavailable or wrong. A late answer must never override a newer situation.
- **Keep experiments affordable.** Use repeatable local scripts, compact observations and short reports. Reserve live game runs for behavior that needs the engine. Keep personal saves, machine settings and raw logs out of the public repository.

Update [progress](progress.md) after each experiment. When a choice changes, append a [decision](decisions.md) and identify which earlier plan it replaces. Keep historical test records tied to the version they describe.
