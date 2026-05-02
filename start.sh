#!/bin/bash

# Fixed startup script for Node.js v25
echo "🚀 Starting Satori Playground (Next.js 14 + Node.js v25)..."
echo ""

# Kill previous processes
echo "1. Cleaning up..."
pkill -f "next dev" 2>/dev/null || true
pkill -f "next" 2>/dev/null || true
sleep 2

# Find available port
echo "2. Finding port..."
PORT=3000
while lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1; do
  ((PORT++))
done
echo "   ✓ Using port: $PORT"

# Go to project directory
cd "$(dirname "$0")"

# Check dependencies
if [ ! -d "playground/node_modules/next" ]; then
  echo "3. Installing dependencies..."
  cd playground && pnpm install && cd ..
fi

# Start server
echo "3. Starting server..."
cd playground

export PORT=$PORT
export BROWSER=none

# Start in background and capture PID
pnpm dev > /tmp/satori-dev.log 2>&1 &
PID=$!

# Save PID
echo $PID > .dev.pid

echo ""
echo "✅ Server started!"
echo ""
echo "📱 URLs:"
echo "   http://localhost:$PORT"
echo "   http://localhost:$PORT/tester"
echo ""
echo "ℹ️  PID: $PID"
echo "📋 Logs: tail -f /tmp/satori-dev.log"
echo "🛑 Stop: kill $PID"
echo ""

# Wait and check
sleep 5

if ps -p $PID > /dev/null; then
  if curl -s "http://localhost:$PORT" > /dev/null 2>&1; then
    echo "✓ Server is running and responding!"
  else
    echo "⏳ Server starting... check logs with: tail -f /tmp/satori-dev.log"
  fi
else
  echo "✗ Server failed to start. Check logs:"
  tail -20 /tmp/satori-dev.log
fi

echo ""