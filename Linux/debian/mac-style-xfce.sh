#!/usr/bin/env bash
# Mac-style desktop for Debian 13 + Xfce (X11).
# Usage: bash mac-style-xfce.sh install | try | keep | undo
#   install  Plank dock, Spotlight-style search and Compiz packages (asks for sudo)
#   try      run Compiz for this session; goes back after 40s unless you confirm
#   keep     load Compiz at every login
#   undo     removes what this script set up (packages stay installed)
set -u

BIN="$HOME/.local/bin"
AUTO="$HOME/.config/autostart"
ZOOM=/net/launchpad/plank/docks/dock1/

say() { printf '\n==> %s\n' "$*"; }
[ "$(id -u)" -ne 0 ] || { echo "Run this as your normal user, not root."; exit 1; }

autostart() { # name, command
  mkdir -p "$AUTO"
  printf '[Desktop Entry]\nType=Application\nName=%s\nExec=%s\n' "$1" "$2" > "$AUTO/$1.desktop"
}

install_all() {
  [ "${XDG_SESSION_TYPE:-x11}" != wayland ] || { echo "This needs an X11 session, not Wayland."; exit 1; }
  sudo apt update || exit 1
  local want=() missing=() p
  for p in plank rofi python3-xlib compiz compiz-plugins compiz-plugins-extra \
           compizconfig-settings-manager compiz-gnome emerald emerald-themes; do
    if apt-cache policy "$p" | grep -q 'Candidate: [0-9]'; then want+=("$p"); else missing+=("$p"); fi
  done
  sudo apt install "${want[@]}" || exit 1

  mkdir -p "$BIN"
  cat > "$BIN/spotlight" <<'S'
#!/bin/sh
pgrep -x rofi >/dev/null && exit 0
exec rofi -show combi -modi combi -combi-modi drun,window -show-icons \
  -display-combi Search -theme-str 'window {width: 640px; location: center; border-radius: 12px;} listview {lines: 7;}'
S
  cat > "$BIN/triple-space" <<'S'
#!/usr/bin/env python3
"""Open the search box on three quick space taps while the desktop has focus.
Only counts space taps; nothing typed is stored or logged."""
import os, subprocess
from Xlib import X, XK, display, error
from Xlib.ext import record
from Xlib.protocol import rq

WINDOW_MS = 700
SEARCH = os.path.expanduser("~/.local/bin/spotlight")
ctl, rec = display.Display(), display.Display()
root = ctl.screen().root
SPACE = ctl.keysym_to_keycode(XK.XK_space)
ACTIVE = ctl.intern_atom("_NET_ACTIVE_WINDOW")
TYPE = ctl.intern_atom("_NET_WM_WINDOW_TYPE")
DESKTOP = ctl.intern_atom("_NET_WM_WINDOW_TYPE_DESKTOP")
taps, last_release, down = [], -1000, False

def on_desktop():
    try:
        p = root.get_full_property(ACTIVE, X.AnyPropertyType)
        if not p or not p.value[0]:
            return True
        t = ctl.create_resource_object("window", p.value[0]).get_full_property(TYPE, X.AnyPropertyType)
        return bool(t and DESKTOP in t.value)
    except error.XError:
        return False

def handle(reply):
    global taps, last_release, down
    if reply.category != record.FromServer or reply.client_swapped:
        return
    data = reply.data
    while len(data):
        ev, data = rq.EventField(None).parse_binary_value(data, rec.display, None, None)
        if ev.type == X.KeyRelease and ev.detail == SPACE:
            last_release, down = ev.time, False
        elif ev.type == X.KeyPress:
            if ev.detail != SPACE:
                taps = []
                continue
            repeat = down or 0 <= ev.time - last_release < 20   # key held down
            down = True
            if not repeat:
                taps = [t for t in taps if ev.time - t < WINDOW_MS] + [ev.time]
                if len(taps) >= 3:
                    taps = []
                    if on_desktop():
                        subprocess.Popen([SEARCH], start_new_session=True)

ctx = rec.record_create_context(0, [record.AllClients], [{
    "core_requests": (0, 0), "core_replies": (0, 0), "ext_requests": (0, 0, 0, 0),
    "ext_replies": (0, 0, 0, 0), "delivered_events": (0, 0),
    "device_events": (X.KeyPress, X.KeyRelease), "errors": (0, 0),
    "client_started": False, "client_died": False}])
import signal; signal.signal(signal.SIGCHLD, signal.SIG_IGN)
rec.record_enable_context(ctx, handle)
S
  chmod +x "$BIN/spotlight" "$BIN/triple-space"

  autostart mac-dock plank
  autostart mac-triple-space "$BIN/triple-space"
  # Super+S opens the same search from inside any app
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Super>s' -n -t string -s "$BIN/spotlight"

  gsettings set net.launchpad.plank.dock.settings:$ZOOM zoom-enabled true
  gsettings set net.launchpad.plank.dock.settings:$ZOOM zoom-percent 170
  pgrep -x plank >/dev/null || setsid plank >/dev/null 2>&1 &
  pkill -f "$BIN/triple-space" 2>/dev/null
  setsid "$BIN/triple-space" >/dev/null 2>&1 &

  say "Dock and search are running."
  [ ${#missing[@]} -eq 0 ] || echo "Not in your repositories, skipped: ${missing[*]}"
  echo "Next: run 'ccsm', pick the effects, then: bash $0 try"
}

start_compiz() {
  setsid compiz --replace ccp >/tmp/compiz-$USER.log 2>&1 &
  sleep 3
  if command -v emerald >/dev/null; then setsid emerald --replace >/dev/null 2>&1 &
  elif command -v gtk-window-decorator >/dev/null; then setsid gtk-window-decorator --replace >/dev/null 2>&1 &
  fi
}

stop_compiz() {
  setsid xfwm4 --replace >/dev/null 2>&1 &
  sleep 2
  pkill -x emerald; pkill -f gtk-window-decorator; return 0
}

try_compiz() {
  command -v compiz >/dev/null || { echo "Run install first."; exit 1; }
  start_compiz
  say "Compiz is on trial. Minimize and drag a window."
  local a=""
  read -r -t 40 -p "Type y + Enter within 40s to keep it for this session: " a
  if [ "$a" = y ]; then echo "Kept. To load it at every login: bash $0 keep"
  else stop_compiz; say "Went back to the normal window manager."; fi
}

keep_compiz() {
  mkdir -p "$BIN"
  { echo '#!/usr/bin/env bash'; declare -f start_compiz; echo 'sleep 2; start_compiz'; } > "$BIN/start-compiz"
  chmod +x "$BIN/start-compiz"
  autostart mac-compiz "$BIN/start-compiz"
  say "Compiz will load at login."
}

undo_all() {
  rm -f "$AUTO"/mac-{dock,triple-space,compiz}.desktop
  pkill -f "$BIN/triple-space"; pkill -x plank
  rm -f "$BIN"/{spotlight,triple-space,start-compiz}
  xfconf-query -c xfce4-keyboard-shortcuts -p '/commands/custom/<Super>s' -r
  stop_compiz
  say "Undone. The packages are still installed."
}

case "${1:-}" in
  install) install_all;; try) try_compiz;; keep) keep_compiz;; undo) undo_all;;
  *) echo "Usage: bash $0 install | try | keep | undo"; exit 1;;
esac
