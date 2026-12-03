#!/usr/bin/env bash
# build-loop driver: one fresh, unattended Claude Code session per hand-off step.
#
#   build-loop.sh --handoff FILE --brief FILE [--repo DIR] [--tag WORD]
#                 [--until STEP] [--max N] [--detach]
#
#   --handoff  the hand-off Markdown file (committed in the git repo that holds it)
#   --brief    the session brief, appended to each session's system prompt (re-read every session)
#   --repo     the build repo, if it is not the hand-off's repo (WIP commits go there too)
#   --tag      the status-line word sessions end with (default LOOP): "LOOP: done <step>" …
#   --until    stop after a session reports "done <STEP>"
#   --max      stop after N sessions (0 = no limit, the default)
#   --detach   run in the background; logs next to the hand-off
#
# Stops on: a STOP file next to the hand-off (checked before each session), "owner", "all done",
# --until, --max, a failed sign-in check, or two sessions in a row with no new commit.
# Files next to the hand-off: loop.log, loop-logs/, loop.pid, STOP.
set -u

HANDOFF=""; BRIEF=""; REPO=""; TAG="LOOP"; UNTIL=""; MAX=0; DETACH=0
while [ $# -gt 0 ]; do
  case "$1" in
    --handoff) HANDOFF="$2"; shift 2;;
    --brief) BRIEF="$2"; shift 2;;
    --repo) REPO="$2"; shift 2;;
    --tag) TAG="$2"; shift 2;;
    --until) UNTIL="$2"; shift 2;;
    --max) MAX="$2"; shift 2;;
    --detach) DETACH=1; shift;;
    -h|--help) sed -n 2,19p "$0"; exit 0;;
    *) sed -n 2,19p "$0"; exit 2;;
  esac
done
[ -f "$HANDOFF" ] && [ -f "$BRIEF" ] || { echo "need an existing --handoff and --brief (see --help)"; exit 2; }

HANDOFF=$(cd "$(dirname "$HANDOFF")" && pwd)/$(basename "$HANDOFF")
BRIEF=$(cd "$(dirname "$BRIEF")" && pwd)/$(basename "$BRIEF")
DIR=$(dirname "$HANDOFF")
HREPO=$(git -C "$DIR" rev-parse --show-toplevel 2>/dev/null) || { echo "the hand-off must be inside a git repo"; exit 2; }
[ -z "$REPO" ] && REPO=$HREPO
REPO=$(cd "$REPO" && pwd)
LOG="$DIR/loop.log"; LOGDIR="$DIR/loop-logs"; STOPF="$DIR/STOP"; PIDF="$DIR/loop.pid"
mkdir -p "$LOGDIR"
# The driver's own files never go into a commit.
ex="$(git -C "$HREPO" rev-parse --git-path info/exclude)"; case "$ex" in /*) ;; *) ex="$HREPO/$ex";; esac
reldir=${DIR#"$HREPO"}; reldir=${reldir#/}; [ -n "$reldir" ] && reldir="$reldir/"
for f in loop.log loop-logs/ loop.pid STOP; do grep -qxF "/$reldir$f" "$ex" 2>/dev/null || echo "/$reldir$f" >> "$ex"; done

if [ -f "$PIDF" ] && kill -0 "$(cat "$PIDF")" 2>/dev/null; then
  echo "a loop is already running (pid $(cat "$PIDF")) — see $LOG"; exit 1
fi
if [ "$DETACH" = 1 ]; then
  args=(--handoff "$HANDOFF" --brief "$BRIEF" --repo "$REPO" --tag "$TAG" --max "$MAX")
  [ -n "$UNTIL" ] && args+=(--until "$UNTIL")
  nohup "$0" "${args[@]}" >>"$LOG" 2>&1 &
  echo "detached pid $! — tail -f $LOG"; exit 0
fi
echo $$ > "$PIDF"; trap 'rm -f "$PIDF"' EXIT

say() { echo "[$(date '+%F %T')] $*"; }
state() { echo "$(git -C "$HREPO" rev-parse HEAD 2>/dev/null) $(git -C "$REPO" rev-parse HEAD 2>/dev/null)"; }
rel=${HANDOFF#"$HREPO"/}

stall=0; i=0
while [ "$MAX" -eq 0 ] || [ "$i" -lt "$MAX" ]; do
  i=$((i+1))
  [ -f "$STOPF" ] && { say "STOP found — exiting"; rm -f "$STOPF"; exit 0; }
  # An expired sign-in makes every session fail at once; check before spending a session.
  if ! timeout 90 claude -p "Reply with the single word ok." --output-format text 2>&1 | grep -qi '\bok\b'; then
    say "sign-in check failed — stopping (run: claude auth login, or claude setup-token for unattended jobs)"; exit 1
  fi
  before=$(state)
  say "session $i — next step per the hand-off's Order line"
  out="$LOGDIR/session-$(date +%Y%m%d-%H%M%S).log"
  (cd "$HREPO" && claude -p "Read $HANDOFF and build the next step in its Order line, one step, as the appended brief says." \
    --append-system-prompt "$(cat "$BRIEF")" \
    --permission-mode auto \
    --output-format text) >"$out" 2>&1
  rc=$?
  mark=$(grep -o "$TAG:.*" "$out" | tail -1)
  say "session $i exit $rc — ${mark:-no $TAG line} — log $out"
  after=$(state)   # progress is what the session committed itself; WIP commits below do not count
  # Never leave work uncommitted: a WIP commit in the build repo, and of the hand-off file.
  if [ -n "$(git -C "$REPO" status --porcelain)" ]; then
    git -C "$REPO" add -A && git -C "$REPO" commit -qm "WIP: build loop session $i" && say "WIP commit in build repo"
  fi
  if [ "$REPO" != "$HREPO" ] && [ -n "$(git -C "$HREPO" status --porcelain -- "$rel")" ]; then
    git -C "$HREPO" add -- "$rel" && git -C "$HREPO" commit -qm "Hand-off: WIP after build loop session $i" && say "WIP commit of hand-off"
  fi
  case "$mark" in
    *"$TAG: owner"*) say "needs the owner — stopping"; exit 0;;
    *"$TAG: all done"*) say "all steps done — stopping"; exit 0;;
  esac
  if [ -n "$UNTIL" ] && [ "$mark" = "$TAG: done $UNTIL" ]; then say "done $UNTIL (--until) — stopping"; exit 0; fi
  if [ "$after" = "$before" ]; then stall=$((stall+1)); else stall=0; fi
  [ "$stall" -ge 2 ] && { say "two sessions in a row made no commit — stopping"; exit 1; }
  sleep 5
done
say "reached --max $MAX sessions — stopping"
