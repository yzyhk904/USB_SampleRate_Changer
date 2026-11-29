#!/system/bin/sh

function usage()
{
    echo "Usage: ${0##*/} [ on | off | status ]" 1>&2
}

function reloadAudioserver()
{
    # wait for system boot completion and audiosever boot up
    local i
    for i in `seq 1 3` ; do
        if [ "`getprop sys.boot_completed`" = "1"  -a  -n "`getprop init.svc.audioserver`" ]; then
            break
        fi
        sleep 0.9
    done

    if [ -n "`getprop init.svc.audioserver`" ]; then

        setprop ctl.restart audioserver
        sleep 0.2
        if [ "`getprop init.svc.audioserver`" != "running" ]; then
            # workaround for Android 12 old devices hanging up the audioserver after "setprop ctl.restart audioserver" is executed
            local pid="`getprop init.svc_debug_pid.audioserver`"
            if [ -n "$pid" ]; then
                kill -HUP $pid 1>"/dev/null" 2>&1
            fi
            for i in `seq 1 10` ; do
                sleep 0.2
                if [ "`getprop init.svc.audioserver`" = "running" ]; then
                    break
                elif [ $i -eq 10 ]; then
                    echo "audioserver reload failed!" 1>&2
                    return 1
                fi
            done
        fi
        return 0
        
    else
        echo "audioserver is not found!" 1>&2 
        return 1
    fi
}

function getStatus()
{
    echo "safe_media_volume_enabled: `settings get global safe_media_volume_enabled`"
    echo "audio_safe_csd_next_warning: `settings get global audio_safe_csd_next_warning`"
    echo "audio_safe_volume_state: `settings get global audio_safe_volume_state`"
}

if [ "$1" = "on" ]; then
    settings put global safe_media_volume_enabled 0
    settings put global audio_safe_csd_next_warning 999999.0
    settings put global audio_safe_volume_state 3
    getStatus
    reloadAudioserver
elif [ "$1" = "off" ]; then
    settings delete global safe_media_volume_enabled
    settings delete global audio_safe_csd_next_warning
    settings put global audio_safe_volume_state 1
    getStatus
    reloadAudioserver
elif [ "$1" = "status" ]; then
    getStatus
else
    usage
fi

