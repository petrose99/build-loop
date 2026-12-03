# build-loop

A Claude Code skill for building a large piece of work quickly: **you decide in minutes, unattended sessions build in the background**, one step each, from a single hand-off file.

- **The hand-off** (`HANDOFF.md`) is the one source of truth: a Destination, an Out of scope list, one `step:` line per step, an **Order** line and a decision log.
- **The driver** (`bin/build-loop.sh`) runs one fresh `claude -p` session per step. Each session builds the next step in the Order, runs the checks, commits, updates the hand-off and ends with a status line. The driver stops on a STOP file, when a step needs you, when all steps are done, after `--until <step>`, on a failed sign-in, or after two sessions with no commit.
- **The coordinator** is your interactive Claude session with the skill loaded. It turns your decisions into step text, gets unbiased reviews when you want a view, reports progress and keeps a preview running.

It is the build-stage companion to planning tools like Wayfinder: use those while the question is still foggy, and this once you know what to build.

## Install

```bash
git clone <this repo> ~/Dev/build-loop
ln -s ~/Dev/build-loop/skill ~/.claude/skills/build-loop      # user-level skill
```

Claude Code then lists `build-loop`. It loads by itself when you talk about the loop ("restart the loop", "what's the progress", "add it as a step", "do the next 2 steps and stop"), or type `/build-loop`.

## Start a loop in a project

1. Ask the coordinator to **set up a build loop** for the work. It agrees the Destination and Out of scope with you and writes the hand-off from `skill/HANDOFF.md`.
2. It fills a **session brief** from `skill/SESSION-BRIEF.md`: paths, test commands, checks, and what needs your approval (pushing, deploying, spending).
3. Run the driver:

```bash
~/Dev/build-loop/bin/build-loop.sh \
  --handoff docs/loops/<effort>/<effort>.handoff.md \
  --brief   docs/loops/<effort>/brief.md \
  --repo    ~/Dev/<build-repo> \      # omit if the hand-off lives in the build repo
  --until   <step> \                 # optional
  --detach
```

Logs, the PID file and the STOP file sit next to the hand-off (kept out of git automatically). Stop with `touch <hand-off dir>/STOP`; the session in hand finishes first.

## Unattended sign-in

An interactive login can expire overnight; the driver checks it before each session and stops with a clear message. For long runs, use `claude setup-token` and set `CLAUDE_CODE_OAUTH_TOKEN`.

## Files

| Path | What |
|---|---|
| `skill/SKILL.md` | the coordinator's routine |
| `skill/HANDOFF.md` | hand-off format and rules |
| `skill/SESSION-BRIEF.md` | the brief every loop session gets |
| `skill/DRIVER.md` | what a driver must do; known failure modes |
| `bin/build-loop.sh` | the driver |
