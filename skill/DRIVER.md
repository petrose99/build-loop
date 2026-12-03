# The driver

A shell script that runs one fresh `claude -p` session per step, unattended, with the session brief appended to the system prompt. This repo ships one: `bin/build-loop.sh --handoff FILE --brief FILE [--repo DIR] [--tag WORD] [--until STEP] [--max N] [--detach]` (`--help` for details). A project may keep its own driver instead; it must do what is listed below.

## What it must do

- **One session per step**, permission mode suitable for unattended work, output saved to a per-session log; one line per session start and exit in the main log, with the session's final status line.
- **Read the status line** the session ends with (`<LOOP>: done <step>` / `progress <step>` / `owner <reason>` / `all done`) and stop on `owner` or `all done`.
- **STOP file** checked before each session start; removed when honoured.
- **WIP commits** in the build repo (and of the hand-off) after a session that ended without a status line, so nothing is lost.
- **Two sessions in a row with no new commit → stop.** This is what ends the loop when something outside it is broken.
- **PID file** and a `--detach` mode.
- `--until <step>` (stop after that step is done, no watcher needed) and a sign-in check before each session; `bin/build-loop.sh` has both.

## Known failure modes

- **Sign-in expiry**: sessions exit at once with "Failed to authenticate"; the two-failure rule stops the loop overnight. Check the session logs for auth errors first; `claude setup-token` with `CLAUDE_CODE_OAUTH_TOKEN` avoids expiry for unattended jobs.
- **Self-matching waits**: `pgrep -f`/`pkill -f` patterns in a loop match the loop's own command line; match by PID file, or with a `[x]name` pattern plus a timeout.
- **Live model keys in checks**: screen checks that assert agent output can fail when a live key is set (slow or empty answers, rate limits). Sessions run those checks with the key blanked unless the step is about the live model.
- **Shared machine**: heavy jobs under a lock (`flock`), never touch other worktrees or containers.
- **A preview server** started before a step keeps serving that step's old server code; restart it by PID after steps that change the server.
- **Tunnels to a server that checks the Host header** answer 421; pass the local host header (`cloudflared --http-host-header 127.0.0.1:<port>`). Quick tunnels can be rate-limited (429): retry after ~45 s.
