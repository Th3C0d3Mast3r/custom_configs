# Applying and changing the Debian setup

How to put this setup on a machine, then change it to your taste. For what each script does, see the [README](README.md).

## Apply

Run these from the repo root as your normal user. Use only the ones you want.

```bash
bash Linux/debian/terminal-style.sh apply      # terminal
bash Linux/debian/mac-style-xfce.sh install    # dock and search
bash Linux/debian/dock-style.sh apply          # dock style, after the line above
bash Linux/debian/dock-style.sh look           # optional: icons and window theme
```

Open a new terminal afterwards to see the terminal changes.

## Change the terminal

```bash
termedit
```

This opens your settings file, `~/.config/terminal-style/settings`. In nano, save with <kbd>Ctrl</kbd>+<kbd>O</kbd> then <kbd>Enter</kbd>, and close with <kbd>Ctrl</kbd>+<kbd>X</kbd>. If there's a typo, `termedit` tells you and changes nothing.

Keep each setting as `NAME=value` with no spaces around the `=`, and put quotes around colours and anything containing a space.

| I want to... | Set |
| --- | --- |
| Make the text bigger | `FONT_SIZE=14` |
| See through the window a little | `OPACITY=90` (100 is solid) |
| Change the background | `BACKGROUND='#1a1b26'` |
| Change the text colour | `TEXT='#ffffff'` |
| Get more or less space at the edges | `PADDING=20` |
| Bring back the menu bar | `MENU_BAR=yes` |
| Show another name | `NAME=debian` |
| Use a 12-hour clock | `CLOCK='%I:%M %p'` |
| Show the date as well | `CLOCK='%a %d %b %H:%M'` |
| Type on the line below the prompt | `TYPE_BELOW=yes` |
| Recolour the prompt | `COLOR_NAME`, `COLOR_FOLDER`, `COLOR_GIT`, `COLOR_CLOCK` |
| Use a smaller logo, or none | `LOGO=debian_small` or `LOGO=none` |
| Recolour the logo | `LOGO_COLOR=blue` |
| Hide the system summary | `SHOW_SUMMARY=no` |
| Make `rm` delete for good again | `SAFE_RM=no` |

Colours are `#RRGGBB` codes. The prompt text is white, so darker colours are easier to read there.

Most changes show up as soon as you close the editor. Logo and summary changes, and the menu bar, show up in the next terminal window. For `PADDING`, close every terminal window first, then open a new one.

### Add your own shortcuts

Put them at the end of the same file:

```bash
alias projs='cd ~/Documents/stuff/projs'
alias update='sudo apt update && sudo apt upgrade'
```

### Start over

This deletes your settings and brings back the defaults:

```bash
rm ~/.config/terminal-style/settings
bash Linux/debian/terminal-style.sh apply
```

## Change the dock

The dock has no settings file. Edit the values in [dock-style.sh](dock-style.sh), then run `apply` again.

| I want to... | Edit |
| --- | --- |
| Resize the icons | `icon-size 48` |
| Change how much icons grow under the mouse | `zoom-percent 150` |
| Turn that growing off | `zoom-enabled true` to `false` |
| Hide the dock when a window needs the space | `hide-mode none` to `hide-mode intelligent` |
| Change the dock's colour | `FillStartColor` and `FillEndColor` (red;;green;;blue;;opacity, each 0-255) |
| Change how round the corners are | `TopRoundness` and `BottomRoundness` |

```bash
bash Linux/debian/dock-style.sh apply
```

For the window effects, run `ccsm` and tick the ones you want.

## Take your changes to another machine

Your terminal settings live outside this repo. Save a copy in it, from the repo root:

```bash
cp ~/.config/terminal-style/settings Linux/debian/my-terminal-settings
```

On the new machine, put it in place **before** running `apply`, which keeps an existing settings file:

```bash
mkdir -p ~/.config/terminal-style
cp Linux/debian/my-terminal-settings ~/.config/terminal-style/settings
bash Linux/debian/terminal-style.sh apply
```

If you've put passwords or tokens in that file, take them out before committing it.

To change the defaults for fresh installs instead, edit the settings block inside [terminal-style.sh](terminal-style.sh). It's only used when no settings file exists yet.

## Undo

```bash
bash Linux/debian/terminal-style.sh undo
bash Linux/debian/dock-style.sh undo
bash Linux/debian/mac-style-xfce.sh undo
```

Undoing the terminal also deletes your settings file, so copy it first if you want to keep it.
