# `sesh` Ghostty Alfred Workflow

English | [中文](README_zh.md)

<img width="480"  src="assets/img.png">

This workflow provides lightning-fast session search, filtering, and switching for `sesh` (a tmux session manager),
using a configurable terminal emulator (default: Ghostty).

## ✨ Features

- 🔍 **Fuzzy Search**: Quickly find sessions by name or path
- 📌 **Smart Sorting**: Active (attached) tmux sessions appear first
- ⚡ **Fast Switching**: Seamlessly switch between sessions using `sesh connect`
- 🎯 **Intelligent Filtering**: Search across session name, path, and source
- 🖥️ **Terminal Integration**: Automatically opens or focuses your chosen terminal app (default: Ghostty)
- 🔧 **Flexible Arguments**: Supports session names or directory paths

## Requirements

- Alfred 5 with Powerpack
- `sesh` v2.0.0+ available in PATH
- Any terminal emulator installed (default: Ghostty)
- Alfred has Accessibility permission (for attaching to an existing terminal window)
- tmux v3.0+ (required by sesh)

## Ghostty + tmux configuration (optional)

This repo includes the exact config files used for a tight Ghostty + tmux workflow:

- `config` -> Ghostty config (original location: `~/Library/Application Support/com.mitchellh.ghostty/config`)
- `.tmux.conf` -> tmux config (original location: `~/.tmux.conf`)

### How to apply

1. Copy `config` to `~/Library/Application Support/com.mitchellh.ghostty/config`
2. Copy `.tmux.conf` to `~/.tmux.conf`
3. Reload Ghostty config (default: Cmd + Shift + ,) or restart Ghostty
4. Reload tmux config: `tmux source-file ~/.tmux.conf` (or restart tmux)

### Key behavior and why it works

Ghostty is configured to send tmux key sequences so that macOS-style shortcuts
drive tmux splits and navigation:

- Cmd + D -> send `C-a %` (vertical split)
- Cmd + Shift + D -> send `C-a "` (horizontal split)
- Cmd + [ / Cmd + ] -> send `C-a Left/Right` (pane navigation)
- Cmd + W -> send `C-a x` (close pane)

tmux is configured to use `C-a` as prefix and to keep the current working
directory when splitting. This matches the Ghostty keybinds above and preserves
the pane path when creating new splits.

### Notes

- Ghostty config disables its default split shortcuts and rebinds them to tmux.
- tmux keeps mouse mode enabled and improves copy-mode selection behavior.
- If you change tmux prefix, update both `config` and `.tmux.conf` together.

## Usage

### Basic Usage

1. Trigger Alfred (default: `Cmd + Space`)
2. Type `sesh` followed by a space
3. Start typing to filter sessions by name, path, or source
4. Press `Enter` to switch to the selected session
5. Your configured terminal app will automatically open or come to focus

### Session Display

Each session item shows:

- **Title**: Session name
- **Subtitle**: Source (tmux/zoxide/config) + Path (tmux/zoxide show last segment only) + Status (attached if active)

### Sorting Logic

Sessions are sorted intelligently:

1. **Active sessions first**: Currently attached tmux sessions appear at the top
2. **Other sessions**: Non-attached sessions and directory suggestions follow

### How It Works

The workflow consists of two main scripts:

- **`sesh_list.sh`**:
    - Calls `sesh list --json` to fetch all sessions
    - Uses JavaScript for Automation (JXA) for client-side filtering and sorting
    - Filters sessions based on your search query across name and path
    - Separates active (attached) and inactive sessions

- **`open_session.sh`**:
    - Executes `sesh connect --switch <session>` to attach/switch to the session
    - Opens the configured terminal app (via `SESH_TERMINAL_APP`, default: Ghostty)

## Install

### Method 1: Import Packaged Workflow

1. Download `Sesh.alfredworkflow` from this repository
2. Double-click the `.alfredworkflow` file
3. Alfred will prompt to import - click "Import"

### Method 2: Manual Installation

1. Open Alfred Preferences > Workflows
2. Click the `+` button > `Add Workflow` > `Blank Workflow`
3. Right-click the new workflow > `Open in Finder`
4. Copy everything from `workflow/` directory into that folder
5. Ensure scripts have execute permissions: `chmod +x scripts/*.sh`

### Method 3: Build From Source

```bash
cd workflow
zip -r "../Sesh-Ghostty.alfredworkflow" .
```

Then double-click the generated `.alfredworkflow` file.

## Troubleshooting

### "sesh not found" Error

Ensure `sesh` is installed and in your PATH:

```bash
# Check if sesh is installed
which sesh

# If not found, install via Homebrew
brew install joshmedeski/sesh/sesh

# Or install via cargo
cargo install sesh
```

### Alfred Can't See PATH

Alfred may not inherit your shell's PATH. Add sesh to a standard location:

```bash
# If using Homebrew
ls -la $(which sesh)
# Should be in /usr/local/bin or /opt/homebrew/bin
```

Or modify the script to use absolute paths:

```bash
/opt/homebrew/bin/sesh list --json
```

### Terminal App Doesn't Open

- Verify your configured app is installed and launchable by `open -a`
- Check Alfred has Accessibility permissions in System Preferences > Privacy & Security > Accessibility

### Configure Terminal App in Alfred

Set the workflow environment variable `SESH_TERMINAL_APP` in Alfred (Workflow Variables panel) to the app name or full
path. Examples:

```bash
SESH_TERMINAL_APP=Ghostty
SESH_TERMINAL_APP=iTerm
SESH_TERMINAL_APP=/Applications/WezTerm.app
```

### Sessions Not Appearing

Run `sesh list --json` in your terminal to verify sesh is working correctly:

```bash
sesh list --json
```

If this command fails, check your sesh configuration.

## Configuration Files Explained

### Ghostty Config (`config`)

This is optional and only needed if you want to use Ghostty with the provided keybindings.

Key configurations:

- **Theme**: `iTerm2 Solarized Dark`
- **Font**: Hack + Noto Sans SC with size 12
- **Working Directory**: Always start in home directory
- **Key Bindings**:
    - `Cmd+D` → `Ctrl+a %` (tmux vertical split)
    - `Cmd+Shift+D` → `Ctrl+a "` (tmux horizontal split)
    - `Cmd+[/]` → `Ctrl+a Left/Right` (pane navigation)
    - `Cmd+W` → `Ctrl+a x` (close pane)

### tmux Config (`.tmux.conf`)

Key configurations:

- **Prefix**: `Ctrl+a` (instead of default `Ctrl+b`)
- **Split Panes**: Preserve current working directory
- **Mouse Support**: Enabled with improved copy behavior
- **Indexing**: Windows and panes start at 1
- **Performance**: 0ms escape time for faster response
- **History**: 10,000 lines
- **Auto Settings**:
    - `detach-on-destroy off`: Don't exit tmux when closing a session
    - Skip "kill-pane" confirmation prompt

## Project Structure

```
.
├── workflow/
│   ├── info.plist           # Alfred workflow configuration
│   ├── icon.png             # Workflow icon
│   └── scripts/
│       ├── sesh_list.sh     # Lists and filters sessions
│       └── open_session.sh  # Switches to selected session
├── config                   # Ghostty terminal config
├── .tmux.conf              # tmux configuration
├── README.md               # This file
└── README_zh.md            # Chinese version
```

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

This project is open source. Feel free to use and modify as needed.

## Related Projects

- [sesh](https://github.com/joshmedeski/sesh) - Smart session manager for tmux
- [Ghostty](https://github.com/ghostty-org/ghostty) - Fast, native terminal emulator
- [tmux](https://github.com/tmux/tmux) - Terminal multiplexer
