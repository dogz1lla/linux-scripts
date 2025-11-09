# Volume controls script.
# Dependencies:
#   - alsa-utils
#   - pulseaudio
#   - pulseaudio-alsa
# It is supposed to automatically pick up the active device ("sink") but the commands were generated
# with an LLM so you never know.
# Usage:
# ./volume.sh mute
# ./volume.sh up 5
# ./volume.sh down 5

#!/bin/sh
ACTION=$1
DELTA=$2

if [[ -n $ACTION ]] then
    case $ACTION in
        "mute")
            pactl set-sink-mute @DEFAULT_SINK@ toggle
            ;;
        "up"|"down")
            case $ACTION in
                "up")
                    sh -c "pactl set-sink-mute @DEFAULT_SINK@ false ; pactl set-sink-volume @DEFAULT_SINK@ +$DELTA%"
                    ;;
                "down")
                    sh -c "pactl set-sink-mute @DEFAULT_SINK@ false ; pactl set-sink-volume @DEFAULT_SINK@ -$DELTA%"
                    ;;
            esac
            ;;
    esac
    # send a signal to dwmblocks
    kill -36 $(pidof dwmblocks)
fi

STATE=$(pactl get-sink-mute @DEFAULT_SINK@ | awk '{print $2}')
if [[ $STATE == "no" ]] then
    ICON=""
else
    ICON=""
fi

# output the current percent
VOLUME=$(pactl get-sink-volume @DEFAULT_SINK@ | awk -F'/' '{gsub(/ /,"",$2); print int($2)}' | head -n1)
printf "$ICON\xC2\xA0$VOLUME%%"
