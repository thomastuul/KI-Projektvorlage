#!/usr/bin/env bash
set -euo pipefail
umask 077

usage() {
    printf 'Aufruf: %s PROJEKTNAME [ZIELORDNER]\n' "${0##*/}"
    printf 'Standardordner: ~/Projekte/Treffpunkt Linux/YT-Beiträge/\n'
}

if [[ $# -eq 1 && ( $1 == --help || $1 == -h ) ]]; then
    usage
    exit 0
fi
if (( $# < 1 || $# > 2 )); then
    usage >&2
    exit 2
fi

project=$1
base=${2-"$HOME/Projekte/Treffpunkt Linux/YT-Beiträge"}
if [[ $project != *[![:space:]]* || $project == . || $project == .. ||
      $project == */* || $project == *[[:cntrl:]]* ]]; then
    printf 'Gib einen einzelnen Projektnamen ohne Schrägstriche oder Steuerzeichen an.\n' >&2
    exit 2
fi
if [[ ! -d $base ]]; then
    printf 'Der Zielordner fehlt oder ist kein Verzeichnis: %s\n' "$base" >&2
    exit 1
fi

target="$base/$project"
if [[ -e $target || -L $target ]]; then
    printf 'Der Projektpfad ist bereits belegt: %s\n' "$target" >&2
    exit 1
fi

source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
directories=(planung drehbuch material aufnahmen schnitt export)
stage=$(mktemp -d -- "$base/.lehrvideo.XXXXXXXX")
cleanup() {
    if [[ -d $stage ]]; then
        rm -f -- "$stage/planung/PLANUNG.md" "$stage/drehbuch/DREHBUCH.md"
        rmdir -- "${directories[@]/#/$stage/}" "$stage"
    fi
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

mkdir -- "${directories[@]/#/$stage/}"
cp -- "$source_dir/vorlagen/PLANUNG.md" "$stage/planung/PLANUNG.md"
cp -- "$source_dir/vorlagen/DREHBUCH.md" "$stage/drehbuch/DREHBUCH.md"

# Keep the target intact if another invocation created it in the meantime.
mv --no-clobber --no-target-directory -- "$stage" "$target"
if [[ -d $stage ]]; then
    printf 'Der Projektpfad ist bereits belegt: %s\n' "$target" >&2
    exit 1
fi
printf 'Lehrvideo-Projekt angelegt: %s\n' "$target"
