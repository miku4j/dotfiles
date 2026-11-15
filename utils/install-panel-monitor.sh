#!/usr/bin/env bash
# Run as the desktop user; installs directly from tracked source.
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
  echo 'Run this installer as the desktop user, without sudo.' >&2
  exit 1
fi

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
widget_id=com.exia.compactsystemmonitor
for dependency in python3 kpackagetool6; do
  command -v "$dependency" >/dev/null || { echo "Missing dependency: $dependency" >&2; exit 1; }
done

operation=--install
if kpackagetool6 --type Plasma/Applet --show "$widget_id" >/dev/null 2>&1; then
  operation=--upgrade
fi
kpackagetool6 --type Plasma/Applet "$operation" "$repo_dir/plasma/compact-system-monitor"
echo 'Installed Compact System Monitor. Add it through panel Edit Mode > Add Widgets.'
echo 'After an upgrade, log out and back in to refresh Plasma’s cached QML.'
