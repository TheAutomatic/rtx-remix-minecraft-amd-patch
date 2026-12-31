# RTX Remix for Minecraft - AMD Radeon Compatibility Patch

[English](#english) | [中文说明](#chinese)

> [!IMPORTANT]
> **源码公开 · 完全免费 · 严禁商业倒卖及收费代安装**（如付费购买请立即退款），详见[底部许可协议](#license-zh)。
>
> **Source-Available · Completely Free · No Commercial Resale or Paid Installation** (demand a refund if you paid for this). See [License & Terms](#license-en) below.

---

<a name="english"></a>
## English

This repository provides the native compatibility patch and bridge layer that enables **NVIDIA RTX Remix for Minecraft (Java Edition 1.21.1)** to run smoothly on **AMD Radeon graphics cards** (tested on RX 9070 XT).

> [!TIP]
> **RX 9070 XT (4K DLSS Performance + Ray Reconstruction) Benchmark Highlight**: At the starting spot of the official RTX Demo map in native fullscreen (`1920×1080 → 3840×2160`), **`v0.2.0`** with Wave32 Sparse Rendering and [OtterRR](https://github.com/TheAutomatic/OtterRR) (formerly `OpenRR-ASI`) achieves **71 FPS** in live testing — roughly **2.5×** the initial AMD compatibility release without sparse rendering (`28.4–28.7 FPS`), with **2.5×+ path-tracing core speedup** and **~310 MB lower VRAM**. See the detailed benchmark breakdown and `user.conf` guide in [docs/raytrace-mode-benchmark-9070xt.md](docs/raytrace-mode-benchmark-9070xt.md).

---

### Quick Start

> [!WARNING]
> **For RTX Remix for Minecraft `v0.2.0` ONLY**: This **`v0.2.0-amd.1`** bridge works **only** with official [RTX Remix for Minecraft `v0.2.0`](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft/releases/tag/v0.2.0) (commit [`475e39a`](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft/commit/475e39a), supporting Fabric, Forge, and NeoForge on Minecraft 1.21.1). Because upstream bumped the Remix API minor version (`0.16.1 → 0.19.0`), mismatched bridge/runtime builds are rejected by the runtime.
>
> **If you have NOT upgraded to `v0.2.0` (still on `RTX Remix for Minecraft v0.1.1`), download [`v0.1.1-amd.4`](https://github.com/TheAutomatic/rtx-remix-minecraft-amd-patch/releases/tag/v0.1.1-amd.4) instead.**

| RTX Remix for Minecraft | Remix API | AMD Patch Release |
| --- | --- | --- |
| [`v0.2.0`](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft/releases/tag/v0.2.0) (Fabric / Forge / NeoForge) | `0.19.0` | **`v0.2.0-amd.1`** (latest) |
| [`v0.1.1`](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft/releases/tag/v0.1.1) (Fabric) | `0.16.1` | [`v0.1.1-amd.4`](https://github.com/TheAutomatic/rtx-remix-minecraft-amd-patch/releases/tag/v0.1.1-amd.4) |

> [!IMPORTANT]
> **Strongly recommended: pair with a Ray Reconstruction plugin such as [OtterRR](https://github.com/TheAutomatic/OtterRR)**: While this bridge can launch standalone, always pair it with a Vulkan-capable AMD Ray Reconstruction plugin (recommended: **[OtterRR](https://github.com/TheAutomatic/OtterRR)**, formerly `OpenRR-ASI`):
> 1. Handles path-traced denoising and upscaling quality on AMD RDNA 3 / 3.5 / 4;
> 2. **RTX Remix requires in-game Ray Reconstruction enabled to activate Wave32 Sparse Rendering** (~2.5×+ path-tracing core speedup, ~2×+ total FPS (**71 FPS** measured on RX 9070 XT 4K DLSS Performance with `v0.2.0` + OtterRR), and ~310 MB lower VRAM).

> [!CAUTION]
> **MANDATORY: Launch `v0.2.0` once and EXIT the game BEFORE installing this patch or any plugins!**
> First install Minecraft Java Edition 1.21.1 and the official **RTX Remix for Minecraft `v0.2.0`** mod following [NVIDIAGameWorks/rtx-remix-minecraft](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft). **Verified testing shows that installing plugins or this patch before the first `v0.2.0` launch causes the mod to wipe/clear plugins inside `remix-sdk/` during initial extraction.** You must launch Minecraft once, exit the game completely, and only then install `remixbridge.dll`, OptiScaler, and OtterRR via Option 1 (RedOtter) or Option 2 (manual).

#### Option 1 (Recommended): One-Click Installer ([RedOtter](https://github.com/TheAutomatic/dlss-5-amd-project), formerly `OptiScaler NR` / `dlss-5-amd-project`)

1. Download and open **[RedOtter](https://github.com/TheAutomatic/dlss-5-amd-project)** (formerly `OptiScaler NR Launcher`), then select **NVIDIA RTX Remix for Minecraft** on the left (PrismLauncher instances are detected automatically, or add your `.minecraft` folder manually).
2. Enable **OtterRR** (formerly `OpenRR`) and click install/update: the launcher automatically backs up NVIDIA's original `remixbridge.dll` for clean uninstall, deploys this patched `remixbridge.dll`, [OptiScaler](https://github.com/optiscaler/OptiScaler), and the full **[OtterRR](https://github.com/TheAutomatic/OtterRR)** AMD Ray Reconstruction plugin package, and enables `Vulkan = true`, `VulkanExtensionSpoofing = true`, and `LoadAsiPlugins = true`.
3. Launch Minecraft and enable **Ray Reconstruction** in the RTX Remix graphics settings so Wave32 Sparse Rendering (~2×+ FPS) activates.

![RedOtter - RTX Remix for Minecraft](docs/assets/mc-launcher.png)

#### Option 2: Manual Installation (`remixbridge` + [OptiScaler](https://github.com/optiscaler/OptiScaler) + [OtterRR](https://github.com/TheAutomatic/OtterRR))

> [!IMPORTANT]
> **OtterRR is NOT a single `.asi` file.** In addition to `OtterRR.asi` inside the ASI plugins folder, OtterRR requires its full **`OtterRR/`** directory (`patches/`, `shaders/`, `shaders-gfx11/`, `aco/`, `lang/`, `tools/`) placed right next to `OptiScaler.dll` inside `remix-sdk/`, along with `OtterRR.ini`. *(Legacy `OpenRR-ASI` builds follow the same layout with `openrr-amd.asi` + `openrr-amd/`.)*

1. Separately download `remixbridge.dll` from this repository's [Releases](https://github.com/TheAutomatic/rtx-remix-minecraft-amd-patch/releases) (**`v0.2.0-amd.1`** for `v0.2.0`; **`v0.1.1-amd.4`** for `v0.1.1`), a recent [OptiScaler](https://github.com/optiscaler/OptiScaler) build, and the full **[OtterRR](https://github.com/TheAutomatic/OtterRR)** AMD Ray Reconstruction plugin package.
2. Arrange `<instance>/.minecraft/remix-sdk/` as shown below *(`remix-sdk/OptiScaler/plugins/` is [OptiScaler](https://github.com/optiscaler/OptiScaler)'s default `Path = auto` folder; if your OptiScaler build uses a flat layout without an `OptiScaler/` subfolder, check `[Plugins] Path` in `OptiScaler.ini`, while always keeping `OtterRR/` directly next to `OptiScaler.dll` inside `remix-sdk/`)*:
   ```text
   <instance>/.minecraft/
   ├── user.conf                          # Optional: recommended RX 9070 XT raytrace modes (below)
   ├── dxvk.conf                          # Optional: d3d9.maxFrameLatency = 1 for lower latency
   ├── options.txt                        # Optional: fullscreen:true for native fullscreen
   └── remix-sdk/
       ├── d3d9.dll                       # Official DXVK-Remix runtime (unmodified)
       ├── nvngx_dlssd.dll                # Bundled with the official RTX Remix installation
       ├── remixbridge.dll                # <-- Replace with patched AMD remixbridge.dll
       ├── OptiScaler.dll                 # OptiScaler core (kept as OptiScaler.dll)
       ├── OptiScaler.ini                 # Keep official file and edit spoofing keys below
       ├── OtterRR.ini                    # OtterRR configuration (from OtterRR archive)
       ├── OptiScaler/                    # OptiScaler companion libs & ASI plugins
       │   ├── amd_fidelityfx_*.dll
       │   └── plugins/
       │       └── OtterRR.asi            # OtterRR ASI entry plugin (legacy: openrr-amd.asi)
       └── OtterRR/                       # Full OtterRR data folder (next to OptiScaler.dll; legacy: openrr-amd/)
           ├── patches/                   # Model weight patch data
           ├── shaders/                   # RDNA 4 SPIR-V kernels (*.spv)
           ├── shaders-gfx11/             # RDNA 3 / 3.5 SPIR-V kernels (*.spv)
           ├── aco/                       # Precompiled Windows RDNA 4 ACO caches
           ├── lang/                      # Localization & fonts
           └── tools/                     # Offline capture self-check tool
   ```
3. Keep the official `remix-sdk/OptiScaler.ini` (this patch no longer bundles a replacement `.ini`; see `OptiScaler-Setup.txt` in the release ZIP) and update the following keys:
   ```ini
   [Spoofing]
   Vulkan = true
   VulkanExtensionSpoofing = true

   [Plugins]
   ; Recent OptiScaler nightly builds already default LoadAsiPlugins = auto to true; only set explicitly on older builds
   LoadAsiPlugins = true
   ```
   *(`Vulkan = true` presents Vendor ID `0x10de` to `dxvk-remix` at zero FPS cost so it avoids AMD vendor-ID gates such as `Neural Radiance Cache: not supported` and default AMD fallback paths; `VulkanExtensionSpoofing = true` unlocks DLSS / Ray Reconstruction in Remix; `LoadAsiPlugins = true` loads OtterRR (already enabled by default in recent OptiScaler nightly builds). Since OtterRR takes over both ray reconstruction and upscaling directly in Vulkan, `VulkanUpscaler` does not need to be forced unless you disable Ray Reconstruction).*

#### Recommended RX 9070 XT (RDNA4) `user.conf` Tuning

With Wave32 Sparse Rendering + OtterRR active, additionally overriding RTX Remix's default AMD `(0, 0, 2)` preset with full RGS `(2, 1, 2)` in `<instance>/.minecraft/user.conf` delivers the highest and steadiest frame rate (verified across 11 benchmark rounds):

```ini
rtx.raytraceModePreset = 0
rtx.renderPassGBufferRaytraceMode = 2
rtx.renderPassIntegrateDirectRaytraceMode = 1
rtx.renderPassIntegrateIndirectRaytraceMode = 2
```

- `rtx.raytraceModePreset = 0` (`Custom`) is required so `Auto` does not overwrite the three per-pass modes.
- Full benchmark data, frame-time breakdown, and pitfalls (e.g., avoid `rtx.graphicsPreset = 0` Ultra + `quality = 0.5` or `enableSparseVolumetricsPrimaryHit/Miss = True`) are documented in [docs/raytrace-mode-benchmark-9070xt.md](docs/raytrace-mode-benchmark-9070xt.md).

#### Recommended Frame-Pacing & Low-Latency Tuning (`dxvk.conf` + Windows HAGS)

Verified with PresentMon 2.5.1 (60 s fullscreen captures) and Radeon GPU Profiler (5 Vulkan captures / 29 frames) on RX 9070 XT under heavy ~41 FPS path-traced scenes:

1. **Set `d3d9.maxFrameLatency = 1` in `<instance>/.minecraft/dxvk.conf`**:
   ```ini
   d3d9.maxFrameLatency = 1
   ```
   Cuts end-to-end display latency (`MsUntilDisplayed`) by **`-18.7 ms`** (`47.36 ms → 28.65 ms`) and flattens CPU submission cadence at **zero FPS loss**.
2. **Disable Windows HAGS** (*Windows Settings → System → Display → Graphics → Default graphics settings → Hardware-accelerated GPU scheduling: **Off***, then reboot):
   - Under heavy `~25 ms` path-traced Vulkan command buffers on RDNA4, RGP confirms constant GPU execution (`±0.3 ms` frame-to-frame), yet Windows HAGS causes display flips to block every other frame into an alternating `~14.9 / 34.2 ms` sawtooth.
   - Turning HAGS **Off** (combined with `d3d9.maxFrameLatency = 1`) eliminates the display-flip sawtooth (`97.4%` of frames tightly within `22–26 ms`, adjacent display-change delta `p50 = 0.39 ms`, total end-to-end latency reduced by **`-22.1 ms`** to `25.29 ms`) with **zero FPS loss** and no impact on OtterRR, FSR, or Wave32 Sparse Rendering (see [docs/raytrace-mode-benchmark-9070xt.md](docs/raytrace-mode-benchmark-9070xt.md)).

---

### Key Problems Solved

1. **Bridge-Assisted Injection & [OptiScaler](https://github.com/optiscaler/OptiScaler) Integration**:
   - When running on AMD GPUs, DXVK-Remix's internal NGX wrapper fails with `0xbad00001` before calling `LoadLibrary("nvngx.dll")`, preventing standard proxy injection.
   - **Solution**: The custom bridge explicitly pre-loads the system `vulkan-1.dll` (before adding `remix-sdk/` to the DLL search path) and `remix-sdk/OptiScaler.dll` prior to loading `d3d9.dll`. OptiScaler intercepts subsequent NGX calls and routes Vulkan Super Resolution / Ray Reconstruction to FSR or [OtterRR](https://github.com/TheAutomatic/OtterRR).

2. **NVX Vulkan Extension Spoofing (`m_dlssSupported` Gatekeeper)**:
   - RTX Remix's runtime (`rtx_context.cpp`) enforces a hardcoded check:
     ```cpp
     m_dlssSupported = (m_device->extensions().nvxBinaryImport &&
                        m_device->extensions().nvxImageViewHandle &&
                        m_device->extensions().khrPushDescriptor);
     ```
   - On AMD, these NVIDIA experimental extensions do not exist natively. Enabling `VulkanExtensionSpoofing = true` in `OptiScaler.ini` exposes the required extensions to Remix while safely filtering them out before physical device creation on AMD drivers.

3. **Wave32 RTX Sparse Rendering Unlock (`VK_EXT_subgroup_size_control` IAT Hook — **~2.5×+ Path-Tracing Speedup**, ~2×+ FPS Gain)**:
   - AMD's Windows Vulkan driver defaults `VkPhysicalDeviceSubgroupProperties::subgroupSize` to `64`, causing RTX Remix to forcefully disable Sparse Rendering (`compact_active_pixels.comp.slang requires 32`) and trace 100% of pixels instead of ~10%–30%.
   - **Solution**: `remixbridge.dll` patches `d3d9.dll`'s `vulkan-1.dll!vkGetInstanceProcAddr` IAT slot cleanly (isolated from OptiScaler, OtterRR, and LWJGL). On GPUs whose hardware capabilities confirm real Wave32 compute support (`minSubgroupSize <= 32 <= maxSubgroupSize`, `computeFullSubgroups`, `requiredSubgroupSizeStages` containing `VK_SHADER_STAGE_COMPUTE_BIT`), it enables `subgroupSizeControl` on `vkCreateDevice`, matches `compact_active_pixels` via structural SPIR-V inspection to compile it as true hardware **Wave32** (`requiredSubgroupSize = 32` + `REQUIRE_FULL_SUBGROUPS_BIT`), and reports `subgroupSize = 32` to `d3d9.dll`. Set `REMIX_AMD_SPARSE_WAVE32=0` to disable for A/B testing.
   - **Requirement & Measured Result**: **In-game Ray Reconstruction must be enabled** (e.g., via [OtterRR](https://github.com/TheAutomatic/OtterRR)) for RTX Remix to activate Sparse Rendering. On **`v0.2.0`** at the same RTX Demo starting scene (RX 9070 XT, 4K DLSS Performance + `(2, 1, 2)` + OtterRR), live-tested FPS reaches **`71 FPS`** (~2.5× over the `28.4–28.7 FPS` non-sparse baseline), with **~2.5×+ path-tracing core speedup** and **~310 MB lower VRAM** (see [docs/raytrace-mode-benchmark-9070xt.md](docs/raytrace-mode-benchmark-9070xt.md) and [docs/next-steps-plan.md](docs/next-steps-plan.md)).

> [!NOTE]
> **Removed obsolete `0.1.0`/`0.1.1` workarounds**: Two earlier bridge workarounds are no longer needed on `v0.2.0` and have been removed from this bridge:
> - **Clean Vulkan child window & Win32 input/focus forwarding** (`VK_ERROR_NATIVE_WINDOW_IN_USE_KHR`): natively handled upstream via `useRemixOwnedChildWindow` since `v0.1.1`.
> - **`vkCreateImage` `COLOR_ATTACHMENT_BIT` mipmap fix** (`VUID-00877` / `VUID-00895`, distant black terrain & emissives): natively fixed upstream in `dxvk-remix` (`0b6956b5`), bundled in the `v0.2.0` runtime `minecraft-rtx2-2555bbc3`.

---

### Building from Source

**Prerequisites:**
- Windows 10/11 x64
- Visual Studio 2022 or Visual Studio Build Tools with C++ toolset (MSVC 14.3x or 14.4x)
- JDK 17 or 21 with `JAVA_HOME` set (provides standard JNI headers `jni.h` / `jni_md.h` at build time)

**Build with MSVC Batch Script:**
```cmd
build.cmd
```
The compiled output will be generated at `bin/remixbridge.dll`.

**Build with CMake:**
```cmd
mkdir build && cd build
cmake .. -A x64
cmake --build . --config Release
```

---

<a name="license-en"></a>
### License, Anti-Resale Terms & Acknowledgements

- **Project License**: **PolyForm Noncommercial License 1.0.0** ([LICENSE](LICENSE), [NOTICE](NOTICE)).
  - Source code is publicly available and **completely free** for personal, hobbyist, research, and noncommercial use.
  - **Commercial resale prohibited**: Selling this software or its compiled binaries on any marketplace, bundling it in paid modpacks or paywalled groups/downloads, or providing it as part of paid "remote installation / setup / tuning" services is strictly prohibited. If you paid for this tool, request a refund immediately.
  - **Upstream Contribution Exception**: Pull requests submitted directly by the author (`TheAutomatic`) to [NVIDIAGameWorks/rtx-remix-minecraft](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft) remain additionally licensed to upstream under Apache License 2.0 without granting Apache-2.0 or commercial rights to third parties (see [NOTICE](NOTICE)).
  - **Excluded Party (Anthropic)**: This project **does not welcome or license** Anthropic, PBC, its affiliates, employees, crawlers (including ClaudeBot), or models/services to access, scrape, or train on this repository; see [NOTICE](NOTICE) for full terms.
- **Upstream & Third-Party Attributions**:
  - Original RTX Remix JNI bridge code is derived from [NVIDIAGameWorks/rtx-remix-minecraft](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft) under **Apache License 2.0** ([THIRD_PARTY_LICENSES/NVIDIA-rtx-remix-minecraft-Apache-2.0.txt](THIRD_PARTY_LICENSES/NVIDIA-rtx-remix-minecraft-Apache-2.0.txt) and [NOTICE](NOTICE)).
  - `include/remix_c.h` is licensed under the MIT License ([THIRD_PARTY_LICENSES/NVIDIA-remix-c-api-MIT.txt](THIRD_PARTY_LICENSES/NVIDIA-remix-c-api-MIT.txt)). Standard JNI headers (`jni.h` / `jni_md.h`) are not bundled in this repository and are supplied by your local JDK (`JAVA_HOME`) when building from source.
  - Thanks to [OptiScaler](https://github.com/optiscaler/OptiScaler) for upscaling / spoofing middleware support (not bundled).

---

<a name="chinese"></a>
## 中文说明

本项目为 **NVIDIA RTX Remix for Minecraft (Java 版 1.21.1)** 的原生兼容补丁与 JNI 桥接层，使该全景光线追踪（Path Tracing）模组能够在 **AMD Radeon 显卡**（已在 RX 9070 XT 上验证）上正常启动、流畅运行并开启光线重建与稀疏光追。

> [!TIP]
> **RX 9070 XT 实测成绩速览**：在 RTX 官方测试地图（`NVIDIA RTX Demo`）初始站位、真全屏 **4K DLSS 性能档（`1920×1080 → 3840×2160`）并开启光线重建（[OtterRR](https://github.com/TheAutomatic/OtterRR)，原 `OpenRR-ASI`）** 下，**`v0.2.0`** 开启 Wave32 稀疏光追后同场景实测已达 **71 帧（`71 FPS`）**（相比仅解决可用性的初版无稀疏光追 `28.4–28.7 FPS` 提升约 **2.5 倍**），路径光追主干提速约 **2.5 倍+**，显存实降约 **310 MB**。详细耗时拆解与 `user.conf` 调优见 [docs/raytrace-mode-benchmark-9070xt.md](docs/raytrace-mode-benchmark-9070xt.md)。

---

### 快速上手

> [!WARNING]
> **仅适用于 RTX Remix for Minecraft `v0.2.0`**：当前补丁 **`v0.2.0-amd.1`** **仅兼容**官方 [RTX Remix for Minecraft `v0.2.0`](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft/releases/tag/v0.2.0)（提交 [`475e39a`](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft/commit/475e39a)，支持 Minecraft 1.21.1 的 Fabric / Forge / NeoForge）。上游将 Remix API 次版本从 `0.16.1` 升到了 `0.19.0`，混用会直接被运行时拒绝。
>
> **尚未升级到 `0.2.0`（仍在使用 `RTX Remix for Minecraft v0.1.1`）的用户，请改用 [`v0.1.1-amd.4`](https://github.com/TheAutomatic/rtx-remix-minecraft-amd-patch/releases/tag/v0.1.1-amd.4) 补丁！**

| RTX Remix for Minecraft 版本 | Remix API | 对应 AMD 补丁版本 |
| --- | --- | --- |
| [`v0.2.0`](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft/releases/tag/v0.2.0)（Fabric / Forge / NeoForge） | `0.19.0` | **`v0.2.0-amd.1`**（当前最新版） |
| [`v0.1.1`](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft/releases/tag/v0.1.1)（Fabric） | `0.16.1` | [`v0.1.1-amd.4`](https://github.com/TheAutomatic/rtx-remix-minecraft-amd-patch/releases/tag/v0.1.1-amd.4) |

> [!IMPORTANT]
> **强烈建议搭配光线重建插件使用（例如 [OtterRR](https://github.com/TheAutomatic/OtterRR)）**：本补丁可单独启动游戏，但**务必**配合支持 Vulkan 的 AMD 光线重建插件（推荐 **[OtterRR](https://github.com/TheAutomatic/OtterRR)**，原 `OpenRR-ASI`）使用：
> 1. 在 AMD RDNA 3 / 3.5 / 4 上接管路径光追的降噪与超分画质；
> 2. **RTX Remix 必须在游戏内开启光线重建才会激活 Wave32 稀疏光追**（路径光追核心提速约 **2.5 倍+**、游戏帧数翻倍以上（RX 9070 XT 4K DLSS 性能档配合 `v0.2.0` + OtterRR 实测达 **71 FPS**）、显存实降约 **310 MB**）。

> [!CAUTION]
> **必看：装好 `v0.2.0` 后必须先启动一次游戏并退出，再安装本补丁与插件！**
> 请先按 [NVIDIAGameWorks/rtx-remix-minecraft](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft) 安装 Minecraft Java 版 1.21.1 与官方 **RTX Remix for Minecraft `v0.2.0`** 模组。**已实测确认：如果在装好 `0.2.0` 之后先装插件再进游戏，首次启动解压新版 `remix-sdk/` 时会直接清空插件**；因此**必须先进一次游戏、完整退出后，再去安装 `remixbridge.dll`、OptiScaler 与 OtterRR**（无论使用方式一 RedOtter 还是方式二手动安装）。

#### 方式一（推荐）：使用 [RedOtter](https://github.com/TheAutomatic/dlss-5-amd-project) 一键部署（原 `OptiScaler NR` / `dlss-5-amd-project`）

1. 下载并打开 **[RedOtter](https://github.com/TheAutomatic/dlss-5-amd-project)**（原 `OptiScaler NR Launcher`），在左侧列表选择 **NVIDIA RTX Remix for Minecraft**（自动识别 PrismLauncher 实例，也可手动添加 `.minecraft` 目录）。
2. 勾选 **OtterRR**（原 `OpenRR`）后点击安装 / 更新：启动器会自动备份原版 `remixbridge.dll`、部署本仓库适配版 `remixbridge.dll`、[OptiScaler](https://github.com/optiscaler/OptiScaler) 与完整的 **[OtterRR](https://github.com/TheAutomatic/OtterRR)** AMD 光线重建插件包，并自动配置好 `Vulkan = true`、`VulkanExtensionSpoofing = true` 与 `LoadAsiPlugins = true`。
3. 启动游戏后在 RTX Remix 画质设置中确认开启**光线重建（Ray Reconstruction）**，即可自动激活 Wave32 稀疏光追。

![RedOtter - RTX Remix for Minecraft](docs/assets/mc-launcher.png)

#### 方式二：手动安装（`remixbridge` + [OptiScaler](https://github.com/optiscaler/OptiScaler) + [OtterRR](https://github.com/TheAutomatic/OtterRR) 目录结构示意）

> [!IMPORTANT]
> **OtterRR 并不是单个 `.asi` 文件！** 除了插件目录下的 `OtterRR.asi`，还必须把完整的 **`OtterRR/`** 数据目录（含 `shaders/`、`shaders-gfx11/`、`aco/`、`patches/`、`lang/`、`tools/` 等）一起放到 `remix-sdk/` 下与 `OptiScaler.dll` 同级，否则无法初始化光线重建。*(如仍在使用旧版 `OpenRR-ASI`，同理需将 `openrr-amd.asi` 与 `openrr-amd/` 一并放置。)*

1. 分别获取本仓库 [Releases](https://github.com/TheAutomatic/rtx-remix-minecraft-amd-patch/releases) 中的 `remixbridge.dll`（`v0.2.0` 请下载 **`v0.2.0-amd.1`**；`v0.1.1` 请下载 **`v0.1.1-amd.4`**）、任意新版 [OptiScaler](https://github.com/optiscaler/OptiScaler) 与完整的 **[OtterRR](https://github.com/TheAutomatic/OtterRR)** AMD 光线重建插件包。
2. 按下面示意摆好 `<实例目录>/.minecraft/remix-sdk/` 的文件与文件夹位置 *（`remix-sdk/OptiScaler/plugins/` 是 [OptiScaler](https://github.com/optiscaler/OptiScaler) `Path = auto` 时的默认插件目录；若你使用的构建不带 `OptiScaler/` 子目录，可按 `OptiScaler.ini` 中 `[Plugins] Path` 对应存放 `.asi` 插件，而 `OtterRR/` 始终直接放在 `remix-sdk/` 下与 `OptiScaler.dll` 同级）*：
   ```text
   <实例目录>/.minecraft/
   ├── user.conf                          # 可选：写入下文 RX 9070 XT 推荐光追管线配置
   ├── dxvk.conf                          # 可选：写入 d3d9.maxFrameLatency = 1 降低输入延迟
   ├── options.txt                        # 可选：fullscreen:true 确保原生全屏
   └── remix-sdk/
       ├── d3d9.dll                       # 官方原版 DXVK-Remix 渲染器（无需修改）
       ├── nvngx_dlssd.dll                # 原版安装后自带
       ├── remixbridge.dll                # <-- 用本仓库编译/下载的 AMD 版覆盖替换
       ├── OptiScaler.dll                 # OptiScaler 核心库（保持原名 OptiScaler.dll）
       ├── OptiScaler.ini                 # 保留官方原版并修改下方两项伪装配置
       ├── OtterRR.ini                    # OtterRR 配置文件（来自 OtterRR 包）
       ├── OptiScaler/                    # OptiScaler 依赖库与 ASI 插件目录
       │   ├── amd_fidelityfx_*.dll       # FidelityFX / XeSS 等配套库
       │   └── plugins/
       │       └── OtterRR.asi            # OtterRR 核心 ASI 插件（旧版为 openrr-amd.asi）
       └── OtterRR/                       # OtterRR 完整数据目录（必须与 OptiScaler.dll 同级；旧版为 openrr-amd/）
           ├── patches/                   # 模型权重差分数据
           ├── shaders/                   # RDNA 4 SPIR-V 内核（*.spv）
           ├── shaders-gfx11/             # RDNA 3 / 3.5 SPIR-V 内核（*.spv）
           ├── aco/                       # Windows RDNA 4 预编译 ACO 缓存
           ├── lang/                      # 多语言文件与字体
           └── tools/                     # 抓包自检工具
   ```
3. 保留你所使用的官方 `remix-sdk/OptiScaler.ini`（本补丁不再随包附带用于覆盖的 `.ini`，详见包内 `OptiScaler-Setup.txt`），手动修改以下配置：
   ```ini
   [Spoofing]
   Vulkan = true
   VulkanExtensionSpoofing = true

   [Plugins]
   ; 新版 OptiScaler nightly 中 LoadAsiPlugins = auto 已默认为 true；仅旧版需要显式改为 true
   LoadAsiPlugins = true
   ```
   *(说明：`Vulkan = true` 可在零帧率损失下让 `dxvk-remix` 按 `0x10de` 路径运行，避开针对 AMD `0x1002` 厂商 ID 的门禁（如 `Neural Radiance Cache: not supported`、默认降级路径与按厂商限制的预热逻辑）；`VulkanExtensionSpoofing = true` 用于暴露所需 Vulkan 扩展并解锁菜单中的 DLSS / 光线重建；`LoadAsiPlugins = true` 用于加载 OtterRR（新版 OptiScaler nightly 已默认开启）。开启 OtterRR 时超分与降噪已由 OtterRR 全权接管，无需强制配置 `VulkanUpscaler`；仅当手动关闭光线重建、想退回普通超分时才需自行指定 `VulkanUpscaler`)*。

#### RX 9070 XT（RDNA4）推荐 `user.conf` 光追管线配置

在 `<实例目录>/.minecraft/user.conf` 中设置以下 4 行（**必须保留 `rtx.raytraceModePreset = 0`**，避免被 `Auto` 覆盖），在开启或关闭稀疏光追下均为实测最快最稳组合（4K 性能档从无稀疏 ~30 FPS 提升至 `v0.2.0` + OtterRR 实测 **71 FPS**）：

```ini
rtx.raytraceModePreset = 0
rtx.renderPassGBufferRaytraceMode = 2
rtx.renderPassIntegrateDirectRaytraceMode = 1
rtx.renderPassIntegrateIndirectRaytraceMode = 2
```

完整 11 轮测试对比、耗时拆解及调优避坑（例如不要切 `rtx.graphicsPreset = 0` Ultra 叠加高采样或开启体积光稀疏开关）详见 [docs/raytrace-mode-benchmark-9070xt.md](docs/raytrace-mode-benchmark-9070xt.md)。

#### 推荐帧平滑度与低延迟调优（`dxvk.conf` + 关闭 Windows HAGS）

经 RX 9070 XT 前台真机全屏 60 秒 PresentMon 与 RGP（5 份共 29 帧）验证，重光追负载下推荐追加以下两项：

1. **在 `<实例目录>/.minecraft/dxvk.conf` 中添加 `d3d9.maxFrameLatency = 1`**：
   ```ini
   d3d9.maxFrameLatency = 1
   ```
   均帧**零损失**的前提下压平 CPU 提交节拍，端到端显示延迟（`MsUntilDisplayed`）实降 **`-18.7 ms`**（重水景 `47.36 ms → 28.65 ms`）。
2. **关闭 Windows 硬件加速 GPU 计划（HAGS）**（*Windows 设置 → 系统 → 显示 → 图形 → 默认图形设置 → 硬件加速 GPU 计划：关闭*，重启生效）：
   - 在 `~25 ms` 量级的单一大光追 Command Buffer 下，RGP 已证实 RDNA4 GPU 每帧实算恒定（相邻帧仅差 `±0.3 ms`），但开启 HAGS 会触发隔帧上屏阻塞，导致真上屏间隔裂成 `~14.9 / 34.2 ms` 交替锯齿。
   - 关闭 HAGS 并配合 `d3d9.maxFrameLatency = 1` 后，锯齿彻底消失（**`97.4%` 帧严格锁在 `22–26 ms`**，相邻上屏差 `p50 = 0.39 ms`，端到端总延迟实降 **`-22.1 ms`** 至 `25.29 ms`），**均帧无任何损失，且对 OtterRR / FSR / Wave32 稀疏光追功能零影响**（实测对比见 [docs/raytrace-mode-benchmark-9070xt.md](docs/raytrace-mode-benchmark-9070xt.md)）。

---

### 核心解决的技术痛点

1. **桥接器引导式预加载（解决 A 卡 [OptiScaler](https://github.com/optiscaler/OptiScaler) 注入）**：
   - 在 A 卡环境下，RTX Remix 的 `d3d9.dll` 会直接返回 `0xbad00001` 并提前退出，根本不会触发对 `nvngx.dll` 的加载，导致常规 Hook 方式全部失效。
   - **解决机制**：定制版桥接器在将 `remix-sdk/` 加入 DLL 搜索路径之前先显式加载系统 `vulkan-1.dll`，随后加载 `remix-sdk/OptiScaler.dll`，再加载 `d3d9.dll`，抢先在进程中安装 Vulkan 钩子，成功接管后续 NGX 调用并转接至 FSR 或 [OtterRR](https://github.com/TheAutomatic/OtterRR)。

2. **NVX Vulkan 扩展伪装（绕过 `m_dlssSupported` 门禁）**：
   - RTX Remix 的渲染管线源码（`rtx_context.cpp`）硬编码要求物理设备必须同时支持 `VK_NVX_binary_import` 和 `VK_NVX_image_view_handle`，否则每帧内部计算 `m_dlssSupported == false` 并强行关闭 DLSS 调度。
   - **解决机制**：在 `OptiScaler.ini` 中启用 `VulkanExtensionSpoofing = true`，向 Remix 暴露对应 NVX 扩展使门禁通过，并在底层创建真实设备时安全剔除，保证 AMD 驱动稳定运行。

3. **AMD Wave32 稀疏光追解锁（`VK_EXT_subgroup_size_control` 隔离 IAT Hook —— **光追性能提升 2.5 倍+**，游戏帧数翻倍以上）**：
   - AMD Windows Vulkan 驱动默认汇报 `subgroupSize = 64`，导致 RTX Remix 强制禁用稀疏光追（`compact_active_pixels.comp.slang requires 32`），被迫对 100% 像素全量追踪。
   - **解决机制**：`remixbridge.dll` 仅针对 `d3d9.dll` 的 `vulkan-1.dll!vkGetInstanceProcAddr` IAT 进行隔离拦截（不干扰 OptiScaler、OtterRR 与 LWJGL）。在确认物理设备真实具备 Wave32 能力（`minSubgroupSize <= 32 <= maxSubgroupSize`、`computeFullSubgroups` 且支持 Compute 阶段指定波前宽度）时，自动在 `vkCreateDevice` 启用 `subgroupSizeControl`、通过 SPIR-V 结构识别精准锁定 `compact_active_pixels` 强制以真硬件 **Wave32**（`requiredSubgroupSize = 32` + `REQUIRE_FULL_SUBGROUPS_BIT`）编译执行，并仅向 `d3d9.dll` 放行 `subgroupSize = 32` 门禁（可通过环境变量 `REMIX_AMD_SPARSE_WAVE32=0` 一键关闭对比）。
   - **生效条件与实测收益**：**必须在游戏内开启光线重建（如 [OtterRR](https://github.com/TheAutomatic/OtterRR)）**，RTX Remix 引擎才会启用稀疏光追。在 **`v0.2.0`** 同场景（RX 9070 XT，4K DLSS 性能档 + `(2, 1, 2)` + OtterRR）下实测已达 **`71 FPS`**（相比无稀疏 `28.4–28.7 FPS` 提升约 **2.5 倍**），路径光追主干提速 **2.5 倍+**，Compact GBuffer 同步节省约 **310 MB** 显存。详见 [docs/raytrace-mode-benchmark-9070xt.md](docs/raytrace-mode-benchmark-9070xt.md)（后续计划见 [docs/next-steps-plan.md](docs/next-steps-plan.md)）。

> [!NOTE]
> **已移除的历史兼容补丁（`0.1.0`/`0.1.1`）**：以下两项补丁已由上游原生修复，面向 `v0.2.0` 的桥接层中已不再拦截：
> - **独立干净 Vulkan 子窗口与 Win32 输入/焦点转发**（`VK_ERROR_NATIVE_WINDOW_IN_USE_KHR`）：上游自 `v0.1.1` 起已通过 `useRemixOwnedChildWindow` 原生解决。
> - **`vkCreateImage` 补全 `COLOR_ATTACHMENT_BIT` Mipmap 修复**（`VUID-00877` / `VUID-00895`，远景变黑与自发光失效）：上游 `dxvk-remix`（`0b6956b5`）已原生修复并随 `v0.2.0` 运行时 `minecraft-rtx2-2555bbc3` 发布。

---

### 源码编译

**环境要求：**
- Windows 10/11 64位
- 安装了 C++ 工具集的 Visual Studio 2022 或 Visual Studio Build Tools (MSVC 14.3x / 14.4x)
- 已安装 JDK 17 或 21 并配置 `JAVA_HOME`（编译时读取标准 JNI 头文件 `jni.h` / `jni_md.h`）

**使用脚本一键编译：**
```cmd
build.cmd
```
产物将生成在 `bin/remixbridge.dll`。

---

<a name="license-zh"></a>
### 许可协议、防倒卖声明与鸣谢

- **本项目授权协议**：**PolyForm Noncommercial License 1.0.0**（详见 [LICENSE](LICENSE) 与 [NOTICE](NOTICE)）。
  - 源码公开，**完全免费**提供给个人用户非商业使用、学习与研究。
  - **严禁商业倒卖**：禁止在闲鱼、淘宝、拼多多等任何平台有偿售卖本软件及其编译产物，禁止打进收费整合包或付费网盘/付费群分发，**严禁以“收费代安装 / 远程调试 / 付费优化”等名义向他人有偿提供本工具**。如您是付费购买所得，请立即申请退款！
  - **上游回馈例外**：仅限作者（`TheAutomatic`）主动向 [NVIDIAGameWorks/rtx-remix-minecraft](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft) 提交的 PR 或书面授权的上游合入，可按上游原 **Apache License 2.0** 使用，不向第三方开放 Apache-2.0 或商业授权（详见 [NOTICE](NOTICE)）。
  - **排除对象（Anthropic）**：本项目**不欢迎且不授权** Anthropic, PBC 及其关联方、员工、爬虫（含 ClaudeBot）与模型/服务使用、抓取或训练，详见 [NOTICE](NOTICE)。
- **上游与第三方归属**：
  - 上游原始桥接代码来自 [NVIDIAGameWorks/rtx-remix-minecraft](https://github.com/NVIDIAGameWorks/rtx-remix-minecraft)，保留其 **Apache License 2.0** 授权（见 [THIRD_PARTY_LICENSES/NVIDIA-rtx-remix-minecraft-Apache-2.0.txt](THIRD_PARTY_LICENSES/NVIDIA-rtx-remix-minecraft-Apache-2.0.txt) 及 [NOTICE](NOTICE)）。
  - `include/remix_c.h` 采用 MIT 协议（见 [THIRD_PARTY_LICENSES/NVIDIA-remix-c-api-MIT.txt](THIRD_PARTY_LICENSES/NVIDIA-remix-c-api-MIT.txt)）；标准 JNI 头文件（`jni.h` / `jni_md.h`）不再随仓库分发，源码编译时使用本地 JDK（`JAVA_HOME`）。
  - 感谢 [OptiScaler](https://github.com/optiscaler/OptiScaler) 提供的中间层转接能力（本仓库与发行包未捆绑 OptiScaler）。
