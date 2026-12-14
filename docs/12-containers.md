# 🦭 12 Containers

🏠 [README](../README.md) · ⬅️ Previous: [🛠️ 11 C++ and VSCodium](11-cpp-vscodium.md) · Next: [💿 13 KVM](13-kvm.md) ➡️

Requires a finished [07 Firewall](07-firewalld.md) (the default zone is `public`) and [08 SELinux](08-selinux.md) (enforcing). Everything here runs as your normal user (rootless); `sudo` appears only for dnf and firewalld.

## 🎯 What

Use **Podman**, which Fedora already ships, to run containers without root. Add `podman-compose` for multi-container files, Podman Desktop as an optional GUI, and **Quadlet** to run a container as a systemd service. An optional last section covers isolated dev containers (Toolbox and Encapsule).

## 💡 Why

- Podman needs no background daemon and no root: containers run as your user, so a bug inside one does not hand out root.
- It is in Fedora's repos and installed by default, so dnf keeps it updated.
- Quadlet lets systemd start, restart and log a container like any other service, with a short config file.
- Fedora 45 runs it with cgroup v2, `pasta` networking (rootless port forwarding) and SELinux enforcing. Two things follow from that and trip people up: bind mounts need `:Z`, and the `public` firewall zone blocks LAN access to published ports until you open them.

## 🔧 Steps

> [!NOTE]
> Every step starts with a read-only check and is safe to re-run. If the check shows the step is already done, skip the change.

### 1. Podman basics

Shows the installed version (the author's machine has 6.2.1). **[🧪 tested]**

```console
$ podman --version
```

Confirms rootless mode. Expect `true`. **[🧪 tested]**

```console
$ podman info --format '{{.Host.Security.Rootless}}'
```

Rootless Podman needs no extra group (there is no `docker` group to join); `id -nG` stays as it is.

Shows the cgroup version and the rootless network helper. Expect `v2` and `pasta`. **[🧪 tested]**

```console
$ podman info --format '{{.Host.CgroupsVersion}} {{.Host.RootlessNetworkCmd}}'
```

Five everyday commands. The first starts an nginx web server in the background (`-d`), deletes it when stopped (`--rm`), names it `web`, and maps your port 8080 to the container's port 80. Then you ask it for its page, list running containers, read its log, list downloaded images and stop it (`--rm` removes it too). **[📖 docs-verified]**

```console
$ podman run --rm -d -p 8080:80 --name web docker.io/library/nginx
$ curl -I localhost:8080
$ podman ps
$ podman logs web
$ podman images
$ podman stop web
```

`podman rm <name>` deletes a stopped container you started without `--rm`. Use the full image name (`docker.io/library/nginx`): short names make Podman ask which registry to use.

**Ports.** Rootless Podman cannot bind ports below 1024 (so `-p 8080:80`, not `-p 80:80`). `localhost` always works. From another device on your network the port is blocked in the `public` zone until you open it ([07 Firewall](07-firewalld.md), section 5). To keep a port local-only whatever the zone, publish it as `-p 127.0.0.1:8080:80`. **[📖 docs-verified]**

Only needed if other devices must reach the port. Check first: `8080/tcp` in the output means it is already open. **[📖 docs-verified]**

```console
$ firewall-cmd --zone=public --list-ports
$ sudo firewall-cmd --permanent --zone=public --add-port=8080/tcp
$ sudo firewall-cmd --reload
```

**Bind mounts.** To share a host folder, add `:Z` (relabels it for this one container) or `:z` (shared between containers). Named volumes (`-v mydata:/data`) need no suffix. **[📖 docs-verified]**

```console
$ mkdir -p ~/web-demo
$ podman run --rm -v ~/web-demo:/data:Z docker.io/library/alpine ls /data
```

> [!WARNING]
> `:Z` and `:z` relabel the real host folder. Use them only on a folder made for the container, never on `$HOME`, `/home`, `/usr`, `/etc` or another system or shared folder: host apps lose access to it. Background and undo (`restorecon -Rv <folder>`) are in [08 SELinux](08-selinux.md), section 4.

### 2. podman-compose

A compose file describes several containers in one `compose.yaml`. `podman compose` is only a wrapper that needs a provider; install `podman-compose` (small, in Fedora's repos). Do **not** also install `docker-compose`: the wrapper would pick it first. Skip `podman-docker` too (it adds a fake `docker` command and socket you do not need). Check first. **[🧪 tested]**

```console
$ rpm -q podman-compose
$ podman compose version
```

Expect `package podman-compose is not installed` and a "looking up compose provider failed" error before the install. Then install: **[📖 docs-verified]**

```console
$ sudo dnf install podman-compose
```

A tiny `compose.yaml` in an empty folder (`~/compose-demo`):

```yaml
services:
  web:
    image: docker.io/library/nginx
    ports:
      - "8080:80"
```

Starts it in the background, lists it, shows its log, and removes it. Both `podman-compose` and `podman compose` work. **[📖 docs-verified]**

```console
$ cd ~/compose-demo
$ podman-compose up -d
$ podman-compose ps
$ podman-compose logs
$ podman-compose down
```

### 3. Podman Desktop (optional GUI)

Not in dnf; Flathub is the install method the Podman Desktop docs list for Linux. Check first. **[🧪 tested]**

```console
$ flatpak list --app | grep -i podman
```

**[📖 docs-verified]**

```console
$ flatpak install flathub io.podman_desktop.PodmanDesktop
```

Podman Desktop talks to Podman through your user's API socket, which is off by default. Enable it only if Podman Desktop reports no container engine (see [podman system service](https://docs.podman.io/en/latest/markdown/podman-system-service.1.html)). Check first (expect `disabled`): **[🧪 tested]** for the check, **[📖 docs-verified]** for the enable.

```console
$ systemctl --user is-enabled podman.socket
$ systemctl --user enable --now podman.socket
```

### 4. Quadlet: containers as systemd services

A Quadlet is a short `.container` file. At `daemon-reload`, a systemd generator turns it into a normal user service. Check first. **[🧪 tested]**

```console
$ ls /usr/libexec/podman/quadlet
$ ls ~/.config/containers/systemd
```

An error on the second `ls` means the folder does not exist yet; the next step creates it.

Creates the folder, and the folder the demo serves (a missing one makes the unit fail). **[📖 docs-verified]**

```console
$ mkdir -p ~/.config/containers/systemd ~/web-demo
$ echo hi > ~/web-demo/index.html
```

Create `~/.config/containers/systemd/web.container`. `%h` means your home folder; `Z` is the SELinux label from section 1. The `[Install]` part is what starts it at login.

```ini
[Unit]
Description=Demo nginx web server

[Container]
Image=docker.io/library/nginx:stable
PublishPort=8080:80
Volume=%h/web-demo:/usr/share/nginx/html:ro,Z

[Service]
Restart=on-failure
TimeoutStartSec=300

[Install]
WantedBy=default.target
```

Prints the service Quadlet would generate, without installing anything. Silence means no `.container` files were found. Errors name the bad line. **[🧪 tested]** (on this example, exit code 0)

```console
$ /usr/libexec/podman/quadlet -dryrun -user
```

Generates the service, starts it, and checks it (the unit name is the file name plus `.service`; the container is called `systemd-web`). **[📖 docs-verified]**

```console
$ systemctl --user daemon-reload
$ systemctl --user start web.service
$ systemctl --user status web.service
$ curl -I localhost:8080
```

> [!NOTE]
> Do not run `systemctl --user enable web.service`: it fails with "unit is transient or generated". The generator already applies the `[Install]` section, so `WantedBy=default.target` makes the service start when you log in.

**Start at boot without logging in.** By default user services run only while you are logged in. Linger keeps your user manager running from boot. The trade-off: your containers run and use memory even when nobody is logged in, and if your disk is encrypted, the laptop still waits for the passphrase first. Check, then enable. **[📖 docs-verified]**

```console
$ loginctl show-user $USER -p Linger
$ loginctl enable-linger $USER
```

<details>
<summary>Optional: automatic image updates</summary>

Add `AutoUpdate=registry` under `[Container]` (it needs the full image name, as above), run `systemctl --user daemon-reload`, then enable the daily timer (check first: `disabled` is the default). `--dry-run` lists what would update. **[📖 docs-verified]**

```console
$ systemctl --user is-enabled podman-auto-update.timer
$ systemctl --user enable --now podman-auto-update.timer
$ podman auto-update --dry-run
```

Extra validation of the generated unit: `systemd-analyze --user --generators=true verify web.service`.

</details>

### 5. Optional: Isolated dev containers, Toolbox vs Encapsule

- **Toolbox** (preinstalled) shares your home folder, user and network with the container. It is the convenient choice for daily dev tools: `toolbox create`, `toolbox enter`.
- **Encapsule** shares nothing by default: no home folder, no ssh keys, no sudo. You opt in to what each container may see. It is in Fedora's repos (0.6.x). Check first. **[🧪 tested]**

```console
$ rpm -q encapsule
```

Installs it. Fedora is the source, no COPR needed. **[📖 docs-verified]**

```console
$ sudo dnf install encapsule
```

Encapsule does not download images itself. Downloads the image once (about 1 GB); `run` needs it locally. **[📖 docs-verified]**

```console
$ encapsule pull registry.fedoraproject.org/fedora-toolbox:45
```

Examples (from the project README; use the full image name). `run` starts a throwaway container that is deleted when you exit (anything you installed inside is lost). For a container you keep, use `encapsule create <name> -p .` with the image and later `encapsule enter <name>`. **[📖 docs-verified]**

```console
$ encapsule run registry.fedoraproject.org/fedora-toolbox:45
$ cd ~/projects/myproj
$ encapsule run registry.fedoraproject.org/fedora-toolbox:45 -p .
$ encapsule run registry.fedoraproject.org/fedora-toolbox:45 --home ~/tmp/home
$ encapsule run registry.fedoraproject.org/fedora-toolbox:45 --no-network
```

The first gets an empty, isolated shell. `-p .` shares only the current project folder. `--home <dir>` gives it a separate home folder you choose. `--no-network` cuts network access. `--sudo` adds passwordless sudo inside the container (off by default; works if the image has sudo). See `encapsule --help` for the rest.

> [!WARNING]
> Encapsule relabels shared folders for SELinux with `:z` (see the warning in section 1 and [08 SELinux](08-selinux.md), section 4). Run `-p .` only inside a project folder, never in `~` or a system folder. The same goes for `--home <dir>`: use a new, empty folder.

> [!CAUTION]
> The author calls the isolation "limited best effort" with no security warranty. It reduces accidents (a script reading your ssh keys); it is not a security boundary for hostile code.

Distrobox is a separate project; see [Related projects](../README.md#-related-projects).

## ✅ Verify

All **[🧪 tested]** unless noted.

```console
$ podman info --format '{{.Host.Security.Rootless}}'
$ podman --version
$ rpm -q podman-compose
$ podman compose version
$ systemctl --user status web.service
$ /usr/libexec/podman/quadlet -dryrun -user
```

Expect `true`, a version, `podman-compose-1.x`, a version line, `active (running)` for the Quadlet service (**[📖 docs-verified]**, only after section 4) and the generated unit text. A `curl -I localhost:8080` answering `HTTP/1.1 200 OK` proves the port mapping and the `:Z` mount. **[📖 docs-verified]**

## ⏪ Undo

Use only the parts you want to undo. **[📖 docs-verified]**

Removes the Quadlet service.

```console
$ systemctl --user stop web.service
$ rm ~/.config/containers/systemd/web.container
$ systemctl --user daemon-reload
```

Other pieces: stop linger, the socket and the timer; close the firewall port (the matching `--remove-port` is in [07 Firewall](07-firewalld.md), Undo); remove the packages and app.

```console
$ loginctl disable-linger $USER
$ systemctl --user disable --now podman.socket podman-auto-update.timer
$ sudo dnf remove podman-compose encapsule
$ flatpak uninstall io.podman_desktop.PodmanDesktop
```

<details>
<summary>Wipe all of Podman's data</summary>

> [!CAUTION]
> `podman system reset` deletes ALL your containers, images, volumes and networks. Your bind-mounted host folders are not touched.

```console
$ podman system reset
```

</details>

## 📚 Sources

- Podman docs (`run`, `-v` with `:z`/`:Z`, `info`, `auto-update`, `compose`): https://docs.podman.io/en/latest/markdown/podman-run.1.html , https://docs.podman.io/en/latest/markdown/podman-info.1.html , https://docs.podman.io/en/latest/markdown/podman-auto-update.1.html , https://docs.podman.io/en/latest/markdown/podman-compose.1.html
- Quadlet: `man podman-systemd.unit`
- podman-compose: https://github.com/containers/podman-compose
- Podman Desktop: https://podman-desktop.io/docs/installation/linux-install , https://flathub.org/apps/io.podman_desktop.PodmanDesktop
- Linger: https://www.freedesktop.org/software/systemd/man/loginctl.html
- Toolbox: https://containertoolbx.org/
- Encapsule: https://github.com/juhp/encapsule , https://docs.fedoraproject.org/en-US/release-notes/f45/ , https://computingforgeeks.com/encapsule-isolated-dev-containers-fedora/

🏠 [README](../README.md) · ⬅️ Previous: [🛠️ 11 C++ and VSCodium](11-cpp-vscodium.md) · Next: [💿 13 KVM](13-kvm.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
