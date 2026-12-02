# Antigravity for Android v1.1.2

### What's Changed in v1.1.2
- **Fixed Blank/Empty `localhost:4400` Web GUI (`install.sh`)**:
  - Updated `agy-gui` and `agy-service` to capture the `#t=<bootstrapToken>` URL printed by `agy --hub` on startup (CLI `1.5.21+` / Server `2.37.0+`) without any binary modification, resolving `Missing LS CSRF token cookie` errors that prevented the React UI from rendering.
  - Stored boot logs and per-port launch URLs (`hub_boot.log`, `hub_<port>.url`) privately under `~/.gemini/antigravity-cli/` with `chmod 600`.
  - Removed the duplicate bare `http://localhost:4400` browser open from `agy-service start` so only the authenticated `#t=` URL is opened, added `--hub-port <port>` support, and updated `resolv.conf` options to `timeout:3 attempts:3 no-aaaa`.
  - Preserved bare-URL fallback for older `agy` binaries.
- **Improved Uninstaller Cleanup (`revert_gui.sh`)**:
  - Added cleanup for `hub_boot.log` and `hub_*.url` when reverting.
- **Updated Documentation (`README.md` & `docs/index.html`)**:
  - Updated **Google Sign-In Instructions** to document the **Copy sign-in link** workflow (authenticate in an auth tab, then return to the previous `localhost:4400` tab to continue in Desktop 2.0).
  - Updated **Shared Project Chats** documentation (with a future CLI-update caution) and **Antigravity CLI Providers** section.
  - Added troubleshooting guidance for blank `localhost:4400` pages.

### Release Assets
- `install.sh`: Automated official Antigravity installer and authenticated Web GUI launcher (`agy-gui`, `agy-service`).
- `legacy_install.sh`: Legacy glibc Web GUI setup script.
- `revert_gui.sh`: Universal uninstaller.
