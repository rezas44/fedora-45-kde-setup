# 💻 06 ThinkPad hardware

🏠 [README](../README.md) · ⬅️ Previous: [🧩 05 Apps](05-apps.md) · Next: [🔥 07 Firewall](07-firewalld.md) ➡️

Requires a finished [00 Preflight](00-preflight.md). Nothing here depends on the repositories chapters.

## 🎯 What

Set up the ThinkPad X1 Carbon Gen 8 hardware: the fingerprint reader, battery charge limits, power profiles, TrackPoint and touchpad. An optional section covers `thinkfan` for fan control.

## 💡 Why

- The fingerprint reader (`06cb:00bd`) is supported by Fedora's `libfprint`. The packages are already installed, so you only enrol a finger.
- Limiting the battery charge (for example 75% to 85%) slows battery wear if the laptop is often on mains power.
- Fedora 45 manages power profiles with `tuned` and `tuned-ppd`. Plasma's battery applet already works with it, so there is nothing to install.
- `thinkfan` is optional. The ThinkPad firmware fan curve is already reasonable; use `thinkfan` only if you want a quieter or cooler machine.

## 🔧 Steps

> [!NOTE]
> Every step starts with a read-only check and is safe to re-run. If the check shows the step is already done, skip the change.

### 1. Fingerprint reader

Shows the reader. Expect `06cb:00bd Synaptics, Inc. Prometheus MIS Touch Fingerprint Reader`. **[🧪 tested]**

```console
$ lsusb | grep -i synaptics
```

Shows that the fingerprint packages are installed. **[🧪 tested]**

```console
$ rpm -q fprintd fprintd-pam libfprint
```

Shows whether a reader is found and whether any finger is enrolled. "has no fingers enrolled" means you still need to enrol. **[🧪 tested]**

```console
$ fprintd-list $USER
```

Enrol a finger in one of two ways. Both write to the same fingerprint store, so either is fine.

- Graphical: System Settings > Users > your user > "Configure Fingerprint Authentication..." **[📖 docs-verified]**
- Terminal: records the right index finger and asks for about 5 to 8 touches. Add `-f left-index-finger` to pick another finger. **[📖 docs-verified]**

```console
$ fprintd-enroll
```

Tests a scan against the stored print. **[📖 docs-verified]**

```console
$ fprintd-verify
```

> [!NOTE]
> The first login after boot, and KWallet, still need your password. If your disk is encrypted, a fingerprint doesn't unlock it at boot either.

<details>
<summary>sudo and unlock prompts do not offer the fingerprint</summary>

On Fedora the fingerprint is wired into the PAM login stack through `authselect`. Check the current profile first (read-only). On the author's machine the profile is `local` and `with-fingerprint` is already listed, so there was nothing to do. **[🧪 tested]**

```console
$ authselect current
```

If the profile lacks the `with-fingerprint` feature, enable it. This is the fallback and was not run. **[📖 docs-verified]**

```console
$ sudo authselect enable-feature with-fingerprint
```

See `man authselect-profiles` for the feature list of your profile. Plasma's Users page says logging in with a fingerprint is not supported yet; it works for screen unlock and admin prompts.

</details>

A few Prometheus units are reported to fail verification after enrolling. If `fprintd-verify` keeps failing, delete the print and enrol again.

### 2. Battery charge limits

Lists the battery files. Expect `charge_control_start_threshold` and `charge_control_end_threshold`. **[🧪 tested]**

```console
$ ls /sys/class/power_supply/BAT0/
```

Shows the current limits. The author's machine prints `75` (start charging below this) and `85` (stop charging here). **[🧪 tested]**

```console
$ cat /sys/class/power_supply/BAT0/charge_control_{start,end}_threshold
```

Set the limits in System Settings > Power Management > Configure Advanced Settings... > Charge Limit: "Start charging once below:" and "Stop charging at:". **[📖 docs-verified]** Plasma checks that start is lower than stop. ThinkPads store the limits in the embedded controller, so they survive a reboot.

<details>
<summary>Advanced: set the limits by hand</summary>

The kernel requires start to be lower than end. Plasma and these commands write the same values to the embedded controller; a BIOS reset to defaults clears both. **[📖 docs-verified]**

```console
$ echo 75 | sudo tee /sys/class/power_supply/BAT0/charge_control_start_threshold
$ echo 80 | sudo tee /sys/class/power_supply/BAT0/charge_control_end_threshold
```

If the kernel refuses the first value, set the end threshold first (when the new start is above the old end).

</details>

### 3. Power profiles

Shows that `tuned-ppd` is installed and the others are not. **[🧪 tested]**

```console
$ rpm -q tuned-ppd power-profiles-daemon thinkfan
```

Shows the active profile (here `balanced` on mains, `balanced-battery` on battery). **[🧪 tested]**

```console
$ tuned-adm active
```

Switch profiles with the power mode slider in the Plasma battery applet (power saver, balanced, performance). It talks to `tuned-ppd` over the same interface `power-profiles-daemon` would use. The `powerprofilesctl` command is not installed; use `tuned-adm list` instead. **[🧪 tested]**

> [!WARNING]
> Do not install `power-profiles-daemon`, TLP or auto-cpufreq. They conflict with `tuned-ppd`. TLP is out of scope for this guide.

### 4. TrackPoint and touchpad

Shows both devices. Expect `platform-i8042-serio-1-event-mouse` (TrackPoint) and `i2c_designware.1-event-mouse` (touchpad). **[🧪 tested]**

```console
$ ls /dev/input/by-path
```

Settings live in System Settings > Mouse & Touchpad. The Touchpad page has tap-to-click, natural scroll, pointer speed and disable-while-typing. The Mouse page lists the TrackPoint, with pointer speed and acceleration. **[📖 docs-verified]**

`libinput list-devices` needs root, so this guide does not use it. Plasma has no switch for TrackPoint middle-button scrolling; that is out of scope here.

### 5. Optional: thinkfan (only if you need it)

> [!CAUTION]
> Fedora's `thinkfan` package itself ships `/etc/modprobe.d/thinkfan.conf` with `options thinkpad_acpi fan_control=1`. After the next reboot the BIOS no longer has sole control of the fan. A bad config can let the CPU overheat. Skip this section unless you accept that.

Shows whether it is already installed, and the current fan state. Without `fan_control` the read-only view still works. "package thinkfan is not installed" and "No such file or directory" mean thinkfan is not set up yet. **[🧪 tested]**

```console
$ rpm -q thinkfan
$ ls /etc/modprobe.d/thinkfan.conf
$ cat /sys/module/thinkpad_acpi/parameters/fan_control
$ cat /proc/acpi/ibm/fan
```

Here `fan_control` reads `N` and the fan shows `level: auto`. Install from Fedora's own repo (no COPR needed). **[📖 docs-verified]**

```console
$ sudo dnf install thinkfan
```

Before writing the config, list your temperature sensors. Use only the numbers that print a value; lines with an error (for example "No such device or address") must be left out of `indices`, because thinkfan refuses to start on an unreadable sensor. A sensor that reads `0` is unused, so leave it out too. On the author's machine temp2 and temp8 error out and temp4 reads 0. **[🧪 tested]**

```console
$ grep . /sys/devices/platform/thinkpad_hwmon/hwmon/hwmon*/temp*_input
```

Create `/etc/thinkfan.yaml`. The sensor path is the stable `thinkpad_hwmon` one; `/sys/class/hwmon/hwmonN` numbers change between boots, so do not use them. Each level row is `[fan level, lower temperature, upper temperature]`. **[📖 docs-verified]**

This is an example to tune after testing, not a recommendation. Do not make it more aggressive. The last row runs the fan flat out, which the thinkfan docs say causes extra wear; it should only happen above 82 C.

```yaml
sensors:
  - hwmon: /sys/devices/platform/thinkpad_hwmon/hwmon
    indices: [1, 3, 5, 6, 7]   # temp2 and temp8 do not exist on this unit; temp4 reads 0
fans:
  - tpacpi: /proc/acpi/ibm/fan
levels:
  - [0, 0,  50]
  - [1, 48, 58]
  - [2, 56, 64]
  - [3, 62, 70]
  - [5, 68, 76]
  - [7, 74, 85]
  - ["level full-speed", 82, 32767]
```

Reboot so `fan_control=1` takes effect. Then check it reads `Y`. With Secure Boot on, `thinkpad_acpi` is a signed in-tree module, and kernel lockdown only blocks module parameters marked as hardware parameters; `fan_control` is not one. That is from the docs and kernel source, not run by the author, so confirm it yourself. **[📖 docs-verified]**

```console
$ cat /sys/module/thinkpad_acpi/parameters/fan_control
```

Start the service now and at every boot. It refuses to start on a typing mistake or an unreadable sensor, and it does not check that your temperatures are safe. Do not also run `thinkfan` by hand while the service runs: two copies fight over the fan. **[📖 docs-verified]**

```console
$ sudo systemctl enable --now thinkfan
```

Read the fan state and the daemon log to see whether it started cleanly. **[📖 docs-verified]**

```console
$ cat /proc/acpi/ibm/fan
$ sudo journalctl -u thinkfan -b
```

If the daemon stops, the firmware returns to `level auto` (at once on a normal stop; within about 2 minutes via the fan watchdog if it crashes).

### 6. Known X1C8 notes

Shows the sleep mode. `s2idle [deep]` means S3 "deep" sleep is selected, which uses less battery. If only `s2idle` is offered, set BIOS Config > Power > Sleep State to "Linux". **[🧪 tested]**

```console
$ cat /sys/power/mem_sleep
```

For BIOS updates use `fwupdmgr` (Lenovo is on LVFS); see [02 Updates and firmware](02-update-firmware.md). NFC is not supported on Linux.

<details>
<summary>Unverified: audio and LTE</summary>

Not tested on the author's machine. Audio needs Sound Open Firmware (`alsa-sof-firmware`); `rpm -q alsa-sof-firmware` shows whether it is present. LTE (Fibocom L850-GL) is an optional model feature; this unit is not verified. Check with `lspci` and `lsusb`.

</details>

## ✅ Verify

Fingerprint: a finger is listed and the scan matches. **[📖 docs-verified]**

```console
$ fprintd-list $USER
$ fprintd-verify
```

Charge limits: the two numbers you chose. **[🧪 tested]**

```console
$ cat /sys/class/power_supply/BAT0/charge_control_{start,end}_threshold
```

Power profile: a profile is active. **[🧪 tested]**

```console
$ tuned-adm active
```

If you installed thinkfan: `fan_control` reads `Y` and the service is active. **[📖 docs-verified]**

```console
$ cat /sys/module/thinkpad_acpi/parameters/fan_control
$ systemctl status thinkfan
```

## ⏪ Undo

Remove all enrolled fingerprints. **[📖 docs-verified]**

```console
$ fprintd-delete $USER
```

Charge limits: change them back in Power Management. To remove thinkfan, stop it, remove the package, delete the modprobe file and your config if they are left over, and reboot so the BIOS controls the fan again. **[📖 docs-verified]**

```console
$ sudo systemctl disable --now thinkfan
$ sudo dnf remove thinkfan
$ sudo rm -f /etc/modprobe.d/thinkfan.conf /etc/thinkfan.yaml
$ sudo reboot
```

## 📚 Sources

- Supported fingerprint devices (libfprint): https://fprint.freedesktop.org/supported-devices.html
- fprintd: https://fprint.freedesktop.org/
- authselect `local` profile (`with-fingerprint` feature; also `man authselect-profiles`): https://github.com/authselect/authselect/blob/master/profiles/local/README
- thinkpad_acpi (charge thresholds, fan control): https://docs.kernel.org/admin-guide/laptops/thinkpad-acpi.html
- Plasma charge limit helper: https://invent.kde.org/plasma/powerdevil
- Fedora tuned as default power profile manager: https://fedoraproject.org/wiki/Changes/TunedAsTheDefaultPowerProfileManagementDaemon
- thinkfan: https://github.com/vmatare/thinkfan
- Fan speed control: https://wiki.archlinux.org/title/Fan_speed_control
- ThinkPad X1 Carbon Gen 8 notes: https://wiki.archlinux.org/title/Lenovo_ThinkPad_X1_Carbon_(Gen_8)

🏠 [README](../README.md) · ⬅️ Previous: [🧩 05 Apps](05-apps.md) · Next: [🔥 07 Firewall](07-firewalld.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
