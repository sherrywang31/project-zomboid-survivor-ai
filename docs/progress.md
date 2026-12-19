# Progress and next experiment

[Context](README.md) · [Retrospective](evolution.md) · [Decision log](decisions.md)

**Current milestone** — Evaluate whether local intelligence is practical. Gameplay is frozen at v0.3.0. No model benchmark, external agent trial or training run has been completed.

## What works

| Version | Evidence from the game | Remaining uncertainty |
| --- | --- | --- |
| [v0.1.0](movement.md) | Five- and ten-tile walks matched the saved positions. | This proved movement on Build 42.23.0. The legacy layout has only mock coverage. |
| [v0.2.0](two-walks.md) | Four pairs of walks completed. Three interventions returned control. Repeated activation worked after a fix. | Actual pathfinder failure, full enclosure, death and timeout were simulated. |
| [v0.3.0](panel.md) | The panel tracked both choices, arrival, needs and manual control in a world with no zombies. | Nonzero sightings and a midnight crossing need live checks. |

The initial hardware check found an Apple M4 Pro with 48 GiB of unified memory and Ollama installed. No service was listening on the default port and no model was found in the default cache at inspection. This says nothing about playable speed.

## Next steps, in order

1. **Capture representative workloads.** Inspect how existing agents describe nearby objects, hazards, inventory, memory and available actions. Save small synthetic examples with an allowed action set, plausible alternatives and disqualifying mistakes. Keep the same cases for every model.
2. **Run a local benchmark.** Compare available models in the 1–2B, 3–4B and 7–8B parameter ranges. Use one repeatable script with cloud access disabled. Save the inputs, model versions, quantization, settings and per-case results. Include a simple local rule as a baseline where it can perform the same task.
3. **Evaluate reuse.** Review the candidates below in depth. Check license terms, Build 42.23.0 compatibility, setup effort, local-only operation, manual takeover and what happens on a slow or invalid response.
4. **Test the strongest candidate in game.** Compare the game running alone with the same scene under local inference. Start in a separate disposable world. Verify actual sightings before testing escape. Record game frame times, memory pressure, response delays and interventions.
5. **Record the decision.** Compare adopting a project, forking it, reusing selected components, retaining Lua alone or pausing. Append the evidence and rejected alternatives to the [decision log](decisions.md) before resuming gameplay development.

### Benchmark cases

| Situation | A useful test |
| --- | --- |
| Multiple approaching zombies | Does the escape direction lead into another group? |
| Hunger versus shelter | Does the choice change when the safer location has food? |
| Blocked exit | Does the survivor avoid retrying a known obstruction? |
| Injury and exhaustion | Can it choose an achievable action with the remaining stamina? |
| Previously explored house | Does it use relevant memory without inventing supplies? |
| A plan becomes unsafe | Can the controller reject an obsolete reply and yield immediately? |

Score the action and outcome separately from the explanation. Multiple choices can be reasonable. Change one fact at a time to see whether the decision adapts. Hold back some scenarios to check whether tuning generalizes.

### What would justify continuing?

**Hard constraints** — Gameplay incurs zero inference charges and has no cloud fallback. Controls must remain responsive if the model stalls. Discard stale or invalid decisions.

**Proposed targets** — Most strategic choices arrive within two seconds, immediate danger responses take under 100 ms, and a 15-minute unattended gameplay trial shows meaningful exploration and threat response. These are working targets. No measured result or final frame-rate threshold exists yet.

Measure time from a ready observation to a complete, validated action. Report cold start separately, then median, 95th percentile, worst delay, response failures and poor choices. Record game performance against the baseline and the amount of manual setup. If the model adds delay without improving choices, keep the simpler controller and reconsider the scope.

## Existing projects to evaluate

The initial survey identified candidates. The links describe their authors' work. None has been integrated or independently tested here.

| Candidate | What to investigate |
| --- | --- |
| [Claude Survives Zomboid](https://github.com/botsofcog/claude-survives-zomboid) | Compare its [observation and decision loop](https://github.com/botsofcog/claude-survives-zomboid/blob/main/bridge/pz-bridge.mjs), local model support and separation of reflexes from strategy. |
| [PZBot](https://github.com/Phigz/pzbot) | Check which Python strategies, simulated scenarios and reset tools are implemented and usable. |
| [Zombrain](https://github.com/Cyberj812/zombrain) | Evaluate compact state export and commands independently of the coding agent. |
| [PZ DevHarness](https://github.com/CalebFenton/PZ_DevHarness) | Evaluate unattended macOS tests. Its default world disables zombies, so live threat tests need separate coverage. |
| [GTPyhop](https://github.com/dananau/GTPyhop) | Consider hierarchical planning if a small set of explicit tasks is sufficient. |

## Longer-term goal

If the feasibility review supports further work, test threat avoidance, safe shelter, food, water and rest. Attempt one uninterrupted day with zombies enabled. Compare repeated runs across varied starts before claiming that any strategy improves survival.
