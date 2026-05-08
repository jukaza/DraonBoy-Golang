#!/usr/bin/env bash
set -euo pipefail
ROOT="$(pwd)"; LOGDIR="$ROOT/.local-logs"; mkdir -p "$LOGDIR"
start_node(){ local s="$1"; echo "starting $s"; cd "$ROOT/$s"; nohup npm run start:prod > "$LOGDIR/$s.log" 2>&1 & echo $! > "$LOGDIR/$s.pid"; cd "$ROOT"; sleep 2; }
for s in dragonboy-pay-service dragonboy-disciple-service dragonboy-item-service dragonboy-game-data-service dragonboy-auth-service dragonboy-user-service dragonboy-social-network-service dragonboy-admin-service dragonboy-queue-service dragonboy-game-service dragonboy-api-gateway; do start_node "$s"; done
echo "starting dragonboy-game-service-go"; cd "$ROOT/dragonboy-game-service-go"; nohup env PATH="$ROOT/.local-bin/go/bin:$PATH" go run ./cmd/api > "$LOGDIR/dragonboy-game-service-go.log" 2>&1 & echo $! > "$LOGDIR/dragonboy-game-service-go.pid"; cd "$ROOT"
echo "started"
