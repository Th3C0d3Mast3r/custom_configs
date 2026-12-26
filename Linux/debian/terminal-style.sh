#!/usr/bin/env bash
# Terminal look and shortcuts for Debian + Xfce Terminal + bash, modelled on
# Chris Titus Tech's "How to Make Bash Terminal look Good"
# (https://youtu.be/D6HmEi9C5K8). Prompt colours come from his MIT-licensed
# config: https://github.com/ChrisTitusTech/mybash
#
# Usage: bash terminal-style.sh apply | undo
#   apply  installs the tools (asks for sudo) and the Meslo Nerd Font, then sets
#          up the terminal; safe to run again, and keeps your settings
#   undo   puts back what was there before (packages and the font stay)
# To change things afterwards, type: termedit
set -u
[ "$(id -u)" -ne 0 ] || { echo "Run this as your normal user, not root."; exit 1; }

CONF="$HOME/.config/terminal-style"
SAVE="$HOME/.local/state/terminal-style"
RC="$HOME/.bashrc"
BEGIN='# >>> terminal-style >>>'
END='# <<< terminal-style <<<'
PACKAGES="fastfetch eza bat fzf zoxide trash-cli rsync curl xz-utils fonts-jetbrains-mono"
FONT_URL=https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/Meslo.tar.xz
FONT_SHA=6b6624632dc6873dfb7681c3f818e7c01ab601ab707690b6440933bbe57e2b11
KEYS="font-name font-use-system color-foreground color-background color-cursor
      color-cursor-use-default color-palette misc-cursor-shape scrolling-lines
      misc-default-geometry background-mode background-darkness
      misc-menubar-default scrolling-bar"

xq() { xfconf-query -c xfce4-terminal "$@"; }

install_font() {
  [ -z "$(fc-list 'MesloLGS Nerd Font' family)" ] || return 0
  local tmp; tmp=$(mktemp -d) || return 1
  echo "Downloading the Meslo Nerd Font (5 MB)..."
  if curl -fL --progress-bar -o "$tmp/font.tar.xz" "$FONT_URL" &&
     echo "$FONT_SHA  $tmp/font.tar.xz" | sha256sum --check --quiet; then
    mkdir -p "$HOME/.local/share/fonts/MesloNerdFont"
    tar -xJf "$tmp/font.tar.xz" -C "$HOME/.local/share/fonts/MesloNerdFont" \
      --wildcards '*MesloLGSNerdFont-*.ttf' && fc-cache -f
  else
    echo "Couldn't get the font; using JetBrains Mono without icons instead."
  fi
  rm -rf "$tmp"
}

write_files() {
  mkdir -p "$CONF"

  [ -f "$CONF/settings" ] || cat > "$CONF/settings" <<'S'
# Your terminal settings. Type "termedit" to open this file; changes show up
# when you save and close it. Delete the file and run "apply" to start over.

# --- Window ---
FONT_SIZE=12
BACKGROUND='#2E3440'
TEXT='#D8DEE9'
OPACITY=100              # 0-100, lower is more see-through; empty = leave alone
PADDING=12               # space around the text
MENU_BAR=no              # yes = show File, Edit... (Shift+F10 has them too)

# --- Prompt ---
NAME=                    # empty = your username
CLOCK='%H:%M'            # 12-hour: '%I:%M %p'   with date: '%a %d %b %H:%M'
TYPE_BELOW=no            # yes = type on the line under the prompt
COLOR_NAME='#3B4252'
COLOR_FOLDER='#5E81AC'
COLOR_GIT='#4C566A'
COLOR_CLOCK='#33658A'

# --- When a terminal opens ---
SHOW_SUMMARY=yes         # yes or no
LOGO=debian              # or: debian_small, arch, ubuntu, tux, none ...
LOGO_COLOR=red           # red, green, yellow, blue ...; empty = the logo's own

# --- Commands ---
SAFE_RM=yes              # yes = rm moves files to the trash instead of deleting

# Add your own shortcuts here, for example:
# alias projs='cd ~/Documents/stuff/projs'
S

  cat > "$CONF/look.sh" <<'L'
#!/usr/bin/env bash
# Written by terminal-style.sh: applies the window part of "settings".
cd "$(dirname "$0")" && . ./settings || exit 1
set_key() { xfconf-query -c xfce4-terminal -p "/$1" -n -t "$2" -s "$3"; }

rm -f nerd-font
if [ -n "$(fc-list 'MesloLGS Nerd Font' family)" ]; then
  font='MesloLGS Nerd Font'; touch nerd-font
elif fc-list : family | grep -q 'JetBrains Mono'; then font='JetBrains Mono'
else font=Monospace; fi

set_key font-use-system bool false
set_key font-name string "$font ${FONT_SIZE:-12}"
set_key color-background string "${BACKGROUND:-#2E3440}"
set_key color-foreground string "${TEXT:-#D8DEE9}"
set_key color-cursor-use-default bool false
set_key color-cursor string "${TEXT:-#D8DEE9}"
set_key color-palette string '#3B4252;#BF616A;#A3BE8C;#EBCB8B;#81A1C1;#B48EAD;#88C0D0;#E5E9F0;#616E88;#D5606C;#B5D19C;#F0D9A8;#8FBCE6;#C9A5C4;#8FBCBB;#ECEFF4'
set_key misc-cursor-shape string TERMINAL_CURSOR_SHAPE_IBEAM
set_key misc-default-geometry string 115x34
set_key scrolling-lines uint 10000
if [ -n "${OPACITY:-}" ]; then
  if [ "$OPACITY" -ge 100 ]; then set_key background-mode string TERMINAL_BACKGROUND_SOLID
  else
    set_key background-mode string TERMINAL_BACKGROUND_TRANSPARENT
    set_key background-darkness double "$(printf '0.%02d' "$OPACITY")"
  fi
fi
set_key scrolling-bar string TERMINAL_SCROLLBAR_NONE
if [ "${MENU_BAR:-no}" = yes ]; then set_key misc-menubar-default bool true
else set_key misc-menubar-default bool false; fi

# Xfce Terminal has no padding option, so this goes in the GTK stylesheet
css="$HOME/.config/gtk-3.0/gtk.css"
mkdir -p "${css%/*}"; touch "$css"
sed -i --follow-symlinks '/>>> terminal-style >>>/,/<<< terminal-style <<</d' "$css"
[ -z "$(tail -c1 "$css")" ] || echo >> "$css"
cat >> "$css" <<C
/* >>> terminal-style >>> */
vte-terminal { padding: ${PADDING:-12}px; }
/* <<< terminal-style <<< */
C
L

  cat > "$CONF/summary.jsonc" <<'J'
{
  "logo": { "padding": { "top": 1, "left": 1, "right": 3 } },
  "display": { "separator": "  " },
  "modules": [
    "break",
    { "type": "os", "key": "\uf17c  DISTRO", "keyColor": "yellow" },
    { "type": "kernel", "key": "│ ├ \uf085", "keyColor": "yellow" },
    { "type": "packages", "key": "│ ├ \uf1b2", "keyColor": "yellow" },
    { "type": "command", "key": "│ ├ \uf073", "keyColor": "yellow",
      "text": "d=$(( ($(date +%s) - $(stat -c %W /)) / 86400 )); [ $d = 1 ] && echo 1 day since install || echo $d days since install" },
    { "type": "shell", "key": "│ └ \uf120", "keyColor": "yellow" },
    { "type": "de", "key": "\uf108  DESKTOP", "keyColor": "blue" },
    { "type": "wmtheme", "key": "│ ├ \uf1fc", "keyColor": "blue" },
    { "type": "icons", "key": "│ ├ \uf03e", "keyColor": "blue" },
    { "type": "terminalfont", "key": "│ ├ \uf031", "keyColor": "blue" },
    { "type": "terminal", "key": "│ └ \uf120", "keyColor": "blue" },
    { "type": "host", "key": "\uf109  SYSTEM", "keyColor": "green" },
    { "type": "cpu", "key": "│ ├ \uf2db", "keyColor": "green" },
    { "type": "gpu", "key": "│ ├ \uf11b", "format": "{2}", "keyColor": "green" },
    { "type": "display", "key": "│ ├ \uf26c", "keyColor": "green", "compactType": "original-with-refresh-rate" },
    { "type": "memory", "key": "│ ├ \uf1c0", "keyColor": "green" },
    { "type": "disk", "key": "│ ├ \uf0a0", "folders": "/", "keyColor": "green" },
    { "type": "uptime", "key": "│ └ \uf017", "keyColor": "green" },
    "break",
    { "type": "colors", "symbol": "circle" }
  ]
}
J
  # The same summary without icons, for when the Nerd Font is missing
  sed -E 's/ ?\\uf[0-9a-f]{3} *//g' "$CONF/summary.jsonc" > "$CONF/summary-plain.jsonc"

  cat > "$CONF/prompt.bash" <<'P'
# Written by terminal-style.sh; "apply" overwrites it. Your changes go in
# "settings" next to this file (type: termedit).
case "$TERM" in dumb|linux) return;; esac
__ts_dir=~/.config/terminal-style

# --- History and completion ---
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT='%F %T  '
bind 'set completion-ignore-case on'
bind 'set show-all-if-ambiguous on'
bind 'set bell-style none'
export EDITOR="${EDITOR:-nano}"

# --- Shortcuts ---
alias ..='cd ..' ...='cd ../..' ....='cd ../../..'
alias cp='cp -i' mv='mv -i' mkdir='mkdir -p' grep='grep --color=auto'
if command -v eza >/dev/null; then
  __ts_ls='eza --group-directories-first'
  [ ! -e "$__ts_dir/nerd-font" ] || { __ts_ls+=' --icons=auto'; export EZA_ICON_SPACING=2; }
  alias ls="$__ts_ls" ll="$__ts_ls -l --git" la="$__ts_ls -la --git" lt="$__ts_ls --tree --level=2"
else
  alias ll='ls -lh' la='ls -lAh'
fi
command -v batcat >/dev/null && alias bat=batcat
# Copy with a progress bar: cpv big-file somewhere/
command -v rsync >/dev/null && alias cpv='rsync -ah --info=progress2'
# Commit everything: gcom "message". The same, then push: lazyg "message"
gcom() { git add . && git commit -m "$1"; }
lazyg() { gcom "$1" && git push; }

if command -v fzf >/dev/null; then
  export FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:---height=60% --layout=reverse --border=rounded --color=bg+:#434C5E,fg+:#ECEFF4,hl:#88C0D0,hl+:#88C0D0,pointer:#BF616A,info:#EBCB8B,prompt:#81A1C1,border:#4C566A}"
  eval "$(fzf --bash 2>/dev/null)"      # Ctrl+R searches history, Ctrl+T finds files
  # Search all Debian packages with a preview; Enter installs
  alias aptf="apt-cache pkgnames | sort | fzf --multi --preview 'apt-cache show {1}' --preview-window=down:70% | xargs -ro sudo apt install"
fi
if command -v zoxide >/dev/null; then
  eval "$(zoxide init bash)"            # z name jumps to a folder you've used
  bind '"\C-f":"zi\n"'                  # Ctrl+F picks one from a list
fi

# --- Settings ---
__ts_rgb() { # variable, #RRGGBB
  local h=${2#\#}
  [[ $h =~ ^[0-9a-fA-F]{6}$ ]] || h=434C5E
  printf -v "$1" '%d;%d;%d' "0x${h:0:2}" "0x${h:2:2}" "0x${h:4:2}"
}
__ts_load() {
  . "$__ts_dir/settings"
  __ts_rgb __ts_c_name "${COLOR_NAME:-}"
  __ts_rgb __ts_c_folder "${COLOR_FOLDER:-}"
  __ts_rgb __ts_c_git "${COLOR_GIT:-}"
  __ts_rgb __ts_c_clock "${COLOR_CLOCK:-}"
  if [ "${SAFE_RM:-}" = yes ] && command -v trash-put >/dev/null; then alias rm=trash-put
  else unalias rm 2>/dev/null; fi
  return 0
}
termedit() {
  "$EDITOR" "$__ts_dir/settings"
  if bash -n "$__ts_dir/settings"; then __ts_load; bash "$__ts_dir/look.sh"
  else echo "There's a typo in the settings, so nothing was changed. Run termedit again."; fi
}
__ts_load

# --- Prompt ---
__ts_seg() { # background, text (empty = just a sliver of colour)
  PS1+="\[\e[38;2;${__ts_bg}m\e[48;2;$1m\]"$'\ue0b0'
  [ -z "${2:-}" ] || PS1+="\[\e[38;2;236;239;244m\] $2 "
  __ts_bg=$1
}
__ts_prompt() {
  local code=$? dirty='' cap='' tail=$'\ue0b0' fail='✘' __ts_bg=$__ts_c_name
  if [ -e "$__ts_dir/nerd-font" ]; then cap=$'\ue0b6'; tail=$'\ue0b4' fail=$'\uf00d'; fi
  printf -v __ts_now "%(${CLOCK:-%H:%M})T" -1
  __ts_name=${NAME:-$USER}
  [ -z "${SSH_CONNECTION:-}" ] || __ts_name+="@${HOSTNAME%%.*}"

  # Values go in as variable names, so odd characters in them never run
  PS1='\[\e]0;\u@\h: \w\a\]\n'
  PS1+="\[\e[38;2;${__ts_bg}m\]$cap\[\e[48;2;${__ts_bg}m\e[38;2;236;239;244m\]"
  if [ -n "${VIRTUAL_ENV:-}" ]; then
    __ts_venv=${VIRTUAL_ENV##*/}; PS1+=' (${__ts_venv})'
  fi
  PS1+=' ${__ts_name} '
  __ts_seg "$__ts_c_folder" '\w'
  if __ts_branch=$(git symbolic-ref --short -q HEAD 2>/dev/null ||
                   git rev-parse --short HEAD 2>/dev/null) && [ -n "$__ts_branch" ]; then
    [ -z "$(GIT_OPTIONAL_LOCKS=0 git status --porcelain 2>/dev/null | head -n 1)" ] || dirty='\[\e[38;2;235;203;139m\] ●'
    __ts_seg "$__ts_c_git" $'\ue0a0 ${__ts_branch}'"$dirty"
  fi
  [ $code -eq 0 ] || __ts_seg '191;97;106' "$fail $code"
  __ts_seg '134;187;216'
  __ts_seg '6;150;154'
  __ts_seg "$__ts_c_clock" '${__ts_now}'
  PS1+="\[\e[0;38;2;${__ts_bg}m\]$tail\[\e[0m\] "
  [ "${TYPE_BELOW:-}" != yes ] || PS1+='\n\[\e[38;2;134;187;216m\]❯\[\e[0m\] '
}
PROMPT_DIRTRIM=3
case " ${PROMPT_COMMAND[*]:-} " in
  *__ts_prompt*) ;;
  # Joined to the first entry, because zoxide only looks for itself there
  *) PROMPT_COMMAND[0]="__ts_prompt${PROMPT_COMMAND[0]:+; ${PROMPT_COMMAND[0]}}";;
esac

# --- System summary, once per terminal tab ---
if [ "${TERMINAL_STYLE_TTY:-}" != "$(tty)" ]; then
  export TERMINAL_STYLE_TTY="$(tty)"
  if [ "${SHOW_SUMMARY:-}" = yes ] && command -v fastfetch >/dev/null; then
    if [ -e "$__ts_dir/nerd-font" ]; then __ts_sum=summary.jsonc; else __ts_sum=summary-plain.jsonc; fi
    # No room for the logo in a narrow window
    [ "$(tput cols)" -ge 90 ] || LOGO=none
    fastfetch --config "$__ts_dir/$__ts_sum" --logo "${LOGO:-debian}" \
      ${LOGO_COLOR:+--logo-color-1 "$LOGO_COLOR" --logo-color-2 "$LOGO_COLOR"}
  fi
fi
:
P
}

remove_block() {
  [ ! -f "$RC" ] || sed -i --follow-symlinks "/^$BEGIN\$/,/^$END\$/d" "$RC"
}

apply() {
  command -v xfce4-terminal >/dev/null || { echo "Xfce Terminal isn't installed."; exit 1; }
  local k v
  # shellcheck disable=SC2086
  dpkg -s $PACKAGES >/dev/null 2>&1 || sudo apt install $PACKAGES ||
    echo "Packages weren't installed; carrying on without them."
  install_font

  # Remember each original value once, also when upgrading an older version
  mkdir -p "$SAVE"; touch "$SAVE/terminal"
  for k in $KEYS; do
    grep -qE "^$k( |\$)" "$SAVE/terminal" && continue
    if v=$(xq -p "/$k" 2>/dev/null); then echo "$k $v"; else echo "$k"; fi >> "$SAVE/terminal"
  done

  write_files
  bash "$CONF/look.sh"
  remove_block
  [ ! -s "$RC" ] || [ -z "$(tail -c1 "$RC")" ] || echo >> "$RC"
  cat >> "$RC" <<B
$BEGIN
if [ -f ~/.config/terminal-style/prompt.bash ]; then . ~/.config/terminal-style/prompt.bash; fi
$END
B
  echo "Done. Close this terminal and open a new one. To change things: termedit"
}

undo() {
  [ -f "$SAVE/terminal" ] || { echo "Nothing saved to undo."; exit 1; }
  local k v t
  while read -r k v; do
    case "$k" in
      font-use-system|color-cursor-use-default|misc-menubar-default) t=bool;;
      scrolling-lines) t=uint;;
      background-darkness) t=double;;
      *) t=string;;
    esac
    if [ -n "$v" ]; then xq -p "/$k" -n -t $t -s "$v"; else xq -p "/$k" -r 2>/dev/null; fi
  done < "$SAVE/terminal"
  remove_block
  local css="$HOME/.config/gtk-3.0/gtk.css"
  if [ -f "$css" ]; then
    sed -i --follow-symlinks '/>>> terminal-style >>>/,/<<< terminal-style <<</d' "$css"
    [ -s "$css" ] || rm -f "$css"
  fi
  rm -rf "$CONF" "$SAVE"
  echo "Undone. Open a new terminal to see it."
}

case "${1:-}" in
  apply) apply;; undo) undo;;
  *) echo "Usage: bash $0 apply | undo"; exit 1;;
esac
