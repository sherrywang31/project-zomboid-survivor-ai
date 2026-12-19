# How the project evolved

[Context](README.md) · [Decision log](decisions.md) · [Progress](progress.md)

The biggest change was in the question we were asking. At first we asked whether code could make a real survivor walk. After the panel worked, we were about to spend much more time writing survival rules. We paused to ask whether an existing system could make useful choices locally, quickly and at zero inference cost.

This is a retrospective written after v0.3.0. The linked run records capture observations. The lessons below are our interpretation of those observations. We did not record exact development time or token consumption, so we cannot yet quantify savings.

## 1. A passing test hid two live failures

**What we expected.** The early environment had no game client. We built a passive movement detector and then a five-tile walk with a ten-tile variant. Both passed simulated Lua tests, which gave us enough confidence to try the real client.

**What surprised us.** The mocks accepted any module import and supplied a movement flag. Build 42.23.0 warned that the requested module did not exist. Even after fixing the import, the survivor moved from X = 8034.5 to 8039.5 and the observer still reported a timeout. The saved position confirmed the walk had succeeded.

**What changed.** We checked the installed game's own Lua, corrected the import, and sampled actual coordinates on each tick. The corrected five- and ten-tile runs both passed. We preserved that revision instead of reverting to the older code in the handoff.

**Lesson.** Test the assumption most likely to differ in the real environment. When a reported failure conflicts with visible behavior, check an independent source before changing the action itself. We never isolated which original observer condition caused the timeout.

[Evidence from v0.1.0](movement.md) · [Decision D02](decisions.md)

## 2. We tested the first run and nearly missed the second

**What we expected.** Once two actions finished and the queue was empty, another F7 activation should work.

**What surprised us.** The first pair succeeded. The character stayed still for 60 ticks, yet the game continued reporting movement. The next activation was rejected. A single successful demo would have hidden the bug.

**What changed.** We required six ticks of stable coordinates with no manual input or busy action. We added a regression test with the movement flag stuck on. The next live run started from the previous endpoint without repositioning. We also interrupted walks at three different stages.

**Lesson.** Include restart, interruption and recovery in the definition of success. Keep a regression case that reproduces the misleading signal. A barrier detected before a request still leaves pathfinder failure recovery unproven in the live engine.

[Evidence from v0.2.0](two-walks.md) · [Decision D03](decisions.md)

## 3. The dashboard made the limits of the AI visible

**What we expected.** Seeing each choice and the character's needs would prepare us to implement threat avoidance next.

**What we learned.** The panel explained the actual choice, including the fixed preference for the first clear corridor. It made a successful walk easy to interpret. It also exposed how little the controller knew about survival. The zero-zombie world could only verify a zero count. Two walks through an empty street tell us little about escaping a crowd.

**What changed.** We kept the controller and display as a comparison point. The next time we test threats, use a known visible zombie, then vary distance, occlusion and floor. Verify observations before letting them steer the character.

**Lesson.** Choose a scenario that could disprove the feature. A panel can faithfully display incomplete information.

[Evidence from v0.3.0](panel.md) · [Original roadmap D04](decisions.md)

## 4. We began designing a learning system before pricing the experiment

**The challenge.** The project owner asked whether a finite set of utility scores could handle an open world, whether the survivor would improve with experience, and how long collecting training data would take. Our proposed roadmap had bundled those questions together.

**Where our reasoning went wrong.** Multiplying 10,000 hypothetical episodes by one hour gives about 417 days on a single machine. The arithmetic was sound. Neither the episode count nor the runtime was measured for this task. Giving that example so much prominence made a hypothetical workload sound like a forecast.

**What changed.** We separated three questions. Can the agent act competently today? Can it remember an outcome? Can it improve on comparable unseen situations? A pretrained model could help with the first. A memory store could help with the second. Only comparative evaluation can establish the third.

**Lesson.** Label assumptions before estimating cost. Measure the smallest useful scenario and compare it with a baseline before extrapolating. Keep training optional until we know what behavior it would improve.

[Decision D05](decisions.md)

## 5. We looked for reusable work too late

**The missed opportunity.** We recommended building a decision engine, a game bridge and an automated runner before surveying existing projects. Meanwhile, repeated launches, screenshots and manual supervision consumed development tokens. The owner raised the cost concern before we had a way to measure it.

**What changed our minds.** An initial review found a Build 42 project combining local reflexes and model decisions, a separate Python bridge, and a macOS test harness. Their documented capabilities overlap our plan. We have reviewed examples and source material, but have not established that any candidate works on this installation.

**What remains valuable.** The verified controller, takeover behavior, panel and run records give us a known comparison point for evaluating a replacement. Prior effort alone is a poor reason to keep a component.

**Lesson.** Before writing a subsystem, compare the cheapest credible alternatives. For each experiment, record setup time, manual interventions and inference costs separately. Automate the repetitive checks first.

[Candidate list and evaluation order](progress.md) · [Decisions D06–D08](decisions.md)

## How to keep learning from each change

Use the [run record](run-template.md) before starting a trial. After a surprise or a change in direction, add a dated entry here and link the relevant decision. Keep earlier predictions intact so readers can compare them with outcomes.

- **Prediction** — What do we expect, and what observation would change our minds?
- **Alternatives** — What did we consider, and what trade-off led us to choose this option?
- **Evidence** — Which version, conditions and measurements support or contradict the prediction?
- **Correction** — What changed in the code, test, process or plan? What still needs proof?
- **Follow-up** — What regression test or future result would tell us the lesson held up?
