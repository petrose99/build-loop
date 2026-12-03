# The hand-off file

One file per effort, committed in the coordinating repo (e.g. `docs/loops/<effort>/<effort>.handoff.md`; the driver keeps its log, STOP file and PID next to it). It is written for a reader with no memory: the next loop session, or a fresh coordinator.

## Layout, top to bottom

```markdown
# <effort> hand-off

destination: <one or two lines: what "finished" looks like, and the date it must be true by>
milestone: <name>

## Out of scope
- <work ruled out, one line each, with why and the date>

step: 1 — <name> — done (<commit>)
step: 2 — <name> (owner yes, <date>) — todo. <why> <what to build, ESSENTIAL first> <what NOT to change> <tests> <checks>
step: 3 — <name> — DROPPED by the owner (<date>: <reason>). Do not build any part of it. Was: …

- Order (updated <date>, owner): 1 ✓ → 2 → 4 → 3 → …

## Decision log
- <date> · owner yes · step <id> · <one-line gist> · <source: e.g. fresh Wren review, research NN>

## <id> done (<date>, <commit>)
- Built: … Measured: … Checks: … Verifier: … Left: … Found (for step <id>): …
- NEXT: <id> — <what the next session needs to know>
```

## Rules

- **The Order line decides what is next**, not the step numbering. Step ids can be anything stable (`4zq`); new steps get the next free id and are placed by editing the Order.
- **A step line carries everything a fresh session needs to build it without asking**: the cause (measured, with file and line), the target behaviour, priorities, what to leave alone, tests, and the checks. Overrides of earlier steps are written into the earlier step too.
- **Status words are machine-read**: `todo`, `in progress`, `done (<commit>)`, `DROPPED`. Keep them right after the name.
- **Current, not a diary.** Each finished step gets one short dated section; older `NEXT:` lines lose authority once a newer one exists (repoint them when dropping or reordering).
- **Commit only this file** from the coordinator; one commit per change, message naming the step and the decision.
- **Out of scope and the Destination are checked** every time a step is added; ten good additions in an afternoon are still scope growth, and the owner should see that.
