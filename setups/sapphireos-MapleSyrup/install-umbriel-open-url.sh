#!/usr/bin/env bash
# Installs umbriel-open-url: opens URLs from non-browser apps in a browser on the
# same Umbriel workspace (focusing it), or spawns a new browser window there.
#
#   ./install-umbriel-open-url.sh              install (keeps an existing browsers.conf)
#   ./install-umbriel-open-url.sh --force      install and regenerate browsers.conf (old one is backed up)
#   ./install-umbriel-open-url.sh --uninstall  remove it and restore your previous default browser
set -euo pipefail

NAME=umbriel-open-url
BIN="$HOME/.local/bin/$NAME"
DESKTOP_ID="$NAME.desktop"
DESKTOP="${XDG_DATA_HOME:-$HOME/.local/share}/applications/$DESKTOP_ID"
CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/$NAME"
CONF="$CONF_DIR/browsers.conf"
PREV="$CONF_DIR/previous-default"
SCHEMES=(x-scheme-handler/http x-scheme-handler/https)

MODE=install FORCE=0
for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    --uninstall) MODE=uninstall ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

set_default() { for s in "${SCHEMES[@]}"; do xdg-mime default "$1" "$s"; done; }

# ---------------------------------------------------------------- uninstall
if [ "$MODE" = uninstall ]; then
  if [ -f "$PREV" ] && [ -n "$(cat "$PREV")" ]; then
    set_default "$(cat "$PREV")" && echo "restored default browser: $(cat "$PREV")"
    rm -f "$PREV"
  else
    echo "no previous default recorded; set your default browser manually"
  fi
  rm -f "$BIN" "$DESKTOP"
  command -v update-desktop-database >/dev/null && update-desktop-database "$(dirname "$DESKTOP")" || true
  echo "removed $BIN and $DESKTOP (kept $CONF)"
  exit 0
fi

# ------------------------------------------------------------------ install
missing=()
for dep in umbriel jq xdg-mime; do command -v "$dep" >/dev/null || missing+=("$dep"); done
if [ "${#missing[@]}" -gt 0 ]; then
  echo "missing required commands: ${missing[*]}" >&2; exit 1
fi
command -v notify-send >/dev/null || echo "note: notify-send not found (only used for error popups)"

mkdir -p "$(dirname "$BIN")" "$(dirname "$DESKTOP")" "$CONF_DIR"

# --- the handler script
cat > "$BIN" <<'HANDLER'
#!/usr/bin/env bash
set -u
url="${1:?usage: umbriel-open-url URL}"
conf="${XDG_CONFIG_HOME:-$HOME/.config}/umbriel-open-url/browsers.conf"

trim() { local s="$1"; s="${s#"${s%%[![:space:]]*}"}"; echo "${s%"${s##*[![:space:]]}"}"; }

ids=(); cmds=(); flags=()
while IFS='|' read -r id cmd flag; do
  id=$(trim "${id:-}"); [[ -z "$id" || "$id" == \#* ]] && continue
  ids+=("$id"); cmds+=("$(trim "${cmd:-}")"); flags+=("$(trim "${flag:-}")")
done < "$conf" 2>/dev/null

if [ "${#ids[@]}" -eq 0 ]; then
  notify-send "umbriel-open-url" "No browsers configured in $conf" 2>/dev/null
  exit 1
fi

launch() {  # launch <index> <new-window? 0|1>
  local -a c f
  read -ra c <<<"${cmds[$1]}"
  if [ "$2" = 1 ]; then
    case "${flags[$1]}" in
      "")   f=(--new-window) ;;
      none) f=() ;;
      *)    read -ra f <<<"${flags[$1]}" ;;
    esac
  else
    f=()
  fi
  exec setsid -f "${c[@]}" "${f[@]}" "$url"
}

# the opener is the focused window, so its workspace is the target
ws=$(umbriel focused-window --json | jq -r '.workspace | tostring')
mapfile -t here < <(umbriel windows --json | jq -r --arg ws "$ws" \
  '.[] | select((.workspace|tostring) == $ws) | "\(.id)\t\(.app_id)"')

shopt -s nocasematch
for i in "${!ids[@]}"; do                 # config order = priority
  for line in "${here[@]}"; do
    wid="${line%%$'\t'*}"; app="${line#*$'\t'}"
    if [[ "$app" =~ ^(${ids[$i]})$ ]]; then
      umbriel msg window-focus "$wid"
      sleep 0.1
      launch "$i" 0                        # existing instance opens a tab in the focused window
    fi
  done
done

launch 0 1                                 # nothing here: new window of the default browser
HANDLER
chmod +x "$BIN"

# --- desktop entry
cat > "$DESKTOP" <<EOF
[Desktop Entry]
Type=Application
Name=Umbriel URL Opener
Exec=$BIN %u
MimeType=x-scheme-handler/http;x-scheme-handler/https;
Categories=Network;WebBrowser;
NoDisplay=true
EOF
command -v update-desktop-database >/dev/null && update-desktop-database "$(dirname "$DESKTOP")" || true

# --- remember the current default so --uninstall can restore it
prev_default=$(xdg-mime query default x-scheme-handler/https 2>/dev/null || true)
if [ "$prev_default" = "$DESKTOP_ID" ]; then
  prev_default=$(cat "$PREV" 2>/dev/null || true)     # re-run: keep the original
elif [ -n "$prev_default" ]; then
  echo "$prev_default" > "$PREV"
fi

# --- generate browsers.conf from what's installed
# aliases (regex, comma-separated) ; flatpak id ; native commands (comma-separated) ; new-window flag
KNOWN=(
  'org\.mozilla\.firefox,firefox;org.mozilla.firefox;firefox;'
  'app\.zen_browser\.zen,zen;app.zen_browser.zen;zen-browser,zen;'
  'io\.gitlab\.librewolf-community,librewolf;io.gitlab.librewolf-community;librewolf;'
  'one\.ablaze\.floorp,floorp;one.ablaze.floorp;floorp;'
  'net\.mullvad\.MullvadBrowser,mullvad-browser;net.mullvad.MullvadBrowser;mullvad-browser;'
  'com\.brave\.Browser,brave-browser;com.brave.Browser;brave-browser;'
  'org\.chromium\.Chromium,chromium,chromium-browser;org.chromium.Chromium;chromium-browser,chromium;'
  'com\.google\.Chrome,google-chrome;com.google.Chrome;google-chrome-stable,google-chrome;'
  'com\.vivaldi\.Vivaldi,vivaldi,vivaldi-stable;com.vivaldi.Vivaldi;vivaldi;'
  'com\.microsoft\.Edge,microsoft-edge;com.microsoft.Edge;microsoft-edge;'
  'org\.gnome\.Epiphany,epiphany;org.gnome.Epiphany;epiphany;'
  'org\.qutebrowser\.qutebrowser,qutebrowser;org.qutebrowser.qutebrowser;qutebrowser;--target window'
)

emit() {  # <aliases> <cmd> <flag>  -> one conf line per alias (aliases can't contain '|')
  local a; IFS=',' read -ra a <<<"$1"
  for x in "${a[@]}"; do printf '%-36s | %s%s\n' "$x" "$2" "${3:+ | $3}"; done
}

gen_conf() {
  local flat entry aliases fid natives flag cmd n block
  local -a first=() rest=() ns
  flat=$(flatpak list --app --columns=application 2>/dev/null || true)
  for entry in "${KNOWN[@]}"; do
    IFS=';' read -r aliases fid natives flag <<<"$entry"
    cmd=""
    if [ -n "$flat" ] && grep -qx "$fid" <<<"$flat"; then
      cmd="flatpak run $fid"
    else
      IFS=',' read -ra ns <<<"$natives"
      for n in "${ns[@]}"; do command -v "$n" >/dev/null && { cmd="$n"; break; }; done
    fi
    [ -z "$cmd" ] && continue
    block=$(emit "$aliases" "$cmd" "$flag")
    # your current default browser goes first (= used when spawning a new one)
    if [ -n "$prev_default" ] && [[ "$prev_default" == "$fid.desktop" || "$prev_default" == "${natives%%,*}.desktop" ]]; then
      first+=("$block")
    else
      rest+=("$block")
    fi
  done
  cat <<'HDR'
# app_id regex | launch command | new-window flag (blank = --new-window, "none" = no flag)
# Order = priority: the first entry is the default browser for spawning, and earlier
# entries win when several browsers are open on the same workspace.
# Check real app_ids with: umbriel windows --json | jq -r '.[].app_id'
HDR
  [ "${#first[@]}" -gt 0 ] && printf '%s\n' "${first[@]}"
  [ "${#rest[@]}" -gt 0 ] && printf '%s\n' "${rest[@]}"
  if [ "${#first[@]}" -eq 0 ] && [ "${#rest[@]}" -eq 0 ]; then
    echo '# no known browsers detected, add lines like:'
    echo '# org\.mozilla\.firefox | flatpak run org.mozilla.firefox'
  fi
}

if [ -f "$CONF" ] && [ "$FORCE" = 0 ]; then
  echo "keeping existing $CONF (use --force to regenerate)"
else
  [ -f "$CONF" ] && cp "$CONF" "$CONF.bak" && echo "backed up old config to $CONF.bak"
  gen_conf > "$CONF"
  echo "generated $CONF:"; sed 's/^/  /' "$CONF"
fi

# --- register as the default URL handler
set_default "$DESKTOP_ID"
echo "default https handler: $(xdg-mime query default x-scheme-handler/https)"

case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "note: ~/.local/bin isn't on PATH (the desktop entry uses the full path, so this is fine)";; esac
echo "done. test: $NAME https://example.com"
