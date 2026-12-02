# Antigravity for Android: Local Web Antigravity 2.0 GUI via Termux

> Run Google Antigravity AI natively on Android with a full mobile Web GUI at `localhost:4400`. 100% standalone, no PC, VNC, or X11 required.

---

## Visual Showcase & Setup Walkthrough

| 1. Termux One-Line Installation (Live Demo) | 2. Google OAuth Onboarding |
| :---: | :---: |
| <img src="docs/assets/01-termux-install.gif" width="100%" alt="Termux Terminal Installation Demo" /> | <img src="docs/assets/02-google-signin.jpg" width="100%" alt="Google OAuth Sign-In" /> |

| 3. Mobile Web GUI Chat Workspace | 4. Agent Permissions & Turbo Mode |
| :---: | :---: |
| <img src="docs/assets/03-web-gui-workspace.jpg" width="100%" alt="Antigravity Web GUI Workspace" /> | <img src="docs/assets/04-settings-permissions.jpg" width="100%" alt="Antigravity Settings and Permissions" /> |

---

## Antigravity CLI Providers

- **Google Antigravity**: Official native Android Bionic `agy` CLI binary (`https://antigravity.google/cli/install.sh`).
- **Legacy Community CLI Builds**: [@wallentx](https://github.com/wallentx) ([antigravity-cli-termux](https://github.com/wallentx/antigravity-cli-termux)) maintains the glibc-repacked `agy` CLI builds, building on the original Termux compatibility and memory patches by [@hjotha](https://github.com/hjotha) and [@Brajesh2022](https://github.com/Brajesh2022).

---

## Method 1: Quick Install

### Option A: Official Google Native Release (Recommended)

Run this command in Termux to install and configure everything automatically using Google's official native Android binary:

```bash
curl -fsSL https://raw.githubusercontent.com/RadnusD/Antigravity-for-Android/main/install.sh | bash
```

Or if running from a local folder:
```bash
bash install.sh
```

**What the automated installer does (for official Google binary):**
1. Requests Android storage access via `termux-setup-storage`.
2. Checks for Google's official `agy` binary. If not found, interactively offers to download and install it via `curl -fsSL https://antigravity.google/cli/install.sh | bash`.
3. Resolves Termux PATH warnings by linking `~/.local/bin/agy -> $PREFIX/bin/agy` and updating `~/.bashrc`.
4. Bridges `xdg-open` to `termux-open-url` so Google OAuth authentication tabs open automatically in your browser.
5. Adds fast DNS settings (`no-aaaa`) to prevent network startup delays.
6. Installs the `agy-gui` launcher and `agy-service` background manager.
7. **Zero glibc requirements** (runs natively on Android Bionic libc).

---

### Option B: Wallentx Community Release (Legacy glibc)

If you are using an older device or prefer the community repack build:

```bash
termux-setup-storage
pkg install glibc-repo glibc-runner -y
curl -fsSL https://raw.githubusercontent.com/wallentx/antigravity-cli-termux/dev/install.sh | bash
curl -fsSL https://raw.githubusercontent.com/RadnusD/Antigravity-for-Android/main/legacy_install.sh | bash
```

---

### Running from Android Internal Storage

If you copied the install script to your phone's internal storage:
```bash
termux-setup-storage

# If copied to Downloads:
bash ~/storage/downloads/install.sh

# Or root of internal storage:
bash ~/storage/shared/install.sh
```

---

## Method 2: Two-Step Installation (CLI + GUI Patch)

If you prefer to separate the core upstream CLI installation from the Web GUI customizer:

### Option A: Official Google CLI (Recommended)
1. **Install upstream official Google CLI**:
   ```bash
   curl -fsSL https://antigravity.google/cli/install.sh | bash
   ```
2. **Apply Web GUI Setup**:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/RadnusD/Antigravity-for-Android/main/install.sh | bash
   ```

### Option B: Wallentx Community CLI (Legacy glibc)
1. **Install core CLI engine** directly from [wallentx/antigravity-cli-termux](https://github.com/wallentx/antigravity-cli-termux):
   ```bash
   curl -fsSL https://raw.githubusercontent.com/wallentx/antigravity-cli-termux/dev/install.sh | bash
   ```
2. **Apply the legacy Web GUI Setup**:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/RadnusD/Antigravity-for-Android/main/legacy_install.sh | bash
   ```
   Or if you have the script locally on your phone:
   ```bash
   bash legacy_install.sh
   ```

---

## Method 3: Manual Step-by-Step Installation

If you prefer to configure each component manually, choose your target engine below:

---

### Option A: Official Google Release (Native Bionic - Recommended)

Follow these steps to manually configure the Web GUI for the official Google Antigravity binary:

#### 1. Grant Storage Access
```bash
termux-setup-storage
```

#### 2. Install Official Google Antigravity CLI
Download and install the official native Android build:
```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash
```

#### 3. Resolve PATH & Symlinks
Link the official binary into Termux's system path:
```bash
ln -sf "$HOME/.local/bin/agy" "$PREFIX/bin/agy"
grep -q '\.local/bin' "$HOME/.bashrc" 2>/dev/null || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
```

#### 4. Configure Fast DNS Resolution
Restrict lookups to IPv4 to prevent mobile connection delays:
```bash
if [ -f "$PREFIX/etc/resolv.conf" ]; then
    grep -q "no-aaaa" "$PREFIX/etc/resolv.conf" || echo "options timeout:3 attempts:3 no-aaaa" >> "$PREFIX/etc/resolv.conf"
else
    mkdir -p "$PREFIX/etc"
    echo "nameserver 8.8.8.8" > "$PREFIX/etc/resolv.conf"
    echo "nameserver 1.1.1.1" >> "$PREFIX/etc/resolv.conf"
    echo "options timeout:3 attempts:3 no-aaaa" >> "$PREFIX/etc/resolv.conf"
fi
```

#### 5. Bridge Browser for Google OAuth
```bash
ln -sf "$PREFIX/bin/termux-open-url" "$PREFIX/bin/xdg-open"
```

#### 6. Create Foreground Launcher (`agy-gui`)
Create `$PREFIX/bin/agy-gui` to launch the server, capture the `#t=<bootstrapToken>` URL, and auto-open your browser:
```bash
cat << 'EOF' > "$PREFIX/bin/agy-gui"
#!/data/data/com.termux/files/usr/bin/bash
set -e

PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
HOME="${HOME:-/data/data/com.termux/files/home}"
PORT=4400

NEXT_IS_PORT=0
for arg in "$@"; do
    if [ "$NEXT_IS_PORT" -eq 1 ]; then
        PORT="$arg"
        NEXT_IS_PORT=0
        continue
    fi
    case "$arg" in
        --hub-port=*) PORT="${arg#*=}" ;;
        --hub-port) NEXT_IS_PORT=1 ;;
    esac
done

URL="http://localhost:${PORT}"
STATE_DIR="$HOME/.gemini/antigravity-cli"
LOG_DIR="$STATE_DIR/log"
BOOT_LOG="$LOG_DIR/hub_boot.log"
URL_FILE="$STATE_DIR/hub_${PORT}.url"

open_browser_url() {
    local target="$1"
    termux-open "$target" 2>/dev/null || termux-open-url "$target" 2>/dev/null || xdg-open "$target" 2>/dev/null || true
}

if [ "$PORT" != "0" ] && curl -s -m 1 "http://127.0.0.1:${PORT}/" >/dev/null 2>&1; then
    LAUNCH_URL="$URL"
    [ -s "$URL_FILE" ] && LAUNCH_URL="$(head -n 1 "$URL_FILE" 2>/dev/null || echo "$URL")"
    echo "Antigravity GUI is already running on ${LAUNCH_URL}"
    open_browser_url "$LAUNCH_URL"
    exit 0
fi

AGY_BIN=""
if [ -x "$PREFIX/bin/agy" ]; then
    AGY_BIN="$PREFIX/bin/agy"
elif [ -x "$HOME/.local/bin/agy" ]; then
    AGY_BIN="$HOME/.local/bin/agy"
fi

if [ -z "$AGY_BIN" ]; then
    echo "[-] Error: Could not locate agy executable"
    exit 1
fi

export AGY_ENABLE_HUB=1
mkdir -p "$STATE_DIR" "$LOG_DIR"
chmod 700 "$STATE_DIR" "$LOG_DIR"
(umask 077 && : > "$BOOT_LOG" && : > "$URL_FILE")

if [ "$PORT" = "0" ]; then
    PORT_REGEX='[0-9]+'
else
    PORT_REGEX="$PORT"
fi

(
    LAUNCH_URL=""
    for i in $(seq 1 60); do
        LAUNCH_URL=$(grep -oE "http://(localhost|127\.0\.0\.1):${PORT_REGEX}/#t=[A-Za-z0-9._-]+" "$BOOT_LOG" 2>/dev/null | head -n 1 || true)
        if [ -n "$LAUNCH_URL" ]; then
            (umask 077 && printf '%s\n' "$LAUNCH_URL" > "$URL_FILE")
            open_browser_url "$LAUNCH_URL"
            break
        fi
        sleep 0.25
    done
    if [ -z "$LAUNCH_URL" ] && [ "$PORT" != "0" ] && curl -s -m 1 "http://127.0.0.1:${PORT}/" >/dev/null 2>&1; then
        (umask 077 && printf '%s\n' "$URL" > "$URL_FILE")
        open_browser_url "$URL"
    fi
) &

exec > >(tee -a "$BOOT_LOG") 2>&1
exec "$AGY_BIN" --hub "$@"
EOF
chmod +x "$PREFIX/bin/agy-gui"
ln -sf "$PREFIX/bin/agy-gui" "$PREFIX/bin/agy-hub"
ln -sf "$PREFIX/bin/agy-gui" "$PREFIX/bin/agy-ui"
```

#### 7. Create Background Daemon Manager (`agy-service`)
Create `$PREFIX/bin/agy-service` to manage the GUI in the background:
```bash
cat << 'EOF' > "$PREFIX/bin/agy-service"
#!/data/data/com.termux/files/usr/bin/bash
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
STATE_DIR="$HOME/.gemini/antigravity-cli"
PID_FILE="$STATE_DIR/hub.pid"
LOG_FILE="$STATE_DIR/log/hub.log"
URL_FILE="$STATE_DIR/hub_4400.url"
mkdir -p "$STATE_DIR/log"
chmod 700 "$STATE_DIR" "$STATE_DIR/log"

is_running() {
    [ -f "$PID_FILE" ] && ps -p "$(cat "$PID_FILE" 2>/dev/null)" >/dev/null 2>&1
}

get_saved_url() {
    if [ -s "$URL_FILE" ]; then
        head -n 1 "$URL_FILE" 2>/dev/null || echo "http://localhost:4400"
    else
        echo "http://localhost:4400"
    fi
}

case "$1" in
    start)
        if is_running; then
            LAUNCH_URL="$(get_saved_url)"
            echo "Antigravity Web GUI is already running (PID: $(cat "$PID_FILE"))."
            echo "URL: $LAUNCH_URL"
            termux-open "$LAUNCH_URL" >/dev/null 2>&1 || termux-open-url "$LAUNCH_URL" >/dev/null 2>&1 || true
            exit 0
        fi
        rm -f "$URL_FILE"
        AGY_ENABLE_HUB=1 nohup "$PREFIX/bin/agy-gui" > "$LOG_FILE" 2>&1 &
        echo $! > "$PID_FILE"
        for i in $(seq 1 40); do
            is_running || { tail -n 20 "$LOG_FILE" 2>/dev/null || true; rm -f "$PID_FILE"; exit 1; }
            [ -s "$URL_FILE" ] && break
            sleep 0.25
        done
        echo "Started. URL: $(get_saved_url)"
        ;;
    stop)
        if is_running; then
            kill $(cat "$PID_FILE") 2>/dev/null || true
            rm -f "$PID_FILE" "$URL_FILE"
            echo "Antigravity Web GUI stopped."
        else
            rm -f "$PID_FILE" "$URL_FILE"
            echo "Antigravity Web GUI is not running."
        fi
        ;;
    status)
        if is_running; then
            echo "Antigravity Web GUI is running (PID: $(cat "$PID_FILE"))."
            echo "URL: $(get_saved_url)"
        else
            echo "Antigravity Web GUI is stopped."
        fi
        ;;
    restart)
        "$0" stop
        sleep 1
        "$0" start
        ;;
    logs)
        [ -f "$LOG_FILE" ] && tail -n 50 -f "$LOG_FILE" || echo "No logs found."
        ;;
    *)
        echo "Usage: agy-service {start|stop|restart|status|logs}"
        exit 1
        ;;
esac
EOF
chmod +x "$PREFIX/bin/agy-service"
```

---

### Option B: Wallentx Community Release (Legacy glibc)

Follow these original steps for the community repack build:

#### 1. Grant Storage Access
```bash
termux-setup-storage
```

#### 2. Install Dependencies
Antigravity requires glibc packages:
```bash
pkg install glibc-repo -y
pkg install glibc-runner -y
```

#### 3. Install Antigravity CLI
Fetch and install the pre-patched binary from [wallentx/antigravity-cli-termux](https://github.com/wallentx/antigravity-cli-termux) (skipping interactive terminal launch):
```bash
export AGY_INSTALL_SKIP_LAUNCH=1
curl -fsSL https://raw.githubusercontent.com/wallentx/antigravity-cli-termux/dev/install.sh | bash
```

#### 4. Configure Fast DNS Resolution
```bash
if [ -f "$PREFIX/etc/resolv.conf" ]; then
    grep -q "no-aaaa" "$PREFIX/etc/resolv.conf" || echo "options timeout:3 attempts:3 no-aaaa" >> "$PREFIX/etc/resolv.conf"
else
    mkdir -p "$PREFIX/etc"
    echo "nameserver 8.8.8.8" > "$PREFIX/etc/resolv.conf"
    echo "nameserver 1.1.1.1" >> "$PREFIX/etc/resolv.conf"
    echo "options timeout:3 attempts:3 no-aaaa" >> "$PREFIX/etc/resolv.conf"
fi
```

#### 5. Create Foreground Launcher (`agy-gui`)
```bash
cat << 'EOF' > "$PREFIX/bin/agy-gui"
#!/data/data/com.termux/files/usr/bin/bash
set -e

PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
HOME="${HOME:-/data/data/com.termux/files/home}"
PORT=4400

NEXT_IS_PORT=0
for arg in "$@"; do
    if [ "$NEXT_IS_PORT" -eq 1 ]; then
        PORT="$arg"
        NEXT_IS_PORT=0
        continue
    fi
    case "$arg" in
        --hub-port=*) PORT="${arg#*=}" ;;
        --hub-port) NEXT_IS_PORT=1 ;;
    esac
done

URL="http://localhost:${PORT}"
STATE_DIR="$HOME/.gemini/antigravity-cli"
LOG_DIR="$STATE_DIR/log"
BOOT_LOG="$LOG_DIR/hub_boot.log"
URL_FILE="$STATE_DIR/hub_${PORT}.url"

open_browser_url() {
    local target="$1"
    termux-open "$target" 2>/dev/null || termux-open-url "$target" 2>/dev/null || xdg-open "$target" 2>/dev/null || true
}

# 1. Ensure fast DNS
RESOLV_CONF="$PREFIX/etc/resolv.conf"
if [ -f "$RESOLV_CONF" ] && ! grep -q "no-aaaa" "$RESOLV_CONF" 2>/dev/null; then
    echo "options timeout:3 attempts:3 no-aaaa" >> "$RESOLV_CONF"
fi

# 2. Check if already running on target port
if [ "$PORT" != "0" ] && curl -s -m 1 "http://127.0.0.1:${PORT}/" >/dev/null 2>&1; then
    LAUNCH_URL="$URL"
    [ -s "$URL_FILE" ] && LAUNCH_URL="$(head -n 1 "$URL_FILE" 2>/dev/null || echo "$URL")"
    echo "Antigravity GUI is already running on ${LAUNCH_URL}"
    open_browser_url "$LAUNCH_URL"
    exit 0
fi

# 3. Locate executable engine
AGY_BIN=""
if [ -x "$PREFIX/bin/agy.real" ]; then
    AGY_BIN="$PREFIX/bin/agy.real"
elif [ -x "$PREFIX/bin/agy.orig" ]; then
    AGY_BIN="$PREFIX/bin/agy.orig"
elif [ -x "$PREFIX/bin/agy" ]; then
    AGY_BIN="$PREFIX/bin/agy"
fi

if [ -z "$AGY_BIN" ]; then
    echo "[-] Error: Could not locate agy executable in $PREFIX/bin"
    exit 1
fi

export AGY_ENABLE_HUB=1
mkdir -p "$STATE_DIR" "$LOG_DIR"
chmod 700 "$STATE_DIR" "$LOG_DIR"
(umask 077 && : > "$BOOT_LOG" && : > "$URL_FILE")

if [ "$PORT" = "0" ]; then
    PORT_REGEX='[0-9]+'
else
    PORT_REGEX="$PORT"
fi

(
    LAUNCH_URL=""
    for i in $(seq 1 60); do
        LAUNCH_URL=$(grep -oE "http://(localhost|127\.0\.0\.1):${PORT_REGEX}/#t=[A-Za-z0-9._-]+" "$BOOT_LOG" 2>/dev/null | head -n 1 || true)
        if [ -n "$LAUNCH_URL" ]; then
            (umask 077 && printf '%s\n' "$LAUNCH_URL" > "$URL_FILE")
            open_browser_url "$LAUNCH_URL"
            break
        fi
        sleep 0.25
    done
    if [ -z "$LAUNCH_URL" ] && [ "$PORT" != "0" ] && curl -s -m 1 "http://127.0.0.1:${PORT}/" >/dev/null 2>&1; then
        (umask 077 && printf '%s\n' "$URL" > "$URL_FILE")
        open_browser_url "$URL"
    fi
) &

exec > >(tee -a "$BOOT_LOG") 2>&1
exec "$AGY_BIN" --hub "$@"
EOF
chmod +x "$PREFIX/bin/agy-gui"
ln -sf "$PREFIX/bin/agy-gui" "$PREFIX/bin/agy-hub"
```

#### 6. Create Background Daemon Manager (`agy-service`)
```bash
cat << 'EOF' > "$PREFIX/bin/agy-service"
#!/data/data/com.termux/files/usr/bin/bash
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
STATE_DIR="$HOME/.gemini/antigravity-cli"
PID_FILE="$STATE_DIR/hub.pid"
LOG_FILE="$STATE_DIR/log/hub.log"
URL_FILE="$STATE_DIR/hub_4400.url"
mkdir -p "$STATE_DIR/log"
chmod 700 "$STATE_DIR" "$STATE_DIR/log"

is_running() {
    [ -f "$PID_FILE" ] && ps -p "$(cat "$PID_FILE" 2>/dev/null)" >/dev/null 2>&1
}

get_saved_url() {
    if [ -s "$URL_FILE" ]; then
        head -n 1 "$URL_FILE" 2>/dev/null || echo "http://localhost:4400"
    else
        echo "http://localhost:4400"
    fi
}

case "$1" in
    start)
        if is_running; then
            LAUNCH_URL="$(get_saved_url)"
            echo "Antigravity Web GUI is already running (PID: $(cat "$PID_FILE"))."
            echo "URL: $LAUNCH_URL"
            termux-open "$LAUNCH_URL" >/dev/null 2>&1 || termux-open-url "$LAUNCH_URL" >/dev/null 2>&1 || true
            exit 0
        fi
        rm -f "$URL_FILE"
        AGY_ENABLE_HUB=1 nohup "$PREFIX/bin/agy-gui" > "$LOG_FILE" 2>&1 &
        echo $! > "$PID_FILE"
        for i in $(seq 1 40); do
            is_running || { tail -n 20 "$LOG_FILE" 2>/dev/null || true; rm -f "$PID_FILE"; exit 1; }
            [ -s "$URL_FILE" ] && break
            sleep 0.25
        done
        echo "Started. URL: $(get_saved_url)"
        ;;
    stop)
        if is_running; then
            kill $(cat "$PID_FILE") 2>/dev/null || true
            rm -f "$PID_FILE" "$URL_FILE"
            echo "Antigravity Web GUI stopped."
        else
            rm -f "$PID_FILE" "$URL_FILE"
            echo "Antigravity Web GUI is not running."
        fi
        ;;
    logs)
        [ -f "$LOG_FILE" ] && tail -n 50 -f "$LOG_FILE" || echo "No logs found."
        ;;
    *)
        echo "Usage: agy-service {start|stop|logs}"
        ;;
esac
EOF
chmod +x "$PREFIX/bin/agy-service"
```

---

## Daily Usage

### Option A: Foreground Mode
Runs directly in your active Termux window. Press `Ctrl+C` to stop.
```bash
agy-gui
```

### Option B: Background Service Mode
Runs in the background, allowing you to minimize or close Termux while keeping the web workspace active in Chrome:
```bash
agy-service start   # Starts the server in background and opens Chrome
agy-service status  # Checks background server status
agy-service logs    # Views recent output for troubleshooting
agy-service stop    # Stops the background server
```

### Option C: Text CLI Mode
Use standard command-line mode without starting the web server:
```bash
agy
```

---

## Standalone Android App Experience

The Web GUI can be installed to your Android home screen via Chrome to provide a dedicated standalone app experience:

1. Start the server using `agy-gui` or `agy-service start`.
2. When the Web GUI opens in Chrome at `http://localhost:4400`, tap the **three dots menu (⋮)** in the top-right corner.
3. Select **Install app** (or **Add to Home screen**).
4. Tap **Install**.

The Favicon icon (Giftbox) will be added to your Android home screen. Tapping it opens Antigravity in full-screen standalone app mode without browser toolbars or address bars.

---

## Authentication

The CLI and Local Web GUI authenticate with your Google Account credentials:

- **Web GUI Sign-In (Desktop 2.0 Flow)**:
  1. On first launch, the Web GUI opens your authenticated `http://localhost:4400/#t=...` workspace and prompts you to sign in.
  2. Tap **Sign In** and use **Copy sign-in link** (or copy the Google OAuth URL shown on the sign-in screen).
  3. Open a new browser tab, paste the copied sign-in link, and complete Google authentication there.
  4. Once authentication finishes, switch back to your **previous `localhost:4400` Web GUI tab** to continue directly into your Antigravity Desktop 2.0 workspace.
- **Session Storage**: OAuth credentials are saved locally at `~/.gemini/antigravity-cli/antigravity-oauth-token` so subsequent launches remain signed in.
- **Sign Out**: Sign-out should be performed directly within the Web GUI interface via your account settings to clear active session credentials.
- **Privacy First**: All tokens are strictly stored inside `~/.gemini/antigravity-cli/` with secure permissions (`chmod 700` on directory, `chmod 600` on token). No outside storage or personal directories are scanned.

---

## Terms of Service, Security & Shared Sessions

> [!WARNING]
> Autonomous AI coding agents carry inherent security risks, including autonomous command execution, prompt injection, and environment changes. Always monitor and verify actions taken by the agent.

By using Antigravity CLI, you agree to Google's product terms and data use policies:
- **Terms of Service**: [antigravity.google/terms](https://antigravity.google/terms)
- **Privacy Policy**: [policies.google.com/privacy](https://policies.google.com/privacy)

### Shared Project Chats (Web GUI & Termux CLI)
Both the `localhost:4400` Web GUI (`agy --hub`) and the Termux terminal CLI (`agy`) read and write the same local workspace and conversation store under `~/.gemini/antigravity-cli/`. All project chats and conversations created in the `agy` CLI are visible and can be resumed or continued directly inside the Web GUI (and vice versa), while each running process keeps its own independent runtime session.

> [!CAUTION]
> Shared CLI/GUI chat visibility depends on the upstream `agy` CLI storage structure and may change in a future Antigravity CLI update.

---

## How It Works

1. **100% Standalone on Android (No PC Required)**: Only your Android phone and an internet connection are needed. Unlike remote desktop streamers or relay proxies, the complete Antigravity CLI engine runs natively on your phone inside Termux, delivering the official Google Antigravity desktop Web GUI experience directly in your mobile browser.
2. **Embedded Web Assets**: The compiled engine binary contains Google's official React web bundle internally. When executed with `--hub`, it serves this full desktop interface locally over HTTP on port 4400.
3. **Authenticated Browser Launch (`#t=` Bootstrap Token)**: `agy-gui` captures the one-time `#t=<bootstrapToken>` URL printed by `agy --hub` at startup (saved privately with `chmod 600` in `~/.gemini/antigravity-cli/`), then automatically opens your Android browser so the Web GUI exchanges it at `/auth` for a valid session CSRF token.
4. **Token Management**: Google OAuth tokens stored at `~/.gemini/antigravity-cli/antigravity-oauth-token` are automatically loaded on each launch for immediate authentication.

---

## Reverting / Uninstalling Web GUI

> [!WARNING]
> **Data Loss & Session Disclaimer**: Running `revert_gui.sh` forcibly terminates active web server processes and cleans local runtime state. All conversations and data inside `localhost:4400` will be permanently deleted. Back up any critical code, prompts, or chat outputs prior to running this script. The repository author and contributors accept no responsibility or legal liability for any data loss, lost conversations, or workflow disruptions caused by executing this uninstaller (see [DISCLAIMER.md](DISCLAIMER.md)).

To remove all Web GUI customizations, background daemon services, launchers, and network tweaks:

```bash
curl -fsSL https://raw.githubusercontent.com/RadnusD/Antigravity-for-Android/main/revert_gui.sh | bash
```

Or run locally:
```bash
bash revert_gui.sh
```

---

## Frequently Asked Questions (FAQ)

### How do I install Google Antigravity on Android via Termux?
Run the automated setup script in Termux:
```bash
curl -fsSL https://raw.githubusercontent.com/RadnusD/Antigravity-for-Android/main/install.sh | bash
```
The script requests Termux storage permissions, installs or links Google's official native ARM64 binary (`agy`), configures browser OAuth redirection (`xdg-open` -> `termux-open-url`), applies network latency optimizations, and installs both `agy-gui` and the `agy-service` daemon.

### Can Google Antigravity run on Android without a PC, root, or VNC?
Yes. Unlike remote desktop solutions, cloud relays, or heavy Linux PRoot containers, this setup runs Google's official native Android binary directly inside Termux on Android's native Bionic libc. No root access, VNC viewer, or X11 desktop environment is needed.

### How do I open and access the Antigravity Web GUI?
Start the server in Termux:
- **Foreground mode**: Run `agy-gui`.
- **Background mode**: Run `agy-service start` (allows minimizing or closing Termux while keeping the server alive).
The launcher automatically opens your Android browser at `http://localhost:4400`.

### How do I make the Antigravity Web GUI faster and smoother in Chrome?
1. **Hardware-Accelerate Mobile Chrome (GPU Flags)**:
   - In Chrome, open `chrome://flags`.
   - Search for and enable:
     - **GPU Rasterization** (`#enable-gpu-rasterization`) ➔ Set to **Enabled**
     - **Override software rendering list** (`#ignore-gpu-blocklist`) ➔ Set to **Enabled**
     - **Zero-Copy Rasterizer** (`#enable-zero-copy`) ➔ Set to **Enabled** (writes tiles directly to GPU memory, bypassing CPU copying for faster code & diff scrolling)
     - **Vulkan** (`#enable-vulkan`) ➔ Set to **Enabled** (for Snapdragon and Dimensity chips, reduces draw-call latency by up to 30%)
     - **Smooth Scrolling** (`#smooth-scrolling`) ➔ Set to **Enabled**
   - Tap **Relaunch** at the bottom of Chrome.
2. **Prevent Chrome from Freezing Localhost (Memory Saver Exclusion)**:
   - In Chrome, go to **Settings** ➔ **Performance**.
   - Under **Always keep these sites active** (or Memory Saver Exclusions), add: `http://localhost:4400`.
   - Prevents Chrome from discarding the tab or disconnecting WebSockets when switching apps.
3. **Install as a Standalone PWA**:
   - Open `http://localhost:4400` in Chrome.
   - Tap Chrome's three-dot menu (**⋮**) ➔ **Install app** (or **Add to Home screen**).
   - Runs full-screen with dedicated GPU rendering and no browser URL bar overhead.
4. **Go Memory Optimization**:
   - `install.sh` automatically configures `export GOMEMLIMIT=1536MiB` in `~/.bashrc` to prevent GC thrashing and Android Low Memory Killer (LMK) process drops.

### How do I install Antigravity as a standalone Android app?
When `http://localhost:4400` is open in Chrome:
1. Tap the three-dot menu (**⋮**) in the top-right corner.
2. Tap **Install app** (or **Add to Home screen**).
3. Confirm **Install**.
The Favicon icon (Giftbox) is placed on your home screen and launches in full-screen standalone mode without URL bars.

### How does Google authentication work?
On first launch, Antigravity displays the Google sign-in prompt in the Web GUI (`http://localhost:4400`). Use **Copy sign-in link**, paste and complete Google authentication in a browser tab, and then return to your previous `localhost:4400` tab to continue in your Antigravity Desktop 2.0 workspace. Once completed, tokens are stored securely in `~/.gemini/antigravity-cli/antigravity-oauth-token` (`chmod 600`).

---

## Troubleshooting Common Errors

### 1. `bash: agy: command not found`
**Cause**: The binary directory is not in your active Termux environment `$PATH`.  
**Fix**: Ensure your shell profile includes `~/.local/bin` and `$PREFIX/bin`:
```bash
echo 'export PATH="$HOME/.local/bin:$PREFIX/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### 2. `This site can't be reached` / `ERR_CONNECTION_REFUSED` on `localhost:4400`
**Cause**: The Antigravity Web GUI server is not running or crashed during background initialization.  
**Fix**: Check status and logs:
```bash
agy-service status  # Check if PID is alive
agy-service logs    # Check recent crash or launch logs
agy-service start   # Restart server in background
```
Also verify that `localhost` is mapped correctly in Termux:
```bash
cat << 'EOF' > $PREFIX/etc/hosts
127.0.0.1 localhost
::1 localhost ip6-localhost
EOF
```

### 3. Termux Process Killed / App Suspends When Minimized
**Cause**: Android battery optimization or Android 12+ Phantom Process Killer terminating background services.  
**Fix**:
1. Run `termux-wake-lock` inside Termux to acquire a CPU wake lock.
2. In Android Settings -> **Apps** -> **Termux** -> **Battery**, select **Unrestricted** (turn off battery optimization).
3. **Lock Termux in Recent Apps**: Open your Android Recent Apps (App Switcher) screen, tap/long-press the Termux app icon or preview, and tap the **Padlock icon (Lock app)**. This prevents aggressive OEM task managers (Samsung One UI, Xiaomi HyperOS/MIUI, OnePlus OxygenOS) from flushing Termux from RAM.

### 4. OAuth Browser Tab Does Not Open During Sign-In
**Cause**: Missing or broken browser bridge (`xdg-open`).  
**Fix**: Re-link `xdg-open` to `termux-open-url`:
```bash
ln -sf $(which termux-open-url) $PREFIX/bin/xdg-open
chmod +x $PREFIX/bin/xdg-open
```
Test by running: `xdg-open https://google.com` (should open your default Android browser).

### 5. Slow Startup or Network Timeout on Mobile Data (IPv6 Delay)
**Cause**: Mobile carriers often fail or delay IPv6 AAAA DNS lookups.  
**Fix**: Configure Termux resolver to prioritize IPv4:
```bash
echo "options timeout:3 attempts:3 no-aaaa" >> $PREFIX/etc/resolv.conf
echo 'export NODE_OPTIONS="--dns-result-order=ipv4first"' >> ~/.bashrc
source ~/.bashrc
```

### 6. Interactive Prompt Options / Clarifying Question Buttons Unresponsive
**Cause**: Mobile Chrome translates taps into touch gestures (`touchstart`/`touchend`) rather than desktop mouse clicks (`onClick`/`pointerup`), or soft keyboard viewport zoom displaces clickable coordinates.  
**Fix**:
1. **Enable Desktop Site**: Tap Chrome's three-dot menu (**⋮**) and check **Desktop site**. This restores standard desktop click handling.
2. **Dismiss the Virtual Keyboard**: Close your phone's soft keyboard before tapping options so viewport scaling does not misalign the touch target.
3. **Type Your Answer as Fallback**: If a touch tap is not captured, type the option number or text response directly into the chat prompt box and press Send.
4. **Pull-to-Refresh**: Refresh the browser tab (`pull-to-refresh` or `Ctrl+R`) to re-sync any stale WebSocket connection.

### 7. "Lost connection to the language server. Agent features may not work"
**Cause**: Android suspending or killing Termux child processes (Language Server/LSP) when switching to Chrome, or loopback heartbeat timeouts.  
**Fix**:
- `install.sh` automatically calls `termux-wake-lock` to keep background services active.
- Ensure Termux battery optimization is set to **Unrestricted** in Android App Settings.
- Verify `$PREFIX/etc/hosts` contains `::1 localhost ip6-localhost` (automatically configured by `install.sh`).

### 8. "There was an unexpected issue setting up your account: Failed to fetch"
**Cause**: Accessing the Web GUI via `http://127.0.0.1:4400` instead of `http://localhost:4400`, or setting `GODEBUG="netdns=go"` which breaks external Android DNS.  
**Fix**: Always access the Web GUI using `http://localhost:4400` so Google's Cloud OAuth whitelist permits authentication, and ensure `GODEBUG` is unset so Android's native `netd` daemon resolves `accounts.google.com`.

### 9. Blank / Empty White Page on `http://localhost:4400` (`Missing LS CSRF token cookie`)
**Cause**: Newer `agy` CLI releases (`1.5.21+`) no longer embed a static CSRF token in `index.html`. Opening bare `http://localhost:4400` without the `#t=<bootstrapToken>` URL fragment causes `/main.js` to throw `Missing LS CSRF token cookie` before the React UI mounts.  
**Fix**:
- Update to `install.sh` **v1.1.2+** (`bash install.sh` or re-run the quick install command) and launch via `agy-gui` or `agy-service start`.
- `agy-gui` automatically extracts the `http://localhost:4400/#t=<token>` URL printed by `agy --hub` and opens it in your browser.
- If reopening manually while the server is running, copy the tokenized URL shown by `agy-service status`.

---

### Need Help or Found a Bug?
If you encounter any unexpected issues, bugs, or have questions, please report them on the [GitHub Issues](https://github.com/RadnusD/Antigravity-for-Android/issues) page.

---

## License & Legal Disclaimers

- **License**: Distributed under the [Apache License 2.0](LICENSE.md).
- **Disclaimer**: See [DISCLAIMER.md](DISCLAIMER.md) for limitation of liability and non-affiliation notices.
