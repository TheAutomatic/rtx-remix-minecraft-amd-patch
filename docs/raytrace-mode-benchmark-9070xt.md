# RX 9070 XT（RDNA4）光追管线、Wave32 稀疏光追与帧平滑度实测调优指南

> 测试日期：2026-11-20 ~ 2026-11-21（含 11 轮管线对照 + PresentMon / RGP / HAGS 专项核验）  
> 适用对象：NVIDIA RTX Remix for Minecraft（Java Edition 1.21.1）+ AMD Radeon RX 9070 XT（RDNA4 / `gfx1201`）

---

## 一、RX 9070 XT（RDNA4）完整推荐配置（速查）

> **核心收益速览**：使用解锁 Wave32 稀疏光追的 `remixbridge.dll`，搭配下述完整配置与 Ray Reconstruction（OpenRR），实测可在 4K DLSS 性能档下将帧率从官方 AMD 无稀疏基线的 **`28.4–28.7 FPS` 直接翻倍至 `58.9–59.1 FPS`（~2.0×）**、显存实降约 **`310 MB`**；同时在重水景满载下消除 `~14.9 / 34.2 ms` 隔帧上屏锯齿，将端到端显示延迟实降 **`-22.1 ms`**（`47.36 → 25.29 ms`）。

### 1. 光追管线模式：`<实例目录>/.minecraft/user.conf`
保持全 RGS 组合 `(2, 1, 2)`，且**必须保留 `rtx.raytraceModePreset = 0`**（否则单项配置会被默认 `Auto` 覆盖）：
```ini
rtx.raytraceModePreset = 0
rtx.renderPassGBufferRaytraceMode = 2
rtx.renderPassIntegrateDirectRaytraceMode = 1
rtx.renderPassIntegrateIndirectRaytraceMode = 2
```

### 2. 低延迟排队控制：`<实例目录>/.minecraft/dxvk.conf`
添加以下一行（保留原文件已有行即可），均帧**零损失**的前提下压平 CPU 提交节拍并实降端到端延迟 **`-18.7 ms`**：
```ini
d3d9.maxFrameLatency = 1
```

### 3. Vulkan 伪装与插件加载：`<实例目录>/.minecraft/remix-sdk/OptiScaler.ini`
确保开启 `Vulkan = true`（零帧率损失下让 `dxvk-remix` 走 `0x10de` 路径，避开按 AMD `0x1002` 厂商 ID 触发的 NRC/预热/默认回退门禁）、扩展伪装与 ASI 加载：
```ini
[Spoofing]
Vulkan = true
VulkanExtensionSpoofing = true

[Plugins]
LoadAsiPlugins = true
```

### 4. Windows 系统与游戏内设置
- **关闭 Windows 硬件加速 GPU 计划（HAGS）并重启**（*Windows 设置 → 系统 → 显示 → 图形 → 默认图形设置 → 硬件加速 GPU 计划：关闭*）：
  - 在重光追 `~25 ms` 单一大 Command Buffer 下，关闭 HAGS 配合 `d3d9.maxFrameLatency = 1` 可彻底消除 `~14.9 / 34.2 ms` 隔帧上屏锯齿（`97.4%` 帧锁在 `22–26 ms`，相邻上屏差 `p50 = 0.39 ms`，端到端总延迟共降 **`-22.1 ms`**），**均帧无损失，且对 OpenRR / FSR / Wave32 稀疏光追零功能影响**。
- **游戏原生全屏与光线重建**：`.minecraft/options.txt` 中保持 `fullscreen:true`；游戏内 RTX Remix 设置确认开启 **Ray Reconstruction**（Wave32 稀疏光追的激活前提）。

### 5. 核心要点与避坑速览
1. **无论开不开稀疏光追，`(2, 1, 2)` 全 RGS 都是 RX 9070 XT 第一名**：
   - 关稀疏：`29.6–30.4 FPS`（领先官方 AMD 默认 `(0, 0, 2)` 的 `28.4–28.7 FPS` 约 `+1.3 FPS` 且更稳）；
   - 开 Wave32 稀疏：**`58.9–59.1 FPS`**（相比无稀疏接近 **2.0×**，相比官方默认无稀疏 **+105%**，仍领先 `(0, 0, 2)` / `(0, 1, 2)` 的 `58.4–58.9 FPS` 与 `(1, 1, 2)` 的 `56.3–56.5 FPS`）。
2. **三个 Pass 的选择规律**：**Indirect 必须为 `2`（Trace Ray RGS）**（切 `1` 掉 ~4 FPS，切 `0` 腰斩至 ~15 FPS）；**GBuffer 推荐 `2`**（开稀疏后切 `1` 掉 ~2.6 FPS）；**Direct 推荐 `1`（Ray Query RGS）**。
3. **OpenRR 耗时稳定且无宿主额外瓶颈**：4K 性能档下 GPU 时间戳稳定在 `7.39–7.51 ms`（`ingest ~0.49 + network ~6.62–6.70 + pack ~0.34 ms`），显存占用约 `886 MB`；开启稀疏后总帧时缩至 `~16.95 ms`（光追主干压至 `~9.5 ms`）。
4. **明确避坑项（已实测）**：
   - 不要把 `rtx.graphicsPreset` 强切到 `0 (Ultra)` 并叠加 `quality = 0.5`（自适应采样率会撞上 `maxSamplingRate = 0.75` 阈值，显存回涨至 `5702 MB`，均帧跌至 ~18.5 FPS）；
   - 不要开启 `enableSparseVolumetricsPrimaryHit / PrimaryMiss = True`（当前轻量化体积雾下稳态反掉 2～3 FPS，且 OpenRR `p95` 从 `7.47 ms` 升至 `9.19–9.34 ms`）。

---

## 二、光追管线模式与 Wave32 稀疏光追实测（2026-11-20，11 轮对照）

### 1. 测试环境
- **GPU / 驱动**：AMD Radeon RX 9070 XT（RDNA4 `gfx1201`），Windows Vulkan 驱动 `26.11.2`
- **显示器**：LG OLED `3840×2160 @ 120 Hz`
- **RTX Remix 渲染器**：`d3d9.dll`（`DXVK_Remix: remix-main+a00da12a`）
- **桥接补丁**：`remixbridge.dll`（仅对 `d3d9.dll` 生效的 Vulkan IAT `Wave32` 稀疏光追补丁；支持 `REMIX_AMD_SPARSE_WAVE32=0` 开关对照）
- **超分与光追重建**：OpenRR `v0.1.7plus`（Vulkan Host 原生直通 + ACO strict，fast mode），DLSS 性能档（`rtx.resolutionScale = 0.5`，`rtx.qualityDLSS = 1`，`rtx.dlssPreset = 2`）
- **显示与路径设置**：真全屏 `1920×1080 → 3840×2160`；SHaRC 激活，`rtx.pathMinBounces = 0`，`rtx.pathMaxBounces = 2`，半透明彩色阴影开启（`rtx.conf` 默认）

### 2. 参数编码说明（按 `d3d9.dll` 实际支持范围）

| 配置键 | `0` | `1` | `2` |
| :--- | :--- | :--- | :--- |
| `rtx.renderPassGBufferRaytraceMode` | `Ray Query (CS)` | `Ray Query (RGS)` | `Trace Ray (RGS)` |
| `rtx.renderPassIntegrateDirectRaytraceMode` | `Ray Query (CS)` | `Ray Query (RGS)` | *(不支持)* |
| `rtx.renderPassIntegrateIndirectRaytraceMode` | `Ray Query (CS)` | `Ray Query (RGS)` | `Trace Ray (RGS)` |

### 3. A 组：开启 Wave32 稀疏光追（`S1–S4`，`quality = 0.3`，`samplingRate = 0.1`）

> `remix-bridge-amd.log` 确认：`subgroupSize 64 -> 32` 能力放行，`compact_active_pixels`（`44,604 B`，`LocalSize=(32, 32, 1)`）强制 `requiredSubgroupSize = 32` + `REQUIRE_FULL_SUBGROUPS_BIT` 返回 `VkResult = 0`，`remix-dxvk.log` 无禁用警告。

| 轮次 | 配置 `(GBuf, Dir, Ind)` | 稳态 FPS（实测读数） | OpenRR p50 | 全程均帧（含进图预热） | 进程显存 | 备注 |
| :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **`S1`** | **`(2, 1, 2)` 全 RGS + 稀疏** | **58.9–59.1** | 7.41 ms | 56.82 FPS (5217f / 91.8s) | 5390 MB | **总榜第一（稳态最高）** |
| **`S4`** | `(0, 1, 2)` GBuf CS + Dir RQ RGS | ~58.4–58.9 | 7.40 ms | 57.13 FPS (5597f / 98.0s) | 5389 MB | 与 S3 体感几乎无差，全程均帧因跑得更久略摊薄预热 |
| **`S3`** | `(0, 0, 2)` 官方默认 + 稀疏 | 58.4–58.9 | 7.40–7.43 ms | 56.08 FPS (3946f / 70.4s) | 5375 MB | Direct 稀疏减负后追近，但仍略逊于 S1 |
| **`S2`** | `(1, 1, 2)` GBuf+Dir 双 RQ RGS | **56.3–56.5** | 7.42 ms | 53.31 FPS (2373f / 44.5s) | 5397 MB | 稠密 GBuffer 用 `RQ RGS` 掉约 2.6 FPS |

### 4. B 组：未开启稀疏光追基线（`R1–R7`，全像素追踪参考对照）

> 此前受 `[RTX Sparse Rendering] Device subgroup size is 64, but compact_active_pixels.comp.slang requires 32` 限制，稀疏光追处于禁用状态。

| 轮次 | 配置 `(GBuf, Dir, Ind)` | 稳态 FPS（实测读数） | OpenRR p50 | 全程均帧（含进图预热） | 进程显存 | 备注 |
| :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **R7** | **`(2, 1, 2)` 全 RGS（复测）** | **~30.0，高峰 30.4** | 7.41–7.42 ms | **29.00 FPS** (2017f / 69.6s) | 5697 MB | State cache `296` 条，热缓存复测 |
| **R2** | **`(2, 1, 2)` 全 RGS** | **29.6–30.0（稳）** | 7.41 ms | 28.60 FPS (1596f / 55.8s) | 5697 MB | 无稀疏状态冠军 |
| **R5** | `(1, 1, 2)` GBuf+Dir 双 RQ RGS | ~29.6–29.9 | 7.40–7.45 ms | 29.17 FPS (4683f / 160.5s) | 5732 MB | 中途天气变化，体感稳态略逊于 R2 |
| **R4** | `(0, 1, 2)` 仅 Direct 改 `1` | 29.6–29.8 | 7.40 ms | 28.77 FPS (2184f / 75.9s) | 5696 MB | 验证 Direct 切 RGS 为核心提速项 |
| **R3** | `(2, 0, 2)` 仅 GBuffer 改 `2` | 29.0–29.4 | 7.42 ms | 28.34 FPS (2580f / 91.0s) | 5691 MB | 偶发回落至 28.7，帧率抖动明显 |
| **R1** | `(0, 0, 2)` 官方 AMD 默认 | 28.4–28.7 | 7.44 ms | 26.69 FPS (1136f / 42.6s) | 5695 MB | 官方 AMD 默认无稀疏基线 |
| **R6** | `(2, 1, 1)` Indirect 改 RQ RGS | **25.6–25.8** | 7.43 ms | 24.91 FPS (1960f / 78.7s) | 5705 MB | 比 `Indirect = 2` 慢约 5.5 ms/帧 |
| *(前期)* | `(0, 0, 0)` 全 CS（窗口化参考） | **~15** | ~7.2 ms | ~15 FPS (548f / 37s) | — | Indirect 走 CS 性能腰斩 |

> 说明：两组测试中 OpenRR GPU `p50` 始终锁定在 `7.39–7.45 ms`，证明不同轮次的帧率与显存变化（`~5697 MB → ~5390 MB`）完全来自光追管线与 Wave32 稀疏光追本身。

---

## 三、帧平滑度、输入延迟与 RGP / HAGS 专项核验（2026-11-21）

在 2026-11-20 的基础上，使用 **PresentMon 2.5.1**（`3840×2160 @ 120 Hz` 前台真机全屏 60 秒稳态采集）与 **Radeon GPU Profiler 2.7.1 / RDP 3.5.1**（5 份完整 RDNA4 Vulkan 抓帧、共 29 帧），对 VSync、OpenRR 细分耗时、`Vulkan = true` 伪装以及重水景帧平滑度进行了单变量核验。

### 1. VSync 状态、OpenRR 分段计时与 `Vulkan = true` 厂商伪装对照
- **无 60 FPS VSync 墙**：120 Hz 显示器下，`remix-dxvk.log` 确认每次 Swapchain 创建均为 `VK_PRESENT_MODE_IMMEDIATE_KHR`；PresentMon 记录为 `Hardware: Independent Flip`、`SyncInterval = 0`、`AllowsTearing = 1`，且轻场景可跑出 `62–71 FPS`。
- **OpenRR GPU 侧分段计时**（同 Vulkan 设备 GPU 时间戳，4K 性能档）：
  - `ingest ~0.49 ms + network ~6.62–6.70 ms + pack ~0.34 ms = 7.44–7.51 ms`（`p50 7.49 ms / p95 7.57 ms`）。相比离线内核约 `6.4 ms`，多出的 `~0.83 ms` 为 GPU 侧输入/输出搬运与打包，`~0.25 ms` 为并发显存带宽竞争，无明显 CPU/宿主桥接额外开销。
- **`OptiScaler.ini` `Vulkan = true` 厂商伪装对照**（同一重水景、固定 `user.conf` `(2, 1, 2)` 隔离对照）：
  - **开启 `Vulkan = true` + `VulkanExtensionSpoofing = true`**：`38.80 FPS`（`25.77 ms`），`dxvk-remix` 识别 `Vendor ID: 0x10de (NVIDIA)`，读取 411–451 条 state cache，`[RTX info] Neural Radiance Cache: supported`；前台真机稳态 60 秒 2,441 帧内 `>50 ms` 长帧尖峰为 **0 帧**（`max = 35.96 ms`）。
  - **仅开 `VulkanExtensionSpoofing = true`（`Vulkan = false`）**：`38.70 FPS`（`25.84 ms`），`dxvk-remix` 识别 `Vendor ID: 0x1002 (AMD)`，`[RTX info] Neural Radiance Cache: not supported`。
  - **结论**：开启 `Vulkan = true` 无性能损耗（实测略高 `0.10 FPS`），同时可避开 `dxvk-remix` 按 AMD `0x1002` 厂商 ID 触发的功能/预热门禁，因此建议在 `[Spoofing]` 中与 `VulkanExtensionSpoofing = true` 一并开启。

### 2. 重水景 Wave32 稀疏对照与 RGP 29 帧时间轴真相
在约 75% 画面为反射/折射水面的重负载视角（`~40.7 FPS`）进行前台全屏 A/B（`30s`）与 RGP 抓帧核验：
- **Wave32 稀疏开 vs 关画质与收益**：两张实机全屏截图在暗色山体方块与大面积水面反射细节上**像素级基本完全一致**，帧率从关闭稀疏的 **`19.76 FPS`（`50.61 ms`）** 翻倍提升至开启稀疏的 **`38.55–40.77 FPS`（`24.53–25.94 ms`）**。
- **RGP 29 帧时间轴真相**：对 5 份 `.rgp` 共 29 帧的 `QueueEvent` 解析证实，每一帧在 Vulkan 队列上就是一个恒定 **`24.5–25.7 ms`** 的单一大 Command Buffer（路径追踪与 OpenRR 均在其中），相邻帧差异仅 **`±0.3 ms`**，帧与帧首尾相接，**无 GPU 空闲，也无 async compute**。
  - 这也修正了对 PresentMon `MsGPUBusy` 的直觉误读：单队列首尾相接满载下，“本帧 GPU 开始 = 上一帧就绪”，因此 CSV 中的 `MsGPUBusy` 反映的是**相邻两帧就绪间隔**（与 `MsBetweenDisplayChange` 仅差 `0.03 ms`），而非单帧 GPU 实算耗时。**锯齿里不存在可拿回的 FPS**，问题纯属上屏翻转被下一帧阻塞。

### 3. `d3d9.maxFrameLatency = 1` + 关闭 Windows HAGS 三轮实测对照（同视角真机 60s）

| 对比组 | 均帧（均帧时） | `MsBetweenDisplayChange` 相邻差 | 落入 `22–26 ms` 稳态比例 | 端到端延迟 `MsUntilDisplayed` 均值 | 现象与结论 |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **默认基线**（HAGS 开，默认 latency） | `40.77 FPS` (`24.53 ms`) | 均值 `14.92 ms` | 长期裂为 `14.9 / 34.4 ms` 交替 | `47.36 ms` | CPU 2 帧排队 + HAGS 隔帧上屏阻塞 |
| **HAGS 开 + `d3d9.maxFrameLatency = 1`** | `40.73 FPS` (`24.55 ms`) | 均值 `13.97 ms` | CPU 排队消除，上屏仍 `14.9 / 34.2 ms` 交替 | `28.65 ms` (**`-18.7 ms`**) | 彻底排除 CPU 节拍问题；仅剩 HAGS 上屏阻塞 |
| **HAGS 关 + `d3d9.maxFrameLatency = 1`** | **`40.69 FPS` (`24.57 ms`)** | **均值 `1.50 ms`（`p50 0.39 ms` / `p95 1.44 ms`）** | **`2,374 / 2,437` 帧（`97.4%`）** | **`25.29 ms`（总降 `-22.1 ms`）** | **`14.9 / 34.2 ms` 交替锯齿彻底消失**，`GPULatency p95 = 24.79 ms` |

---

## 四、机制与原因分析

1. **为什么解锁 Wave32 稀疏光追能直接从 ~30 FPS 翻倍到 ~59 FPS？**
   - 解锁后 `compact_active_pixels.comp.slang` 以真正的 **Wave32** 执行像素活跃度筛选与前缀压缩（`CompactedPixelIndices`），只对约 `samplingRate`（10%～30%）的活跃像素调度 Direct / Indirect 光追追踪，同时启用 Compact GBuffer 省下约 **310 MB** 显存。
   - 扣除每帧固定约 `7.4 ms` 的 OpenRR 开销，光追与渲染主干耗时从 `~25.9 ms` 骤降到 `~9.5 ms`（**提速 ~2.7×**），按阿姆达尔定律折合总帧率接近 **2.0×**。

2. **为什么开启稀疏光追后，GBuffer `2 (TraceRay RGS)` vs `1 (RayQuery RGS)` 拉开到 2.6 FPS 差距，而 `(0, 0, 2)` 追近到 `58.4–58.9`？**
   - 稀疏光追只削减 **Direct 与 Indirect** 光线，**GBuffer（主光线 + PSR）仍必须覆盖 100% 屏幕像素**以供给 OpenRR/DLSS-RR 稠密 Guide。
   - 当 Direct/Indirect 耗时被砍薄、总帧时间缩至 `~17 ms` 时，GBuffer 在剩余光追时间里的占比大幅上升，暴露出 **`2 (Trace Ray RGS)` ≥ `0 (Ray Query CS)` ≫ `1 (Ray Query RGS)`** 的固有差距（`S1` 比 `S2` 快 ~0.8 ms/帧，在 60 帧尺度上对应 `+2.6 FPS`）。
   - 同时 Direct 的光线基数被显著压缩后，Direct `0` 与 `1` 的差距自然缩小，但 `(2, 1, 2)` 依然守住稳态第一。

3. **为什么不建议强切 `Ultra` 预设或开启体积光稀疏？**
   - **`rtx.graphicsPreset = 0 (Ultra)` + `quality = 0.5`**：实测 `39.2 s` 仅 `725` 帧（~18.5 FPS），进程显存回到非稀疏的 `5702 MB`。在 1080p 内部渲染分辨率下，Ultra 自带的较高基准采样率叠加 `quality = 0.5` 容易触碰 `maxSamplingRate = 0.75` 关闭阈值，加之 Ultra 全量反弹/SHaRC/体积雾成本大幅增加，反而严重拖垮性能。
   - **`enableSparseVolumetricsPrimaryHit / PrimaryMiss = True`**：实测对比显示在保留轻量化 froxel 参数（`froxelGridResolutionScale = 32`、`froxelDepthSlices = 48`）下开启两项会导致稳态降低约 `2–3 FPS`，且 `openrr-amd.log` 的 `p95` 出现 `9.19–9.34 ms` 毛刺（其余各轮均稳定在 `7.45–7.50 ms`）。

4. **为什么 `d3d9.maxFrameLatency = 1` 与关闭 Windows HAGS 需要配合使用？**
   - **`d3d9.maxFrameLatency = 1`** 解决的是**引擎侧 2 帧排队延迟**：将端到端延迟从 `47.36 ms` 直降至 `28.65 ms`（`-18.7 ms`），并将 CPU 提交节拍压成直线，但无法绕开系统层翻转调度阻塞。
   - **关闭 Windows HAGS** 解决的是**系统调度层隔帧上屏阻塞**：在长达 `~25 ms` 的单一大路径追踪 Command Buffer 下，HAGS 开启会让成对第一帧的显示翻转被下一帧阻塞约 `9.7 ms`（形成 `14.9 / 34.2 ms` 交替）；关闭 HAGS 后，每帧渲染完成即可准时翻转，`97.4%` 帧锁在 `22–26 ms`，总延迟进一步下探至 **`25.29 ms`**（累计 **`-22.1 ms`**）。

---

## 五、自测比较与其它显卡复测建议

如果你使用的是其他 AMD 显卡（如 RDNA3 / 其他 RDNA4 型号）或后续升级了驱动 / RTX Remix，可按以下控制变量方法快速对比：

### 1. 控制变量清单
- **固定真全屏与推荐延迟基线**：`.minecraft/options.txt` 设置 `fullscreen:true`；`.minecraft/dxvk.conf` 加入 `d3d9.maxFrameLatency = 1`；推荐关闭 Windows HAGS 后再做帧平滑度采集。
- **锁时间与天气**：在测试存档执行 `/time set noon`、`/gamerule doDaylightCycle false`、`/weather clear`、`/gamerule doWeatherCycle false`（严格基准可再设 `renderClouds:"false"`）。
- **固定视角与热缓存**：进图不动视角静置 10 秒等 SHaRC/NRC 收敛后读稳态 FPS；新组合首轮建议视作预热局。
- **核对双日志生效**：
  - `rtx-remix/logs/remix-bridge-amd.log` 确认 `matched compact compute shader ... VkResult=0`；
  - `rtx-remix/logs/remix-dxvk.log` 确认无 `Sparse rendering will be disabled` 警告且三行 `RenderPass ... Raytrace Mode:` 与目标一致。

### 2. 精简对比组（只需 3～4 轮）
保持 `rtx.raytraceModePreset = 0` 且固定 `Indirect = 2`：
1. **`(2, 1, 2)`**：全 RGS（RX 9070 XT 推荐冠军，开启与关闭稀疏均为第一）；
2. **`(0, 1, 2)`**：GBuffer CS + Direct RQ RGS；
3. **`(0, 0, 2)`**：官方 AMD 默认基线（可用 `REMIX_AMD_SPARSE_WAVE32=0` 与开启稀疏做直接 A/B 对比）；
4. **`(1, 1, 2)`**（可选）：验证当前卡型下稠密 GBuffer 是否同样明显弱于 `2` 和 `0`。
