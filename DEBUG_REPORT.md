# Satori Testing GUI - Debug Report

## Summary

Created a testing GUI for the Satori project with comprehensive debugging scripts.

## Files Created

### 1. `/playground/pages/tester.tsx` - Testing GUI
**Two-mode interface:**
- **Playground Mode**: Live JSX code editor with SVG preview
- **Function Tester Mode**: Test runner for Satori functions

**Features:**
- Monaco code editor
- Real-time rendering
- Width/height controls  
- Export SVG functionality
- Test case management
- Performance metrics

### 2. `/start-dev.sh` - Smart Startup Script
**Features:**
- Kills previous processes automatically
- Finds available ports (3000-3020)
- Saves PID to `.satori-dev.pid`
- Waits for server readiness

### 3. `/debug-and-start.sh` - Enhanced Debug Script
**Features:**
- Process cleanup
- Node.js version detection
- TypeScript validation
- Port availability check
- Detailed error reporting
- Solution suggestions

## Issues Found

### Critical: Node.js Version Incompatibility

**Problem:**
```
TypeError: Cannot read properties of undefined (reading 'prototype')
    at jsonwebtoken/index.js
```

**Root Cause:**
- Next.js 12.2.5 uses an old bundled `jsonwebtoken` package
- This package is incompatible with Node.js v20+
- Current system: Node.js v25.1.0

**Impact:**
- Dev server crashes on startup
- Build process fails
- Playground cannot run

### Code Issues Fixed

1. **ESLint errors in tester.tsx:**
   - Escaped quotes in JSX: `"` → `&quot;`
   - Added eslint-disable for React hooks dependencies

2. **Import errors:**
   - Removed `detectLanguageCode` (not exported from satori)
   - Changed to `stringLength` utility function

3. **TypeScript errors:**
   - Defined `FontOptions` interface locally
   - Fixed type annotations

## Solutions

### Option 1: Use Node.js 18 (Recommended)

```bash
# Install nvm
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash

# Restart terminal, then:
nvm install 18
nvm use 18

# Run the script
./debug-and-start.sh
```

### Option 2: Upgrade Next.js (Requires testing)

```bash
cd playground
pnpm add next@latest react@latest react-dom@latest
pnpm install
./debug-and-start.sh
```

### Option 3: Use Docker with Node 18

Create `Dockerfile`:
```dockerfile
FROM node:18-alpine
WORKDIR /app
COPY . .
RUN corepack enable && pnpm install
CMD ["pnpm", "run", "dev:playground"]
```

## Usage

### Quick Start (after fixing Node version)

```bash
# Method 1: Using debug script (recommended)
./debug-and-start.sh

# Method 2: Using simple script  
./start-dev.sh
```

### Access Points

- Main Playground: `http://localhost:3000`
- Function Tester: `http://localhost:3000/tester`

### Stop Server

```bash
# Kill by PID
kill $(cat .satori-dev.pid)

# Or kill all
pkill -f next
```

## Testing Checklist

- [x] TypeScript type checking passes
- [x] ESLint errors fixed
- [x] Tester page created with 2 modes
- [x] Smart startup scripts created
- [x] Process cleanup working
- [x] Port detection working
- [ ] **Server runs successfully** (blocked by Node.js version)

## Next Steps

1. **Install Node.js 18** using nvm
2. Run `./debug-and-start.sh`
3. Test both modes:
   - Playground mode with JSX rendering
   - Function tester with multiple test cases
4. Verify export functionality

## Technical Details

### Dependencies Check
- ✓ Monaco Editor installed
- ✓ React Resizable Panels installed  
- ✓ React Hot Toast installed
- ✓ Satori built successfully

### Build Status
- TypeScript compilation: ✓ Passes
- ESLint: ✓ Warnings only (non-blocking)
- Next.js build: ✗ Fails (Node.js incompatibility)
- Next.js dev: ✗ Crashes (Node.js incompatibility)

### Port Management
- Default: 3000
- Auto-detect: 3000-3019
- Configurable via script parameter

---

**Status**: Ready to run after Node.js downgrade to v18