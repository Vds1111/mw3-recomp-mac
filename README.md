# Call of Duty: Modern Warfare 3 — Static Recompilation (macOS Apple Silicon Port)

A native macOS (Apple Silicon `arm64`) port and launcher for the **Call of Duty: Modern Warfare 3 (Xbox 360)** static recompilation (`mw3-recomp`), running natively on **Metal via MoltenVK** without Wine, CrossOver, or virtual machines.

---

## Features Added for macOS

- **Native Apple Silicon (`arm64`) Runtime & Metal Rendering:** Built with Clang, Ninja, SDL3, and MoltenVK (`MVK_CONFIG_USE_METAL_ARGUMENT_BUFFERS=1`) with main-thread Cocoa presentation and `kSamplerCount` shader bindings fixed for Apple GPUs.
- **Native 4-Tab macOS Cocoa Launcher (`macos/mw3_launcher.swift`):**
  1. **Multiplayer & Bots:** Offline / System Link, Online Relay Server (`mw3.yassin.app`), LAN, Steam, Server Password, Manual or Auto Bots (`0–17`), Bot Difficulty (`Recruit`–`Veteran`), Bots Against Players, End-of-Match Map Vote, Voice Chat / Push-to-Talk, Cut Game Modes (`Arena`, `One-Flag CTF`, `Global Thermonuclear War`), and Host Match Physics (`Gravity`, `Move Speed`, `Jump Height`, `Unlimited Sprint`, `No Fall Damage`).
  2. **Cheats & Stats:** Non-destructive `MW2_UNLOCK_ALL` (all weapons, attachments, Gold/Marine/Winter camos, perks, titles, emblems, and 15 custom classes) plus safe `mpdata` CRC-32 save tools with automatic `.backup` creation.
  3. **Graphics & Presets:** Graphics Presets (`Automatic`, `Battery Saver`, `Balanced`, `Best Looking`), Render Scale (`1x` / `2x`), Dynamic 3D Scene Resolution, FOV (`65–110`), FPS Limit, Sun Shadows, MSAA, Anisotropic Filtering, Sharpening, Texture Budget, and Async Background Shader Compilation.
  4. **Mods, Maps, Camos & DLC:** Custom PC Maps (`MW2_CUSTOM_MAPS`), Custom Camo Packs (`camos/` + `animate-gold=1`), GSC Mods (`mods/`), and Xbox 360 DLC Package Folder (`MW2_DLC_DIR`).
- **Desktop Mouse & Keyboard Enhancements:**
  - **Single-Click Toggle ADS** on Right Mouse Button (automatically releases on Sprint or Reload).
  - **Dedicated Melee / Knife (`V` key)** bound to `BTN_RTHUMB` without triggering weapon swap.
- **Clean Save & Config Directory:** Automatically stores saves, `mpdata`, `.env`, `camos/`, and `dlc/` inside `Documents/MW3 Save`.

---

## Prerequisites

Install Xcode Command Line Tools and Homebrew dependencies on an Apple Silicon Mac (M1/M2/M3/M4):

```bash
xcode-select --install
brew install cmake ninja sdl3 molten-vk zstd lz4
```

---

## Game Files & Directory Layout

You must supply your own legally dumped Xbox 360 copy of **Call of Duty: Modern Warfare 3 (`415608CB`)**:

1. Place your decrypted `default_mp.xex` inside `mw3/tu0/default_mp.xex`.
2. Place your extracted Xbox 360 `.ff` and `.pak` FastFiles (`code_post_gfx_mp.ff`, `common_mp.ff`, map FastFiles, etc.) inside `mw2/game/`.
3. Optional: Place unextracted Xbox 360 LIVE/PIRS/STFS DLC packages (`415608CB`) inside `Documents/MW3 Save/dlc/`.
4. Optional: Place custom PNG camo packs (`pack.json`) inside `Documents/MW3 Save/camos/`.

---

## Building from Source

1. **Recompile & Build the Multiplayer Binary (`build.sh`):**
   ```bash
   TITLE=mp ./build.sh
   ```
   *(Automatically fetches dependencies, runs static recompilation on `mw3/tu0/default_mp.xex`, and compiles `build-mw3mp/mw3mp`.)*

2. **Package the Standalone `Modern Warfare 3.app` Bundle (`macos/build_app.sh`):**
   ```bash
   ./macos/build_app.sh
   ```
   *(Compiles `macos/mw3_launcher.swift`, bundles `mw3mp` + game files into `Modern Warfare 3.app`, and ad-hoc signs it for Apple Silicon.)*

---

## Controls

| Key / Input | Action |
| :--- | :--- |
| `WASD` / `Space` / `C` / `Ctrl` | Move / Jump / Crouch / Prone |
| `Left Click` / `Right Click` | Fire / **Toggle ADS** |
| `V` or `Middle Click` | **Melee / Knife** |
| `1` / `2` / `Mouse Wheel` | Switch Weapon |
| `R` / `E` / `G` / `Q` | Reload / Use / Frag / Tactical |

---

## Credits & Upstream

Based on the [`mw3-recomp`](https://github.com) and [`mw2-recomp`](https://github.com) static recompilation projects, ported to macOS Apple Silicon by **Vds1111**.
