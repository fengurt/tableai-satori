# Satori Playground - Quick Start

## One-Command Run 🚀

```bash
./run.sh
```

That's it! The script handles everything:

## What It Does

1. **Cleanup** - Kills previous processes
2. **Node.js Setup** - Auto-installs nvm & Node 18 if needed
3. **Dependencies** - Installs packages
4. **Build** - Compiles satori library
5. **Port Detection** - Finds available port
6. **Start Server** - Launches playground
7. **Health Check** - Waits for ready state

## Access Points

- **Main Playground**: http://localhost:3000
- **Function Tester**: http://localhost:3000/tester

## Features

### Playground Mode
- Live JSX code editor
- Real-time SVG preview
- Adjustable dimensions
- Export SVG files

### Tester Mode
- Test satori functions
- Multiple test cases
- Performance metrics
- JSON output viewer

## Manual Commands

```bash
# Stop server
kill $(cat playground/.satori-dev.pid)

# Or kill all
pkill -f next

# Rebuild
pnpm run build

# Type check
cd playground && npx tsc --noEmit
```

## Troubleshooting

### Script exits with Node.js error
The script will auto-install nvm and Node 18. If it fails:
```bash
# Manual nvm installation
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
source ~/.nvm/nvm.sh
nvm install 18
nvm use 18
./run.sh
```

### Port already in use
Script automatically finds next available port (3000-3030)

### Build fails
```bash
pnpm install
pnpm run build
```

## Files Created

- `playground/pages/tester.tsx` - Testing GUI
- `run.sh` - Universal startup script
- `DEBUG_REPORT.md` - Full documentation

## Requirements

- macOS/Linux
- pnpm (auto-installs Node 18 via nvm)
- curl (for nvm installation)

---

**Quick Start**: `./run.sh` → Open browser → Start coding!