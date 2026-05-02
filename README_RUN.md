# 🚀 Run Satori Playground Locally

## Quick Start

```bash
chmod +x start.sh
./start.sh
```

Then open: **http://localhost:3000**

## Scripts

| Script | Purpose |
|--------|---------|
| `start.sh` | Start the playground |
| `stop.sh` | Stop the server |
| `run.sh` | Advanced script with auto-setup |

## What You Get

### Main Playground (http://localhost:3000)
- Live JSX code editor
- Real-time SVG rendering
- Multiple example templates
- Export to SVG/PNG/PDF

### Function Tester (http://localhost:3000/tester)
- Test satori API functions
- Multiple test cases
- Performance metrics
- JSON output viewer

## Requirements

⚠️ **Important**: This project requires **Node.js 18**

Current version check:
```bash
node --version
```

If you have Node v20+, install Node 18:

```bash
# Install nvm
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash

# Restart terminal, then:
source ~/.nvm/nvm.sh
nvm install 18
nvm use 18

# Now run the project
./start.sh
```

## Usage

### Start Server
```bash
./start.sh
```

### Stop Server
```bash
./stop.sh
# or
kill $(cat playground/.dev.pid)
```

### Rebuild
```bash
pnpm run build
```

### Type Check
```bash
cd playground && npx tsc --noEmit
```

## Troubleshooting

### Server won't start
- Check Node.js version: `node --version` (need v18)
- Kill previous processes: `./stop.sh`
- Reinstall deps: `rm -rf node_modules && pnpm install`

### Port already in use
The script auto-finds the next available port (3000, 3001, 3002...)

### Build errors
```bash
pnpm install
pnpm run build
```

## Project Structure

```
tableai-satori/
├── playground/
│   └── pages/
│       ├── index.tsx      # Main playground
│       └── tester.tsx     # Function tester (NEW)
├── src/                   # Satori library source
├── start.sh              # Simple start script
├── stop.sh               # Stop script
└── run.sh                # Advanced auto-setup script
```

## Features

✅ JSX code editor with syntax highlighting  
✅ Live SVG preview  
✅ Width/height controls  
✅ Font embedding options  
✅ Emoji provider selection  
✅ Export SVG/PNG/PDF  
✅ Function testing interface  
✅ Performance metrics  

---

**Quick command**: `./start.sh` → Open browser → Code!