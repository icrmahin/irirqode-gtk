#!/usr/bin/env bash
set -euo pipefail

variant="${1:-dark}"
case "$variant" in
  dark|light) ;;
  *) printf 'Usage: %s [dark|light]\n' "$0" >&2; exit 2 ;;
esac

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source_dir="$root/dist/IRIQODE-$variant"
target_dir="${XDG_DATA_HOME:-$HOME/.local/share}/themes/IRIQODE-$variant"

if [[ ! -f "$source_dir/gtk-3.0/gtk.css" || ! -f "$source_dir/gtk-4.0/gtk.css" ]]; then
  printf 'Theme output missing. Run npm run build first.\n' >&2
  exit 1
fi

mkdir -p "$target_dir"
cp -R "$source_dir/." "$target_dir/"
printf 'Installed IRIQODE-%s to %s\n' "$variant" "$target_dir"
printf 'Select IRIQODE-%s in your desktop appearance settings.\n' "$variant"
