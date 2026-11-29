#!/system/bin/sh

function usage()
{
    echo "Usage: ${0##*/} [--help] [--status] [ enable | disable ]" 1>&2
}

function BluetoothAbsVolStatus()
{
    if [ "`getprop persist.bluetooth.disableabsvol`" = "true" ]; then
        echo "Bluetooth Absolute Volume : disabled" 1>&2
    else
        echo "Bluetooth Absolute Volume : enabled" 1>&2
    fi
}

AbsVolmode="true"

if [ $# -eq 1 ]; then
    case "$1" in
        "-s" | "--status" )
            BluetoothAbsVolStatus
            exit 0
            ;;
        "-h" | "--help" )
            usage
            exit 0
            ;;
        "enable" )
            AbsVolmode="true"
            ;;
        "disable" )
            AbsVolmode="false"
            ;;
        -* | * )
            usage
            exit 1
            ;;
    esac
else
    usage
    exit 0
fi

if [ "$AbsVolmode" = "false" ]; then
    setprop persist.bluetooth.disableabsvol true 1>"/dev/null" 2>&1
    settings put global bluetooth_disable_absolute_volume 1 1>"/dev/null" 2>&1
else
    setprop persist.bluetooth.disableabsvol "" 1>"/dev/null" 2>&1
    settings delete global bluetooth_disable_absolute_volume 1>"/dev/null" 2>&1
fi

# force to stop the bluetooth system app for reloading the above property (however, never function on Android 17 devices)
am force-stop com.google.android.bluetooth
am force-stop com.android.bluetooth

BluetoothAbsVolStatus
exit 0
