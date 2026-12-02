#!/data/data/com.termux/files/usr/bin/bash
# ==============================================================================
# Antigravity Web GUI Revert / Uninstaller Script
# ==============================================================================
# Completely removes all post-installation Web GUI components, launchers,
# background daemon services, DNS configurations, and CLI wrappers,
# restoring the system to a clean, upstream Antigravity CLI installation.
#
# Supports both:
# 1. Official Google native Android releases
# 2. Wallentx community builds
#
# Preserved:
# - User authentication tokens and chat session history in ~/.gemini/
# - Android storage permissions (termux-setup-storage)
# - Core packages (glibc-repo, glibc-runner)
# - Upstream native Antigravity CLI binary
# ==============================================================================
set -e

PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
HOME="${HOME:-/data/data/com.termux/files/home}"
BIN_DIR="${PREFIX}/bin"

echo "======================================================"
echo "    Antigravity Web GUI Revert / Uninstaller          "
echo "======================================================"
echo ""
echo "This will stop the Web GUI, remove GUI launchers,"
echo "and restore your pure upstream Antigravity CLI."
echo ""
echo "NOTE: Your chat history, workspaces, and Google tokens"
echo "in ~/.gemini/ are safely preserved."
echo "======================================================"
echo ""

if [ "${AGY_FORCE:-0}" != "1" ] && [ "${1:-}" != "-y" ] && [ "${1:-}" != "--yes" ]; then
    if [ -t 0 ]; then
        read -r -p "Do you want to proceed with reverting Web GUI? [y/N]: " CONFIRM
    elif [ -e /dev/tty ]; then
        read -r -p "Do you want to proceed with reverting Web GUI? [y/N]: " CONFIRM < /dev/tty
    else
        CONFIRM="n"
    fi
    case "$CONFIRM" in
        [yY]|[yY][eE][sS])
            echo "Proceeding with Web GUI uninstallation..."
            ;;
        *)
            echo "Aborted by user. No changes were made."
            exit 0
            ;;
    esac
fi

# ==============================================================================
# [1/4] Terminate Running Web GUI Processes
# ==============================================================================
echo "[1/5] Stopping any active Antigravity Web GUI instances..."

PID_FILE="$HOME/.gemini/antigravity-cli/hub.pid"
if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE" 2>/dev/null || true)
    if [ -n "$PID" ] && ps -p "$PID" >/dev/null 2>&1; then
        echo "      Stopping background service (PID: $PID)..."
        kill "$PID" 2>/dev/null || true
        sleep 1
    fi
    rm -f "$PID_FILE"
fi

# Kill any lingering process listening on port 4400 or running agy --hub
pkill -f "agy.*--hub" 2>/dev/null || true
pkill -f "agy-gui" 2>/dev/null || true

# Check if port 4400 is still occupied
if command -v fuser >/dev/null 2>&1; then
    fuser -k 4400/tcp 2>/dev/null || true
fi
echo "      Web GUI processes stopped."

# ==============================================================================
# [2/4] Restore Native agy Binary & Remove Wrapper
# ==============================================================================
echo "[2/4] Restoring native agy CLI binary..."

# If agy was wrapped and native binary was saved as agy.real or agy.orig, restore it
if [ -f "$BIN_DIR/agy.real" ]; then
    mv -f "$BIN_DIR/agy.real" "$BIN_DIR/agy"
    echo "      Restored native binary from $BIN_DIR/agy.real -> $BIN_DIR/agy"
elif [ -f "$BIN_DIR/agy.orig" ]; then
    mv -f "$BIN_DIR/agy.orig" "$BIN_DIR/agy"
    echo "      Restored native binary from $BIN_DIR/agy.orig -> $BIN_DIR/agy"
fi

# ==============================================================================
# [3/4] Remove Web GUI Launchers, Utilities and Symlinks
# ==============================================================================
echo "[3/4] Removing Web GUI launchers and symlinks..."

LAUNCHERS=(
    "$BIN_DIR/agy-gui"
    "$BIN_DIR/agy-hub"
    "$BIN_DIR/agy-ui"
    "$BIN_DIR/agy-service"
    "$BIN_DIR/agy-patch"
    "$BIN_DIR/agy-patch-official"
)

for file in "${LAUNCHERS[@]}"; do
    if [ -e "$file" ] || [ -L "$file" ]; then
        rm -f "$file"
        echo "      Removed: $file"
    fi
done

# Clean up xdg-open if it is a symlink pointing to termux-open
if [ -L "$BIN_DIR/xdg-open" ]; then
    TARGET_LINK=$(readlink "$BIN_DIR/xdg-open" 2>/dev/null || true)
    if [[ "$TARGET_LINK" == *"termux-open"* ]]; then
        rm -f "$BIN_DIR/xdg-open"
        echo "      Removed browser bridge: $BIN_DIR/xdg-open"
    fi
fi

# Clean up daemon log file
LOG_FILE="$HOME/.gemini/antigravity-cli/log/hub.log"
if [ -f "$LOG_FILE" ]; then
    rm -f "$LOG_FILE"
    echo "      Removed daemon log: $LOG_FILE"
fi

BOOT_LOG="$HOME/.gemini/antigravity-cli/log/hub_boot.log"
if [ -f "$BOOT_LOG" ]; then
    rm -f "$BOOT_LOG"
    echo "      Removed boot log: $BOOT_LOG"
fi

for url_file in "$HOME/.gemini/antigravity-cli"/hub_*.url; do
    if [ -f "$url_file" ]; then
        rm -f "$url_file"
        echo "      Removed cached hub URL: $url_file"
    fi
done

# ==============================================================================
# [4/4] Revert Fast DNS Configuration
# ==============================================================================
echo "[4/4] Cleaning up DNS resolver settings..."
RESOLV_CONF="$PREFIX/etc/resolv.conf"
if [ -f "$RESOLV_CONF" ]; then
    if grep -q "no-aaaa" "$RESOLV_CONF" 2>/dev/null; then
        sed -i '/no-aaaa/d' "$RESOLV_CONF" 2>/dev/null || true
        echo "      Removed 'no-aaaa' configuration from resolv.conf."
    else
        echo "      resolv.conf does not contain custom settings."
    fi
fi

# ==============================================================================
# Final Verification & Token Sync
# ==============================================================================
CLI_TOKEN="$HOME/.gemini/antigravity-cli/antigravity-oauth-token"
HUB_TOKEN="$HOME/.gemini/jetski-standalone-oauth-token"
if [ -s "$HUB_TOKEN" ] && { [ ! -s "$CLI_TOKEN" ] || [ "$HUB_TOKEN" -nt "$CLI_TOKEN" ]; }; then
    mkdir -p "$HOME/.gemini/antigravity-cli"
    chmod 700 "$HOME/.gemini/antigravity-cli"
    (umask 077 && cp "$HUB_TOKEN" "$CLI_TOKEN")
    echo "      Synced Hub auth token back to CLI."
fi

echo ""
echo "======================================================"
echo "    Web GUI Successfully Removed / Reverted          "
echo "======================================================"
echo ""
if [ -f "$BIN_DIR/agy" ] || [ -f "$HOME/.local/bin/agy" ]; then
    echo "Your upstream Antigravity CLI remains fully functional."
    echo "To launch the CLI in your terminal, simply run:"
    echo "  agy"
else
    echo "[-] Warning: Upstream 'agy' binary was not found."
    echo "    To reinstall official Google Antigravity, run:"
    echo "    curl -fsSL https://antigravity.google/cli/install.sh | bash"
fi
echo ""
