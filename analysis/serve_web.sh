#!/usr/bin/env bash
# Serve artifacts/web on a local HTTP port with a deterministic lifecycle.
#
# WHY THIS EXISTS (2026-09-07). The dev server used to be started ad-hoc, and
# the invocation silently diverged between sessions:
#
#   session A:  pkill -f "http.server 3000" ; nohup python3 -m http.server 3000 &...
#   session B:  setsid python3 -m http.server 3000 ... & echo $! > pidfile
#
# Two failures compounded:
#   1. The kill-first step was DROPPED when the command was swapped for the
#      pidfile variant. The old listener was never killed, so a later
#      `python3 -m http.server 3000` died with "Address already in use" by a
#      process whose own PID nobody had recorded.
#   2. `$!` after `setsid ... &` records the PID of the setsid WRAPPER, not
#      the python listener. The wrapper exits immediately; the pidfile then
#      pointed at a dead PID while the real listener kept the port. So even
#      "kill by pidfile" failed to find the server.
#
# This script is the single source of truth: it is idempotent, always
# kill-first on start, resolves the ACTUAL listening PID (not $!), refuses to
# leave a stale pidfile behind, and logs to a known path. Use it instead of
# hand-rolled `setsid ... &` one-liners.
#
# Usage:
#   serve_web.sh [{start|stop|restart|status}] [PORT]
#   PORT=8080 serve_web.sh start
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WEB_DIR="$ROOT/artifacts/web"
CMD="${1:-start}"
PORT="${2:-${PORT:-3000}}"
PIDFILE="/tmp/libertad-web-$PORT.pid"
LOGFILE="/tmp/libertad-web-$PORT.log"

# The real listener PID for the port, from ss (same-user access). Empty if none.
# ss is Linux-only; on macOS (no ss) the same question goes to lsof.
listener_pid() {
  if command -v ss >/dev/null 2>&1; then
    ss -tlnp 2>/dev/null | grep -E ":$PORT\b" | grep -oE 'pid=[0-9]+' | head -1 | grep -oE '[0-9]+' || true
  else
    lsof -tiTCP:"$PORT" -sTCP:LISTEN 2>/dev/null | head -1 || true
  fi
}

port_in_use() {
  local pid
  pid="$(listener_pid)"
  [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null
}

# Kill whatever currently listens on $PORT and wait until the port is free.
# Uses ss when it can see the pid; falls back to lsof/fuser when the listener
# belongs to another user or namespace and ss hides it — without this fallback
# the port stays bound by a process we never find, and the next start dies with
# "Address already in use" (the incident this script exists to prevent).
kill_listener() {
  local pid
  pid="$(listener_pid)"
  if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
    kill "$pid" 2>/dev/null || true
    echo "serve_web: killed previous listener pid $pid on :$PORT"
  elif command -v lsof >/dev/null 2>&1; then
    local old
    old="$(lsof -ti tcp:"$PORT" 2>/dev/null || true)"
    if [[ -n "$old" ]]; then
      kill $old 2>/dev/null || true
      echo "serve_web: killed previous listener(s) on :$PORT: $old (ss could not see a pid)"
    fi
  elif command -v fuser >/dev/null 2>&1; then
    local n
    n="$(fuser -k "$PORT"/tcp 2>/dev/null || true)"
    if [[ -n "$n" ]]; then
      echo "serve_web: killed listener(s) on :$PORT via fuser (ss/lsof could not see a pid)"
    fi
  fi
  # Bound wait for the socket to actually leave the kernel (bounded, 5s max).
  for _ in $(seq 1 25); do
    port_in_use || break
    sleep 0.2
  done
}

stop() {
  kill_listener
  rm -f "$PIDFILE" "$LOGFILE"
}

# start is ALWAYS kill-first: any previous listener on $PORT is taken over so
# a stale server can never make the next start fail with "Address already in
# use", nor linger silently when its pidfile was lost.
start() {
  kill_listener
  # setsid detaches on Linux; stock macOS has no setsid, so fall back to nohup. Either way the
  # pidfile comes from the real listener below, never from $! of the wrapper.
  local detach=setsid
  command -v setsid >/dev/null 2>&1 || detach=nohup
  ($detach python3 "$ROOT/analysis/server_handler.py" "$PORT" </dev/null >>"$LOGFILE" 2>&1 &)
  rm -f "$PIDFILE"
  local pid=""
  for _ in $(seq 1 20); do
    pid="$(listener_pid)"
    [[ -n "$pid" ]] && break
    sleep 0.2
  done
  if [[ -z "$pid" ]]; then
    echo "serve_web: FAILED to start on :$PORT — see $LOGFILE" >&2
    return 1
  fi
  echo "$pid" >"$PIDFILE"
  echo "serve_web: http://localhost:$PORT  (listener pid $pid, pidfile $PIDFILE, log $LOGFILE)"
}

status() {
  local pid
  pid="$(listener_pid)"
  if [[ -n "$pid" ]]; then
    echo "serve_web: running http://localhost:$PORT  pid=$pid  pidfile=$PIDFILE"
  else
    echo "serve_web: stopped :$PORT"
  fi
}

version() {
  local sha="" date=""
  if [[ -f "$WEB_DIR/build.json" ]]; then
    sha="$(python3 -c "import json,sys;print(json.load(open(sys.argv[1])).get('git_sha',''))" "$WEB_DIR/build.json" 2>/dev/null || true)"
    date="$(python3 -c "import json,sys;print(json.load(open(sys.argv[1])).get('git_date',''))" "$WEB_DIR/build.json" 2>/dev/null || true)"
  fi
  if [[ -n "$sha" ]]; then
    echo "serve_web: libertad web, revisión $sha${date:+ ($date)} — $WEB_DIR"
  else
    echo "serve_web: (sin build.json — corré analysis/build_all.sh primero)"
  fi
}

usage() {
  sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'
}

case "$CMD" in
  start)  start ;;
  stop)   stop ;;
  restart) start ;;  # start is already kill-first; restart is just its alias
  status) status ;;
  version|--version|-V) version ;;
  help|--help|-h) usage ;;
  *) echo "usage: $0 {start|stop|restart|status|version|help} [PORT]"; exit 2 ;;
esac