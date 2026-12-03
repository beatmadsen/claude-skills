#!/usr/bin/env bash
# Watches builders' worktrees and exits, with one line naming the worktree, when one has gone quiet: no file in it
# changed for MINUTES minutes and no process running with its path on the command line. Run it in the background;
# its exit is the alert. A worktree that has been removed is dropped from the watch; when none is left, it exits.
#
#   watch-worktrees.sh MINUTES WORKTREE [WORKTREE ...]
#
# POLL_SECONDS (default 300) sets how often it looks.
set -u

if [ $# -lt 2 ]; then
  echo "usage: watch-worktrees.sh MINUTES WORKTREE [WORKTREE ...]" >&2
  exit 2
fi
minutes=$1
shift
poll=${POLL_SECONDS:-300}

changed_lately() {
  [ -n "$(find "$1" -path "$1/.git" -prune -o -type f -mmin "-$minutes" -print 2>/dev/null | head -1)" ]
}

# The watcher and the shells that started it carry the paths on their own command lines, as do this pipeline's
# children before they exec, so those are left out: pgrep -f would match them on Linux (BSD pgrep skips ancestors).
ancestors() {
  local pid=$$
  while [ -n "$pid" ] && [ "$pid" -gt 1 ]; do
    printf '%s ' "$pid"
    pid=$(ps -o ppid= -p "$pid" | tr -d ' ')
  done
}

running_from() {
  ps -Ao pid=,ppid=,command= | WATCHED="$1" SELF=$$ SKIP=" $(ancestors)" awk '
    index($0, ENVIRON["WATCHED"]) && $2 != ENVIRON["SELF"] && index(ENVIRON["SKIP"], " " $1 " ") == 0 { found = 1 }
    END { exit found ? 0 : 1 }'
}

while true; do
  sleep "$poll"
  left=0
  for worktree in "$@"; do
    [ -d "$worktree" ] || continue
    left=1
    if ! changed_lately "$worktree" && ! running_from "$worktree"; then
      echo "$(date '+%Y-%m-%d %H:%M:%S') quiet for ${minutes} min: $worktree (no file changed, no process running from it)"
      exit 0
    fi
  done
  if [ "$left" -eq 0 ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') no watched worktree is left"
    exit 0
  fi
done
