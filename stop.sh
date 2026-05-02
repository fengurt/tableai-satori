#!/bin/bash

# Stop Satori playground
# Usage: ./stop.sh

echo "🛑 Stopping Satori Playground..."

# Method 1: Kill by PID file
if [ -f "playground/.dev.pid" ]; then
  PID=$(cat playground/.dev.pid)
  if ps -p $PID > /dev/null 2>&1; then
    kill $PID
    echo "✓ Stopped server (PID: $PID)"
  fi
  rm playground/.dev.pid
fi

if [ -f "playground/.satori-dev.pid" ]; then
  PID=$(cat playground/.satori-dev.pid)
  if ps -p $PID > /dev/null 2>&1; then
    kill $PID
    echo "✓ Stopped server (PID: $PID)"
  fi
  rm playground/.satori-dev.pid
fi

# Method 2: Kill by process name
pkill -f "next dev" && echo "✓ Stopped Next.js dev server"
pkill -f "turbo" && echo "✓ Stopped Turbo"

echo ""
echo "✅ All processes stopped"