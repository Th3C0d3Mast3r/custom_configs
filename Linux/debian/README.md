# Debian 13 (Xfce)

Scripts that give Debian 13 with Xfce a Mac-style desktop and a colourful terminal. The desktop scripts need an X11 session. Run them as your normal user, not root; they ask for `sudo` when installing packages.

| Script | What it does |
| --- | --- |
| `mac-style-xfce.sh` | Installs the Plank dock, a Spotlight-style search (rofi) and Compiz window effects |
| `dock-style.sh` | Styles the Plank dock, and optionally the icons and window theme |
| `terminal-style.sh` | Styles Xfce Terminal and the bash prompt, with a clock |

To apply and change everything step by step, see [CUSTOMIZING.md](CUSTOMIZING.md).

## Usage

Run these from the repo root, in this order. `dock-style.sh` needs Plank, which the first script installs.

```bash
bash Linux/debian/mac-style-xfce.sh install
bash Linux/debian/dock-style.sh apply
bash Linux/debian/dock-style.sh look    # optional
```

Running `install` again sets the dock zoom back to 170%, so run `apply` after it to return to 150%.

### Window effects (optional)

```bash
ccsm                                        # pick the effects
bash Linux/debian/mac-style-xfce.sh try     # reverts after 40s unless you type y
bash Linux/debian/mac-style-xfce.sh keep    # load Compiz at every login
```

### Terminal

This one works on its own, without the desktop scripts.

```bash
bash Linux/debian/terminal-style.sh apply
```

Then open a new terminal.

## What changes

**`mac-style-xfce.sh install`**

- Installs Plank, rofi, python3-xlib, Compiz and Emerald, skipping any that your repositories don't have.
- Writes `spotlight` and `triple-space` to `~/.local/bin`.
- Starts Plank and `triple-space` at login.
- Binds <kbd>Super</kbd>+<kbd>S</kbd> to the search, replacing any existing binding. Three quick taps of space on the desktop also open it.

`triple-space` listens to key events across the X session to spot the taps. It doesn't store or log what you type.

**`dock-style.sh apply`**

- Adds a "Glass" Plank theme and keeps the dock always visible at the bottom centre.
- Removes Xfce's bottom-centre panel, unless it is the only panel.

**`dock-style.sh look`**

- Installs and applies Papirus-Dark icons and the Arc-Dark theme.

**`terminal-style.sh apply`**

Modelled on Chris Titus Tech's [How to Make Bash Terminal look Good](https://youtu.be/D6HmEi9C5K8), with prompt colours from his MIT-licensed [mybash](https://github.com/ChrisTitusTech/mybash).

- Installs fastfetch, eza, bat, fzf, zoxide, trash-cli, rsync, curl, xz-utils and JetBrains Mono. If that fails, it carries on without them.
- Downloads the Meslo Nerd Font from its GitHub release and checks it against a fixed checksum. Without it, the terminal uses JetBrains Mono and no icons.
- Sets Nord colours, a solid background, the font, a 115x34 window, a thin cursor and 10,000 lines of scrollback. Hides the menu bar and scrollbar.
- Adds space around the text through a marked block in `~/.config/gtk-3.0/gtk.css`.
- Adds a one-line prompt: name, folder, git branch (a yellow dot means uncommitted changes), exit code if the last command failed, and the time.
- Shows a system summary in each new tab, without the logo if the window is narrow.

The clock shows when each prompt appeared; it doesn't tick.

### Changing the terminal

Type `termedit`, change what you like, then save and close. [CUSTOMIZING.md](CUSTOMIZING.md) lists every setting, and covers the dock and moving your settings to another machine.

### Terminal shortcuts

| Type | What it does |
| --- | --- |
| `ll`, `la`, `lt` | Long list, with hidden files, as a tree |
| `..`, `...`, `....` | Go up one, two or three folders |
| `z name` or <kbd>Ctrl</kbd>+<kbd>F</kbd> | Jump to a folder you've used before |
| <kbd>Ctrl</kbd>+<kbd>R</kbd> | Search your command history |
| `rm` | Moves files to the trash (`trash-restore` brings them back). `SAFE_RM=no` turns this off |
| `cpv file folder/` | Copy with a progress bar |
| `aptf` | Search all Debian packages, and install the ones you pick |
| `gcom "message"` | Commit everything in the current folder |
| `lazyg "message"` | The same, then push |

`cp` and `mv` ask before overwriting a file.

## Undo

```bash
bash Linux/debian/terminal-style.sh undo
bash Linux/debian/dock-style.sh undo
bash Linux/debian/mac-style-xfce.sh undo
```

`dock-style.sh` saves your previous settings in `~/.local/state/dock-style` the first time you run it, and restores them from there. `mac-style-xfce.sh undo` removes its scripts, autostart entries and shortcut. It doesn't restore an earlier <kbd>Super</kbd>+<kbd>S</kbd> binding. `terminal-style.sh undo` restores your earlier terminal settings and removes its blocks from `~/.bashrc` and `gtk.css`. None of the scripts uninstall packages.
