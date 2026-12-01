#!/usr/bin/env bash
# adb-tui: fzf-based launcher for common ADB commands.
# Filterable list (name | description | #tags); pick one and it runs immediately.
#
#   ./adb.sh             open the menu
#   ./adb.sh <query>     pre-fill the filter (e.g. ./adb.sh wifi)
#
# {placeholders} in a command are prompted for before it runs.
set -u

command -v fzf  >/dev/null || { echo "fzf is required (apt install fzf)"; exit 1; }
command -v adb  >/dev/null || echo "adb not found: commands will fail (apt install adb)"

GREEN=$'\e[0;1;38;5;46m'; DGREEN=$'\e[0;38;5;34m'; RST=$'\e[0m'
SEP='|'

ART='    ___    ____  ____
   /   |  / __ \/ __ )
  / /| | / / / / __  |
 / ___ |/ /_/ / /_/ /
/_/  |_/_____/_____/   command launcher'

# name | description | #tags | command ({x} = value prompted before running)
read -r -d '' DB <<'EOF'
devices            | list connected devices                            | #list #device       | adb devices -l
state              | device connection state                           | #device #info       | adb get-state
wait               | wait until a device is ready                      | #device             | adb wait-for-device
connect            | connect a device over wifi                        | #wifi #connect      | adb connect {ip:port}
disconnect         | disconnect (empty = all)                          | #wifi #connect      | adb disconnect {ip:port}
pair               | wifi pairing (Android 11+)                        | #wifi #connect #pair| adb pair {ip:port} {code}
tcpip              | switch device to tcpip mode 5555                  | #wifi #connect      | adb tcpip 5555
usb                | switch device back to usb mode                    | #connect            | adb usb
get-ip             | device wlan ip                                    | #wifi #network #info| adb shell ip -f inet addr show wlan0
mdns-services      | adb devices visible over wifi (mdns)              | #wifi #connect #list| adb mdns services
reboot             | reboot the device                                 | #power #reboot      | adb reboot
reboot-recovery    | reboot into recovery                              | #power #reboot      | adb reboot recovery
reboot-bootloader  | reboot into bootloader / fastboot                 | #power #reboot      | adb reboot bootloader
root               | restart adbd as root                              | #root               | adb root
unroot             | restart adbd without root                         | #root               | adb unroot
remount            | remount /system read-write                        | #root #system       | adb remount
install            | install an apk (reinstall)                        | #apk #install       | adb install -r {path.apk}
install-multiple   | install a split apk                               | #apk #install       | adb install-multiple {paths.apk}
uninstall          | uninstall a package                               | #apk #uninstall     | adb uninstall {package}
uninstall-keep     | uninstall but keep data                           | #apk #uninstall     | adb uninstall -k {package}
sideload           | flash an OTA zip (in recovery)                    | #apk #system        | adb sideload {ota.zip}
packages           | list all packages                                 | #apk #list          | adb shell pm list packages
packages-3         | list third-party apps                             | #apk #list          | adb shell pm list packages -3
packages-sys       | list system apps                                  | #apk #list          | adb shell pm list packages -s
grep-package       | search packages by keyword                        | #apk #list          | adb shell pm list packages {keyword}
apk-path           | apk path of a package                             | #apk #path          | adb shell pm path {package}
pull-apk           | pull a package's apk into .                       | #apk #pull          | adb pull "$(adb shell pm path {package} | sed 's/package://' | tr -d '\r')" .
clear-data         | clear an app's data                               | #apk #data          | adb shell pm clear {package}
start-app          | launch an app by package name                     | #apk #launch        | adb shell monkey -p {package} -c android.intent.category.LAUNCHER 1
force-stop         | force-stop an app                                 | #apk #launch        | adb shell am force-stop {package}
current-app        | foreground app                                    | #apk #debug         | adb shell dumpsys window | grep -E 'mCurrentFocus|mFocusedApp'
start-activity     | start an activity (pkg/.Activity)                 | #apk #launch        | adb shell am start -n {component}
open-url           | open a url on the device                          | #apk #launch        | adb shell am start -a android.intent.action.VIEW -d {url}
shell              | open an interactive shell                         | #shell              | adb shell
shell-cmd          | run a single shell command                        | #shell              | adb shell {command}
push               | push a file to the device                         | #file #transfer     | adb push {local_source} {device_dest}
pull               | pull a file from the device                       | #file #transfer     | adb pull {device_source} {local_dest}
ls-sdcard          | list /sdcard                                      | #file               | adb shell ls -la /sdcard
df                 | device disk usage                                 | #file #info         | adb shell df -h
logcat             | live logs                                         | #log #debug         | adb logcat
logcat-clear       | clear the log buffer                              | #log #debug         | adb logcat -c
logcat-crash       | crash logs only                                   | #log #debug         | adb logcat -b crash
logcat-grep        | logs filtered by keyword                          | #log #debug         | adb logcat | grep -i {keyword}
dmesg              | kernel logs                                       | #log #root          | adb shell dmesg
bugreport          | write a bugreport to a folder                     | #log #debug         | adb bugreport {output_dir}
screenshot         | screenshot to a png file                          | #screen #capture    | adb exec-out screencap -p > {file.png}
screenrecord       | record the screen (Ctrl-C to stop)                | #screen #capture    | adb shell screenrecord /sdcard/rec.mp4
scrcpy             | screen mirror (requires scrcpy)                   | #screen             | scrcpy
input-text         | type text                                         | #input              | adb shell input text {text}
input-tap          | tap at coordinates                                | #input              | adb shell input tap {x} {y}
input-swipe        | swipe between two points                          | #input              | adb shell input swipe {x1} {y1} {x2} {y2}
key-home           | home button                                       | #input #key         | adb shell input keyevent KEYCODE_HOME
key-back           | back button                                       | #input #key         | adb shell input keyevent KEYCODE_BACK
key-power          | power button                                      | #input #key         | adb shell input keyevent KEYCODE_POWER
key-enter          | enter key                                         | #input #key         | adb shell input keyevent KEYCODE_ENTER
keyevent           | send a keyevent by number/name                    | #input #key         | adb shell input keyevent {code}
battery            | battery status                                    | #info #battery      | adb shell dumpsys battery
battery-reset      | reset simulated battery state                     | #battery            | adb shell dumpsys battery reset
wifi-on            | enable wifi                                       | #network            | adb shell svc wifi enable
wifi-off           | disable wifi                                      | #network            | adb shell svc wifi disable
data-on            | enable mobile data                                | #network            | adb shell svc data enable
data-off           | disable mobile data                               | #network            | adb shell svc data disable
airplane-on        | enable airplane mode                              | #network            | adb shell cmd connectivity airplane-mode enable
airplane-off       | disable airplane mode                             | #network            | adb shell cmd connectivity airplane-mode disable
model              | device model                                      | #info               | adb shell getprop ro.product.model
android-version    | Android version                                   | #info               | adb shell getprop ro.build.version.release
serial             | serial number                                     | #info               | adb shell getprop ro.serialno
props              | all system properties                             | #info               | adb shell getprop
resolution         | screen resolution                                 | #info #screen       | adb shell wm size
density            | screen density                                    | #info #screen       | adb shell wm density
meminfo            | memory usage                                      | #info #debug        | adb shell dumpsys meminfo
top                | running processes                                 | #info #debug        | adb shell top -n 1
date               | device date / time                                | #info               | adb shell date
kill-server        | stop the adb server                               | #server             | adb kill-server
start-server       | start the adb server                              | #server             | adb start-server
version            | adb version                                       | #server #info       | adb version
EOF

run_cmd() {
    local cmd=$1 label val
    while [[ $cmd == *'{'*'}'* ]]; do
        label=${cmd#*\{}; label=${label%%\}*}
        read -r -e -p "  ${label} : " val
        cmd=${cmd//\{$label\}/$val}
    done
    printf '%s> %s%s\n\n' "$DGREEN" "$cmd" "$RST"
    eval -- "$cmd"
}

# with several devices attached, pick the target (except connection/server commands)
pick_device() {
    case $1 in *" connect"*|*" disconnect"*|*" pair "*|*devices*|*-server*|*mdns*) return;; esac
    [[ $1 == adb* ]] || return
    local devs; mapfile -t devs < <(adb devices 2>/dev/null | awk 'NR>1 && $2=="device"{print $1}')
    (( ${#devs[@]} > 1 )) || return
    ANDROID_SERIAL=$(printf '%s\n' "${devs[@]}" | \
        fzf --height=40% --layout=reverse --prompt='device> ' \
            --color='fg:2,fg+:10,pointer:10,prompt:2,bg+:-1,gutter:-1') || return
    export ANDROID_SERIAL
    printf '%starget: %s%s\n' "$DGREEN" "$ANDROID_SERIAL" "$RST"
}

while :; do
    clear
    printf '%s%s%s\n\n' "$GREEN" "$ART" "$RST"
    line=$(printf '%s\n' "$DB" | sed '/^[[:space:]]*$/d' | \
        fzf --height=75% --layout=reverse --ansi \
            --delimiter="$SEP" --with-nth=1,2,3 --nth=1,2,3 \
            --query="${*:-}" \
            --prompt='adb> ' \
            --info=inline \
            --border=rounded --border-label=' adb-tui ' \
            --header=$'enter = run   |   type to filter (name, desc, #tag)   |   esc = quit\n' \
            --preview="printf '%s' {4..}" --preview-window='down,3,wrap,border-top' \
            --color='fg:2,hl:10,fg+:10:bold,bg+:-1,hl+:46,pointer:46,marker:46,prompt:2,info:2,header:2,border:2,label:2,gutter:-1,preview-fg:46') \
        || break   # esc / Ctrl-C quits

    [[ -n "$line" ]] || break
    cmd=${line#*"$SEP"*"$SEP"*"$SEP"}   # drop the first 3 fields; the command itself may contain "|"
    cmd=${cmd#"${cmd%%[![:space:]]*}"}; cmd=${cmd%"${cmd##*[![:space:]]}"}  # trim

    clear
    printf '%s%s%s\n\n' "$GREEN" "$ART" "$RST"
    pick_device "$cmd"
    run_cmd "$cmd"
    printf '\n%s-- enter to return to the menu, Ctrl-C to quit --%s' "$DGREEN" "$RST"
    read -r || break
done
clear
