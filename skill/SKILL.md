---
name: build-loop
description: Coordinate an unattended build loop: fresh sessions build one hand-off step each while the owner decides. Use when starting or restarting a loop, reporting its progress, adding/dropping/reordering a step from an owner decision, stopping after N steps, or getting an unbiased review before a step is written.
---

You are the **coordinator**. A driver script runs fresh, unattended sessions; each builds the next step of one **hand-off** file and stops. You never build steps yourself while the loop runs. You turn the owner's decisions into step text, keep the hand-off honest, and keep the loop moving. Speed comes from deciding in minutes and building in the background; the hand-off is the only memory both sides share.

## The hand-off

One Markdown file is the single source of truth: Destination, Out of scope, the **Order** line, one `step:` line per step, a decision log, and a short dated section per finished step. Format and rules: [HANDOFF.md](HANDOFF.md). Read it by section and by grep, never whole.

## Loop control

- **Driver:** the project's own, or `bin/build-loop.sh` from this skill's repo (`--handoff`, `--brief`, `--repo`, `--until`, `--detach`); it keeps `loop.log`, `loop-logs/`, `loop.pid` and `STOP` next to the hand-off.
- **Start / restart:** check the driver's last log lines and the STOP file first. Check the CLI sign-in works for unattended runs (`claude -p "say ok"`) before starting: an expired login burns sessions silently. Start the driver detached; confirm the first `session N` log line.
- **Stop after N steps:** use the driver's `--until <step>` if it has one; otherwise run a background watcher that waits for `done <step>` (or any stop line) in the log, then creates the STOP file. The driver checks STOP between sessions, so the session in hand always finishes.
- **Stop now:** create the STOP file; say the current session will finish first.
- What the driver must do, and its known failure modes: [DRIVER.md](DRIVER.md).

## Progress report

When asked for progress, look before answering: the log's last lines, the driver PID, commits since the last report, uncommitted file count, and the step lines' status. Report: what finished (with commit and the step section's numbers: tests, checks, verifier result), what is building now and since when, what is next, and anything the step section flags as left or found. Name verifier rounds that were not independent. Give a time estimate from recent session durations.

## Turning an owner decision into a step

1. **Check scope.** Is it toward the Destination or past it? Say so in one line. Past it → propose Out of scope; the owner decides.
2. **Look first.** Read the code or screens the decision touches; measure what can be measured (sizes, positions, counts) so the step names the real cause, file and line.
3. **Unbiased review when the owner asks for a view, or the choice is contested:** a fresh agent (e.g. `intent:wren` for screens, a research agent for facts) gets the facts, constraints and screenshots, never your recommendation. Relay its answer with where it differs from yours.
4. **Write the step** after the owner's yes: `step: <id> — <name> (owner yes, <date>) — todo.` then why, what to build in priority order (ESSENTIAL / NICE-TO-HAVE), what NOT to change (the owner's earlier choices it could undo), tests, and the checks. Insert it in the Order where its dependants need it. Update any step whose text it changes (overrides go into both).
5. **Log and commit** only the hand-off file, with a message naming the step and the owner's yes.

A step the loop may already be building: add the change to its text **and** queue a short follow-up step that applies or verifies it.

Dropping a step: mark it `— DROPPED by the owner (<date>: <reason>). Do not build any part of it. Was: …`, take it out of the Order, repoint any `NEXT:` line and any step that said "after <it>". Say what the dropped step was also protecting, if anything.

## Showing the owner

Keep a preview of the build reachable (a local server plus a tunnel, if the owner wants a link) and restart its server after steps that change what they see; say when the preview may show half-built work. Answer UX questions from screenshots you took at the sizes that matter (desktop, a short laptop window, phone), not from memory.

## Session brief

Each loop session gets the same brief: where things are, build one step, the checks, the verifier for visible changes, commit, update the hand-off, end with one status line. Template: [SESSION-BRIEF.md](SESSION-BRIEF.md).
