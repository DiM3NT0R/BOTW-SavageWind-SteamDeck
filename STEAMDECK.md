# BOTW — Steam Deck Optimized Build (`SavageWindRecomp`)

Standalone Steam Deck (OLED / LCD, Zen 2 + RDNA 2, SteamOS) optimized build of [Revivedx/SavageWindRecomp](https://github.com/Revivedx/SavageWindRecomp).

> **No game files or proprietary binaries included.** You must supply your own legally dumped Switch copy of *The Legend of Zelda: Breath of the Wild* (v1.9.0) and run the official `--prepare` step once.

## Benchmarks (Steam Deck OLED, 15W TDP, Pure Native `1280×800`, No FSR, No FrameGen)

Real-world gameplay runs at **60–90 FPS** depending on the area and camera movement (`60–83 FPS` in the open world, **90 FPS** in shrines and menus). Controlled Great Plateau benchmark (`MainField/D-6`, 12:00 clear weather, ~4,300 draw calls/frame, `graphics_preset = 4`, `vsync = mailbox`, `frame_rate = 90`):

| Metric | Stock AppImage (`0.6.0-alpha.6`) | **Steam Deck `znver2` PGO+ThinLTO** | Delta |
|---|---:|---:|---:|
| **Great Plateau (static bench)** | `76.6 – 78.1` (avg **77.2**) | **`82.7 – 83.5`** (avg **83.2**) | **`+6.0 FPS` (`+7.8%`)** |
| **Open World (running / heavy areas)** | `~55 – 75 FPS` | **`~60 – 83 FPS`** | smoother pacing |
| **Shrines & Menus** | `90.0 FPS` | **`90.0 FPS` locked** | — |
| **CPU `exec` / frame** | `12.31 ms` | **`10.13 ms`** | **`-17.7%`** |
| **GPU / frame** | `10.87 ms` | **`10.51 ms`** | **`-3.3%`** |
| **Texture hash/upload (2s)** | `130 ms` (`175.7 MB`) | **`41 ms` (`0.7–4.0 MB`)** | **`-68%` CPU** |
| **Visual artifacts** | None | **None** | Verified |

## What's Optimized
- **Compiler:** `clang -O3 -march=znver2 -flto=thin` + PGO trained on Great Plateau open world, linked natively against SteamOS host libraries (zero bundled libs needed).
- **`exec.c`:** 2-way associative `gcopy` cache (`16384×2`) + `UUB_MAX=128`, direct in-place reads for immutable compiler constants (`cbuf k==1`) on unified iGPU memory, 2-way `SETC_TAB (16384)`, expanded texture descriptor memos (`8192` / `4096`), single-pass `stage_set()`, fast-path `is_attachment()` and `snap_mask` guards.
- **`textures.c`:** AVX2-vectorized `hash_full()` (64 bytes/iter) + reduced redundant re-hashing of static (`dynamic == 0`) textures.
- **Safe Vulkan flags (`botw.sh`):** `SAVAGEWIND_VK_SUBMIT_DRAWS=0`, `SAVAGEWIND_VK_DEDUP_ATTACHMENTS=1`, `SAVAGEWIND_VK_MEMORY_PRIORITY=1`.
- **Native Linux FSR 4.1.2 Lite (`fsr_api.cpp` + `device.c`):** Added Linux `dlopen("amd_fidelityfx_upscaler_vk.so")` and `shaderStorageImageWriteWithoutFormat` so users can optionally run **FSR 4.1.2 Lite (`FSR4L-i8` INT8)** natively on Linux without Proton/Wine (toggle live in-game via `View + Menu` → `Video → Upscaler`).

## Quick Install on Steam Deck
1. Extract `botw-steamdeck-v1.0.tar.gz` into your BOTW Savage Wind folder (where `data/savagewind` lives).
2. Run `./botw.sh` (or add `botw.sh` to Steam via `steamos-add-to-steam`).
3. *(Optional)* To enable **FSR 4.1.2 Lite**, run `./install-fsr4-lite.sh` inside a distrobox container (builds `lib/amd_fidelityfx_upscaler_vk.so` locally from AMD's official FidelityFX SDK v2.4.0 via `auz466/fsr4up-vk`).
4. *(Tip for Gaming Mode)* Since CPU load is ~18% lower, locking GPU Clock to `1300–1400 MHz` in Steam Deck Quick Access Menu (`•••`) can shift more of the 15W APU budget toward the GPU.
