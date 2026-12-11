# 🔥 07 Firewall

🏠 [README](../README.md) · ⬅️ Previous: [💻 06 ThinkPad hardware](06-thinkpad.md) · Next: [🔒 08 SELinux](08-selinux.md) ➡️

Requires a finished [00 Preflight](00-preflight.md). Chapter [05 Apps](05-apps.md) checked that KDE Connect is installed; this chapter keeps it working.

## 🎯 What

Switch firewalld's default zone from `FedoraWorkstation` to `public`, and open only what KDE Connect needs.

## 💡 Why

- A firewalld **zone** is a named set of rules (open services and ports). Each network interface or connection is placed in one zone, and that zone decides which incoming connections are allowed.
- Fedora KDE's default zone is `FedoraWorkstation`. It allows incoming TCP and UDP on every port from 1025 to 65535, plus `ssh`, `samba-client` and `dhcpv6-client`. That suits a desktop on a trusted network, because apps just work.
- On a laptop on café or hotel Wi-Fi it is loose. Anything that listens on a high port (a dev server, a sync tool, a media server) is reachable by everyone on that network.
- The `public` zone allows only `ssh`, `dhcpv6-client` and `mdns`. You then open exactly what you use. KDE Connect needs ports 1714-1764 (TCP and UDP), which the `kdeconnect` service covers.
- You can still use `firewall-config` (installed) as a graphical editor. KDE's `plasma-firewall` is in the Fedora repos but optional; this guide does not install it.

## 🔧 Steps

> [!NOTE]
> Every step starts with a read-only check and is safe to re-run. If the check shows the step is already done, skip the change.

> [!WARNING]
> Do these steps at the laptop, not over SSH. A zone change can cut a remote session.

### 1. Check the current zones

Shows that firewalld is running. Expect `running`. **[🧪 tested]**

```console
$ firewall-cmd --state
```

Shows the default zone. Expect `FedoraWorkstation` on a fresh install; if it already says `public`, skip step 3. **[🧪 tested]**

```console
$ firewall-cmd --get-default-zone
```

Shows which zones are in use and which interface each one holds. Here `FedoraWorkstation (default)` holds `wlp0s20f3`, the Wi-Fi card. **[🧪 tested]**

```console
$ firewall-cmd --get-active-zones
```

Shows everything the default zone allows. Expect `services: dhcpv6-client samba-client ssh` and `ports: 1025-65535/udp 1025-65535/tcp`. **[🧪 tested]**

```console
$ firewall-cmd --list-all
```

Shows your Wi-Fi connection's own zone. Find the connection name first, then query it. Empty output means "no zone set, use the default", which is the case here. A non-empty answer overrides the default zone, so the switch in step 3 would not touch that connection. **[🧪 tested]**

```console
$ nmcli -g NAME,TYPE connection show --active
$ nmcli -g connection.zone connection show "<name>"
```

### 2. Allow KDE Connect

Shows whether `public` already allows it. Prints `yes` or `no`. **[🧪 tested]**

```console
$ firewall-cmd --zone=public --query-service=kdeconnect
```

Adds the `kdeconnect` service (1714-1764, TCP and UDP) to `public` permanently, then reloads so the permanent rules become the live ones. `public` is not in use yet, so nothing changes until step 3, and KDE Connect has no downtime. Re-running is harmless. **[📖 docs-verified]**

```console
$ sudo firewall-cmd --permanent --zone=public --add-service=kdeconnect
$ sudo firewall-cmd --reload
```

> [!NOTE]
> Without `--permanent` a change lasts only until the next reload or reboot. `--set-default-zone` is the exception: it is always permanent.

### 3. Make `public` the default zone

Sets the default zone. This is permanent by itself and applies at once to every connection without its own zone. **[📖 docs-verified]**

```console
$ sudo firewall-cmd --set-default-zone=public
```

### 4. Optional: close ssh if you run no SSH server

`public` still allows `ssh`. That only matters if something listens on port 22. Shows whether the SSH server is enabled and running. On the author's machine it prints `disabled` and `inactive`. Fedora also has an `sshd.socket` unit, so check that too. **[🧪 tested]**

```console
$ systemctl is-enabled sshd
$ systemctl is-active sshd sshd.socket
$ ss -ltn 'sport = :22'
```

`ss` lists anything listening on port 22; no output means nothing does (checked on the author's machine). If the services are disabled and inactive and `ss` prints nothing, you can remove the rule. If you ever enable `sshd`, add it back with `--add-service=ssh`. **[📖 docs-verified]**

```console
$ sudo firewall-cmd --permanent --zone=public --remove-service=ssh
$ sudo firewall-cmd --reload
```

### 5. Notes for later chapters

- **libvirt (chapter 12):** libvirt creates and manages its own `libvirt` zone for the `virbr0` bridge, so guest DHCP, DNS and NAT work whatever the default zone is. Do not touch it and do not move `virbr0` into `public`. Once libvirt runs, `firewall-cmd --get-active-zones` will list `libvirt` next to `public`; that is expected. It does not exist before libvirt is installed. **[📖 docs-verified]**
- **Rootless Podman (chapter 11):** this applies to rootless Podman (`podman` as your user), not `sudo podman`. A published port such as `-p 8080:80` always works from `localhost`. From another device on the LAN it is blocked in `public`, because 1025+ is no longer open. To allow it, open that one port. To keep a port local-only whatever the zone, publish it as `-p 127.0.0.1:8080:80`. **[📖 docs-verified]**

```console
$ sudo firewall-cmd --permanent --zone=public --add-port=8080/tcp
$ sudo firewall-cmd --reload
```

<details>
<summary>Trusted home network? Give it the home zone</summary>

If you trust your home Wi-Fi, you can put just that connection in the `home` zone and keep `public` everywhere else. On the author's machine `home` allows `dhcpv6-client mdns samba-client ssh` and no `kdeconnect`, so add it to `home` as well. Replace `<name>` with the connection name from step 1. **[🧪 tested]** for the zone contents, **[📖 docs-verified]** for the commands.

Check first. The first command prints `no` if `home` does not allow KDE Connect yet. The second prints nothing if the connection has no zone; `home` means it is already done. **[🧪 tested]**

```console
$ firewall-cmd --zone=home --query-service=kdeconnect
$ nmcli -g connection.zone connection show "<name>"
```

```console
$ sudo firewall-cmd --permanent --zone=home --add-service=kdeconnect
$ sudo firewall-cmd --reload
$ sudo nmcli connection modify "<name>" connection.zone home
```

The zone is stored in the connection, so it follows that network only. NetworkManager applies it at once, with no reconnect. Check that `home` now holds `wlp0s20f3`. **[🧪 tested]** for the command, **[📖 docs-verified]** for the result.

```console
$ firewall-cmd --get-active-zones
```

To undo, see Undo below.

</details>

## ✅ Verify

The default zone is `public`. **[🧪 tested]** for the command, **[📖 docs-verified]** for the result after the change.

```console
$ firewall-cmd --get-default-zone
```

`public` is active and holds your Wi-Fi interface. If libvirt is already running, `libvirt` is listed too. **[🧪 tested]** for the command, **[📖 docs-verified]** for the result after the change.

```console
$ firewall-cmd --get-active-zones
```

`services:` includes `kdeconnect` and `ports:` is empty. The `--permanent` view of the zone runs without root and matches after a reload. **[🧪 tested]** for the commands, **[📖 docs-verified]** for the result after the change.

```console
$ firewall-cmd --list-all
$ firewall-cmd --permanent --zone=public --list-services
```

KDE Connect still works: with the phone on the same Wi-Fi, open KDE Connect on both. The phone should appear, pair, and answer "Send ping". If it does not appear, check that your router has no "client isolation" or "AP isolation" on; that blocks discovery and is not a firewall problem.

## ⏪ Undo

Restores the Fedora default zone. **[📖 docs-verified]**

```console
$ sudo firewall-cmd --set-default-zone=FedoraWorkstation
```

Removes the KDE Connect rule from `public`. **[📖 docs-verified]**

```console
$ sudo firewall-cmd --permanent --zone=public --remove-service=kdeconnect
$ sudo firewall-cmd --reload
```

Only if you did step 4: bring the ssh rule back. **[📖 docs-verified]**

```console
$ sudo firewall-cmd --permanent --zone=public --add-service=ssh
$ sudo firewall-cmd --reload
```

Only if you opened a Podman port: close it again (change the port number to yours). **[📖 docs-verified]**

```console
$ sudo firewall-cmd --permanent --zone=public --remove-port=8080/tcp
$ sudo firewall-cmd --reload
```

Only if you used the home-zone box: remove the rule from `home` and clear the connection's zone. **[📖 docs-verified]**

```console
$ sudo firewall-cmd --permanent --zone=home --remove-service=kdeconnect
$ sudo firewall-cmd --reload
$ sudo nmcli connection modify "<name>" connection.zone ""
```

## 📚 Sources

- firewall-cmd man page (zones, `--set-default-zone`, `--permanent`, `--reload`, `--query-service`): https://firewalld.org/documentation/man-pages/firewall-cmd.html
- firewalld zones: https://firewalld.org/documentation/zone/
- Zone definition shipped with Fedora: `/usr/lib/firewalld/zones/FedoraWorkstation.xml`
- NetworkManager `connection.zone`: https://networkmanager.dev/docs/api/latest/nm-settings-nmcli.html
- KDE Connect firewall ports: https://userbase.kde.org/KDEConnect#Troubleshooting
- libvirt and firewalld (`libvirt` zone): https://libvirt.org/firewall.html
- Podman `--network` (pasta) and `--publish`: https://docs.podman.io/en/latest/markdown/podman-run.1.html
- passt/pasta: https://passt.top/passt/about/

🏠 [README](../README.md) · ⬅️ Previous: [💻 06 ThinkPad hardware](06-thinkpad.md) · Next: [🔒 08 SELinux](08-selinux.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
