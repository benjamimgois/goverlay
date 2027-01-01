<p align="center">
  <img width="320" height="225" alt="Goverlay" src="/data/goverlay_splash.png" />
</p>

<p align="center">
  <a href="https://github.com/benjamimgois/goverlay/releases">
    <img src="https://img.shields.io/github/v/release/benjamimgois/goverlay?color=4CAF50&label=Latest%20release&style=for-the-badge" alt="Latest release">
  </a>
  <a href="https://aur.archlinux.org/packages/goverlay-git">
    <img src="https://img.shields.io/aur/version/goverlay-git?color=1793d1&label=AUR&style=for-the-badge" alt="AUR version">
  </a>
  <a href="https://github.com/benjamimgois/goverlay/releases">
    <img src="https://img.shields.io/badge/AppImage-Stable-orange?style=for-the-badge&logo=linux" alt="AppImage stable">
  </a>
  <a href="https://github.com/benjamimgois/goverlay/blob/main/LICENSE">
    <img src="https://img.shields.io/github/license/benjamimgois/goverlay?color=2196f3&label=License&style=for-the-badge" alt="License">
  </a>
</p>

---

**Goverlay** is a modern Qt6 GUI for Linux gamers to configure performance overlays, post-processing shaders, upscalers, frame generation, and Proton tweaks—globally or per game—in a few clicks.

<img alt="Goverlay 2.0 overview with PasCube" src="/data/screenshots/0.webp" />

---

## Table of Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Installation](#installation)
- [Prerequisites](#prerequisites)
- [Building from Source](#building-from-source)
- [Uninstalling](#uninstalling)
- [Architecture & How It Works](#architecture--how-it-works)
- [Credits](#credits)
- [Donations](#donations)

---

## Features

- **Games & Per-Game Profiles:** Auto-detects Steam and non-Steam games (with **Bottles** support in the *Apply Configuration* dialog). Switch between Global and Game Mode with one-click launch command generation (`bgmod ... %command%`) and a non-blocking launch splash (`bgmod-splash`).
- **MangoHud + PasPlot:** Configure presets, layouts, and hardware metrics, and inspect benchmark logs directly in the integrated **PasPlot** viewer with summary cards and metric chips.
- **Unified Post-Processing:** Manage **vkBasalt** (including 3D `.cube`/`.png` LUTs), **vkSumi**, and native **ReShade** (32/64-bit Windows DLL deployment, shader packs, hotkey capture, and `d3dcompiler_47` automation) from a single tab.
- **Upscalers & Frame Generation:** Built-in setup and per-game configuration for **OptiScaler** (including official nightlies, custom FSR 4 builds, and `fakenvapi`), **DLSS-Enabler**, **DLSS-NR 0.0.9** (including RDNA3/4), **HelixSR 3.1**, **Lossless Scaling (`lsfg-vk`)**, **MAKO**, and **AFMF (`afmf-linux`)**.
- **Tweaks:** Streamlined Material Design 3 tab for Proton/Wine overrides, **Controllers**, **GE/ZLUDA** tweaks, custom launch arguments, and environment variables.
- **PasCube Vulkan Preview & Benchmark:** Real-time Vulkan preview powered by PasVulkan, featuring a Ray Tracing benchmark suite, community insights, hardware-isolated comparisons via **PasCubeDB**, and web run submission.

---

## Screenshots

<details>
<summary><strong>Click to view screenshots</strong></summary>

| | |
|---|---|
| <img src="/data/screenshots/1.webp" alt="MangoHud Presets" /><br>*MangoHud presets & layout configuration* | <img src="/data/screenshots/2.webp" alt="vkBasalt Post-Processing" /><br>*vkBasalt post-processing & 3D LUTs* |
| <img src="/data/screenshots/3.webp" alt="vkSumi Post-Processing" /><br>*vkSumi post-processing effects* | <img src="/data/screenshots/4.webp" alt="ReShade Shaders" /><br>*Native ReShade shader packs & hotkeys* |
| <img src="/data/screenshots/5.webp" alt="OptiScaler" /><br>*OptiScaler upscaling & fakenvapi* | <img src="/data/screenshots/6.webp" alt="Frame Generation" /><br>*Frame Generation (LSFG-VK, MAKO, AFMF, DLSS-NR & HelixSR)* |
| <img src="/data/screenshots/7.webp" alt="Launch Arguments" /><br>*Tweaks: Custom launch arguments* | <img src="/data/screenshots/8.webp" alt="Environment Variables" /><br>*Tweaks: Environment variables & overrides* |

</details>

---

## Installation

### Universal Packages

#### AppImage & Native Packages (`amd64` & `aarch64`) (Recommended)
Official **`.deb`** (Debian / Ubuntu), **`.rpm`** (Fedora), **AppImage**, and **tarball** builds for both `amd64` and `aarch64` are provided on the [Releases page](https://github.com/benjamimgois/goverlay/releases). On immutable distros like **SteamOS / Steam Deck** and **Bazzite**, the official AppImage is the recommended option — it includes built-in in-app auto-updates and optional first-launch Desktop menu and Steam Gaming Mode shortcut integration (with artwork):

```bash
chmod +x goverlay*.AppImage
./goverlay*.AppImage
```

#### Migrating from Flatpak
The Flatpak edition of Goverlay has been discontinued due to sandbox limitations. To move to the official AppImage:

1. Your shared tool configs (`~/.config/MangoHud`, `vkBasalt`, `vkSumi`, `lsfg-vk`) are picked up automatically.
2. Copy any per-game profiles/data from the old Flatpak sandbox:
   ```bash
   mkdir -p ~/.local/share/goverlay
   cp -a ~/.var/app/io.github.benjamimgois.goverlay/data/goverlay/. ~/.local/share/goverlay/
   ```
3. Uninstall the old Flatpak:
   ```bash
   flatpak uninstall --delete-data io.github.benjamimgois.goverlay
   ```

### Distributions

- **Debian / Ubuntu:** Download the `.deb` package (`amd64` or `aarch64`) from [Releases](https://github.com/benjamimgois/goverlay/releases).
- **Fedora:** Download the `.rpm` package (`amd64` or `aarch64`) from [Releases](https://github.com/benjamimgois/goverlay/releases).
- **Arch & derivatives:** `sudo pacman -S goverlay` (or `yay -S goverlay-git` from AUR)
- **openSUSE:** `sudo zypper install goverlay`
- **Solus:** `sudo eopkg it goverlay`

> [!IMPORTANT]
> **Fedora / Debian / Ubuntu users:** Official distribution repositories often ship outdated versions. Use the official `.deb` / `.rpm` release packages or the [AppImage](#appimage--native-packages-amd64--aarch64-recommended) instead.
>
> If your distro lacks `libqt6pas`, grab it from [David Bannon’s releases](https://github.com/davidbannon/libqt6pas/releases).

---

## Prerequisites

### Required
- [**`mangohud`**](https://github.com/flightlessmango/MangoHud) — Performance overlay
- [**`qt6pas`**](https://gitlab.com/freepascal.org/lazarus/lazarus/-/tree/main/lcl/interfaces/qt6/cbindings) — Qt6 bindings for Free Pascal / Lazarus
- [**`git`**](https://github.com/git/git) — Clones shader and component repositories
- [**`gamemode`**](https://github.com/FeralInteractive/gamemode) — Feral GameMode daemon
- **Nerd Fonts** — Sidebar and game badge glyphs

### Optional (Managed via Setup Wizard)
Goverlay includes a built-in **Setup Wizard** to install and update optional tools on demand:
- [**`vkBasalt`**](https://github.com/DadSchoorse/vkBasalt) / [**`vksumi`**](https://github.com/reakjra/vkSumi) — Vulkan post-processing
- **ReShade**, **OptiScaler**, **DLSS-NR**, **HelixSR**, **MAKO**, **AFMF**, [**`lsfg-vk`**](https://github.com/PancakeTAS/lsfg-vk) — Post-processing, upscaling, and frame generation
- [**`zenergy`**](https://github.com/BoukeHaarsma23/zenergy) — AMD CPU power metrics in MangoHud
- [**`protontricks`**](https://github.com/Matoking/protontricks) — Proton prefix helper

---

## Building from Source

### Build Dependencies

- **Free Pascal Compiler (FPC)** 3.2.0+ (`fpc` and `fpc-src`)
- **Lazarus IDE** with the **Qt6 widgetset** (provides `lazbuild`), or a Qt6-enabled Lazarus package
- **Qt6 bindings for Pascal** (`qt6pas`) and **Qt6 development libraries** (`qt6-base-dev` / `qt6-base`)
- **`make`** and **`git`**

Install them for your distribution:

```bash
# Arch / CachyOS / Manjaro
sudo pacman -S --needed base-devel fpc fpc-src lazarus-qt6 qt6pas qt6-base make git

# Debian / Ubuntu
sudo apt install fp-compiler fpc-source lazarus-qt6 qt6pas qt6-base-dev make git

# Fedora
sudo dnf install fpc fpc-src lazarus qt6pas qt6-qtbase-devel make git
```

Optional packages used by the integrated **PasCube** Vulkan preview/benchmark and at runtime:

```bash
# Arch / CachyOS
sudo pacman -S --needed sdl2-compat mesa glu hicolor-icon-theme clang
```

> `clang` is only needed if you have to rebuild `lzmadec_linux_x86_64.o`; a prebuilt object file is already included in the repository.

### Build

```bash
git clone https://github.com/benjamimgois/goverlay.git
cd goverlay
make
./start_goverlay.sh
```

`make` compiles `goverlay`, `pascube`, `bgmod`, `bgmod-uninstaller`, and `bgmod-splash`. The build uses `lazbuild --ws=qt6` by default; override it with `LAZBUILDOPTS` (e.g. `LAZBUILDOPTS="--lazarusdir=/usr/lib/lazarus --widgetset=qt6"`). To install system-wide:

```bash
sudo make install
goverlay
```

---

## Uninstalling

<details>
<summary><strong>Click to view manual uninstall instructions</strong></summary>

To completely remove Goverlay and every layer/runtime it downloaded or installed in your user directory:

### 1. Remove Goverlay

Run the command that matches how you installed Goverlay:

```bash
# Arch / CachyOS
sudo pacman -Rns goverlay

# Debian / Ubuntu
sudo apt remove goverlay

# Fedora
sudo dnf remove goverlay

# openSUSE
sudo zypper remove goverlay

# AppImage: simply delete the .AppImage file you downloaded

# Manual install from source (from the cloned repo)
sudo make uninstall
```

If you no longer have the cloned repo for a manual `sudo make install`:

```bash
sudo rm -f \
  /usr/local/bin/goverlay \
  /usr/local/libexec/goverlay \
  /usr/local/libexec/pascube \
  /usr/local/libexec/bgmod \
  /usr/local/libexec/bgmod-uninstaller \
  /usr/local/libexec/bgmod-splash \
  /usr/local/share/applications/io.github.benjamimgois.goverlay.desktop \
  /usr/local/share/metainfo/io.github.benjamimgois.goverlay.metainfo.xml \
  /usr/local/share/man/man1/goverlay.1 \
  /usr/local/share/icons/hicolor/*/apps/io.github.benjamimgois.goverlay.*
sudo rm -rf /usr/local/share/goverlay
```

### 2. Remove Vulkan / OpenGL layers and downloaded runtimes

```bash
# Implicit Vulkan layer manifests (user)
rm -f \
  ~/.local/share/vulkan/implicit_layer.d/vkPost.x86_64.json \
  ~/.local/share/vulkan/implicit_layer.d/vkPost.x86.json \
  ~/.local/share/vulkan/implicit_layer.d/vkBasalt.json \
  ~/.local/share/vulkan/implicit_layer.d/vkBasalt.x86.json \
  ~/.local/share/vulkan/implicit_layer.d/vksumi.json \
  ~/.local/share/vulkan/implicit_layer.d/vknemu.json \
  ~/.local/share/vulkan/implicit_layer.d/afmf-linux.json \
  ~/.local/share/vulkan/implicit_layer.d/VkLayer_LSFGVK*.json \
  ~/.local/share/vulkan/implicit_layer.d/VkLayer_LS_frame_generation.json \
  ~/.local/share/vulkan/implicit_layer.d/VkLayer_MAKO_*.json

# 64-bit and 32-bit shared libraries (.so)
rm -rf \
  ~/.local/lib/vkpost \
  ~/.local/lib32/vkpost \
  ~/.local/lib/vkpost-gl \
  ~/.local/lib/vkbasalt \
  ~/.local/lib32/vkbasalt \
  ~/.local/lib/afmf-linux \
  ~/.local/lib/helixsr

rm -f \
  ~/.local/lib/libafmf.so \
  ~/.local/lib/libVkLayer_vksumi.so \
  ~/.local/lib64/libVkLayer_vksumi.so \
  ~/.local/lib32/libVkLayer_vksumi.so \
  ~/.local/lib/libVkLayer_vknemu.so \
  ~/.local/lib64/libVkLayer_vknemu.so \
  ~/.local/lib32/libVkLayer_vknemu.so \
  ~/.local/lib/libVkLayer_LSFGVK_frame_generation.so \
  ~/.local/lib32/libVkLayer_LSFGVK_frame_generation.so \
  ~/.local/lib/liblsfg-vk-layer.so \
  ~/.local/lib/liblsfg-vk-layer.x86.so \
  ~/.local/lib32/liblsfg-vk-layer.so \
  ~/.local/lib/libVkLayer_MAKO_render.so \
  ~/.local/lib32/libVkLayer_MAKO_render.so \
  ~/.local/lib/libVkLayer_MAKO_spatial_scaling.so \
  ~/.local/lib32/libVkLayer_MAKO_spatial_scaling.so \
  ~/.local/lib/libmako-render.so \
  ~/.local/lib/libmako-render-scaling.so \
  ~/.local/lib32/libmako-render.so \
  ~/.local/lib32/libmako-render-scaling.so

# Helper binaries and desktop shortcuts
rm -f \
  ~/.local/bin/vkpost \
  ~/.local/bin/mako \
  ~/.local/bin/mako-launch \
  ~/.local/share/applications/mako.desktop \
  ~/.local/share/applications/mako-renderer.desktop \
  ~/Desktop/mako.desktop

# Downloaded runtimes & data (OptiScaler, ReShade, DLSS-Enabler, HelixSR, vkBasalt shaders, bgmod, logs)
rm -rf \
  ~/.local/share/goverlay \
  ~/.local/share/vkBasalt \
  ~/.local/share/lsfg-vk \
  ~/.local/share/mako-render \
  ~/.local/share/HelixSR
```

### 3. Remove user configuration and cache

```bash
rm -rf \
  ~/.config/goverlay \
  ~/.cache/goverlay \
  ~/.config/vkPost \
  ~/.config/vkBasalt \
  ~/.config/lsfg-vk \
  ~/.config/MangoHud

# Flatpak Steam mirrored configs (if applicable)
rm -rf \
  ~/.var/app/com.valvesoftware.Steam/config/MangoHud \
  ~/.var/app/com.valvesoftware.Steam/config/vkBasalt \
  ~/.var/app/com.valvesoftware.Steam/config/vkPost
```

> [!TIP]
> If you configured games in Steam, Lutris, or Heroic with the `bgmod` wrapper (`...bgmod %command%`), remove it from each game's launch options as well. You can also run `bgmod-uninstaller` beforehand to remove injected DLLs and restore original backups in game folders.

</details>

---

## Architecture & How It Works

<details>
<summary><strong>Technical details: How bgmod works, per-game XDG configs, and tech stack</strong></summary>

### How `bgmod` Works

```mermaid
flowchart TD
    A["Steam / Lutris / Heroic<br/>(bgmod &lt;game&gt; %command%)"] --> B["Load Per-Game Config<br/>(bgmod.conf, env vars, Wine DLL overrides)"]
    B --> C{"Detect Executable Type<br/>(skips intermediate launchers)"}
    C -->|"Native Linux ELF"| D["Skip DLL Injection<br/>Apply MangoHud, vkBasalt, vkSumi &amp; LSFG-VK"]
    C -->|"Windows EXE (Proton / Wine)"| E["Deploy 32/64-bit Plugins<br/>Copy OptiScaler, ReShade, DLSS-NR, HelixSR + backups"]
    D --> F["Launch Game + bgmod-splash<br/>Logs saved to ~/.local/share/goverlay/logs/"]
    E --> F
```

### Per-Game Config Architecture
When a game is selected, Goverlay switches to **Game Mode** and manages an isolated XDG-compliant config directory per game containing:
- `MangoHud.conf`
- `vkBasalt.conf`
- `vkSumi.conf`
- `OptiScaler.ini`
- `fakenvapi.ini`
- `bgmod.conf` and the `bgmod` wrapper binary

`bgmod` is a compiled Free Pascal binary replacing legacy bash scripts. It keeps game directories anti-cheat safe by storing logs in `/tmp/bgmod.log` and `~/.local/share/goverlay/logs/[Game Name]/`. To remove injected files and restore original backups, run `bgmod-uninstaller`.

### Tech Stack

| Component | Technology |
|---|---|
| Language | Free Pascal (ObjFPC mode) |
| GUI Framework | Lazarus LCL with Qt6 widgetset |
| Build System | `make` (wrapping `lazbuild` & `fpc`) |
| Preview / Benchmark | Integrated Vulkan demo (`pascube`, PasVulkan engine) |
| Game Wrapper | Compiled Free Pascal binaries (`bgmod`, `bgmod-uninstaller`, `bgmod-splash`) |

</details>

---

## Credits

Goverlay builds on the work of the Linux gaming and open-source community:

- **Overlay & Post-Processing:** [MangoHud](https://github.com/flightlessmango/MangoHud) (FlightlessMango), [vkBasalt](https://github.com/DadSchoorse/vkBasalt) (DadSchoorse), [vkSumi](https://github.com/reakjra/vkSumi) (reakjra), [ReShade Shaders](https://github.com/crosire/reshade-shaders)
- **Upscaling & Frame Generation:** [OptiScaler](https://github.com/optiscaler/OptiScaler) & [fakenvapi](https://github.com/optiscaler/fakenvapi), [DLSS-Enabler](https://github.com/artur-graniszewski/DLSS-Enabler) (Artur Graniszewski), [DLSSNR-RDNA3](https://github.com/saaaaaaaaaaaaaaaaaas/DLSSNR-RDNA3), [HelixSR](https://github.com/lonewolf0622/HelixSR), [MAKO](https://github.com/eugeniosegala/MAKO), [afmf-linux](https://github.com/serialexperimentslainnnn/afmf-linux) (serialexperimentslainnnn), [Decky-Framegen](https://github.com/xXJSONDeruloXx/Decky-Framegen) (xXJSONDeruloXx), [fgmod](https://github.com/FakeMichau/fgmod) (FakeMichau)
- **Built with:** [Lazarus IDE](https://www.lazarus-ide.org/) (Free Pascal + Qt6)

---

## Donations

If Goverlay has been useful to you, consider supporting its development ❤️

<a href='https://ko-fi.com/T6T8ERJJ7' target='_blank'><img height='36' style='border:0px;height:36px;' src='https://storage.ko-fi.com/cdn/kofi6.png?v=6' border='0' alt='Buy Me a Coffee at ko-fi.com' /></a>
<a href='https://www.paypal.com/cgi-bin/webscr?cmd=_s-xclick&hosted_button_id=Q5EYYEJ5NSJAU&source=url' target='_blank'><img height='36' style='border:0px;height:36px;' src='https://www.paypalobjects.com/en_US/i/btn/btn_donateCC_LG.gif' border='0' alt='Donate with PayPal' /></a>
