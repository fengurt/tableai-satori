#!/bin/bash

# Kill any running Next.js/Satori processes
echo "Stopping any existing processes..."
pkill -f "next" 2>/dev/null || true
pkill -f "turbo" 2>/dev/null || true
pkill -f "tsup" 2>/dev/null || true

# Wait for processes to terminate
sleep 2

# Function to check if a port is available
is_port_available() {
  local port=$1
  if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
    return 1  # Port is in use
  else
    return 0  # Port is free
  fi
}

# Function to find an available port
find_available_port() {
  local start_port=${1:-3000}
  local max_attempts=${2:-20}
  local port=$start_port

  for ((i=0; i<max_attempts; i++)); do
    if is_port_available $port; then
      echo $port
      return 0
    fi
    ((port++))
  done

  echo "ERROR: No available port found in range $start_port-$((start_port + max_attempts - 1))" >&2
  return 1
}

# Find available port
echo "Looking for available port..."
PORT=$(find_available_port 3000)
if [ $? -ne 0 ]; then
  echo "$PORT"
  exit 1
fi
echo "Using port: $PORT"

# Change to playground directory
cd "$(dirname "$0")/playground" 2>/dev/null || cd "$(dirname "$0")"

# Check if playground directory exists, if not use parent
if [ ! -d "playground" ]; then
  cd .. 2>/dev/null
fi

PLAYGROUND_DIR=$(pwd)/playground

# Set environment and start dev server
export PORT=$PORT
export BROWSER=none  # Don't auto-open browser

echo "Starting satori playground on port $PORT..."
cd "$PLAYGROUND_DIR" && pnpm dev &
PID=$!

echo "Server started with PID: $PID"
echo "Access the playground at: http://localhost:$PORT"
echo "Access the tester at: http://localhost:$PORT/tester"

# Save PID to file for future reference
echo $PID > .satori-dev.pid
echo "PID saved to .satori-dev.pid"

# Wait for server to be ready
echo "Waiting for server to start..."
for i in {1..30}; do
  if curl -s "http://localhost:$PORT" > /dev/null 2>&1; then
    echo "Server is ready!"
    exit 0
  fi
  sleep 1
done

echo "Warning: Server may still be starting. Check manually at http://localhost:$PORT"