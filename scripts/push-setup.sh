#!/usr/bin/env bash
# Vertrauensreferenz der geprüften Vorlagenfassung. Keine Berechnung aus
# dem Installationskandidaten. Bei Änderungen eine neue Version vergeben.
push_version=5
push_hook_sha=7d48f5acafc8a975ab1e994113950e4e7bc6fd9398199e8c7202a1f9b6dce9ef
push_guard_sha=0d1c36fcda50b3f0d591c89cbfbff711a8f7f54c808a49fb079de054c3c5b62d
push_guard_name="ki-push-guard-v$push_version.sh"

push_matches() {
  local sum
  [[ $2 =~ ^[0-9a-f]{64}$ && -f $1 && ! -L $1 && -r $1 ]] || return 1
  sum=$(sha256sum < "$1") || return 1
  [[ $sum == "$2  -" ]]
}

push_sources_ready() {
  if ! push_matches scripts/pre-push "$push_hook_sha" ||
     ! push_matches scripts/push-guard.sh "$push_guard_sha"; then
    echo "Push-Schutz unvollständig. Quellen und sha256sum prüfen." >&2
    return 1
  fi
}

# Beide Aufrufer stehen im Stammordner. --path-format=absolute würde
# fehlende Zwischenordner vor .. verbergen, die Git beim Push durchläuft.
push_hook_path() {
  local hook root
  hook=$(git rev-parse --git-path hooks/pre-push) || return 1
  # Ohne Schrägstrich kann Git den Hook über PATH suchen. Ein vorangestellter
  # Stammordner würde dann eine andere Datei als die ausgeführte bestätigen.
  if [[ $hook != */* ]]; then
    printf 'Push-Hook %s | installiert unbekannt | erwartet %s | Integrität nicht prüfbar\n' \
      "$hook" "$push_version" >&2
    echo "Prüfe core.hooksPath. Verwende ein Unterverzeichnis oder einen absoluten Pfad." >&2
    return 1
  fi
  if [[ $hook != /* ]]; then
    root=$(pwd -P) || return 1
    hook=$root/$hook
  fi
  printf '%s\n' "$hook"
}

push_hook_ready() {
  local hook version=unbekannt integrity=fehlerhaft
  hook=$(push_hook_path) || return 1
  if [[ ! -e $hook && ! -L $hook ]]; then
    version=fehlt
  elif [[ -f $hook && ! -L $hook && -r $hook ]]; then
    # Nur zur Anzeige auch bei alten Fassungen. Die Kennung gibt nichts frei.
    version=$(sed -n '1,3s/^# KI-Projektvorlage pre-push: \([0-9][0-9]*\)$/\1/p;3q' "$hook") || return 1
    if [[ $version == "$push_version" && -x $hook ]] && push_matches "$hook" "$push_hook_sha" &&
       push_matches "${hook%/*}/$push_guard_name" "$push_guard_sha"; then
      integrity=OK
    fi
  fi
  printf 'Push-Hook %s | installiert %s | erwartet %s | Integrität %s\n' \
    "$hook" "${version:-unbekannt}" "$push_version" "$integrity"
  [[ $integrity == OK ]] || return 1
  push_local_ready "$hook.local"
}

push_local_ready() {
  if [[ -L $1 || ( -e $1 && ( ! -f $1 || ! -x $1 ) ) ]]; then
    echo "pre-push.local muss eine ausführbare reguläre Datei sein." >&2
    return 1
  fi
}

register_maintenance() {
  local root config
  root=$(worktree_root) || return 1
  if [[ $root != "$(pwd -P)" ]]; then
    echo "Registriere die Pflege-Arbeitskopie in ihrem Stammordner." >&2
    return 1
  fi
  config=$(maintenance_config) || return 1
  git config --file "$config" ki-vorlage.pflegearbeitskopie "$root"
}

check_push_repository() {
  local root remotes remote urls url failed=0
  if ! root=$(git rev-parse --show-toplevel 2>/dev/null); then
    if [[ -e .git || -L .git ]]; then
      echo "Die Git-Arbeitskopie des Projektordners konnte nicht geprüft werden." >&2
      return 1
    fi
    return 0
  fi
  if [[ ! $root -ef . ]]; then
    echo "Der Projektordner liegt in einem übergeordneten Git-Repository. Nutze eine eigene Arbeitskopie oder einen Ordner außerhalb dieses Repositorys." >&2
    return 1
  fi

  # Auch ohne Remote kann Git direkt an eine URL pushen.
  if [[ $1 == --check-setup ]]; then
    push_hook_ready || failed=1
  fi
  remotes=$(git remote) || return 1
  [[ -n $remotes ]] || return "$failed"
  push_sources_ready || return 1
  # shellcheck source=scripts/push-guard.sh
  source scripts/push-guard.sh || return 1
  while IFS= read -r remote; do
    urls=$(git remote get-url --push --all "$remote") || return 1
    while IFS= read -r url; do
      check_target "$url" || failed=1
    done <<< "$urls"
  done <<< "$remotes"
  return "$failed"
}
