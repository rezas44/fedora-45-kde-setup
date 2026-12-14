# 🎨 14 Oxygen theme (optional)

🏠 [README](../README.md) · ⬅️ Previous: [🔐 13 Hardening](13-hardening.md)

Requires [02 Updates and firmware](02-update-firmware.md). You can do this chapter at any time after that.

## 🎯 What

Give the whole Plasma desktop the Oxygen look: windows, buttons, panel, icons, pointer, splash screen, sounds and terminal colours.

## 💡 Why

Oxygen was KDE's default look in the KDE 4 days: soft gradients, glowing highlights and detailed icons, instead of Breeze's flat style. KDE still maintains it for Plasma 6, and every part except the terminal colours comes from Fedora's own repos.

It has many parts, and one **global theme** sets most of them at once:

| | Part | Package | Set by the global theme? |
| :---: | --- | --- | :---: |
| 🖼️ | Global theme: Oxygen Dark, Oxygen Light | `plasma-oxygen` | – |
| 🔘 | Application style (buttons, menus, scroll bars) | `plasma-oxygen-qt6` | ✅ |
| 🪟 | Window decorations (title bars) | `plasma-oxygen` | ✅ |
| 📐 | Plasma style (panel, widgets) | `plasma-oxygen` | ✅ |
| 🌈 | Colours: Oxygen, Oxygen Cold, Oxygen Dark | `plasma-oxygen` | ✅ |
| 📁 | Icons | `oxygen-icon-theme` | ✅ |
| 🖱️ | Pointers: Black, Blue, White, Yellow, Zion | `oxygen-cursor-themes` | ✅ |
| 💦 | Splash screen | `plasma-oxygen` | ✅ |
| 🌄 | Wallpapers: Horos, Air | `plasma-oxygen` | ❌ step 3 |
| 🔔 | Sounds | `oxygen-sounds` | ❌ step 3 |
| 🔤 | Font: Oxygen-Sans | `oxygen-sans-fonts` | ❌ step 3 |
| 🐚 | Konsole colours | KDE Store | ❌ step 4 |

## 🔧 Steps

> [!NOTE]
> Every step starts with a read-only check and is safe to re-run. If the check shows the step is already done, skip the change.

### 1. Install

Shows which parts you already have. "is not installed" means you need the next command. **[🧪 tested]**

```console
$ rpm -q plasma-oxygen plasma-oxygen-qt6 oxygen-icon-theme oxygen-cursor-themes oxygen-sounds oxygen-sans-fonts
```

Installs everything, about 175 MB on disk. `plasma-oxygen` brings the application style, icons, pointers and sounds with it; only the font has to be named. Leave out `oxygen-sans-fonts` if you don't want the font. **[📖 docs-verified]**

```console
$ sudo dnf install plasma-oxygen oxygen-sans-fonts
```

### 2. Apply the global theme

Shows your current global theme. Write it down: you need it to go back. No output means you're on Fedora's default. **[🧪 tested]**

```console
$ kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage
```

Lists the global themes you can apply. `org.kde.oxygen` is the dark one, `org.kde.oxygenlight` the light one. **[🧪 tested]**

```console
$ plasma-apply-lookandfeel --list
```

> [!WARNING]
> A global theme replaces your current colours, icons, pointer, window decorations and splash screen. Apply it first, and make your own changes afterwards.

Applies Oxygen Dark to your user only. No `sudo`, and no group needed. **[📖 docs-verified]**

```console
$ plasma-apply-lookandfeel --apply org.kde.oxygen
```

For the light version, use `org.kde.oxygenlight` instead. Prefer the mouse? Use **System Settings → Global Theme**.

Log out and back in, so that every open app picks up the new style.

### 3. The parts the global theme leaves out

Set each one you want in System Settings. The search box finds the page by name. **[📖 docs-verified]**

| Part | Page in System Settings | Choose |
| --- | --- | --- |
| 🔔 Sounds | **System Sounds** | **Oxygen** (Plasma's default is Ocean) |
| 🔤 Font | **Fonts** | **Oxygen-Sans** |
| 🌄 Wallpaper | **Wallpaper** | **Horos** or **Air** |

> [!TIP]
> Oxygen-Sans covers few scripts besides Latin. For the rest, including Bengali, the system uses another font such as Noto. If you read such a script every day, keep Noto Sans as the main font.

You can swap any single part and keep the rest. The author, for example, uses Oxygen Dark with a Bibata pointer, the default font and the default sounds. Pointers are on the **Pointers** page.

### 4. Konsole colours

Konsole has its own colour schemes, which the global theme doesn't touch. Fedora has no package for this one, so it comes from the KDE Store, through Konsole's own downloader.

Shows whether you already have an Oxygen scheme. No output means you don't. **[🧪 tested]**

```console
$ find ~/.local/share/konsole -iname '*oxygen*'
```

**[📖 docs-verified]**

1. In Konsole: **Settings → Manage Profiles…**, select your profile (`Fish`, if you followed [chapter 09](09-shells.md)), then **Edit…**
2. **Appearance** page: press **Get New…**, search for `Oxygen Konsole Color Scheme` by apachelogger, and install it.
3. Select **Oxygen** in the list, then **OK**.

### 5. Fine-tuning (optional)

Oxygen has its own settings window for the style and the title bars: animations, the glow around the active window, shadows and button sizes. **[📖 docs-verified]**

```console
$ oxygen-settings6
```

Shows every button, tab and list in the Oxygen style in one window, which is handy for judging your changes. **[📖 docs-verified]**

```console
$ oxygen-demo6
```

<details>
<summary>What doesn't turn Oxygen</summary>

- **GTK apps** (Firefox, GIMP and similar) get the Oxygen icons, but their buttons stay Breeze. Fedora's `oxygen-gtk2` package only covers old GTK 2 apps.
- **Flatpak apps** can't see the system's Oxygen style, so they may look like Breeze.
- **The login screen** has its own settings, under **System Settings → Login Screen**.

</details>

## ✅ Verify

Prints the style, colours, icons and Plasma style in use. With Oxygen Dark you get `oxygen` (or `Oxygen`), `OxygenDark`, `oxygen` and `oxygen`. **[🧪 tested]**

```console
$ kreadconfig6 --file kdeglobals --group KDE --key widgetStyle
$ kreadconfig6 --file kdeglobals --group General --key ColorScheme
$ kreadconfig6 --file kdeglobals --group Icons --key Theme
$ kreadconfig6 --file plasmarc --group Theme --key name
```

Prints the window decoration. Expect `org.kde.oxygen`. **[🧪 tested]**

```console
$ kreadconfig6 --file kwinrc --group org.kde.kdecoration2 --key library
```

## ⏪ Undo

Go back first, and remove the packages second, so Plasma never looks for a theme that's gone.

Applies Fedora's own global theme. Use the name you wrote down in step 2 if you had another one. **[📖 docs-verified]**

```console
$ plasma-apply-lookandfeel --apply org.fedoraproject.fedora.desktop
```

Set sounds, font, wallpaper and Konsole colours back on the pages from steps 3 and 4. Then log out and back in.

Removes the packages. **[📖 docs-verified]**

```console
$ sudo dnf remove plasma-oxygen oxygen-icon-theme oxygen-cursor-themes oxygen-sounds oxygen-sans-fonts
```

## 📚 Sources

- Oxygen style, decorations, colours and pointers: https://invent.kde.org/plasma/oxygen
- Oxygen icons: https://invent.kde.org/frameworks/oxygen-icons
- Oxygen sounds: https://invent.kde.org/plasma/oxygen-sounds
- Fedora packages: https://packages.fedoraproject.org/pkgs/plasma-oxygen/ and https://packages.fedoraproject.org/pkgs/oxygen-fonts/oxygen-sans-fonts/
- Oxygen Konsole Color Scheme: https://store.kde.org/p/1220174
- `plasma-apply-lookandfeel --help`, and the theme's own defaults in `/usr/share/plasma/look-and-feel/org.kde.oxygen/contents/defaults`

🏠 [README](../README.md) · ⬅️ Previous: [🔐 13 Hardening](13-hardening.md)

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
