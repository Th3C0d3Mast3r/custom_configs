#!/usr/bin/env bash
# Mac-style look for the Plank dock on Xfce.
# Usage: bash dock-style.sh apply | look | undo
#   apply  glass dock, always visible, removes Xfce's own bottom panel
#   look   optional: Papirus icons + Arc-Dark window theme (asks for sudo)
#   undo   puts back what was there before
set -u
[ "$(id -u)" -ne 0 ] || { echo "Run this as your normal user, not root."; exit 1; }

DOCK=net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/
THEME="$HOME/.local/share/plank/themes/Glass"
SAVE="$HOME/.local/state/dock-style"
KEYS="theme hide-mode icon-size zoom-enabled zoom-percent position alignment items-alignment"

restart_plank() {
  pkill -x plank; sleep 1
  setsid plank >/dev/null 2>&1 </dev/null &
}

set_panels() { # panel ids to keep
  local args=() id
  for id in "$@"; do args+=(-t int -s "$id"); done
  xfce4-panel -q; sleep 1
  xfconf-query -c xfce4-panel -p /panels -n -a "${args[@]}"
  setsid xfce4-panel >/dev/null 2>&1 </dev/null &
}

panel_ids() { xfconf-query -c xfce4-panel -p /panels | grep -E '^[0-9]+$'; }

apply() {
  command -v plank >/dev/null || { echo "Plank isn't installed."; exit 1; }
  mkdir -p "$SAVE"
  if [ ! -f "$SAVE/dock" ]; then
    for k in $KEYS; do echo "$k $(gsettings get $DOCK $k)"; done > "$SAVE/dock"
  fi

  mkdir -p "$THEME"
  cat > "$THEME/dock.theme" <<'T'
[PlankTheme]
TopRoundness=18
BottomRoundness=18
LineWidth=1
OuterStrokeColor=0;;0;;0;;90
FillStartColor=38;;40;;48;;205
FillEndColor=58;;61;;72;;205
InnerStrokeColor=255;;255;;255;;45

[PlankDockTheme]
HorizPadding=2
TopPadding=2
BottomPadding=2
ItemPadding=2.5
IndicatorSize=5
IconShadowSize=1
UrgentBounceHeight=1.6666666666666667
LaunchBounceHeight=0.625
FadeOpacity=1
ClickTime=300
UrgentBounceTime=600
LaunchBounceTime=600
ActiveTime=300
SlideTime=300
FadeTime=250
HideTime=250
GlowSize=30
GlowTime=10000
GlowPulseTime=2000
UrgentHueShift=150
ItemMoveTime=450
CascadeHide=true
BadgeColor=0;;0;;0;;0
T

  gsettings set $DOCK theme Glass
  gsettings set $DOCK hide-mode none          # always visible; windows stop above it
  gsettings set $DOCK position bottom
  gsettings set $DOCK alignment center
  gsettings set $DOCK items-alignment center
  gsettings set $DOCK icon-size 48
  gsettings set $DOCK zoom-enabled true
  gsettings set $DOCK zoom-percent 150

  # Remove only a panel that sits bottom-centre (p=10), and never the last one
  local keep=() drop=() id
  for id in $(panel_ids); do
    case "$(xfconf-query -c xfce4-panel -p /panels/panel-$id/position 2>/dev/null)" in
      p=10\;*) drop+=("$id");;
      *) keep+=("$id");;
    esac
  done
  if [ ${#drop[@]} -gt 0 ] && [ ${#keep[@]} -gt 0 ]; then
    [ -f "$SAVE/panels" ] || panel_ids > "$SAVE/panels"
    set_panels "${keep[@]}"
    echo "Removed Xfce's bottom panel (undo brings it back)."
  else
    echo "No separate Xfce bottom-centre panel found, so panels were left alone."
  fi
  restart_plank
  echo "Done."
}

look() {
  sudo apt install papirus-icon-theme arc-theme || exit 1
  mkdir -p "$SAVE"
  if [ ! -f "$SAVE/look" ]; then
    { xfconf-query -c xsettings -p /Net/IconThemeName
      xfconf-query -c xsettings -p /Net/ThemeName
      xfconf-query -c xfwm4 -p /general/theme; } > "$SAVE/look"
  fi
  set_look Papirus-Dark Arc-Dark Arc-Dark
  restart_plank
}

set_look() {
  xfconf-query -c xsettings -p /Net/IconThemeName -n -t string -s "$1"
  xfconf-query -c xsettings -p /Net/ThemeName -n -t string -s "$2"
  xfconf-query -c xfwm4 -p /general/theme -n -t string -s "$3"
}

undo() {
  [ -d "$SAVE" ] || { echo "Nothing saved to undo."; exit 1; }
  if [ -f "$SAVE/dock" ]; then
    while read -r k v; do gsettings set $DOCK "$k" "$v"; done < "$SAVE/dock"
  fi
  if [ -f "$SAVE/panels" ]; then set_panels $(cat "$SAVE/panels"); fi
  if [ -f "$SAVE/look" ]; then
    mapfile -t l < "$SAVE/look"; set_look "${l[0]}" "${l[1]}" "${l[2]}"
  fi
  rm -rf "$THEME" "$SAVE"
  restart_plank
  echo "Undone."
}

case "${1:-}" in
  apply) apply;; look) look;; undo) undo;;
  *) echo "Usage: bash $0 apply | look | undo"; exit 1;;
esac
