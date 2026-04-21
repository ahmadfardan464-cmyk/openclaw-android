# OpenClaw Android - Termux Launcher

Run OpenClaw on Android Termux with automatic Bionic/Android patches.

## Quick Install

```bash
# 1. Install Termux from F-Droid (NOT Play Store)
# 2. In Termux:
pkg update && pkg install proot-distro -y
proot-distro install ubuntu
proot-distro login ubuntu

# 3. Inside Ubuntu proot:
apt update && apt install curl git build-essential -y
curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt install -y nodejs
npm install -g openclaw@latest

# 4. Download the launcher
mkdir -p ~/.openclaw/workspace
curl -o ~/.openclaw/workspace/launch.sh https://raw.githubusercontent.com/ahmadfardan464-cmyk/openclaw-android/main/launch.sh
chmod +x ~/.openclaw/workspace/launch.sh

# 5. Run OpenClaw
bash ~/.openclaw/workspace/launch.sh onboard   # First time setup
bash ~/.openclaw/workspace/launch.sh gateway --verbose  # Start gateway
```

## What This Fixes

1. **`process.platform = android`** → Override to `linux` so OpenClaw doesn't reject it
2. **`os.networkInterfaces()` crash** → Returns safe fallback on Bionic libc
3. **Invalid config keys** → Auto-removes obsolete `ai` key
4. **Read-only `/tmp`** → Falls back to `$HOME/tmp`

## Keep It Alive

```bash
# In a SEPARATE Termux session (not in proot):
termux-wake-lock
```

Also: Android Settings → Battery → Termux → Unrestricted

## Gateway Bind

**ALWAYS select "Loopback (127.0.0.1)"** when asked. LAN/0.0.0.0 will crash on non-rooted Android.

## Dashboard

After starting: open `http://127.0.0.1:18789` in your phone browser.

Token: `openclaw config get gateway.auth.token`