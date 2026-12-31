#!/usr/bin/env bash
# Gemeinsame Zielentscheidung. Nur nach Prüfung der freigegebenen Datei laden.

# Nur URL-Escapes und genau einmal dekodieren. Die Kurzform host:pfad
# übergibt Git dagegen wörtlich. NUL lässt sich in Bash nicht darstellen.
decode_url() {
  local rest=$1 decoded="" escape byte
  while [[ $rest =~ %[[:xdigit:]]{2} ]]; do
    escape=${BASH_REMATCH[0]}
    [[ $escape != %00 ]] || return 2
    printf -v byte '%b' "\\x${escape#%}" || return 2
    decoded+="${rest%%"$escape"*}$byte"
    rest=${rest#*"$escape"}
  done
  printf '%s' "$decoded$rest"
}

# Wie bei einem absoluten HTTP-Pfad bleibt .. an der Wurzel stehen.
# Leere Segmente erhalten, damit .. genau ein Segment entfernt.
normalize_http_path() {
  local rest=$1 segment result=""
  while [[ -n $rest ]]; do
    segment=${rest%%/*}
    if [[ $rest == */* ]]; then rest=${rest#*/}; else rest=""; fi
    case "$segment" in
      .) ;;
      ..) result=${result%/*} ;;
      *) result+="/$segment" ;;
    esac
  done
  printf '%s' "${result#/}"
}

targets_template() {
  local LC_ALL=C
  local url=${1,,} scheme=ssh authority host path
  if [[ $url == *://* ]]; then
    scheme=${url%%://*}
    url=${url#*://}
    case "$scheme" in
      # libcurl akzeptiert vor dem Host auch einen dritten Schrägstrich.
      http|https) url=${url#/} ;;
      # Bei SSH dekodiert Git auch den Trenner vor dem Repository-Pfad.
      ssh|git+ssh|ssh+git)
        if [[ $url == *%* ]]; then
          url=$(decode_url "$url") || return 2
          url=${url,,}
        fi ;;
    esac
    authority=${url%%/*}
    path=${url#*/}
    # Bei HTTP darf ein kodierter Schrägstrich in den Zugangsdaten
    # nicht den Anfang des Pfads verschieben.
    if [[ $scheme == http || $scheme == https ]]; then
      path=$(normalize_http_path "$path") || return 2
      if [[ $path == *%* ]]; then
        path=$(decode_url "$path") || return 2
        path=$(normalize_http_path "${path,,}") || return 2
      fi
    fi
  elif [[ $url =~ ^([^/:@]+@)?\[([^]]+)\]:(.*)$ ]]; then
    # In der SSH-Kurzform trennt erst der Doppelpunkt nach ] den Pfad ab.
    path=${BASH_REMATCH[3]}
  elif [[ $url =~ ^([^/:]+):(.*)$ ]]; then
    authority=${BASH_REMATCH[1]}
    path=${BASH_REMATCH[2]}
  else
    return 1
  fi

  path=${path#/}
  path=${path%/}
  [[ $path =~ ^thomastuul/(ki-projektvorlage|codexvorlage)(\.git)?$ ]] || return 1

  # SSH-Ziele können über Host-Aliasse auf GitHub zeigen.
  case "$scheme" in ssh|git+ssh|ssh+git) return 0 ;; esac
  host=${authority##*@}
  host=${host%%:*}
  if [[ $host == *%* ]]; then
    host=$(decode_url "$host") || return 2
    host=${host,,}
  fi
  [[ ${host%.} =~ ^((www|ssh)\.)?github\.com$ ]]
}

worktree_root() {
  local root
  root=$(git rev-parse --show-toplevel) || return 1
  (cd -- "$root" && pwd -P)
}

maintenance_config() {
  local git_dir
  git_dir=$(git rev-parse --absolute-git-dir) || return 1
  printf '%s/ki-vorlage-pflege.conf\n' "$git_dir"
}

check_target() {
  local root config allowed status=0
  [[ -n ${1:-} ]] || return 1
  targets_template "$1" || status=$?
  # Nur der reguläre Rückgabecode 1 bezeichnet ein anderes Ziel.
  case "$status" in
    0) ;;
    1) return 0 ;;
    *) echo "Push-Ziel konnte nicht geprüft werden." >&2; return 1 ;;
  esac
  root=$(worktree_root) || return 1
  config=$(maintenance_config) || return 1
  if [[ -e $config || -L $config ]]; then
    allowed=$(git config --file "$config" --get ki-vorlage.pflegearbeitskopie) || return 1
  else
    # Bereits registrierte Haupt-Arbeitskopien können ihre Freigabe weiterverwenden.
    allowed=$(git config --local --get ki-vorlage.pflegearbeitskopie) || allowed=
  fi
  if [[ $root == "$allowed" ]]; then
    if [[ -z ${GIT_PREFIX:-} ]]; then
      return 0
    fi
    echo "Push-Ziel ist die KI-Projektvorlage. Starte Pflege-Pushes im Stammordner." >&2
    return 1
  fi

  echo "Push-Ziel ist die KI-Projektvorlage. Verwende das eigene Projekt-Repository." >&2
  return 1
}
