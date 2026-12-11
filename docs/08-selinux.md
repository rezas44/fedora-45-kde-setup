# 🔒 08 SELinux

🏠 [README](../README.md) · ⬅️ Previous: [🔥 07 Firewall](07-firewalld.md) · Next: [🐚 09 Shells](09-shells.md) ➡️

Requires a finished [00 Preflight](00-preflight.md). Nothing here changes SELinux's default behaviour; it shows you how to read it and fix the rare denial.

## 🎯 What

Check that SELinux is enforcing, optionally add the `sealert` troubleshooter, and learn a short workflow for the day an app is blocked.

## 💡 Why

- SELinux puts a **label** on every file, process and port. The **policy** is a list of rules saying which process labels may touch which file labels.
- In **enforcing** mode, anything the policy does not allow is blocked and written to the audit log as an **AVC denial**. In **permissive** mode it is only logged. **Disabled** turns SELinux off.
- Fedora ships it enforcing, and it is invisible most of the time. When something breaks, the cause is usually a wrong file label, a feature switch (a **boolean**) that is off, or a service on a non-standard port. Each has a small, targeted fix.
- Do not disable it. It limits the damage if a network service or app is compromised. Disabling it leaves new files unlabeled, so turning it back on later needs a full relabel and a long boot. The usual trouble-shooting tool is permissive mode for one domain, not off.
- `sealert` and the desktop denial pop-ups (from `setroubleshoot`) are not installed by default on Fedora KDE. They are optional: the workflow below works without them using `ausearch`.

## 🔧 Steps

> [!NOTE]
> Every step starts with a read-only check and is safe to re-run. If the check shows the step is already done, skip the change.

### 1. Check the status

Shows the full state. Expect `SELinux status: enabled`, `Loaded policy name: targeted`, `Current mode: enforcing`. **[🧪 tested]**

```console
$ sestatus
```

Shows the mode in one word. Expect `Enforcing`. **[🧪 tested]**

```console
$ getenforce
```

Shows the label of each file. The third part of `user:role:type:level` is the one that matters most: the **type**, such as `user_home_t`. **[🧪 tested]**

```console
$ ls -Z ~
```

Shows your own label, and the label of a running program. Expect `unconfined_t`: most desktop apps run unconfined, and SELinux mainly confines services, which is why denials are rare on a desktop. **[🧪 tested]**

```console
$ id -Z
$ ps -eZ | grep -i firefox
```

### 2. Optional: install `setroubleshoot`

Shows whether it is installed. `package setroubleshoot is not installed` (and the same for `-server`) is the default on Fedora KDE. **[🧪 tested]**

```console
$ rpm -q setroubleshoot setroubleshoot-server
```

There are two packages, and the names are easy to mix up:

| Package | What you get |
| --- | --- |
| `setroubleshoot-server` | Terminal only: `sealert` (explains a denial in plain words and suggests a fix) and the background service that writes notices to the journal. No pop-ups. |
| `setroubleshoot` | The desktop part: the **SELinux Troubleshooter** app and `seapplet`, which shows a desktop notification for each new denial. It pulls in `setroubleshoot-server`, so this one package gives you both. |

Install `setroubleshoot`, not just `-server`. If you already installed only `setroubleshoot-server`, run the same command; it adds the desktop part. **[📖 docs-verified]**

```console
$ sudo dnf install setroubleshoot
```

The applet starts automatically at login through `/etc/xdg/autostart/sealertauto.desktop`, which Plasma honours. Log out and back in once, then check it is running. **[📖 docs-verified]**

```console
$ pgrep -a seapplet
```

Expect one line ending in `/usr/bin/seapplet`. No output means the applet isn't running: start it once by hand with `seapplet &`, or log out and back in again. You can also open **SELinux Troubleshooter** from the application menu at any time to browse past denials.

### 3. When something is blocked

> [!NOTE]
> Reading the audit log and the policy needs root, so most commands here use `sudo`. Without it they print nothing or fail with a permission error (for `semanage`: `SELinux policy is not managed or store cannot be accessed`). **[🧪 tested]**

Work down the list and stop at the first fix that works. Reproduce the problem right before step (1), so the denial is fresh.

1. **Find the denial.** Lists recent denials in readable form. Look for `denied { ... }`, the program (`comm=`), the target (`name=` or `path=`) and `scontext` / `tcontext` (source and target labels). No output means SELinux is probably not the cause. `-ts recent` covers the last 10 minutes; use `-ts boot` or `-ts today` to search wider. **[📖 docs-verified]**

   ```console
   $ sudo ausearch -m AVC -ts recent -i
   ```

   The same list from the journal, if you prefer it. **[📖 docs-verified]**

   ```console
   $ sudo journalctl -b -g 'avc:  denied'
   ```

   With `setroubleshoot` installed, this prints a readable report for each denial, with a suggested fix. Alternatively, `sudo journalctl -t setroubleshoot` shows the short notices. **[📖 docs-verified]**

   ```console
   $ sudo sealert -a /var/log/audit/audit.log
   ```

   Asks `audit2why` to explain the denial; it often names the boolean to switch. **[📖 docs-verified]**

   ```console
   $ sudo ausearch -m AVC -ts recent | sudo audit2why
   ```

2. **Wrong label on a file?** This is the most common cause, for example after you move files from your home folder. `mv` keeps the old label, `cp` takes the new folder's label. Resets the labels under a path to what the policy says they should be, and prints each change. Safe to re-run. Then reproduce the problem. **[📖 docs-verified]**

   ```console
   $ sudo restorecon -Rv /path/to/folder
   $ ls -Zd /path/to/folder
   ```

   > [!NOTE]
   > `chcon` also changes a label, but `restorecon` and relabels wipe it. Prefer step 3 for a lasting change.

3. **A non-standard location you chose?** If a service reads a folder the policy does not know (for example a web root in `/srv/mysite`), teach the policy once. First find a type to copy by looking at a similar standard path. **[📖 docs-verified]**

   ```console
   $ sudo semanage fcontext -l | grep '/var/www'
   ```

   Adds a rule that labels the folder and everything below it, then applies it. Replace `httpd_sys_content_t` and the path with yours. The rule survives relabels. **[📖 docs-verified]**

   ```console
   $ sudo semanage fcontext -a -t httpd_sys_content_t '/srv/mysite(/.*)?'
   $ sudo restorecon -Rv /srv/mysite
   $ ls -Zd /srv/mysite
   ```

   Check that the type is the one you set, then reproduce the problem.

4. **A feature toggle?** The policy ships about 370 booleans for optional behaviour (for example "let the web server connect to the network"). Lists the ones matching a word. No sudo needed. **[🧪 tested]**

   ```console
   $ getsebool -a | grep httpd
   ```

   Turns one on and keeps it across reboots (`-P`). Replace the name with the one `audit2why` or `sealert` gave you. **[📖 docs-verified]**

   ```console
   $ sudo setsebool -P httpd_can_network_connect on
   $ getsebool httpd_can_network_connect
   ```

   The check should print `on`. Then reproduce the problem.

5. **A service on a non-standard port?** Shows which ports a type may use, then adds yours. If the port already belongs to another type, the `-a` fails; use `-m` (modify) instead, but only if you know the other service does not need that port. **[📖 docs-verified]**

   ```console
   $ sudo semanage port -l | grep http_port_t
   $ sudo semanage port -a -t http_port_t -p tcp 8888
   $ sudo semanage port -l | grep 8888
   ```

   Then reproduce the problem.

6. **Still stuck?** Make just that one program's domain permissive: it is logged but no longer blocked, and everything else stays enforced. Use it to test, then report a bug to the package (the policy should be fixed upstream). Replace the domain with the `scontext` type from the denial (for example `httpd_t`). **[📖 docs-verified]**

   ```console
   $ sudo semanage permissive -a httpd_t
   $ sudo semanage permissive -l
   ```

   Denials still appear in `ausearch` while it is permissive, which is how you collect them for the bug report. Remove it afterwards: **[📖 docs-verified]**

   ```console
   $ sudo semanage permissive -d httpd_t
   ```

7. **`audit2allow`, last.** See the box below. Only for the rare case where nothing above fits and you understand the denial.

> [!WARNING]
> `sudo setenforce 0` switches the whole system to permissive until the next reboot. Use it only for one quick test: if the problem vanishes, SELinux is the cause, and you switch back at once with `sudo setenforce 1`. It is a diagnostic, never a fix. **[📖 docs-verified]**
>
> ```console
> $ sudo setenforce 0
> $ sudo setenforce 1
> ```

<details>
<summary>Advanced: a custom module with audit2allow</summary>

`audit2allow` turns recorded denials into a policy module that allows exactly them. It allows whatever was denied, including an attack that triggered the denial, so read the generated `.te` file before loading it. **[📖 docs-verified]**

> [!CAUTION]
> A module built from a log can grant far more than you intend, such as access to your whole home folder. Try steps 2 to 6 first. Never load a module you have not read, and never one you copied from a forum.

Builds `mypol.te` (readable) and `mypol.pp` (loadable) from the denials of one program. Replace `myapp` with its command name. `-ts recent` limits it to fresh denials, so reproduce the problem first. `--raw` keeps the log lines in the format `audit2allow` expects. **[📖 docs-verified]**

```console
$ sudo ausearch -m AVC -c 'myapp' -ts recent --raw | audit2allow -M mypol
$ cat mypol.te
$ sudo semodule -i mypol.pp
```

Hidden denials: some are silenced by `dontaudit` rules. If a denial is expected but missing, `sudo semodule -DB` turns those rules off so everything is logged, and `sudo semodule -B` turns them back on. **[📖 docs-verified]**

</details>

### 4. Containers: `:Z` and `:z`

Podman bind mounts (`-v host:container`) are blocked by default, because the host folder has a normal label and the container is confined. Add `:Z` to relabel the folder for that one container, or `:z` to share it between several. Chapter 11 covers Podman; this is the short version. **[📖 docs-verified]**

```console
$ mkdir -p ~/data
$ podman run --rm -v ~/data:/data:Z docker.io/library/alpine ls /data
$ ls -Zd ~/data
```

The folder must exist first, or the mount fails. The last command should show `container_file_t`.

> [!WARNING]
> `:Z` and `:z` relabel the real host folder to `container_file_t`. Use them only on a folder made for the container. Never on `$HOME`, `/home`, `/usr`, `/etc` or another shared or system folder: host apps lose access to it. For such a folder, `--security-opt label=disable` turns off SELinux separation for that one container only; do not use it with untrusted images. Undo: `restorecon -Rv <folder>`.

<details>
<summary>Full relabel (rarely needed)</summary>

You need this after SELinux was disabled for a while, or after labels were damaged on a large scale. It is not part of normal use, and it is not destructive. On an encrypted Btrfs laptop the next boot can take several minutes. **[📖 docs-verified]**

Schedules a full relabel for the next boot, then reboot. Run one of these, not both (`-F` also resets customizable labels). **[📖 docs-verified]**

```console
$ sudo fixfiles -F onboot
```

Or, as the alternative:

```console
$ sudo touch /.autorelabel
```

</details>

## ✅ Verify

SELinux is enforcing, with the targeted policy. **[🧪 tested]**

```console
$ getenforce
$ sestatus
```

Booleans can be read without root. **[🧪 tested]**

```console
$ getsebool -a | head -n 5
```

Home folders carry the expected labels (`user_home_t`, `audio_home_t` for `Music`). **[🧪 tested]**

```console
$ ls -Z ~
```

Optional, if you installed it: both packages should be listed, and the applet should be running after a fresh login. **[📖 docs-verified]**

```console
$ rpm -q setroubleshoot setroubleshoot-server
$ pgrep -a seapplet
```

## ⏪ Undo

Nothing is changed by the checks. To undo a fix from the workflow: **[📖 docs-verified]**

```console
$ sudo setsebool -P httpd_can_network_connect off
$ sudo semanage fcontext -d '/srv/mysite(/.*)?'
$ sudo restorecon -Rv /srv/mysite
$ sudo semanage port -d -t http_port_t -p tcp 8888
$ sudo semanage permissive -d httpd_t
$ sudo semodule -r mypol
$ sudo dnf remove setroubleshoot setroubleshoot-server
```

Use only the lines for what you did, with your own names.

## 📋 Cheat sheet

| Task | Command |
|---|---|
| Mode in one word | `getenforce` |
| Full status | `sestatus` |
| Show file / process labels | `ls -Z <path>` / `ps -eZ \| grep <name>` |
| Recent denials | `sudo ausearch -m AVC -ts recent -i` |
| Explain a denial | `sudo ausearch -m AVC -ts recent \| sudo audit2why` |
| Readable report (needs `setroubleshoot`) | `sudo sealert -a /var/log/audit/audit.log` |
| Fix a wrong label | `sudo restorecon -Rv <path>` |
| Permanent label for a custom folder | `sudo semanage fcontext -a -t <type> '<path>(/.*)?'` then `restorecon -Rv <path>` |
| Find a boolean | `getsebool -a \| grep <word>` |
| Set a boolean permanently | `sudo setsebool -P <name> on` |
| Allow a non-standard port | `sudo semanage port -a -t <type> -p tcp <port>` |
| One domain permissive / back | `sudo semanage permissive -a <domain>` / `-d <domain>` |
| Whole system permissive until reboot (test only) | `sudo setenforce 0` / `sudo setenforce 1` |
| Container bind mount | `podman run -v <dir>:<dir>:Z` (`:z` to share) |
| Full relabel at next boot | `sudo fixfiles -F onboot` |

## 📚 Sources

- Fedora Quick Docs, Getting started with SELinux: https://docs.fedoraproject.org/en-US/quick-docs/selinux-getting-started/
- Fedora Quick Docs, Troubleshooting SELinux: https://docs.fedoraproject.org/en-US/quick-docs/selinux-troubleshooting/
- Red Hat, Using SELinux (labels, booleans, `semanage`, `sealert`, troubleshooting): https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html/using_selinux/index
- Man pages: `sestatus`, `getenforce`, `setenforce`, `ausearch`, `audit2why`, `audit2allow`, `getsebool`, `setsebool`, `restorecon`, `semanage-fcontext`, `semanage-port`, `semanage-permissive`, `fixfiles`
- Podman bind mounts and `:z` / `:Z`: https://docs.podman.io/en/latest/markdown/podman-run.1.html

🏠 [README](../README.md) · ⬅️ Previous: [🔥 07 Firewall](07-firewalld.md) · Next: [🐚 09 Shells](09-shells.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
