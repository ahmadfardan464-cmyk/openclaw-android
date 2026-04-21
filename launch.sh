#!/bin/bash
# OpenClaw Android/Termux Launcher
# Patches: process.platform (android→linux) + os.networkInterfaces crash
# Usage: bash launch.sh [command] [args]
# Example: bash launch.sh onboard
#          bash launch.sh gateway --verbose

OPENCLAW_DIR="$HOME/.openclaw"
WORKSPACE_DIR="$HOME/.openclaw/workspace"

# Create workspace dir
mkdir -p "$WORKSPACE_DIR"

# Create the platform hijack script
cat > "$OPENCLAW_DIR/hijack.js" << 'HIJACK'
const os = require('os');
const path = require('path');

// Fix 1: os.networkInterfaces() crashes on Android/Bionic
const origNetworkInterfaces = os.networkInterfaces;
try {
  origNetworkInterfaces();
} catch (e) {
  os.networkInterfaces = () => ({ lo: [{ address: '127.0.0.1', netmask: '255.0.0.0', family: 'IPv4', internal: true }] });
}

// Fix 2: Override process.platform from 'android' to 'linux'
// This makes OpenClaw think it's running on Linux (which proot Ubuntu effectively is)
if (process.platform === 'android') {
  Object.defineProperty(process, 'platform', { value: 'linux', writable: false });
}
HIJACK

# Fix config if it has invalid keys
CONFIG="$OPENCLAW_DIR/openclaw.json"
if [ -f "$CONFIG" ]; then
  # Remove invalid "ai" key that causes config errors
  node -e "
    try {
      const fs = require('fs');
      const cfg = JSON.parse(fs.readFileSync('$CONFIG', 'utf8'));
      let changed = false;
      if (cfg.ai) { delete cfg.ai; changed = true; }
      if (changed) {
        fs.writeFileSync('$CONFIG', JSON.stringify(cfg, null, 2));
        console.log('Config fixed');
      } else {
        console.log('Config OK');
      }
    } catch(e) { console.log('Config error:', e.message); }
  "
fi

# Set NODE_OPTIONS to load hijack before OpenClaw starts
export NODE_OPTIONS="-r $OPENCLAW_DIR/hijack.js"

# Set TMPDIR if /tmp is read-only (common on Termux)
if [ ! -w "/tmp" ]; then
  export TMPDIR="$HOME/tmp"
  mkdir -p "$TMPDIR"
fi

echo "🦞 OpenClaw Android Launcher"
echo "   Platform: $(node -e 'console.log(process.platform)')"
echo "   Node: $(node -v)"
echo "   OpenClaw: $(openclaw --version 2>/dev/null || echo 'not found')"
echo ""

# Run openclaw with the command
if [ -z "$1" ]; then
  echo "Usage: bash launch.sh [command]"
  echo "Commands:"
  echo "  onboard    - First time setup"
  echo "  gateway    - Start the gateway"
  echo "  start      - Start the gateway (alias)"
  echo "  doctor     - Run diagnostics"
  echo "  config     - Edit configuration"
  echo ""
  echo "Starting gateway (default)..."
  openclaw gateway --verbose
else
  openclaw "$@"
fi