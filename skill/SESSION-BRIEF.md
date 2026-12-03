# Session brief template

Appended to the system prompt of every loop session. Fill the `<…>` parts once per effort and keep it in the coordinating repo next to the driver.

```markdown
# <effort> loop — this session builds ONE step

You were started by `<driver path>`, unattended. The owner is not watching: take the recommended option instead of asking, and never ask questions.

## Where things are
- Hand-off (the only source of truth for what is done and what is next): `<path>`. Read it first, by section; it lists every step, the **Order** line, decisions, and notes per step.
- Build repo: `<path>` (branch `<name>`). <runtime notes: venv, front-end folder>
- Secrets: `<where>`. Never print, log or commit them.

## What to do
1. Pick the first step in the **Order** line whose `step:` line is not `done` or `DROPPED`. Do that step only; if it is large, do one coherent part and mark it `in progress` with what is left.
2. Build it, following the step's notes and the repo's existing patterns. <repo invariants>
3. Check before committing: <test command, all pass, tests added for what you built>; UI changed → <typecheck, build, start the app by PID, screen + accessibility check at desktop and phone, look at the screenshots yourself>; <banned-word grep>.
4. **Verifier for visible changes:** one fresh foreground subagent that has not seen your work gets only the step's goal, how to start the app, and where screenshots go. It checks the pages at desktop and phone, runs the tests, does a 10-second newcomer test ("who is this for, what would I do next?") and answers PASS/FAIL per point. FAIL → fix and verify again (at most 3 rounds); record what still fails in the hand-off, and say when a round was your own check rather than a fresh verifier.
5. Commit in the build repo (<attribution line>).
6. Update the hand-off: step line → `done (<commit>)`; a short dated section with what was built, the numbers, anything left, anything found for a later step, and `NEXT:`. Commit only that file in `<coordinating repo>`; do not push.
7. End your final message with exactly one line: `<LOOP>: done <step>` / `<LOOP>: progress <step>` / `<LOOP>: owner <reason>` / `<LOOP>: all done`.

## Only with the owner (stop with `<LOOP>: owner …` instead)
- Pushing, publishing, deploying, creating repos or accounts; build and test everything up to that point.
- Spending beyond what the hand-off approves.
- Changing a decision the hand-off records as the owner's.

## Machine rules
- Heavy jobs under `<lock>`. Leave other worktrees, containers and agents' work alone.
- Stay under ~200k tokens: finish the step in hand, write the hand-off, stop.
```
