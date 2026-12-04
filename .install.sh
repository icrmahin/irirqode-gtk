#!/usr/bin/env bash
set -Eeuo pipefail

GTK_REPO_URL="https://github.com/icrmahin/irirqode-gtk.git"
GRAPHITE_GTK_REPO_URL="https://github.com/vinceliuice/Graphite-gtk-theme.git"
GRAPHITE_GTK_COMMIT="364173f47407164948788e4abb5e2eb46600f71a"
IRIQODE_REPO_URL="https://github.com/icrmahin/IRIQODE.git"
WHITE_SUR_CURSOR_REPO_URL="https://github.com/vinceliuice/WhiteSur-cursors.git"
WHITE_SUR_CURSOR_COMMIT="e190baf618ed95ee217d2fd45589bd309b37672b"
ICON_THEME_NAME="IRIQODE"
CURSOR_THEME_NAME="IRIQODE-Cursors"
USER_THEME_EXTENSION="user-theme@gnome-shell-extensions.gcampax.github.com"
VARIANT="dark"
ACTIVATE=1
ADW_COMPAT=1
for arg in "$@"; do
  case "$arg" in
    dark|light) VARIANT="$arg" ;;
    --no-activate) ACTIVATE=0 ;;
    --no-libadwaita-overrides) ADW_COMPAT=0 ;;
    -h|--help)
      echo "Usage: bash .install.sh [dark|light] [--no-libadwaita-overrides] [--no-activate]"
      exit 0 ;;
    *) echo "Unknown argument: $arg" >&2; exit 2 ;;
  esac
done

log(){ printf '[IRIQODE] %s\n' "$*"; }
warn(){ printf '[IRIQODE WARNING] %s\n' "$*" >&2; }
die(){ printf '[IRIQODE ERROR] %s\n' "$*" >&2; exit 1; }

[[ "$EUID" -ne 0 ]] || die "Run as your desktop user, not root."
[[ -r /etc/os-release ]] || die "Cannot detect Linux distribution."
# shellcheck disable=SC1091
. /etc/os-release
DISTRO_ID="$ID"
DISTRO_LIKE="${ID_LIKE-}"
DISTRO_LABEL="${PRETTY_NAME-$DISTRO_ID}"
[[ ! -e /run/ostree-booted ]] || die "Immutable/ostree systems need host-specific package layering."

DESKTOP="${XDG_CURRENT_DESKTOP-${DESKTOP_SESSION-unknown}}"
DESKTOP_LOWER="$(printf '%s' "$DESKTOP" | tr '[:upper:]' '[:lower:]')"
IS_GNOME=0
IS_PLASMA=0
case "$DESKTOP_LOWER" in *gnome*|*ubuntu*|*pop*) IS_GNOME=1 ;; esac
case "$DESKTOP_LOWER" in *kde*|*plasma*) IS_PLASMA=1 ;; esac

DATA_HOME="$HOME/.local/share"
CONFIG_HOME="$HOME/.config"
[[ -z "${XDG_DATA_HOME-}" ]] || DATA_HOME="$XDG_DATA_HOME"
[[ -z "${XDG_CONFIG_HOME-}" ]] || CONFIG_HOME="$XDG_CONFIG_HOME"
THEME_NAME="IRIQODE-$VARIANT"
if [[ "$VARIANT" == "dark" ]]; then COLOR_SCHEME_NAME="IRIQODE-Dark"; PREFER_DARK=true
else COLOR_SCHEME_NAME="IRIQODE-Light"; PREFER_DARK=false; fi
PLASMA_STYLE_NAME="$COLOR_SCHEME_NAME"
LOOK_AND_FEEL_ID="com.icrmahin.iriqode.$VARIANT"
TMP_ROOT="$(mktemp -d "/tmp/iriqode-install.XXXXXX")"
trap 'rm -rf "$TMP_ROOT"' EXIT

SUDO=""
if command -v sudo >/dev/null 2>&1; then SUDO=sudo
elif command -v doas >/dev/null 2>&1; then SUDO=doas; fi
run_root(){ [[ -n "$SUDO" ]] || die "Package installation needs sudo or doas."; "$SUDO" "$@"; }

fetch_pinned_repo(){
  url="$1"; commit="$2"; destination="$3"
  mkdir -p "$destination"
  git -C "$destination" init -q
  git -C "$destination" remote add origin "$url"
  git -C "$destination" fetch --quiet --depth 1 origin "$commit"
  git -C "$destination" checkout --quiet --detach FETCH_HEAD
}

install_dependencies(){
  log "Detected $DISTRO_LABEL; installing build and GTK dependencies."
  local need_node=1 node_major=0 arch
  if command -v node >/dev/null 2>&1; then
    node_major="$(node -p 'Number(process.versions.node.split(".")[0])')"
    if (( node_major >= 18 )); then need_node=0; fi
  fi
  (( need_node == 0 )) && log "Keeping existing Node.js $(node --version)."

  case "$DISTRO_ID $DISTRO_LIKE" in
    *debian*|*ubuntu*)
      run_root apt-get update
      run_root apt-get install -y --no-install-recommends curl ca-certificates gnupg
      arch="$(dpkg --print-architecture)"
      if (( need_node == 1 )) && [[ "$arch" == amd64 || "$arch" == arm64 ]]; then
        curl -fsSL https://deb.nodesource.com/setup_22.x -o "$TMP_ROOT/node-setup.sh"
        run_root bash "$TMP_ROOT/node-setup.sh"
      fi
      packages=(git curl ca-certificates python3 libgtk-3-0 libgtk-4-1 libglib2.0-bin gsettings-desktop-schemas hicolor-icon-theme adwaita-icon-theme shared-mime-info librsvg2-common sassc)
      (( need_node == 0 )) || packages+=(nodejs)
      [[ "$IS_GNOME" -eq 0 ]] || packages+=(gnome-shell-extension-user-theme)
      [[ "$DESKTOP_LOWER" != *xfce* ]] || packages+=(xfconf)
      run_root apt-get install -y --no-install-recommends "${packages[@]}"
      ;;
    *fedora*|*rhel*|*centos*|*rocky*|*alma*)
      run_root dnf install -y curl ca-certificates
      if (( need_node == 1 )); then
        curl -fsSL https://rpm.nodesource.com/setup_22.x -o "$TMP_ROOT/node-setup.sh"
        run_root bash "$TMP_ROOT/node-setup.sh"
      fi
      packages=(git curl ca-certificates python3 gtk3 gtk4 glib2 gsettings-desktop-schemas hicolor-icon-theme adwaita-icon-theme shared-mime-info librsvg2 sassc)
      (( need_node == 0 )) || packages+=(nodejs)
      [[ "$IS_GNOME" -eq 0 ]] || packages+=(gnome-shell-extension-user-theme)
      [[ "$DESKTOP_LOWER" != *xfce* ]] || packages+=(xfconf)
      run_root dnf install -y "${packages[@]}"
      ;;
    *arch*|*manjaro*|*endeavouros*)
      packages=(git curl ca-certificates python gtk3 gtk4 glib2 gsettings-desktop-schemas hicolor-icon-theme adwaita-icon-theme shared-mime-info librsvg sassc)
      (( need_node == 0 )) || packages+=(nodejs)
      [[ "$IS_GNOME" -eq 0 ]] || packages+=(gnome-shell-extensions)
      [[ "$DESKTOP_LOWER" != *xfce* ]] || packages+=(xfconf)
      run_root pacman -S --needed --noconfirm "${packages[@]}"
      ;;
    *opensuse*|*suse*)
      run_root zypper --non-interactive refresh
      packages=(git curl ca-certificates python3 gtk3 gtk4 glib2 gsettings-desktop-schemas hicolor-icon-theme adwaita-icon-theme shared-mime-info librsvg-2-2 sassc)
      (( need_node == 0 )) || packages+=(nodejs)
      [[ "$IS_GNOME" -eq 0 ]] || packages+=(gnome-shell-extension-user-theme)
      [[ "$DESKTOP_LOWER" != *xfce* ]] || packages+=(xfconf)
      run_root zypper --non-interactive install --no-recommends "${packages[@]}"
      ;;
    *alpine*)
      packages=(git curl ca-certificates python3 gtk+3.0 gtk4.0 glib gsettings-desktop-schemas hicolor-icon-theme adwaita-icon-theme shared-mime-info librsvg sassc)
      (( need_node == 0 )) || packages+=(nodejs)
      [[ "$DESKTOP_LOWER" != *xfce* ]] || packages+=(xfconf)
      run_root apk add --no-cache "${packages[@]}"
      ;;
    *) die "Unsupported distribution: $DISTRO_LABEL." ;;
  esac

  command -v git >/dev/null 2>&1 || die "Git is required."
  command -v node >/dev/null 2>&1 || die "Node.js is required."
  command -v python3 >/dev/null 2>&1 || die "Python 3 is required."
  command -v sassc >/dev/null 2>&1 || die "SassC is required to compile the pinned Graphite GTK theme."
  node_major="$(node -p 'Number(process.versions.node.split(".")[0])')"
  py="$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])')"
  IFS=. read -r py_major py_minor <<< "$py"
  (( node_major >= 18 )) || die "Node.js 18 or newer required."
  (( py_major > 3 || (py_major == 3 && py_minor >= 9) )) || die "Python 3.9 or newer required."
}

if [[ -n "$SUDO" ]]; then install_dependencies
else
  command -v git >/dev/null 2>&1 || die "Git missing; install Git or enable sudo."
  command -v node >/dev/null 2>&1 || die "Node missing; install Node.js 18+ or enable sudo."
  command -v python3 >/dev/null 2>&1 || die "Python missing; install Python 3.9+ or enable sudo."
  command -v sassc >/dev/null 2>&1 || die "SassC missing; install sassc before running without sudo."
  node_major="$(node -p 'Number(process.versions.node.split(".")[0])')"
  py="$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])')"
  IFS=. read -r py_major py_minor <<< "$py"
  (( node_major >= 18 )) || die "Node.js 18 or newer required."
  (( py_major > 3 || (py_major == 3 && py_minor >= 9) )) || die "Python 3.9 or newer required."
fi

ROOT=""
if [[ -f "$PWD/tokens/dark.json" && -f "$PWD/scripts/build.mjs" ]]; then ROOT="$PWD"; fi
if [[ -z "$ROOT" ]]; then
  ROOT="$TMP_ROOT/irirqode-gtk"
  log "Fetching IRIQODE Linux theme source."
  git clone --depth 1 --recurse-submodules --shallow-submodules "$GTK_REPO_URL" "$ROOT" >/dev/null
fi

GRAPHITE_SOURCE="$ROOT/vendor/Graphite-gtk-theme"
if [[ -f "$ROOT/.gitmodules" && ( -d "$ROOT/.git" || -f "$ROOT/.git" ) ]]; then
  git -C "$ROOT" submodule update --init --depth 1 >/dev/null 2>&1 || warn "Submodule update failed; checking the pinned fallback source."
fi
GRAPHITE_REVISION="$(git -C "$GRAPHITE_SOURCE" rev-parse HEAD 2>/dev/null || true)"
if [[ "$GRAPHITE_REVISION" != "$GRAPHITE_GTK_COMMIT" ]]; then
  log "Fetching the exact pinned Graphite GTK foundation."
  rm -rf "$GRAPHITE_SOURCE"
  fetch_pinned_repo "$GRAPHITE_GTK_REPO_URL" "$GRAPHITE_GTK_COMMIT" "$GRAPHITE_SOURCE"
fi
GRAPHITE_REVISION="$(git -C "$GRAPHITE_SOURCE" rev-parse HEAD 2>/dev/null || true)"
[[ "$GRAPHITE_REVISION" == "$GRAPHITE_GTK_COMMIT" ]] || die "Pinned Graphite GTK source is unavailable or has the wrong revision."
[[ -f "$GRAPHITE_SOURCE/src/sass/_colors.scss" ]] || die "Graphite GTK Sass sources are incomplete."
command -v sassc >/dev/null 2>&1 || die "SassC is required to compile the GTK theme."

log "Building GTK, GNOME Shell and KDE theme variants."
(cd "$ROOT" && node scripts/build.mjs && node scripts/validate.mjs)

SOURCE_ROOT="$TMP_ROOT/iriqode-vscode"
log "Fetching IRIQODE and its pinned icon assets."
git clone --depth 1 --recurse-submodules --shallow-submodules "$IRIQODE_REPO_URL" "$SOURCE_ROOT" >/dev/null
[[ -f "$SOURCE_ROOT/vendor/iriqode-icons/LICENSE.txt" ]] || die "The IRIQODE icon source submodule is missing."
node "$SOURCE_ROOT/scripts/prepare-icons.js"
[[ -f "$SOURCE_ROOT/themes/iriqode-file-icons.json" ]] || die "IRIQODE file icon map generation failed."
[[ -f "$SOURCE_ROOT/themes/iriqode-product-icons.json" ]] || die "IRIQODE product icon map generation failed."

WHITE_SUR_CURSOR_ROOT="$TMP_ROOT/whitesur-cursor-source"
log "Fetching the pinned cursor source; desktop application icons are generated from original IRIQODE artwork."
fetch_pinned_repo "$WHITE_SUR_CURSOR_REPO_URL" "$WHITE_SUR_CURSOR_COMMIT" "$WHITE_SUR_CURSOR_ROOT"

GTK_SOURCE="$ROOT/dist/$THEME_NAME"
ICON_STAGE="$TMP_ROOT/IRIQODE-icons"
ICON_DEST="$DATA_HOME/icons/$ICON_THEME_NAME"
CURSOR_STAGE="$TMP_ROOT/IRIQODE-cursors"
CURSOR_DEST="$DATA_HOME/icons/$CURSOR_THEME_NAME"
[[ -f "$GTK_SOURCE/gtk-3.0/gtk.css" ]] || die "GTK 3 output missing."
[[ -f "$GTK_SOURCE/gtk-4.0/gtk.css" ]] || die "GTK 4 output missing."
[[ -f "$GTK_SOURCE/gtk-4.0/iriqode-compat.css" ]] || die "GTK 4 compatibility output missing."
[[ -f "$GTK_SOURCE/gnome-shell/gnome-shell.css" ]] || die "GNOME Shell output missing."

log "Building the full IRIQODE application and system icon theme."
python3 "$ROOT/scripts/build-icon-theme.py" "$SOURCE_ROOT" "$ICON_STAGE"
[[ -s "$ICON_STAGE/index.theme" ]] || die "Icon theme index missing."
grep -Fq "Name=IRIQODE" "$ICON_STAGE/index.theme" || die "IRIQODE icon theme identity missing."
grep -Fq "Inherits=Adwaita,hicolor" "$ICON_STAGE/index.theme" || die "Icon fallback chain missing."
[[ -s "$ICON_STAGE/places/scalable/folder.svg" ]] || die "Default IRIQODE folder SVG missing."
[[ -s "$ICON_STAGE/mimes/scalable/text-javascript.svg" ]] || die "IRIQODE MIME icons missing."
[[ -s "$ICON_STAGE/apps/scalable/org.gnome.Settings.svg" ]] || die "Original IRIQODE Settings icon missing."
[[ -s "$ICON_STAGE/apps/scalable/firefox.svg" ]] || die "Original IRIQODE browser icon missing."
[[ -s "$ICON_STAGE/README.txt" ]] || die "IRIQODE icon theme metadata missing."

log "Building the IRIQODE WhiteSur-style cursor theme."
python3 "$ROOT/scripts/build-cursor-theme.py" "$WHITE_SUR_CURSOR_ROOT" "$CURSOR_STAGE"
[[ -s "$CURSOR_STAGE/index.theme" ]] || die "Cursor theme index missing."
[[ -s "$CURSOR_STAGE/cursors/default" ]] || die "Default cursor asset missing."
[[ -s "$CURSOR_STAGE/COPYING-WhiteSur-cursors" ]] || die "Cursor theme license missing."

install_tree(){
  source="$1"; destination="$2"; stage="$destination.installing.$$"
  backup="$destination.backup.$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$(dirname "$destination")"
  rm -rf "$stage"; mkdir -p "$stage"; cp -a "$source/." "$stage/"
  if [[ -e "$destination" ]]; then mv "$destination" "$backup"; log "Previous copy backed up at $backup"; fi
  mv "$stage" "$destination"
}
install_file(){
  source="$1"; destination="$2"; mkdir -p "$(dirname "$destination")"
  if [[ -e "$destination" ]]; then cp -a "$destination" "$destination.backup.$(date +%Y%m%d-%H%M%S)"; fi
  install -m 0644 "$source" "$destination"
}

install_legacy_icon_link(){
  local name="$1"
  local legacy_root xdg_root target
  legacy_root="$(python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$HOME/.icons")"
  xdg_root="$(python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$DATA_HOME/icons")"
  # Some systems already symlink ~/.icons to the XDG icon directory.
  [[ "$legacy_root" != "$xdg_root" ]] || return 0
  target="$HOME/.icons/$name"
  mkdir -p "$HOME/.icons"
  if [[ -L "$target" ]]; then
    rm -f "$target"
  elif [[ -e "$target" ]]; then
    mv "$target" "$target.backup.$(date +%Y%m%d-%H%M%S)"
  fi
  ln -s "$DATA_HOME/icons/$name" "$target"
}

log "Installing IRIQODE GTK and GNOME Shell theme."
install_tree "$GTK_SOURCE" "$DATA_HOME/themes/$THEME_NAME"
install_tree "$GTK_SOURCE" "$HOME/.themes/$THEME_NAME"
install_tree "$ICON_STAGE" "$ICON_DEST"
install_tree "$CURSOR_STAGE" "$CURSOR_DEST"
# Legacy X11/GTK consumers still search ~/.icons; keep those paths pointed
# at the canonical XDG installs instead of maintaining duplicate copies.
install_legacy_icon_link "$ICON_THEME_NAME"
install_legacy_icon_link "$CURSOR_THEME_NAME"

if [[ "$ACTIVATE" -eq 1 ]]; then
  python3 - "$CONFIG_HOME" "$THEME_NAME" "$ICON_THEME_NAME" "$CURSOR_THEME_NAME" "$PREFER_DARK" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])
values = {
    "gtk-theme-name": sys.argv[2],
    "gtk-icon-theme-name": sys.argv[3],
    "gtk-cursor-theme-name": sys.argv[4],
    "gtk-application-prefer-dark-theme": sys.argv[5],
}
for version in ("gtk-3.0", "gtk-4.0"):
    path = root / version / "settings.ini"
    lines = path.read_text(encoding="utf-8").splitlines() if path.exists() else []
    start = None
    end = len(lines)
    for i, line in enumerate(lines):
        if line.strip() == "[Settings]":
            start = i
            for j in range(i + 1, len(lines)):
                if lines[j].lstrip().startswith("[") and lines[j].rstrip().endswith("]"):
                    end = j
                    break
            break
    if start is None:
        if lines and lines[-1].strip(): lines.append("")
        lines.append("[Settings]")
        start = len(lines)-1
        end = len(lines)
    for key, value in values.items():
        found = False
        for i in range(start+1, end):
            current = lines[i].lstrip()
            if current.startswith(key+"=") or current.startswith(key+" ="):
                lines[i] = key+"="+value
                found = True
                break
        if not found:
            lines.insert(end, key+"="+value)
            end += 1
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines).rstrip()+"\n", encoding="utf-8")
PY

  if [[ "$ADW_COMPAT" -eq 1 ]]; then
    log "Installing IRIQODE GTK 4/libadwaita user overrides."
    mkdir -p "$CONFIG_HOME/gtk-4.0"
    install_file "$GTK_SOURCE/gtk-4.0/iriqode-compat.css" "$CONFIG_HOME/gtk-4.0/iriqode-compat.css"
    python3 - "$CONFIG_HOME/gtk-4.0/gtk.css" <<'PY'
from pathlib import Path
import shutil
import sys
path = Path(sys.argv[1])
marker = '@import url("iriqode-compat.css");'
old = path.read_text(encoding="utf-8") if path.exists() else ""
lines = [line for line in old.splitlines() if line.strip() != marker]
updated = marker + "\n" + "\n".join(lines).lstrip() + "\n"
if old != updated:
    if path.exists(): shutil.copy2(path, path.with_name(path.name + ".backup"))
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(updated, encoding="utf-8")
PY
    if command -v flatpak >/dev/null 2>&1; then
      flatpak override --user --filesystem=xdg-config/gtk-4.0 --filesystem=xdg-data/themes --filesystem=xdg-data/icons >/dev/null 2>&1 ||
        warn "Could not add Flatpak access to GTK 4 and theme directories."
    fi
  fi

  set_gsetting(){
    schema="$1"; key="$2"; value="$3"
    if command -v gsettings >/dev/null 2>&1 &&
       gsettings list-schemas 2>/dev/null | grep -Fxq "$schema" &&
       gsettings list-keys "$schema" 2>/dev/null | grep -Fxq "$key"; then
      gsettings set "$schema" "$key" "$value" >/dev/null 2>&1 || warn "Could not set $schema.$key"
    fi
  }

  if [[ "$IS_GNOME" -eq 1 ]]; then
    set_gsetting org.gnome.desktop.interface gtk-theme "$THEME_NAME"
    set_gsetting org.gnome.desktop.interface icon-theme "$ICON_THEME_NAME"
    set_gsetting org.gnome.desktop.interface cursor-theme "$CURSOR_THEME_NAME"
    if [[ "$VARIANT" == dark ]]; then set_gsetting org.gnome.desktop.interface color-scheme "'prefer-dark'"
    else set_gsetting org.gnome.desktop.interface color-scheme "'prefer-light'"; fi

    if command -v gnome-extensions >/dev/null 2>&1 &&
       { [[ -d "/usr/share/gnome-shell/extensions/$USER_THEME_EXTENSION" ]] ||
         [[ -d "$DATA_HOME/gnome-shell/extensions/$USER_THEME_EXTENSION" ]]; }; then
      gnome-extensions enable "$USER_THEME_EXTENSION" >/dev/null 2>&1 || warn "Could not enable GNOME User Themes."
      if gsettings list-schemas 2>/dev/null | grep -Fxq org.gnome.shell.extensions.user-theme; then
        gsettings set org.gnome.shell.extensions.user-theme name "$THEME_NAME" >/dev/null 2>&1 ||
          warn "Could not select the IRIQODE GNOME Shell theme."
      else
        warn "GNOME User Themes schema is unavailable."
      fi
    else
      warn "GNOME User Themes extension missing; Shell CSS is installed but not activated."
    fi
  elif [[ "$DESKTOP_LOWER" == *cinnamon* ]]; then
    set_gsetting org.cinnamon.desktop.interface gtk-theme "$THEME_NAME"
    set_gsetting org.cinnamon.desktop.interface icon-theme "$ICON_THEME_NAME"
    set_gsetting org.cinnamon.desktop.interface cursor-theme "$CURSOR_THEME_NAME"
  elif [[ "$DESKTOP_LOWER" == *mate* ]]; then
    set_gsetting org.mate.interface gtk-theme "$THEME_NAME"
    set_gsetting org.mate.interface icon-theme "$ICON_THEME_NAME"
    set_gsetting org.mate.peripherals-mouse cursor-theme "$CURSOR_THEME_NAME"
  elif [[ "$DESKTOP_LOWER" == *xfce* ]] && command -v xfconf-query >/dev/null 2>&1; then
    xfconf-query -c xsettings -p /Net/ThemeName --create -t string -s "$THEME_NAME" >/dev/null 2>&1 || true
    xfconf-query -c xsettings -p /Net/IconThemeName --create -t string -s "$ICON_THEME_NAME" >/dev/null 2>&1 || true
    xfconf-query -c xsettings -p /Gtk/CursorThemeName --create -t string -s "$CURSOR_THEME_NAME" >/dev/null 2>&1 || true
  fi

  if [[ "$IS_PLASMA" -eq 1 ]]; then
    set_gsetting org.gnome.desktop.interface color-scheme "$([[ "$VARIANT" == dark ]] && printf "'prefer-dark'" || printf "'prefer-light'")"
    KDE_ROOT="$GTK_SOURCE/kde"
    COLOR_SCHEME="$KDE_ROOT/color-schemes/$COLOR_SCHEME_NAME.colors"
    PLASMA_STYLE="$KDE_ROOT/plasma/desktoptheme/$PLASMA_STYLE_NAME"
    GLOBAL_THEME="$KDE_ROOT/plasma/look-and-feel/$LOOK_AND_FEEL_ID"
    [[ -f "$COLOR_SCHEME" ]] || die "KDE color scheme missing."
    [[ -f "$PLASMA_STYLE/metadata.json" || -f "$PLASMA_STYLE/metadata.desktop" ]] || die "KDE Plasma Style metadata missing."
    install_file "$COLOR_SCHEME" "$DATA_HOME/color-schemes/$COLOR_SCHEME_NAME.colors"
    install_tree "$PLASMA_STYLE" "$DATA_HOME/plasma/desktoptheme/$PLASMA_STYLE_NAME"

    KDE_VERSION=""
    if command -v plasmashell >/dev/null 2>&1; then KDE_VERSION="$(plasmashell --version 2>/dev/null | grep -oE '[0-9]+' | head -n1 || true)"; fi
    if [[ "$KDE_VERSION" == "6" ]]; then
      [[ -f "$GLOBAL_THEME/manifest.json" ]] || die "Plasma 6 Global Theme manifest missing."
      install_tree "$GLOBAL_THEME" "$DATA_HOME/plasma/look-and-feel/$LOOK_AND_FEEL_ID"
    fi

    if command -v kwriteconfig6 >/dev/null 2>&1; then
      kwriteconfig6 --file kdeglobals --group General --key ColorScheme "$COLOR_SCHEME_NAME"
      kwriteconfig6 --file kdeglobals --group Icons --key Theme "$ICON_THEME_NAME"
      kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme "$CURSOR_THEME_NAME"
      kwriteconfig6 --file plasmarc --group Theme --key name "$PLASMA_STYLE_NAME"
    elif command -v kwriteconfig5 >/dev/null 2>&1; then
      kwriteconfig5 --file kdeglobals --group General --key ColorScheme "$COLOR_SCHEME_NAME"
      kwriteconfig5 --file kdeglobals --group Icons --key Theme "$ICON_THEME_NAME"
      kwriteconfig5 --file kcminputrc --group Mouse --key cursorTheme "$CURSOR_THEME_NAME"
      kwriteconfig5 --file plasmarc --group Theme --key name "$PLASMA_STYLE_NAME"
    fi
    if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
      plasma-apply-colorscheme "$COLOR_SCHEME_NAME" >/dev/null 2>&1 || warn "Could not activate IRIQODE Plasma colors."
    fi
    if [[ "$KDE_VERSION" == "6" ]] && command -v plasma-apply-lookandfeel >/dev/null 2>&1; then
      # No --resetLayout: this Global Theme contains no layout template.
      plasma-apply-lookandfeel --apply "$LOOK_AND_FEEL_ID" >/dev/null 2>&1 ||
        warn "Could not activate the IRIQODE Global Theme; color scheme and Plasma Style are still applied individually."
      # Ensure the two explicit components remain selected after applying defaults.
      if command -v kwriteconfig6 >/dev/null 2>&1; then
        kwriteconfig6 --file kdeglobals --group General --key ColorScheme "$COLOR_SCHEME_NAME"
        kwriteconfig6 --file kdeglobals --group Icons --key Theme "$ICON_THEME_NAME"
        kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme "$CURSOR_THEME_NAME"
        kwriteconfig6 --file plasmarc --group Theme --key name "$PLASMA_STYLE_NAME"
      fi
      command -v plasma-apply-colorscheme >/dev/null 2>&1 &&
        plasma-apply-colorscheme "$COLOR_SCHEME_NAME" >/dev/null 2>&1 || true
      command -v plasma-apply-desktoptheme >/dev/null 2>&1 &&
        plasma-apply-desktoptheme "$PLASMA_STYLE_NAME" >/dev/null 2>&1 || true
    fi
    log "KDE appearance applied without changing the panel layout."
  fi
fi

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f -t "$ICON_DEST" >/dev/null 2>&1 || warn "IRIQODE icon cache update skipped."
fi

log "Installation complete: $THEME_NAME / $ICON_THEME_NAME / $CURSOR_THEME_NAME"
warn "Restart GTK applications after installation."
if [[ "$IS_GNOME" -eq 1 && "${XDG_SESSION_TYPE-}" == wayland ]]; then
  warn "Log out and back in to reload GNOME Shell on Wayland."
elif [[ "$IS_GNOME" -eq 1 ]]; then
  warn "If the Shell does not refresh, press Alt+F2, type r, then Enter (X11 only)."
fi
if [[ "$IS_PLASMA" -eq 1 ]]; then warn "Log out and back in, or restart Plasma Shell, to reload desktop widgets and cursors."; fi
warn "Application-specific appearance settings can still override system theme preferences."
