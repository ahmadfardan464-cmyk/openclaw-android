#!/bin/bash
# OpenClaw Android/Termux Manual Setup
# Bypasses interactive onboard that doesn't work in proot

OPENCLAW_DIR="$HOME/.openclaw"
WORKSPACE_DIR="$HOME/.openclaw/workspace"

mkdir -p "$OPENCLAW_DIR"
mkdir -p "$WORKSPACE_DIR"

# Create hijack.js
cat > "$OPENCLAW_DIR/hijack.js" << 'HIJACK'
const os = require('os');
try { os.networkInterfaces(); } catch(e) {
  os.networkInterfaces = () => ({ lo: [{ address: '127.0.0.1', netmask: '255.0.0.0', family: 'IPv4', internal: true }] });
}
HIJACK

# Ask for API key
echo "🦞 OpenClaw Android Manual Setup"
echo ""
echo "Which AI provider do you want to use?"
echo "  1) Ollama (local/cloud - default: qwen3.5:cloud)"
echo "  2) OpenAI"  
echo "  3) Google Gemini"
echo "  4) Anthropic Claude"
echo ""
read -p "Choice [1-4]: " PROVIDER_CHOICE

case $PROVIDER_CHOICE in
  2)
    PROVIDER="openai"
    DEFAULT_MODEL="gpt-4o-mini"
    read -p "OpenAI API key: " API_KEY
    ;;
  3)
    PROVIDER="google"
    DEFAULT_MODEL="gemini-2.0-flash"
    read -p "Google API key: " API_KEY
    ;;
  4)
    PROVIDER="anthropic"
    DEFAULT_MODEL="claude-sonnet-4-20250514"
    read -p "Anthropic API key: " API_KEY
    ;;
  *)
    PROVIDER="ollama"
    DEFAULT_MODEL="qwen3.5:cloud"
    API_KEY=""
    ;;
esac

read -p "Model name [${DEFAULT_MODEL}]: " MODEL
MODEL=${MODEL:-$DEFAULT_MODEL}

# Generate gateway token
GW_TOKEN=$(node -e "console.log(require('crypto').randomBytes(32).toString('hex'))")

# Create config
cat > "$OPENCLAW_DIR/openclaw.json" << EOF
{
  "gateway": {
    "port": 18789,
    "bind": "127.0.0.1",
    "auth": {
      "token": "${GW_TOKEN}"
    }
  },
  "agents": {
    "defaults": {
      "model": "ollama/${MODEL}"
    }
  },
  "models": {
    "ollama/${MODEL}": {
      "provider": "${PROVIDER}",
      "apiKey": "${API_KEY}"
    }
  }
}
EOF

# If using Ollama, check if local or cloud
if [ "$PROVIDER" = "ollama" ]; then
  echo ""
  echo "Ollama URL:"
  echo "  1) Local (http://127.0.0.1:11434) - if running on this phone"
  echo "  2) Remote VPS (http://187.77.41.182:11434) - your VPS"
  read -p "Choice [1/2]: " OLLAMA_CHOICE
  
  if [ "$OLLAMA_CHOICE" = "2" ]; then
    # Update config with remote Ollama
    node -e "
      const fs = require('fs');
      const cfg = JSON.parse(fs.readFileSync('$OPENCLAW_DIR/openclaw.json', 'utf8'));
      cfg.models['ollama/${MODEL}'].baseURL = 'http://187.77.41.182:11434';
      fs.writeFileSync('$OPENCLAW_DIR/openclaw.json', JSON.stringify(cfg, null, 2));
    "
  fi
fi

echo ""
echo "✅ Setup complete!"
echo ""
echo "Dashboard URL: http://127.0.0.1:18789"
echo "Gateway token:  ${GW_TOKEN}"
echo ""
echo "To start the gateway:"
echo "  bash ~/.openclaw/workspace/launch.sh gateway --verbose"
echo ""
echo "Token saved to: $OPENCLAW_DIR/openclaw.json"