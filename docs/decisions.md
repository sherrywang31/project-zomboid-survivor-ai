# Decision log

[Project context](README.md) · [Progress and next experiment](progress.md)

These entries reconstruct the initial choices and the subsequent feasibility review. **Accepted** records a commitment, **superseded** preserves an earlier direction, and **proposed** identifies an idea that still needs evidence.

## Round 1 · Prove that a survivor can act in the running game

### D01 · Start with one day of observable survival — Accepted

The long-term question is how different strategies affect survival. A single day gives us a concrete first target and leaves room to compare personalities, base building and longer runs later. Explain the survivor's actions on screen so failures can be understood. Measure elapsed game hours across midnight.

### D02 · Keep the working Lua mod as the baseline — Accepted

The reference walk in the handoff predated the live fixes. Its module import failed on the installed build, and the original observer timed out after actual movement. Preserve the corrected local code under the stable mod ID `DayOneWalk`. Use the public repository name `project-zomboid-survivor-ai` because the project extends beyond the day-one milestone.

[Movement evidence](movement.md) · [v0.1.0 commit](https://github.com/sherrywang31/project-zomboid-survivor-ai/commit/74de2bbb002d32162d3074b58af796129d884525)

### D03 · Verify effects and always allow takeover — Accepted

A queued request proves only that the controller asked the game to act. We saw a stale movement flag prevent a valid restart. Use actual displacement, a completion signal, queue state and a stable destination to confirm a walk. Allow one alternative after a confirmed path failure. Stop issuing actions when the player intervenes. Keep mocks and live results distinct.

[Two-walk evidence](two-walks.md) · [v0.2.0 commit](https://github.com/sherrywang31/project-zomboid-survivor-ai/commit/6b119a68f34e8f23fd282bca7fb66290f9b812a0) · [Panel evidence](panel.md) · [v0.3.0 commit](https://github.com/sherrywang31/project-zomboid-survivor-ai/commit/e8dabcc265fb9740609b9fcf5fc2f402e6f58b67)

### D04 · Expand the custom controller one behavior at a time — Superseded by D05–D08

The original sequence was movement, observations, danger avoidance, food, water, rest and a full-day trial. After v0.3.0, the immediate plan was to enable zombies and implement escape. We also considered building a utility engine, optimizing weights and eventually training a reinforcement learning policy. Those were proposals. Only movement and observation had shipped when we paused.

## Round 2 · Test feasibility before investing in a strategy engine

### D05 · Defer training from scratch and a general utility engine — Accepted

The open world makes it costly to anticipate every interaction among threats, needs, terrain and inventory. Replaying whole days to train a new policy could also consume a large amount of machine time. The earlier year-long example assumed 10,000 one-hour runs. We have no evidence that this many samples are required.

Keep simple local calculations where they help, such as comparing escape directions. Evaluate pretrained intelligence for higher-level choices before committing to a larger custom system. Reinforcement learning remains optional. Remembering past failures, changing model weights and demonstrating better survival are three different outcomes.

### D06 · Require zero spending on gameplay inference — Accepted, hard constraint

A playable agent must run without paid model calls or a subscription. Benchmark local inference with cloud fallback disabled. A failed local request must leave control with the local controller or return it to the player. A paid service cannot rescue a failing benchmark.

Development effort is a separate cost. Reduce repeated screen inspection and assistant-driven supervision by automating trials and saving compact summaries.

### D07 · Separate urgent reactions from slower planning — Proposed architecture

A strategic choice such as selecting a water source can tolerate more delay than a nearby attack. Keep emergency responses and action validation in Lua. Test sending a compact observation to a local model only when the situation changes. Accept a short, structured choice only if it is still valid. Discard stale replies after a new threat, changed target or manual takeover.

This design still needs a benchmark and a live trial. The current mod has no model connection or emergency avoidance behavior.

### D08 · Freeze gameplay at v0.3.0 and benchmark before integration — Accepted

First inspect representative inputs and outputs from existing projects. Then compare local models on the same situations, evaluate reusable projects in depth, and run the best candidate alongside the game. Decide whether to adopt, fork, integrate selected components, continue with Lua alone or pause. The [experiment plan](progress.md) defines what evidence to bring back.

The model, runtime, codebase and final latency thresholds remain open. No architecture change follows automatically from a fast benchmark.

## Future entries

Use the next ID, date, short decision title and status. Link the experiment or commit that informed the choice. Preserve the original prediction and add a follow-up when results arrive.

| Record | Question |
| --- | --- |
| Context | What changed, and which earlier decision does this revisit? |
| Options | Which alternatives did we compare under the same constraints? |
| Evidence | What did we observe, what did we assume and what remains unknown? |
| Choice | Why did we choose this option, and what did we give up? |
| Prediction | Which measurable outcome would justify keeping or reversing it? |
| Follow-up | What happened, what did we learn and which decision or regression test followed? |
