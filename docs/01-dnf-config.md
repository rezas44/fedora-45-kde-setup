# ⚡ 01 dnf configuration

🏠 [README](../README.md) · ⬅️ Previous: [🛫 00 Preflight](00-preflight.md) · Next: [🔄 02 Updates and firmware](02-update-firmware.md) ➡️

## 🎯 What

Two small changes to dnf5's main config file, `/etc/dnf/dnf.conf`: download more packages at once, and make Enter at the confirmation prompt mean "yes". This chapter runs before your first system update so that update already benefits.

## 💡 Why

- `max_parallel_downloads` defaults to 3. Raising it to 10 can speed up updates on a fast connection with many small packages. The gain is modest and not guaranteed. The maximum dnf accepts is 20; 10 stays well under it and is polite to mirrors.
- `defaultyes=True` makes a bare Enter answer the `Is this ok [y/N]` prompt with yes. You still see every prompt. This is not the same as `-y` / `assumeyes`, which skips prompts entirely, and this guide does not recommend that.

Settings deliberately **not** in the set:

- **`fastestmirror`** is omitted. It sorts mirrors by connection latency and overrides Fedora's own mirror ranking, which already accounts for your location. Low latency is not high bandwidth, and it adds a probe step to every metadata refresh. It is off by default; leave it off.
- **`deltarpm`** does not exist in dnf5. Delta RPMs were dropped from Fedora in F40 and dnf5 has no support for them. dnf5 still accepts the line (it shows up in `dnf --dump-main-config`), but it does nothing, so there is nothing to configure.
- **`best=True`** is not set. Fedora's default is `best=False`, so dnf can fall back to an older installable version. With `best=True`, an upgrade fails outright whenever the newest version cannot be installed.

## 🔧 Steps

> [!NOTE]
> Both setting commands edit `/etc/dnf/dnf.conf` and are safe to re-run: running them again just sets the same value. Do not append lines with `tee -a`; that duplicates them.

### 1. Check current values first

Shows the effective, merged values. Defaults on a clean system are `3` and `0`. **[🧪 tested]**

```console
$ dnf --dump-main-config | grep -E 'max_parallel_downloads|defaultyes'
```

### 2. Set the options

Sets the number of simultaneous downloads to 10. **[📖 docs-verified]**

```console
$ sudo dnf config-manager setopt max_parallel_downloads=10
```

Makes Enter at the prompt mean yes. **[📖 docs-verified]**

```console
$ sudo dnf config-manager setopt defaultyes=True
```

The relevant part of `/etc/dnf/dnf.conf` now looks like this. Other lines, such as `gpgcheck` or `installonly_limit`, depend on your install and can stay as they are.

```ini
[main]
max_parallel_downloads=10
defaultyes=True
```

### Example: the author's `dnf.conf`

This is the file on the machine this guide is tested on, X1 Carbon Gen 8. It goes beyond the two-option set above, so each extra line is explained below. Copy only what you understand and want.

```ini
# see `man dnf.conf` for defaults and possible options

[main]
gpgcheck=True
clean_requirements_on_remove=True
#best=True
skip_if_unavailable=False
defaultyes=True

# Speed & Network Optimizations
max_parallel_downloads=10
fastestmirror=True
#deltarpm=False
```

| Line | What it does | Note |
| --- | --- | --- |
| `gpgcheck=True` | Checks package signatures. | Already Fedora's default (`pkg_gpgcheck=True`). `gpgcheck` is the older dnf4 name that dnf5 still accepts. Harmless, but redundant. |
| `clean_requirements_on_remove=True` | Removing a package also removes dependencies nothing else needs. | Already the dnf5 default. Redundant. |
| `#best=True` | Commented out, so it has no effect. | Good: see why `best=True` is avoided above. |
| `skip_if_unavailable=False` | If any enabled repo can't be reached, dnf stops with an error instead of skipping that repo. | Overrides Fedora's default of `True`. Upside: you never update with a repo silently missing. Downside: one offline third-party repo (Chrome, VSCodium, a COPR) blocks every update until it's back or disabled. A deliberate choice; leave it out if you'd rather not be blocked. |
| `defaultyes=True` | Enter means yes. | Same as step 2. |
| `max_parallel_downloads=10` | 10 downloads at once. | Same as step 2. |
| `fastestmirror=True` | Picks mirrors by response time. | The author keeps it on. This guide still recommends leaving it off, for the reasons above; try both and keep whatever is faster for you. |
| `#deltarpm=False` | Commented out, no effect. | Fine: the option does nothing in dnf5 anyway. |

> [!TIP]
> `dnf --dump-main-config` shows the final merged values, which is the easiest way to see what a line actually changes. Fedora's own defaults live in `/usr/share/dnf5/libdnf.conf.d/20-fedora-defaults.conf`. Read them there, but never edit that file.

### Already have old settings?

Old blog posts often tell you to add `fastestmirror=True`, `deltarpm=False` or `best=True`. Check whether you have them. **[🧪 tested]**

```console
$ grep -nE '^(fastestmirror|deltarpm|best)' /etc/dnf/dnf.conf
```

No output means you are clean. If lines appear and you did not set them on purpose, remove them. Removing a line makes dnf use its default again. **[📖 docs-verified]**

```console
$ sudo dnf config-manager unsetopt fastestmirror deltarpm best
```

<details>
<summary>Advanced: other options and a drop-in file</summary>

`installonly_limit` (kernels kept, default 3, minimum 2), `keepcache` (keep downloaded RPMs, default off) and `countme` (anonymous per-repo counter) are fine at their defaults. Leave them alone.

dnf5 reads distro defaults from `/usr/share/dnf5/libdnf.conf.d/`, then drop-ins from `/etc/dnf/libdnf5.conf.d/*.conf`, and `/etc/dnf/dnf.conf` last, so `dnf.conf` wins. A drop-in such as `/etc/dnf/libdnf5.conf.d/50-local.conf` with a `[main]` block works too, but any same option in `dnf.conf` overrides it. Never edit files under `/usr/share`; package updates overwrite them.

</details>

## ✅ Verify

Same command as the check; expect the new values. **[🧪 tested]**

```console
$ dnf --dump-main-config | grep -E 'max_parallel_downloads|defaultyes'
```

Expect:

```text
defaultyes = 1
max_parallel_downloads = 10
```

You can also look at the file itself. **[🧪 tested]**

```console
$ grep -E 'parallel|defaultyes' /etc/dnf/dnf.conf
```

## ⏪ Undo

Removes both lines so dnf returns to its defaults (3 downloads, Enter means no). **[📖 docs-verified]**

```console
$ sudo dnf config-manager unsetopt max_parallel_downloads defaultyes
```

## 📚 Sources

- dnf5 configuration reference: https://dnf5.readthedocs.io/en/latest/dnf5.conf.5.html (or `man dnf5.conf`)
- `config-manager` plugin (`setopt`, `unsetopt`): https://dnf5.readthedocs.io/en/latest/dnf5_plugins/config-manager.8.html
- Changes from dnf4 (deltarpm): https://dnf5.readthedocs.io/en/latest/dnf5_changes_from_dnf4.7.html
- Fedora dropped delta RPMs: https://fedoraproject.org/wiki/Changes/Drop_Delta_RPMs

🏠 [README](../README.md) · ⬅️ Previous: [🛫 00 Preflight](00-preflight.md) · Next: [🔄 02 Updates and firmware](02-update-firmware.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
