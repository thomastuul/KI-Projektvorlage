#!/usr/bin/env bash
set -euo pipefail

# Nur aus dem Stammordner einer vertrauenswürdigen Arbeitskopie aufrufen.
root=$(git rev-parse --show-toplevel)
if [[ ! $root -ef . ]]; then
  echo "Starte die Installation im Stammordner der Git-Arbeitskopie." >&2
  exit 1
fi

# shellcheck source=scripts/push-setup.sh
source scripts/push-setup.sh
(( $# <= 1 )) || exit 2
case "${1:-}" in
  --register-maintenance)
    push_sources_ready
    # shellcheck source=scripts/push-guard.sh
    source scripts/push-guard.sh
    register_maintenance
    exit 0 ;;
  ""|--with-local) ;;
  *) echo "Aufruf ohne Option, mit --with-local oder --register-maintenance." >&2; exit 2 ;;
esac

# Nur das Verzeichnis auflösen. Auch defekte Symlinks bleiben erhalten.
directory=$(git rev-parse --path-format=absolute --git-path hooks)
hook=$directory/pre-push
guard=$directory/$push_guard_name
if [[ -e $hook || -L $hook ]]; then
  echo "Vorhandenen pre-push-Hook erhalten. Siehe Migration in docs/INITIALISIERUNG.md." >&2
  exit 1
fi
push_local_ready "$hook.local"
if [[ -e $hook.local && ${1:-} != --with-local ]]; then
  echo "Vorhandenen pre-push.local prüfen und mit --with-local bestätigen." >&2
  exit 1
fi
push_sources_ready
mkdir -p -- "$directory"
stage=$(mktemp -d "$directory/.ki-push.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT
cat scripts/push-guard.sh > "$stage/guard"
cat scripts/pre-push > "$stage/hook"
chmod 644 "$stage/guard"
chmod 755 "$stage/hook"
push_matches "$stage/guard" "$push_guard_sha"
push_matches "$stage/hook" "$push_hook_sha"

# Ein abgebrochener Versuch darf eine vollständige, inaktive Logik hinterlassen.
# Keine vorhandene Datei ersetzen. Erst der letzte Hardlink aktiviert den Hook.
if [[ -e $guard || -L $guard ]]; then
  if ! push_matches "$guard" "$push_guard_sha"; then
    echo "Vorhandene Schutzlogik weicht ab. Installation angehalten." >&2
    exit 1
  fi
else
  ln -T -- "$stage/guard" "$guard"
fi
ln -T -- "$stage/hook" "$hook"
echo "Push-Schutz $push_version installiert. Prüfe die Einrichtung mit ./scripts/doctor.sh."
