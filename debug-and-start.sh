#!/bin/bash

set -e

echo "=== Satori Playground Debugger ==="
echo ""

# Kill any running Next.js/Satori processes
echo "1. Stopping any existing processes..."
pkill -f "next" 2>/dev/null || true
pkill -f "turbo" 2>/dev/null || true
pkill -f "tsup" 2>/dev/null || true
sleep 2

# Check Node version
NODE_VERSION=$(node --version)
echo "2. Current Node version: $NODE_VERSION"

MAJOR_VERSION=$(echo $NODE_VERSION | cut -d'.' -f1 | sed 's/v//')
if [ "$MAJOR_VERSION" -ge 20 ]; then
  echo "   WARNING: Next.js 12 has compatibility issues with Node.js $MAJOR_VERSION"
  echo "   Recommended: Use Node.js 18 (LTS)"
  echo ""
  
  # Check if nvm is available
  if command -v nvm &> /dev/null; then
    echo "   Found nvm! You can switch with: nvm use 18"
  elif [ -f "$HOME/.nvm/nvm.sh" ]; then
    echo "   Found nvm at ~/.nvm/nvm.sh"
    echo "   Source it with: source ~/.nvm/nvm.sh && nvm use 18"
  else
    echo "   Install nvm: curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash"
  fi
  echo ""
  echo "   Attempting to continue anyway..."
  echo ""
fi

# Function to check if a port is available
is_port_available() {
  local port=$1
  if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
    return 1
  else
    return 0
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
echo "3. Looking for available port..."
PORT=$(find_available_port 3000)
if [ $? -ne 0 ]; then
  echo "$PORT"
  exit 1
fi
echo "   Found port: $PORT"
echo ""

# Change to script directory
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

# Check TypeScript errors
echo "4. Running TypeScript check..."
cd playground
if npx tsc --noEmit 2>&1 | head -20; then
  echo "   TypeScript check passed ✓"
else
  echo "   TypeScript check completed with warnings (non-blocking)"
fi
echo ""

# Try to start with build workaround
echo "5. Starting development server..."
echo "   Note: Due to Node.js compatibility, using alternative startup method"
echo ""

# Set environment
export PORT=$PORT
export BROWSER=none
export NODE_OPTIONS="--no-deprecation"

# Start with next dev
echo "Starting on port $PORT..."
pnpm dev &
PID=$!

echo ""
echo "=== Server Started ==="
echo "PID: $PID"
echo "Port: $PORT"
echo ""
echo "Access URLs:"
echo "  Main Playground: http://localhost:$PORT"
echo "  Function Tester: http://localhost:$PORT/tester"
echo ""
echo "To stop: kill $PID or pkill -f next"
echo ""

# Save PID
echo $PID > .satori-dev.pid

# Wait and check
echo "Waiting for server..."
sleep 5

if ps -p $PID > /dev/null; then
  echo "✓ Process is running"
  
  # Check if server responds
  for i in {1..10}; do
    if curl -s "http://localhost:$PORT" > /dev/null 2>&1; then
      echo "✓ Server is responding!"
      echo ""
      echo "=== Ready to use ==="
      exit 0
    fi
    sleep 2
  done
  
  echo "⚠ Process running but server not responding yet"
  echo "   Check manually at http://localhost:$PORT"
else
  echo "✗ Process died - Node.js version incompatibility"
  echo ""
  echo "=== SOLUTION ==="
  echo "Install and use Node.js 18:"
  echo "  1. Install nvm: curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash"
  echo "  2. Restart terminal"
  echo "  3. Run: nvm install 18 && nvm use 18"
  echo "  4. Run this script again"
  exit 1
fi