#!/usr/bin/env bash
set -euo pipefail
umask 077

usage() {
    cat <<'HELP'
Aufruf:
  aufnahme.sh live DATEI.mkv [MIKROFON [ANWENDUNGSTON]]
  aufnahme.sh bild DATEI.mkv [ANWENDUNGSTON]
  aufnahme.sh stimme DATEI.wav [MIKROFON]

live zeichnet Bildschirm und Mikrofon auf, bild den Bildschirm für eine
spätere Vertonung und stimme eine separate Mikrofonaufnahme. Ohne Geräteangabe
verwendet das Profil das Standardmikrofon. Anwendungston ist eine benannte
PulseAudio-Quelle und wird nur bei Angabe als eigene Spur aufgenommen.
Mit q endet die Aufnahme. Der Ausgabeordner muss bereits existieren.
HELP
}

if [[ $# -eq 1 && ( $1 == --help || $1 == -h ) ]]; then
    usage
    exit 0
fi
if (( $# < 2 )); then
    usage >&2
    exit 2
fi

mode=$1
output=$2
microphone=''
application=''
case "$mode" in
    live)
        microphone=${3:-default}
        application=${4:-}
        max_args=4
        suffix=.mkv
        ;;
    bild)
        application=${3:-}
        max_args=3
        suffix=.mkv
        ;;
    stimme)
        microphone=${3:-default}
        max_args=3
        suffix=.wav
        ;;
    *)
        usage >&2
        exit 2
        ;;
esac
if (( $# > max_args )) || [[ $output != *"$suffix" ]]; then
    usage >&2
    exit 2
fi

if [[ $output != /* ]]; then
    output="./$output"
fi
if [[ -e $output || -L $output ]]; then
    printf 'Die Ausgabedatei ist bereits belegt: %s\n' "$output" >&2
    exit 1
fi
if [[ ! -d $(dirname -- "$output") ]]; then
    printf 'Der Ausgabeordner fehlt: %s\n' "$(dirname -- "$output")" >&2
    exit 1
fi

inputs=()
streams=()
input_index=0
audio_index=0
if [[ $mode != stimme ]]; then
    if [[ -z ${DISPLAY:-} ]]; then
        printf 'Für die Bildschirmaufnahme muss DISPLAY auf die zu erfassende X11-Sitzung zeigen.\n' >&2
        exit 1
    fi
    inputs+=(-thread_queue_size 16 -f x11grab -framerate 30 -video_size 1920x1080 -i "$DISPLAY")
    streams+=(-map 0:v:0 -c:v libx264 -preset veryfast -crf 18 -pix_fmt yuv420p)
    input_index=1
fi
if [[ -n $microphone ]]; then
    if [[ $microphone == default ]]; then
        microphone=$(pactl get-default-source) || {
            printf 'Das Standardmikrofon der Aufnahmesitzung konnte nicht ermittelt werden.\n' >&2
            exit 1
        }
    fi
    if [[ -z $microphone || $microphone == *.monitor ]]; then
        printf 'Wähle für den Kommentar eine Mikrofonquelle. Monitorquellen erfassen Anwendungston.\n' >&2
        exit 1
    fi
    inputs+=(-thread_queue_size 64 -f pulse -i "$microphone")
    streams+=(-map "$input_index:a:0" -metadata:s:a:0 title=Mikrofon)
    input_index=$((input_index + 1))
    audio_index=1
fi
if [[ -n $application ]]; then
    inputs+=(-thread_queue_size 64 -f pulse -i "$application")
    streams+=(-map "$input_index:a:0" "-metadata:s:a:$audio_index" title=Anwendungston)
fi

if [[ -n $microphone || -n $application ]]; then
    streams+=(-c:a pcm_s16le -ar 48000)
fi
exec ffmpeg -hide_banner -n "${inputs[@]}" "${streams[@]}" "$output"
