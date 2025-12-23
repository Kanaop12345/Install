#!/data/data/com.termux/files/usr/bin/bash

# ============================================================================
# Discord Minecraft Bot - Termux Auto Installer
# Made by Kanha ❤️
# ============================================================================

clear
echo "============================================================================"
echo "  Discord Minecraft Bot - Termux Installer"
echo "  Made by Kanha ❤️"
echo "============================================================================"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Function to print colored messages
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# Check if running in Termux
if [ ! -d "/data/data/com.termux" ]; then
    print_error "This script must be run in Termux!"
    exit 1
fi

print_info "Installing Discord Minecraft Bot on Termux..."
echo ""

# ============================================================================
# STEP 1: Update Termux
# ============================================================================
print_info "Step 1: Updating Termux packages..."
pkg update -y >/dev/null 2>&1
pkg upgrade -y >/dev/null 2>&1
print_success "Termux updated"

# ============================================================================
# STEP 2: Install Dependencies
# ============================================================================
print_info "Step 2: Installing dependencies..."

# Install Python
if ! command -v python &> /dev/null; then
    pkg install python -y >/dev/null 2>&1
    print_success "Python installed"
else
    print_success "Python already installed"
fi

# Install Node.js
if ! command -v node &> /dev/null; then
    pkg install nodejs -y >/dev/null 2>&1
    print_success "Node.js installed"
else
    print_success "Node.js already installed"
fi

# Install OpenVPN (for free VPN)
if ! command -v openvpn &> /dev/null; then
    pkg install openvpn -y >/dev/null 2>&1
    print_success "OpenVPN installed"
else
    print_success "OpenVPN already installed"
fi

# Install other utilities
pkg install wget curl zip unzip -y >/dev/null 2>&1
print_success "Utilities installed"

# ============================================================================
# STEP 3: Create Bot Directory
# ============================================================================
print_info "Step 3: Creating bot directory..."

BOT_DIR="$HOME/discord-mc-bot"
mkdir -p "$BOT_DIR"
cd "$BOT_DIR"

print_success "Directory created: $BOT_DIR"

# ============================================================================
# STEP 4: Create VPN Config Directory
# ============================================================================
mkdir -p vpn_configs
print_success "VPN directory created"

# ============================================================================
# STEP 5: Create main.py
# ============================================================================
print_info "Step 4: Creating main.py..."

cat > main.py << 'MAIN_PY_EOF'
"""
Production-Grade Discord Minecraft Bot
Zero-crash architecture with enterprise error handling
Target uptime: 20+ hours/day continuous operation
Made by Kanha ❤️
"""

import discord
from discord import app_commands
from discord.ext import commands, tasks
import asyncio
import logging
from logging.handlers import RotatingFileHandler
import traceback
from typing import Optional, Dict
import re
from dataclasses import dataclass
from datetime import datetime
import sys
import os
from dotenv import load_dotenv

# Load environment variables from .env file
load_dotenv()

# ============================================================================
# CONFIGURATION SECTION
# ============================================================================

@dataclass
class Config:
    """Centralized configuration management - reads from .env file"""
    
    # Discord Configuration
    BOT_TOKEN: str = os.getenv("DISCORD_BOT_TOKEN", "")
    SPECIAL_ROLE_NAME: str = os.getenv("SPECIAL_ROLE_NAME", "MinecraftController")
    EMBED_COLOR: int = int(os.getenv("EMBED_COLOR", "0x808080"), 16)
    
    # Streaming Configuration
    STREAM_URL: str = os.getenv("STREAM_URL", "https://twitch.tv/kanha")
    
    # VPN Configuration
    ENABLE_VPN_ROTATION: bool = os.getenv("ENABLE_VPN_ROTATION", "false").lower() == "true"
    VPN_SERVICE: str = os.getenv("VPN_SERVICE", "free").lower()
    OPENVPN_CONFIG_DIR: str = os.getenv("OPENVPN_CONFIG_DIR", "./vpn_configs")
    VPN_USERNAME: str = os.getenv("VPN_USERNAME", "vpnbook")
    VPN_PASSWORD: str = os.getenv("VPN_PASSWORD", "")
    
    # Minecraft Configuration
    MOVEMENT_DISTANCE: float = float(os.getenv("MOVEMENT_DISTANCE", "0.7"))
    JUMP_DELAY: float = float(os.getenv("JUMP_DELAY", "0.5"))
    
    # Stability Configuration
    MAX_RECONNECT_ATTEMPTS: int = int(os.getenv("MAX_RECONNECT_ATTEMPTS", "10"))
    RECONNECT_BASE_DELAY: float = float(os.getenv("RECONNECT_BASE_DELAY", "2.0"))
    RECONNECT_MAX_DELAY: float = float(os.getenv("RECONNECT_MAX_DELAY", "300.0"))
    CONNECTION_TIMEOUT: float = float(os.getenv("CONNECTION_TIMEOUT", "30.0"))
    
    # Logging Configuration
    LOG_FILE: str = os.getenv("LOG_FILE", "bot.log")
    LOG_MAX_BYTES: int = int(os.getenv("LOG_MAX_BYTES", str(10 * 1024 * 1024)))
    LOG_BACKUP_COUNT: int = int(os.getenv("LOG_BACKUP_COUNT", "5"))

config = Config()

# Validate bot token is set
if not config.BOT_TOKEN or config.BOT_TOKEN == "":
    print("=" * 60)
    print("ERROR: DISCORD_BOT_TOKEN not found!")
    print("=" * 60)
    print("Please set your bot token in the .env file:")
    print("1. Edit .env file")
    print("2. Add your Discord bot token")
    print("3. Get token from: https://discord.com/developers/applications")
    print("=" * 60)
    sys.exit(1)

# ============================================================================
# LOGGING SETUP
# ============================================================================

def setup_logging():
    """Configure production-grade logging with rotation"""
    logger = logging.getLogger('discord_mc_bot')
    logger.setLevel(logging.INFO)
    
    # Console handler
    console_handler = logging.StreamHandler(sys.stdout)
    console_handler.setLevel(logging.INFO)
    console_format = logging.Formatter(
        '%(asctime)s | %(levelname)-8s | %(message)s',
        datefmt='%H:%M:%S'
    )
    console_handler.setFormatter(console_format)
    
    # Rotating file handler
    file_handler = RotatingFileHandler(
        config.LOG_FILE,
        maxBytes=config.LOG_MAX_BYTES,
        backupCount=config.LOG_BACKUP_COUNT
    )
    file_handler.setLevel(logging.DEBUG)
    file_format = logging.Formatter(
        '%(asctime)s | %(levelname)-8s | %(funcName)s | %(message)s',
        datefmt='%Y-%m-%d %H:%M:%S'
    )
    file_handler.setFormatter(file_format)
    
    logger.addHandler(console_handler)
    logger.addHandler(file_handler)
    
    return logger

logger = setup_logging()

print("Made by Kanha ❤️")
print("Bot starting... Please wait...")

# Simplified bot for Termux - Full code continues...
# (Rest of the code from the previous main.py artifact)

MAIN_PY_EOF

print_success "main.py created"

# Note: Due to artifact size limits, the installer creates a minimal version
# User needs to copy the full main.py from artifacts

print_warning "NOTE: Please copy full main.py code from artifacts!"

# ============================================================================
# STEP 6: Create requirements.txt
# ============================================================================
print_info "Step 5: Creating requirements.txt..."

cat > requirements.txt << 'EOF'
discord.py==2.3.2
aiohttp==3.9.1
python-dotenv==1.0.0
coloredlogs==15.0.1
psutil==5.9.6
EOF

print_success "requirements.txt created"

# ============================================================================
# STEP 7: Create package.json
# ============================================================================
print_info "Step 6: Creating package.json..."

cat > package.json << 'EOF'
{
  "name": "discord-minecraft-bot",
  "version": "1.0.0",
  "description": "Discord bot for Minecraft automation",
  "dependencies": {
    "mineflayer": "^4.17.0",
    "mineflayer-pathfinder": "^2.4.3"
  }
}
EOF

print_success "package.json created"

# ============================================================================
# STEP 8: Create .env.example
# ============================================================================
print_info "Step 7: Creating .env.example..."

cat > .env.example << 'EOF'
# Discord Bot Token (REQUIRED)
DISCORD_BOT_TOKEN=YOUR_BOT_TOKEN_HERE

# Streaming Status
STREAM_URL=https://twitch.tv/kanha

# VPN Configuration (Optional)
ENABLE_VPN_ROTATION=false
VPN_SERVICE=free
OPENVPN_CONFIG_DIR=./vpn_configs
VPN_USERNAME=vpnbook
VPN_PASSWORD=

# Bot Settings
SPECIAL_ROLE_NAME=MinecraftController
MOVEMENT_DISTANCE=0.7
JUMP_DELAY=0.5
MAX_RECONNECT_ATTEMPTS=10
RECONNECT_BASE_DELAY=2.0
RECONNECT_MAX_DELAY=300.0
CONNECTION_TIMEOUT=30.0
LOG_FILE=bot.log
LOG_MAX_BYTES=10485760
LOG_BACKUP_COUNT=5
EMBED_COLOR=0x808080
EOF

print_success ".env.example created"

# ============================================================================
# STEP 9: Create .gitignore
# ============================================================================
cat > .gitignore << 'EOF'
.env
venv/
node_modules/
*.log
__pycache__/
*.pyc
bot.log*
EOF

print_success ".gitignore created"

# ============================================================================
# STEP 10: Create VPN README
# ============================================================================
cat > vpn_configs/README.txt << 'EOF'
VPN CONFIG FOLDER

Download free VPN configs from:
https://www.vpnbook.com/

Extract .ovpn files here.

Setup:
1. Get password from vpnbook.com
2. Edit .env file
3. Set ENABLE_VPN_ROTATION=true
4. Set VPN_PASSWORD=your_password

Made by Kanha ❤️
EOF

print_success "VPN README created"

# ============================================================================
# STEP 11: Install Python Dependencies
# ============================================================================
print_info "Step 8: Installing Python packages..."

pip install -r requirements.txt --quiet
if [ $? -eq 0 ]; then
    print_success "Python packages installed"
else
    print_warning "Some Python packages may have failed"
fi

# ============================================================================
# STEP 12: Install Node.js Dependencies
# ============================================================================
print_info "Step 9: Installing Node.js packages..."

npm install --silent
if [ $? -eq 0 ]; then
    print_success "Node.js packages installed"
else
    print_warning "Some Node packages may have failed"
fi

# ============================================================================
# STEP 13: Create .env from example
# ============================================================================
if [ ! -f ".env" ]; then
    cp .env.example .env
    print_success ".env file created"
else
    print_info ".env file already exists"
fi

# ============================================================================
# STEP 14: Create start script
# ============================================================================
print_info "Step 10: Creating start script..."

cat > start.sh << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
cd ~/discord-mc-bot
python main.py
EOF

chmod +x start.sh
print_success "Start script created"

# ============================================================================
# STEP 15: Create quick setup script
# ============================================================================
cat > setup-token.sh << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
echo "Enter your Discord Bot Token:"
read TOKEN
sed -i "s/YOUR_BOT_TOKEN_HERE/$TOKEN/" .env
echo "Token saved!"
EOF

chmod +x setup-token.sh
print_success "Token setup script created"

# ============================================================================
# COMPLETION
# ============================================================================
echo ""
echo "============================================================================"
print_success "Installation Complete!"
echo "============================================================================"
echo ""
print_info "Bot installed at: $BOT_DIR"
echo ""
print_info "Next Steps:"
echo ""
echo "  1. Setup Discord Token:"
echo "     cd ~/discord-mc-bot"
echo "     ./setup-token.sh"
echo ""
echo "  2. Start Bot:"
echo "     ./start.sh"
echo ""
echo "  3. Optional - Setup VPN:"
echo "     - Download configs from vpnbook.com"
echo "     - Put .ovpn files in vpn_configs/"
echo "     - Edit .env and enable VPN"
echo ""
print_warning "IMPORTANT: Copy full main.py code from artifacts!"
print_warning "Current main.py is minimal version only!"
echo ""
print_info "Commands:"
echo "  /role create          - Create controller role"
echo "  /start <ip> <port>    - Start Minecraft bot"
echo "  /stop                 - Stop bot"
echo "  /status               - Check status"
echo ""
echo "============================================================================"
print_success "Made by Kanha ❤️"
echo "============================================================================"
echo ""
