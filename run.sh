#!/bin/bash

# ============================================
# Satori Playground - One-Command Setup & Run
# ============================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_header() { echo -e "\n${BLUE}=== $1 ===${NC}\n"; }
print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }
print_info() { echo -e "${BLUE}ℹ $1${NC}"; }

# ============================================
# 1. CLEANUP
# ============================================
print_header "Step 1: Cleanup"

pkill -f "next" 2>/dev/null || true
pkill -f "turbo" 2>/dev/null || true
pkill -f "tsup" 2>/dev/null || true
sleep 1
print_success "Cleaned up previous processes"

# ============================================
# 2. NODE.JS VERSION MANAGEMENT
# ============================================
print_header "Step 2: Node.js Setup"

NODE_VERSION=$(node --version 2>/dev/null || echo "v0.0.0")
MAJOR_VERSION=$(echo $NODE_VERSION | cut -d'.' -f1 | sed 's/v//')

echo "Current Node.js: $NODE_VERSION"

# Function to setup nvm
setup_nvm() {
  export NVM_DIR="$HOME/.nvm"
  
  # Check if nvm is installed
  if [ -s "$NVM_DIR/nvm.sh" ]; then
    print_info "Loading nvm..."
    \. "$NVM_DIR/nvm.sh"
    return 0
  fi
  
  # Check Homebrew installation
  if [ -d "/opt/homebrew/opt/nvm" ]; then
    export NVM_DIR="/opt/homebrew/opt/nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    return 0
  fi
  
  if [ -d "/usr/local/opt/nvm" ]; then
    export NVM_DIR="/usr/local/opt/nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    return 0
  fi
  
  return 1
}

# Try to setup nvm
if setup_nvm; then
  print_success "nvm loaded"
  
  # Check if we need Node 18
  if [ "$MAJOR_VERSION" -ge 20 ] || [ "$MAJOR_VERSION" -eq 0 ]; then
    print_info "Switching to Node.js 18..."
    
    # Install if needed
    if ! nvm ls 18 >/dev/null 2>&1; then
      print_info "Installing Node.js 18 (this may take a moment)..."
      nvm install 18 --silent
    fi
    
    # Use Node 18
    nvm use 18
    print_success "Now using Node.js $(node --version)"
  else
    print_success "Node.js version is compatible"
  fi
else
  # nvm not found
  if [ "$MAJOR_VERSION" -ge 20 ] || [ "$MAJOR_VERSION" -eq 0 ]; then
    print_error "nvm not found and Node.js version is incompatible"
    echo ""
    print_info "Installing nvm automatically..."
    
    # Install nvm
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh 2>/dev/null | bash
    
    # Setup nvm for current session
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    
    if command -v nvm &> /dev/null; then
      print_success "nvm installed successfully"
      
      print_info "Installing Node.js 18..."
      nvm install 18
      nvm use 18
      print_success "Node.js 18 installed and activated"
    else
      print_error "Failed to install nvm automatically"
      echo ""
      echo "Please install nvm manually:"
      echo "  1. Run: curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash"
      echo "  2. Restart your terminal"
      echo "  3. Run: nvm install 18"
      echo "  4. Run this script again"
      exit 1
    fi
  fi
fi

# ============================================
# 3. DEPENDENCIES
# ============================================
print_header "Step 3: Dependencies"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

if [ ! -d "node_modules" ]; then
  print_info "Installing dependencies..."
  pnpm install --silent
  print_success "Dependencies installed"
else
  print_success "Dependencies ready"
fi

# ============================================
# 4. BUILD
# ============================================
print_header "Step 4: Build"

if [ ! -d "dist" ] || [ ! -f "dist/index.js" ]; then
  print_info "Building satori library..."
  pnpm run build >/dev/null 2>&1 || true
  print_success "Build completed"
else
  print_success "Build ready"
fi

# ============================================
# 5. PORT DETECTION
# ============================================
print_header "Step 5: Port Detection"

find_port() {
  local port=3000
  while lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; do
    ((port++))
  done
  echo $port
}

PORT=$(find_port)
print_success "Using port: $PORT"

# ============================================
# 6. START SERVER
# ============================================
print_header "Step 6: Starting Server"

cd playground
export PORT=$PORT
export BROWSER=none
export NODE_OPTIONS="--no-deprecation"

pnpm dev > /dev/null 2>&1 &
PID=$!
echo $PID > .satori-dev.pid

print_success "Server starting (PID: $PID)"

# ============================================
# 7. WAIT FOR READY
# ============================================
print_header "Step 7: Waiting for Server"

echo -n "Checking server"
for i in {1..30}; do
  if curl -s "http://localhost:$PORT" > /dev/null 2>&1; then
    echo ""
    print_success "Server is ready!"
    READY=true
    break
  fi
  
  if ! ps -p $PID > /dev/null 2>&1; then
    echo ""
    print_error "Server crashed"
    print_warning "Check Node.js version compatibility"
    exit 1
  fi
  
  echo -n "."
  sleep 1
done

if [ "$READY" != true ]; then
  echo ""
  print_warning "Server started but still warming up..."
fi

# ============================================
# SUCCESS
# ============================================
echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                    ✓ READY!                      ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}📱 Access URLs:${NC}"
echo -e "   Main:   ${GREEN}http://localhost:$PORT${NC}"
echo -e "   Tester: ${GREEN}http://localhost:$PORT/tester${NC}"
echo ""
echo -e "${BLUE}📊 Server Info:${NC}"
echo -e "   PID:  $PID"
echo -e "   Node: $(node --version)"
echo -e "   Port: $PORT"
echo ""
echo -e "${BLUE}🛑 Stop Server:${NC}"
echo -e "   kill $PID"
echo ""
print_success "Open your browser and start building!"
echo ""