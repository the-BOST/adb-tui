# adb-tui

A terminal launcher for ~75 common ADB commands. Fuzzy-search by name, description or `#tag`, press Enter and it runs. Arguments like `{package}` or `{ip:port}` are prompted for, and when several devices are attached you pick the target first.

![Menu](screenshots/menu.png)

| Filtering | Running a command |
|---|---|
| ![Filter](screenshots/filter.png) | ![Run](screenshots/run.png) |

## Installation

Requirements: Bash 4+, [fzf](https://github.com/junegunn/fzf) 0.35+, `adb` (Android platform-tools). Optional: [scrcpy](https://github.com/Genymobile/scrcpy).

```bash
sudo apt install fzf adb            # Debian/Ubuntu
git clone https://github.com/the-BOST/adb-tui.git
cd adb-tui
chmod +x adb.sh
./adb.sh            # open the menu
./adb.sh wifi       # open with the filter pre-filled
```

## Commands

| Command | Description |
|---|---|
| `./adb.sh [query]` | Open the menu, optionally pre-filtered |
| `devices`, `state`, `wait` | List devices, connection state, wait for a device |
| `connect`, `disconnect`, `pair`, `tcpip`, `usb`, `mdns-services` | Wireless / USB connection |
| `reboot`, `reboot-recovery`, `reboot-bootloader` | Power and boot modes |
| `root`, `unroot`, `remount` | Root adbd, remount `/system` read-write |
| `install`, `install-multiple`, `uninstall`, `uninstall-keep`, `sideload` | Install / remove APKs, flash OTA |
| `packages`, `packages-3`, `packages-sys`, `grep-package`, `apk-path`, `pull-apk` | List packages, locate and pull APKs |
| `start-app`, `start-activity`, `force-stop`, `clear-data`, `current-app`, `open-url` | App control |
| `shell`, `shell-cmd` | Interactive shell or one-off command |
| `push`, `pull`, `ls-sdcard`, `df` | File transfer and storage |
| `logcat`, `logcat-clear`, `logcat-crash`, `logcat-grep`, `dmesg`, `bugreport` | Logs and diagnostics |
| `screenshot`, `screenrecord`, `scrcpy` | Screen capture and mirroring |
| `input-text`, `input-tap`, `input-swipe`, `key-*`, `keyevent` | Simulated input |
| `wifi-on/off`, `data-on/off`, `airplane-on/off` | Network toggles |
| `battery`, `battery-reset`, `model`, `android-version`, `serial`, `props`, `resolution`, `density`, `meminfo`, `top`, `date` | Device info |
| `kill-server`, `start-server`, `version` | ADB server |

The command list lives in the `DB` heredoc at the top of `adb.sh`; edit it to add your own.

## Compatibility

| OS / Device | Version | Supported |
|---|---|---|
| Linux | any with Bash 4+ | ✅ |
| macOS | with Bash 4+ (`brew install bash`) | ⚠️ default Bash 3.2 lacks `mapfile` |
| Windows (WSL) | WSL2 | ⚠️ USB needs `usbipd`; Wi-Fi ADB works |
| Windows (native) | — | ❌ |
| Android device | any with USB debugging | ✅ |
| Android wireless pairing (`pair`) | 11+ | ✅ |
| Root commands (`root`, `remount`) | userdebug/eng builds or emulators | ⚠️ |

## License

MIT, see [LICENSE](LICENSE).
