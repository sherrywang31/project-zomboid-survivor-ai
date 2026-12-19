# Run record

Record the run ID, game build, OS, commit, loaded revision marker and comparison run. Mark missing observations as unknown.

## Before the run

- Which decision does this experiment inform? Link its entry in the [decision log](decisions.md).
- What do we predict, and why? Which alternative are we comparing?
- What result would change our minds? Write this down before the run and preserve it afterward.

## Setup

Describe the expected behavior, disposable world, preset, zombie population, other mods, spawn conditions, game speed and activation trigger.

| Game time | Choice and reason | Start | Target or expected effect | Observed outcome | Verdict |
| --- | --- | --- | --- | --- | --- |

## Outcome

- Record elapsed game hours, final state, injuries or cause of death.
- Note obstacles, retries, cancellations, timeouts, errors and any continuing movement.
- Describe any human gameplay input after activation separately from deployment, launch, loading or reset assistance.
- List offline checks and their limits. Record the live verdict as pass, fail or inconclusive.
- Reference sanitized evidence by run ID and identify the next regression case.

## After the run

- Where did the observation differ from the prediction? Separate a verified cause from a hypothesis.
- What did the experiment cost in setup time, interventions and inference charges?
- What should we keep, change or stop doing? What would show the change worked?
- If the result changes direction, add a dated entry to the [retrospective](evolution.md) and [decision log](decisions.md). Update [progress](progress.md) with the next experiment.
