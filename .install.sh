#!/usr/bin/env bash
# IRIQODE GTK installer
# Usage: bash .install.sh [dark|light] [--no-activate]
set -Eeuo pipefail

readonly GTK_REPO_URL="https://github.com/icrmahin/irirqode-gtk.git"
readonly IRIQODE_SOURCE_URL="https://github.com/icrmahin/IRIQODE.git"
readonly ICON_THEME_NAME="IRIQODE"

VARIANT="dark"
ACTIVATE=1
for arg in "$@"; do
  case "$arg" in
    dark|light) VARIANT="$arg" ;;
    --no-activate) ACTIVATE=0 ;;
    -h|--help)
      cat <<'HELP'
IRIQODE GTK installer

Usage:
  bash .install.sh [dark|light] [--no-activate]

Default: dark

Detects the Linux distribution, installs dependencies, builds GTK 3/4 styles,
prepares IRIQODE's original VS Code folder artwork and app icon, installs the
IRIQODE icon theme, and configures the current user's desktop settings.

It does not edit system theme directories or patch libadwaita applications.
HELP
      exit 0
      ;;
    *) printf 'Unknown argument: %s\n' "$arg" >&2; exit 2 ;;
  esac
done

log()  { printf '\033[1;36m[IRIQODE]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[IRIQODE]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[IRIQODE ERROR]\033[0m %s\n' "$*" >&2; exit 1; }

TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/iriqode-install.XXXXXX")"
trap 'rm -rf "$TMP_ROOT"' EXIT

[[ -r /etc/os-release ]] || die "Cannot identify this Linux distribution: /etc/os-release is missing."
# shellcheck disable=SC1091
. /etc/os-release
DISTRO_ID="${ID:-unknown}"
DISTRO_LIKE="${ID_LIKE:-}"
DISTRO_LABEL="${PRETTY_NAME:-$DISTRO_ID}"
DESKTOP="${XDG_CURRENT_DESKTOP:-${DESKTOP_SESSION:-unknown}}"
DESKTOP_LOWER="$(printf '%s' "$DESKTOP" | tr '[:upper:]' '[:lower:]')"

if [[ "$EUID" -eq 0 ]]; then
  SUDO=()
elif command -v sudo >/dev/null 2>&1; then
  SUDO=(sudo)
elif command -v doas >/dev/null 2>&1; then
  SUDO=(doas)
else
  SUDO=()
fi

run_root() {
  if [[ "$EUID" -eq 0 ]]; then "$@"; else "${SUDO[@]}" "$@"; fi
}

install_dependencies() {
  log "Detected: $DISTRO_LABEL"
  log "Installing Git, Node.js, Python 3, GTK 3/4, GSettings schemas and SVG/icon support."

  case "$DISTRO_ID $DISTRO_LIKE" in
    *debian*|*ubuntu*)
      run_root apt-get update
      local packages=(git curl ca-certificates tar python3 nodejs libgtk-3-0 libgtk-4-1 libglib2.0-bin gsettings-desktop-schemas hicolor-icon-theme librsvg2-common)
      if [[ "$DESKTOP_LOWER" == *xfce* ]]; then packages+=(xfconf); fi
      run_root apt-get install -y --no-install-recommends "${packages[@]}"
      ;;
    *fedora*|*rhel*|*centos*|*rocky*|*alma*)
      local packages=(git curl ca-certificates tar python3 nodejs gtk3 gtk4 glib2 gsettings-desktop-schemas hicolor-icon-theme adwaita-icon-theme librsvg2)
      if [[ "$DESKTOP_LOWER" == *xfce* ]]; then packages+=(xfconf); fi
      if command -v dnf >/dev/null 2>&1; then
        run_root dnf install -y "${packages[@]}"
      elif command -v yum >/dev/null 2>&1; then
        run_root yum install -y "${packages[@]}"
      else
        die "No dnf/yum package manager was found."
      fi
      ;;
    *arch*|*manjaro*|*endeavouros*)
      command -v pacman >/dev/null 2>&1 || die "pacman was not found."
      local packages=(git curl ca-certificates tar python nodejs gtk3 gtk4 glib2 gsettings-desktop-schemas hicolor-icon-theme adwaita-icon-theme librsvg)
      if [[ "$DESKTOP_LOWER" == *xfce* ]]; then packages+=(xfconf); fi
      run_root pacman -S --needed --noconfirm "${packages[@]}"
      ;;
    *opensuse*|*suse*)
      command -v zypper >/dev/null 2>&1 || die "zypper was not found."
      run_root zypper --non-interactive refresh
      local packages=(git curl ca-certificates tar python3 nodejs gtk3 gtk4 glib2 gsettings-desktop-schemas hicolor-icon-theme adwaita-icon-theme librsvg-2-2)
      if [[ "$DESKTOP_LOWER" == *xfce* ]]; then packages+=(xfconf); fi
      run_root zypper --non-interactive install --no-recommends "${packages[@]}"
      ;;
    *alpine*)
      command -v apk >/dev/null 2>&1 || die "apk was not found."
      local packages=(git curl ca-certificates tar python3 nodejs gtk+3.0 gtk4.0 glib gsettings-desktop-schemas hicolor-icon-theme adwaita-icon-theme librsvg)
      run_root apk add --no-cache "${packages[@]}"
      ;;
    *)
      die "Unsupported distribution: $DISTRO_LABEL. Supported families: Debian/Ubuntu, Fedora/RHEL, Arch, openSUSE and Alpine."
      ;;
  esac

  command -v git >/dev/null 2>&1 || die "Git is required but was not installed."
  command -v node >/dev/null 2>&1 || die "Node.js is required but was not installed."
  command -v python3 >/dev/null 2>&1 || die "Python 3 is required but was not installed."
  local node_major
  node_major="$(node -p 'Number(process.versions.node.split(".")[0])')"
  (( node_major >= 16 )) || die "Node.js 16 or newer is required; detected $(node --version)."
}

if [[ "$EUID" -eq 0 ]] || command -v sudo >/dev/null 2>&1 || command -v doas >/dev/null 2>&1; then
  install_dependencies
else
  command -v git >/dev/null 2>&1 || die "Git is missing and this account cannot install packages without sudo/doas."
  command -v node >/dev/null 2>&1 || die "Node.js is missing and this account cannot install packages without sudo/doas."
  command -v python3 >/dev/null 2>&1 || die "Python 3 is missing and this account cannot install packages without sudo/doas."
  log "No sudo/doas detected; using the existing Git, Node.js and Python installation."
  node_major="$(node -p 'Number(process.versions.node.split(".")[0])')"
  (( node_major >= 16 )) || die "Node.js 16 or newer is required; detected $(node --version)."
fi

# Locate the GTK repository when run from a checkout. When piped from curl,
# clone it into a temporary directory so this same script remains standalone.
ROOT=""
SCRIPT_PATH="${BASH_SOURCE[0]:-}"
if [[ -n "$SCRIPT_PATH" && -f "$SCRIPT_PATH" ]]; then
  candidate="$(cd -- "$(dirname -- "$SCRIPT_PATH")" && pwd)"
  if [[ -f "$candidate/tokens/dark.json" && -f "$candidate/templates/gtk3.css.tpl" ]]; then ROOT="$candidate"; fi
fi
if [[ -z "$ROOT" && -f "$PWD/tokens/dark.json" && -f "$PWD/templates/gtk3.css.tpl" ]]; then ROOT="$PWD"; fi
if [[ -z "$ROOT" ]]; then
  ROOT="$TMP_ROOT/irirqode-gtk"
  log "Fetching IRIQODE GTK source."
  git clone --depth 1 "$GTK_REPO_URL" "$ROOT" >/dev/null
fi

log "Building and validating GTK 3/4 dark/light variants."
(
  cd "$ROOT"
  node scripts/build.mjs
  node scripts/validate.mjs
)

# The VS Code repository pins Nacre as a Git submodule. Recursive checkout
# obtains the precise Nacre revision selected by IRIQODE's repository.
SOURCE_ROOT="$TMP_ROOT/iriqode-vscode"
log "Fetching IRIQODE VS Code source and its pinned Nacre icon submodule."
git clone --depth 1 "$IRIQODE_SOURCE_URL" "$SOURCE_ROOT" >/dev/null
git -C "$SOURCE_ROOT" submodule sync --recursive >/dev/null
git -C "$SOURCE_ROOT" submodule update --init --depth 1 --recursive

[[ -f "$SOURCE_ROOT/scripts/prepare-icons.js" ]] || die "The IRIQODE icon preparation script was not found."
[[ -f "$SOURCE_ROOT/vendor/nacre-icons/icons/folders/filled/folder_dark.variant.carbon.svg" ]] || die "The pinned Nacre icon assets were not checked out."

log "Generating IRIQODE's VS Code icon artwork and semantic folder colors."
(
  cd "$SOURCE_ROOT"
  node scripts/prepare-icons.js
)

DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
THEME_NAME="IRIQODE-$VARIANT"
GTK_SOURCE="$ROOT/dist/$THEME_NAME"
THEME_DEST="$DATA_HOME/themes/$THEME_NAME"
ICON_DEST="$DATA_HOME/icons/$ICON_THEME_NAME"
ICON_STAGE="$TMP_ROOT/$ICON_THEME_NAME"

[[ -f "$GTK_SOURCE/gtk-3.0/gtk.css" ]] || die "GTK 3 build output is missing."
[[ -f "$GTK_SOURCE/gtk-4.0/gtk.css" ]] || die "GTK 4 build output is missing."
[[ -f "$SOURCE_ROOT/assets/iriqode-icon.png" ]] || die "The IRIQODE application icon was not generated."

install_tree() {
  local source="$1" destination="$2"
  local stage="${destination}.installing.$$"
  local backup="${destination}.backup.$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$(dirname "$destination")"
  rm -rf "$stage"
  mkdir -p "$stage"
  cp -a "$source/." "$stage/"
  if [[ -e "$destination" ]]; then
    mv "$destination" "$backup"
    log "Previous installation backed up to $backup"
  fi
  mv "$stage" "$destination"
}

log "Installing GTK theme into the current user's data directory."
install_tree "$GTK_SOURCE" "$THEME_DEST"

log "Assembling the IRIQODE desktop icon theme from the VS Code assets."
mkdir -p "$ICON_STAGE/scalable/places/source" "$ICON_STAGE/scalable/mimetypes" "$ICON_STAGE/256x256/apps"

FOLDER_SOURCE="$SOURCE_ROOT/icons/build/main/folders/filled"
FILE_SOURCE="$SOURCE_ROOT/icons/files"
PLACE_DIR="$ICON_STAGE/scalable/places"

[[ -f "$FOLDER_SOURCE/folder_dark.variant.carbon.svg" ]] || die "Generated default folder SVG is missing."
[[ -f "$FOLDER_SOURCE/folder_open.accent.white.svg" ]] || die "Generated open-folder SVG is missing."

# Keep the full filled and outlined IRIQODE folder collection available.
cp -a "$SOURCE_ROOT/icons/build/main/folders/." "$ICON_STAGE/scalable/places/source/"
cp "$FOLDER_SOURCE/folder_dark.variant.carbon.svg" "$PLACE_DIR/folder.svg"
cp "$FOLDER_SOURCE/folder_open.accent.white.svg" "$PLACE_DIR/folder-open.svg"
cp "$PLACE_DIR/folder.svg" "$PLACE_DIR/inode-directory.svg"
cp "$PLACE_DIR/folder-open.svg" "$PLACE_DIR/inode-directory-open.svg"
cp "$PLACE_DIR/folder.svg" "$PLACE_DIR/user-home.svg"

copy_folder_pair() {
  local icon_name="$1" source_name="$2"
  local closed="$FOLDER_SOURCE/folder_${source_name}.variant.carbon.svg"
  local opened="$FOLDER_SOURCE/folder_${source_name}_open.accent.white.svg"
  [[ -f "$closed" ]] || die "Missing IRIQODE folder asset: $closed"
  cp "$closed" "$PLACE_DIR/${icon_name}.svg"
  if [[ -f "$opened" ]]; then
    cp "$opened" "$PLACE_DIR/${icon_name}-open.svg"
  else
    cp "$FOLDER_SOURCE/folder_open.accent.white.svg" "$PLACE_DIR/${icon_name}-open.svg"
  fi
}

copy_folder_pair folder-applications app
copy_folder_pair folder-download assets
copy_folder_pair folder-music assets
copy_folder_pair folder-videos images
copy_folder_pair folder-remote server
copy_folder_pair folder-assets assets
copy_folder_pair folder-components components
copy_folder_pair folder-config config
copy_folder_pair folder-database database
copy_folder_pair folder-development src
copy_folder_pair folder-documents docs
copy_folder_pair folder-fonts fonts
copy_folder_pair folder-git git
copy_folder_pair folder-images images
copy_folder_pair folder-network api
copy_folder_pair folder-packages packages
copy_folder_pair folder-publicshare public
copy_folder_pair folder-scripts scripts
copy_folder_pair folder-server server
copy_folder_pair folder-tests test

copy_mime_icon() {
  local source_name="$1" mime_name="$2"
  [[ -f "$FILE_SOURCE/$source_name.svg" ]] || die "Missing IRIQODE file icon: $FILE_SOURCE/$source_name.svg"
  cp "$FILE_SOURCE/$source_name.svg" "$ICON_STAGE/scalable/mimetypes/$mime_name.svg"
}
copy_mime_icon js application-javascript
copy_mime_icon js text-x-javascript
copy_mime_icon typescript application-x-typescript
copy_mime_icon python text-x-python
copy_mime_icon json application-json
copy_mime_icon html text-html
copy_mime_icon css text-css
copy_mime_icon markdown text-markdown
copy_mime_icon svg image-svg+xml
copy_mime_icon image image-x-generic
copy_mime_icon pdf application-pdf
copy_mime_icon zip application-zip
copy_mime_icon yaml application-yaml
copy_mime_icon xml application-xml

cp "$SOURCE_ROOT/assets/iriqode-icon.png" "$ICON_STAGE/256x256/apps/irirqode.png"
if [[ -f "$SOURCE_ROOT/vendor/nacre-icons/LICENSE.txt" ]]; then
  cp "$SOURCE_ROOT/vendor/nacre-icons/LICENSE.txt" "$ICON_STAGE/THIRD-PARTY-LICENSE-NACRE.txt"
fi

cat > "$ICON_STAGE/README.txt" <<'ICON_README'
IRIQODE icon theme
==================

Folder, file-type and application artwork is sourced from the IRIQODE Visual
Studio Code repository and its pinned Nacre icon submodule.

Nacre icon artwork is distributed under the MIT License. The original
copyright and license are preserved in THIRD-PARTY-LICENSE-NACRE.txt.

The GTK installer installs this theme for the current user only.
ICON_README

cat > "$ICON_STAGE/index.theme" <<'INDEX_THEME'
[Icon Theme]
Name=IRIQODE
Comment=IRIQODE folder and file artwork
Inherits=Adwaita,hicolor
Directories=256x256/apps,scalable/places,scalable/mimetypes

[256x256/apps]
Size=256
Type=Fixed
Context=Applications

[scalable/places]
Size=48
MinSize=16
MaxSize=256
Type=Scalable
Context=Places

[scalable/mimetypes]
Size=48
MinSize=16
MaxSize=256
Type=Scalable
Context=MimeTypes
INDEX_THEME

log "Installing IRIQODE icon theme."
install_tree "$ICON_STAGE" "$ICON_DEST"

# GTK reads these files when no desktop settings service supplies values.
# Existing keys and unrelated settings are retained.
update_gtk_settings() {
  local file="$1" theme="$2" icon="$3" prefer_dark="$4"
  python3 - "$file" "$theme" "$icon" "$prefer_dark" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
values = {
    "gtk-theme-name": sys.argv[2],
    "gtk-icon-theme-name": sys.argv[3],
    "gtk-application-prefer-dark-theme": sys.argv[4],
}
text = path.read_text(encoding="utf-8") if path.exists() else ""
lines = text.splitlines()
section_start = None
section_end = len(lines)

for i, line in enumerate(lines):
    if line.strip() == "[Settings]":
        section_start = i
        for j in range(i + 1, len(lines)):
            if lines[j].lstrip().startswith("[") and lines[j].rstrip().endswith("]"):
                section_end = j
                break
        break

if section_start is None:
    if lines and lines[-1].strip():
        lines.append("")
    lines.append("[Settings]")
    section_start = len(lines) - 1
    section_end = len(lines)

for key, value in values.items():
    found = False
    for i in range(section_start + 1, section_end):
        stripped = lines[i].lstrip()
        if stripped.startswith(key + "=") or stripped.startswith(key + " ="):
            indent = lines[i][:len(lines[i]) - len(stripped)]
            lines[i] = indent + key + "=" + value
            found = True
            break
    if not found:
        lines.insert(section_end, key + "=" + value)
        section_end += 1

path.parent.mkdir(parents=True, exist_ok=True)
path.write_text("\n".join(lines).rstrip() + "\n", encoding="utf-8")
PY
}

PREFER_DARK="true"
[[ "$VARIANT" == "light" ]] && PREFER_DARK="false"
update_gtk_settings "$CONFIG_HOME/gtk-3.0/settings.ini" "$THEME_NAME" "$ICON_THEME_NAME" "$PREFER_DARK"
update_gtk_settings "$CONFIG_HOME/gtk-4.0/settings.ini" "$THEME_NAME" "$ICON_THEME_NAME" "$PREFER_DARK"

if [[ "$ACTIVATE" -eq 1 ]]; then
  set_gsetting() {
    local schema="$1" key="$2" value="$3"
    if command -v gsettings >/dev/null 2>&1 &&
       gsettings list-schemas 2>/dev/null | grep -Fxq "$schema" &&
       gsettings list-keys "$schema" 2>/dev/null | grep -Fxq "$key"; then
      gsettings set "$schema" "$key" "$value" >/dev/null 2>&1 || warn "Could not update gsettings key $schema.$key"
    fi
  }

  if [[ "$DESKTOP_LOWER" == *gnome* || "$DESKTOP_LOWER" == *ubuntu* || "$DESKTOP_LOWER" == *pop* ]]; then
    set_gsetting org.gnome.desktop.interface gtk-theme "$THEME_NAME"
    set_gsetting org.gnome.desktop.interface icon-theme "$ICON_THEME_NAME"
    if [[ "$VARIANT" == "dark" ]]; then
      set_gsetting org.gnome.desktop.interface color-scheme "'prefer-dark'"
    else
      set_gsetting org.gnome.desktop.interface color-scheme "'prefer-light'"
    fi
  elif [[ "$DESKTOP_LOWER" == *cinnamon* ]]; then
    set_gsetting org.cinnamon.desktop.interface gtk-theme "$THEME_NAME"
    set_gsetting org.cinnamon.desktop.interface icon-theme "$ICON_THEME_NAME"
  elif [[ "$DESKTOP_LOWER" == *mate* ]]; then
    set_gsetting org.mate.interface gtk-theme "$THEME_NAME"
    set_gsetting org.mate.interface icon-theme "$ICON_THEME_NAME"
  elif [[ "$DESKTOP_LOWER" == *xfce* ]]; then
    if command -v xfconf-query >/dev/null 2>&1; then
      xfconf-query -c xsettings -p /Net/ThemeName --create -t string -s "$THEME_NAME" >/dev/null 2>&1 || true
      xfconf-query -c xsettings -p /Net/IconThemeName --create -t string -s "$ICON_THEME_NAME" >/dev/null 2>&1 || true
    else
      warn "xfconf-query is unavailable; GTK settings.ini was updated, but XFCE may need manual theme selection."
    fi
  elif [[ "$DESKTOP_LOWER" == *kde* || "$DESKTOP_LOWER" == *plasma* ]]; then
    if command -v kwriteconfig6 >/dev/null 2>&1; then
      kwriteconfig6 --file kdeglobals --group Icons --key Theme "$ICON_THEME_NAME" >/dev/null 2>&1 || true
    elif command -v kwriteconfig5 >/dev/null 2>&1; then
      kwriteconfig5 --file kdeglobals --group Icons --key Theme "$ICON_THEME_NAME" >/dev/null 2>&1 || true
    else
      warn "KDE config utility was not found; select the icon theme in System Settings."
    fi
  else
    log "No supported desktop settings backend detected; GTK settings.ini files were configured."
  fi
fi

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f -t "$ICON_DEST" >/dev/null 2>&1 || warn "Icon cache update skipped; the icon theme should still load."
fi

log "Installation complete."
printf '\n'
printf '  GTK theme:  %s\n' "$THEME_NAME"
printf '  Icon theme: %s\n' "$ICON_THEME_NAME"
printf '  Location:   %s\n\n' "$DATA_HOME"
warn "Restart GTK applications or log out and back in to reload themes."
warn "libadwaita applications and desktop shells are separate styling layers; this installer does not patch them."
