# 🛠️ 11 C++ and VSCodium

🏠 [README](../README.md) · ⬅️ Previous: [🐍 10 Python with uv](10-python-uv.md) · Next: [🦭 12 Containers](12-containers.md) ➡️

Requires [02 Updates and firmware](02-update-firmware.md). The terminal settings in step 4 assume [09 Shells](09-shells.md).

## 🎯 What

Install a C++ compiler and build tools from Fedora, install the VSCodium editor, and connect the two, so you can write, build and debug a C++ program in one window.

## 💡 Why

| Tool | Job |
| --- | --- |
| `gcc-c++` | The GNU C++ compiler (`g++`) and the C++ standard library |
| `cmake` | Describes how to build a project, in one `CMakeLists.txt` file |
| `ninja-build` | Runs the build that CMake plans. Faster than `make` |
| `gdb` | Debugger for the terminal |
| `clang-tools-extra` | Holds `clangd`, which gives the editor completion, error checking and "go to definition" |

**VSCodium** is Visual Studio Code's open-source code, built without Microsoft's branding and telemetry. It gets extensions from [Open VSX](https://open-vsx.org) instead of Microsoft's marketplace. Microsoft's own C/C++ extension isn't there, so this chapter uses open alternatives: clangd, CMake Tools and CodeLLDB.

**Where it comes from:** Fedora doesn't package VSCodium, and there is no official COPR. The Flathub version runs in a sandbox that hides your system's compiler and shells. That leaves the RPM repo recommended on [vscodium.com](https://vscodium.com/#install).

> [!WARNING]
> That repo is run by one volunteer, not by Fedora or the VSCodium team. Its packages are signed, and step 2 shows how to check the key. If you'd rather not trust it, use the Flatpak and accept the sandbox's limits.

## 🔧 Steps

> [!NOTE]
> Every step starts with a read-only check and is safe to re-run. If the check shows the step is already done, skip the change.
>
> The C++ install, the example project, a `gdb` breakpoint and clangd were also tried in a clean Fedora 45 container. The steps inside the editor window were not.

### 1. C++ tools

Shows which tools you already have. "is not installed" means you need the next command. **[🧪 tested]**

```console
$ rpm -q gcc-c++ cmake ninja-build gdb clang-tools-extra
```

Installs them all from Fedora's repos. **[📖 docs-verified]**

```console
$ sudo dnf install gcc-c++ cmake ninja-build gdb clang-tools-extra
```

<details>
<summary>Why not the "C Development Tools and Libraries" group?</summary>

`sudo dnf group install c-development` also works, but it brings about 20 packages such as `autoconf`, `bison` and `flex`, and leaves out CMake, Ninja and clangd. Install it if you build older projects that use `./configure`.

</details>

### 2. The VSCodium repo

Shows whether the repo is already set up. Skip to step 3 if a line appears. **[🧪 tested]**

```console
$ dnf repolist | grep -i codium
```

Prints the fingerprint of the key that signs the packages, without importing it. **[🧪 tested]**

```console
$ curl -sL https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg | gpg --show-keys --with-fingerprint
```

Expect this fingerprint, owned by Pavlo Rudyi:

```text
1302 DE60 2318 89FE 1EBA  CADC 5467 8CF7 5A27 8D9C
```

Adds the repo as `/etc/yum.repos.d/vscodium.repo`, with signature checks on for both packages and repo data. vscodium.com shows a `tee << EOF` command instead; that form doesn't work in fish. **[📖 docs-verified]**

```console
$ sudo dnf config-manager addrepo --id=vscodium --set=name=VSCodium --set=baseurl=https://paulcarroty.gitlab.io/vscodium-deb-rpm-repo/rpms/ --set=gpgkey=https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg --set=gpgcheck=1 --set=repo_gpgcheck=1 --set=metadata_expire=1h --set=skip_if_unavailable=1
```

`skip_if_unavailable=1` means that if this one server is down, your Fedora updates still work, even with the stricter setting from [chapter 01](01-dnf-config.md).

### 3. Install VSCodium

Shows whether it's installed. **[🧪 tested]**

```console
$ rpm -q codium
```

Installs it. dnf asks before importing the signing key: compare the fingerprint with the one above, then accept. From now on, VSCodium updates with the rest of your system. **[📖 docs-verified]**

```console
$ sudo dnf install codium
```

### 4. Extensions and settings

Lists the extensions you have. **[🧪 tested]**

```console
$ codium --list-extensions
```

Installs the three C++ extensions, for your user only. **[📖 docs-verified]**

```console
$ codium --install-extension llvm-vs-code-extensions.vscode-clangd
$ codium --install-extension ms-vscode.cmake-tools
$ codium --install-extension vadimcn.vscode-lldb
```

| Extension | Adds |
| --- | --- |
| clangd | Completion, errors as you type, go to definition, formatting |
| CMake Tools | Configure and build from the editor |
| CodeLLDB | Breakpoints and stepping. It downloads its debugger from its GitHub page the first time it starts |

For Python from [chapter 10](10-python-uv.md), add `ms-python.python` the same way.

Open the settings file: press **Ctrl+Shift+P** and choose **Preferences: Open User Settings (JSON)**. Add these lines inside the outer `{ }`, with a comma between them and any lines already there. **[📖 docs-verified]**

```json
"terminal.integrated.defaultProfile.linux": "fish",
"terminal.integrated.fontFamily": "JetBrainsMono Nerd Font",
"cmake.generator": "Ninja",
"[cpp]": {
    "editor.formatOnSave": true
}
```

The first line makes fish the shell in the editor's terminal; leave it out if you use bash. The second shows the Starship icons correctly. The last part tidies C++ files each time you save.

### 5. Your first project

Creates the project folder and opens it. If VSCodium asks whether you trust the authors, answer yes: it's your own folder. **[📖 docs-verified]**

```console
$ mkdir -p ~/Projects/hello/.vscode
$ codium ~/Projects/hello
```

Create these three files in the editor.

`CMakeLists.txt` says what to build:

```cmake
cmake_minimum_required(VERSION 3.25)
project(hello LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

add_executable(hello main.cpp)
target_compile_options(hello PRIVATE -Wall -Wextra)
```

`CMAKE_EXPORT_COMPILE_COMMANDS` writes a file that tells clangd how each source file is compiled. Without it, clangd reports errors that aren't real. `-Wall -Wextra` turns on the compiler's useful warnings.

`main.cpp` is the program:

```cpp
#include <print>
#include <string>
#include <vector>

int main() {
    std::vector<std::string> tools{"g++", "CMake", "clangd"};
    for (const auto& tool : tools) {
        std::println("{} works", tool);
    }
}
```

`.vscode/launch.json` tells the debugger what to start:

```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Debug C++",
            "type": "lldb",
            "request": "launch",
            "program": "${command:cmake.launchTargetPath}",
            "cwd": "${workspaceFolder}"
        }
    ]
}
```

### 6. Build and debug in the editor

**[📖 docs-verified]**

1. Press **Ctrl+Shift+P** and run **CMake: Configure**. If it asks for a kit (a compiler), choose the one that starts with **GCC**.
2. Press **F7** to build. The result goes into the `build` folder.
3. Open `main.cpp` and click left of line 8 to set a breakpoint (a red dot).
4. Press **F5**. The program stops at line 8, and the left panel shows the value of `tool`. Press **F10** for the next line, or **F5** to continue.

## ✅ Verify

Prints the versions. **[📖 docs-verified]**

```console
$ g++ --version | head -1
$ cmake --version | head -1
$ clangd --version | head -1
$ codium --version | head -1
```

Builds and runs the project without the editor. Expect `g++ works`, `CMake works` and `clangd works`. **[📖 docs-verified]**

```console
$ cd ~/Projects/hello
$ cmake -S . -B build -G Ninja
$ cmake --build build
$ ./build/hello
```

<details>
<summary>If something doesn't work</summary>

- **"Does not match the generator used previously"**: the `build` folder came from another tool. Delete it and configure again. It only holds generated files.
- **clangd underlines `#include <print>` in red**: configure the project first (step 6.1), then press **Ctrl+Shift+P** and run **clangd: Restart language server**.
- **F5 does nothing**: CodeLLDB may still be downloading its debugger. Wait for the notification, then reload the window.
- **You use git**: add `build/` to the project's `.gitignore`.

</details>

## ⏪ Undo

Removes VSCodium and its repo. Your settings stay in `~/.config/VSCodium`, and your extensions in `~/.vscode-oss`. **[📖 docs-verified]**

```console
$ sudo dnf remove codium
$ sudo rm /etc/yum.repos.d/vscodium.repo
```

Removes the C++ tools. Read dnf's list before you confirm, in case something else needs one of them. **[📖 docs-verified]**

```console
$ sudo dnf remove gcc-c++ cmake ninja-build gdb clang-tools-extra
```

## 📚 Sources

- VSCodium install instructions: https://vscodium.com/#install
- VSCodium extensions and Open VSX: https://github.com/VSCodium/vscodium/blob/master/docs/extensions.md
- The RPM repo: https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo
- dnf5 `config-manager addrepo`: https://dnf5.readthedocs.io/en/latest/dnf5_plugins/config-manager.8.html
- CMake tutorial: https://cmake.org/cmake/help/latest/guide/tutorial/index.html
- clangd project setup: https://clangd.llvm.org/installation
- CMake Tools: https://github.com/microsoft/vscode-cmake-tools/blob/main/docs/README.md
- CodeLLDB manual: https://github.com/vadimcn/codelldb/blob/master/MANUAL.md

🏠 [README](../README.md) · ⬅️ Previous: [🐍 10 Python with uv](10-python-uv.md) · Next: [🦭 12 Containers](12-containers.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
