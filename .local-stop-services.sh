#!/usr/bin/env bash
set -euo pipefail
if [ -d .local-logs ]; then
  for f in .local-logs/*.pid; do
    [ -f "$f" ] || continue
    p=$(cat "$f" || true)
    [ -n "$p" ] && kill "$p" 2>/dev/null || true
  done
fi
pkill -f 'node dist/src/main' 2>/dev/null || true
pkill -f 'go run ./cmd/api' 2>/dev/null || true
pkill -f '/tmp/go-build.*/exe/api' 2>/dev/null || true
