#!/usr/bin/env bash
set -euo pipefail

# Nur aus dem Stammordner einer vertrauenswürdigen Arbeitskopie aufrufen.
root=$(git rev-parse --show-toplevel)
if [[ $(cd -- "$root" && pwd -P) != "$(pwd -P)" ]]; then
  echo "Starte die Installation im Stammordner der Git-Arbeitskopie." >&2
  exit 1
fi

# Nur das Verzeichnis auflösen. Git würde sonst auch einem symbolischen
# Link namens pre-push folgen, dessen Ziel noch gar nicht existiert.
directory=$(git rev-parse --path-format=absolute --git-path hooks)
hook=$directory/pre-push
if [[ -e $hook || -L $hook ]]; then
  echo "Vorhandenen pre-push-Hook erhalten und die Prüfungen zusammenführen." >&2
  exit 1
fi

# Erst die vollständige Kopie im selben Verzeichnis prüfen. Git darf
# während des Kopierens keine teilweise geschriebene Datei ausführen.
mkdir -p -- "$directory"
temp=$(mktemp "$hook.tmp.XXXXXXXX")
trap 'rm -f -- "$temp"' EXIT
cat scripts/pre-push > "$temp"
chmod 755 "$temp"
if ! cmp -s scripts/pre-push "$temp" || ! bash -n "$temp" ||
   ! result=$(bash "$temp" --check-standalone) || [[ $result != 'Push-Prüfung abgeschlossen.' ]]; then
  echo "Push-Schutz unvollständig. Hook wurde nicht installiert." >&2
  exit 1
fi

# Ein Hardlink macht die Datei in einem Schritt sichtbar und ersetzt
# auch einen zwischenzeitlich angelegten Hook nicht.
ln -T -- "$temp" "$hook"
echo "Push-Schutz installiert. Prüfe die Einrichtung mit ./scripts/doctor.sh."
