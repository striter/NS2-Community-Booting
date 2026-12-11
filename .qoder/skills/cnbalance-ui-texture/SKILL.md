---
name: cnbalance-ui-texture
description: CNBalance/NS2 UI DDS 图集直接编辑——解析 DDS 头（宽/高/mip/pitch）、按网格定位格子（buildmenu 960x1520 12x80、buttons 882x2622 2x441x114、prototypelab_bigicons 403x2544、minimap_blip 32x32）、逐行 MD5 定位差异、搬格/清格、底部扩画布重建 mip 链、渲染源图抠底合成图标行、描边剖面与亮度色相统一、TEMP 预览与 PNG 导入、落盘库只读比对、测试库逐文件同步。Use when 改 buildmenu.dds / buttons.dds / prototypelab_bigicons.dds / armory_bigicons.dds / minimap_blip.dds / inventory_icons.dds 等 UI 图集，加图标或换行、调图集行数或 mip 级数、核对贴图差异、把渲染图做成图集行、修描边粗细不统一或缺淡蓝描边、修图标发灰偏色，或用户提到 UI 贴图、图标、图集、DDS、mip、描边、抠底、大图行、光照不统一。
---

# CNBalance UI 贴图工作流（直接操作 DDS）

## 术语（三库口径，与 ns2-mod-workflow 一致）

| 名称 | 路径 | 说明 |
|---|---|---|
| 发布库 | `D:\Collaborate\NS2-Community-Balance` | git 仓库，唯一源；UI 产物在 `output\ui`，`source\ui` 的 PSD 只作历史参考 |
| 落盘库 | `...\4920\3673681380` | 本仓库 `publish_id` 对应目录，Steam 会把手改还原，只做只读比对 |
| 测试库 | `...\4920\2950556522` | 多开共享，不作一致性判据；每轮改动完成后默认逐文件同步 |

- **唯一编辑对象是发布库里的 `.dds`**：直接读字节、改像素、按需重建 mip。
- 不再生成或维护 PSD / PNG 母版。`source\ui\*.psd` 工具链不碰。
- 预览 PNG 只写系统 TEMP（`%TEMP%`），跑完删除；发布库零残留。

## 图集规格

| 文件（相对 `output\ui`） | 尺寸 | 网格 | mip |
|---|---|---|---|
| `buildmenu.dds` | 960×1520 | 12 列 × 80px，19 行 @80；索引 = row*12+col | 11 |
| `buymenu_marine\buttons.dds` | 882×2622 | 2 列 × 441px，23 行 @114；左半常态、右半悬浮；索引 = ButtonTextureIndex(row) | 0 |
| `buymenu_marine\prototypelab_bigicons.dds` | 403×2544 | 每行 424，6 行 | 0 |
| `buymenu_marine\armory_bigicons.dds` | 651×5742 | 行式 | 13 |
| `buymenu_marine\special_frames.dds` | 717×555 | — | 10 |
| `minimap_blip.dds` | 256×288 | 32×32 网格，8 列 × 9 行 | 9 |
| `drop_icons.dds` / `pickup_icons.dds` / `inventory_icons.dds` | 64×1152 / 128×960 / 128×4160 | 行式，行高见 GUI 常量 | 11 / 10 / 13 |
| `gorge_build_menu.dds` / `Combat\BuildMenu\marine_build_menu.dds` | 384×3072 / 256×640 | 行式 | 12 / 0 |
| `hmgdisplay0..5.dds` / `lmgdisplay.dds` | 256×218 / 512×512 | 单图 | 9 / 10 |

行数/索引一律现场用 `Get-DdsInfo -RowHeight -ColumnWidth` 复核，不要凭表推断。

## DDS 头

128 字节：高(off 12)、宽(off 16)、pitch(off 20 = 宽×4)、mipCount(off 28)、flags(off 8)、caps(off 108)。
未压缩 32bpp BGRA，内存序 `[B,G,R,A]`，与 GDI+ `Format32bppArgb` 一致，**BlockCopy 直接搬运，不换通道**。
mip 与头字段强相关：有链 → `flags |= 0x20000`、`caps |= 0x400008`；无链 → 两位清零、`caps` 只留 `0x1000`。链长恒等于 `mipCount(宽,高)` 级 `w=max(1,w>>1)` 累加，必须等于 `文件长度 - 128 - 宽*高*4`。

## 工具库

`. "<工程根>\.qoder\skills\cnbalance-ui-texture\scripts\DdsTools.ps1"`（本机即 `D:\Collaborate\NS2-Community-Booting\.qoder\skills\cnbalance-ui-texture\scripts\DdsTools.ps1`；技能目录跟着 Booting 仓走，要改的图集却在 Balance 仓 `output\ui`，别把两者混成一个根），调用后得到 `[CnDds]` 内核与下列函数（纯 ASCII、PS 5.1）。

```powershell
Get-DdsInfo -Path <dds> [-RowHeight 114] [-ColumnWidth 441]        # 尺寸/mip/链长校验/行数列数/余数/md5
Compare-DdsRows -PathA <a> -PathB <b> -RowHeight 114 [-Columns 2] [-MaxRows 23]   # 逐行逐列 MD5，返回差异行号数组
Copy-DdsRect -Source <dds> -SourceX 0 -SourceY 2394 -Target <dds> -TargetX 0 -TargetY 2508 -Width 441 -Height 114
Fill-DdsRect -Target <dds> -X 0 -Y 2508 -Width 882 -Height 114 [-Color 0,0,0,0]   # 默认清成全透明
Import-DdsPng -Png <png> -Target <dds> -X 100 -Y 2622 [-Width 64] [-Height 64] [-Fit]
Resize-DdsHeight -Path <dds> -NewHeight 2736 [-Mode Auto|Full|Strip]  # 只在底部追加/截断，自动重排 mip
Update-DdsMips -Path <dds> [-Mode Auto|Full|Strip]                    # 重建整条链并自校验链长
Export-DdsPreview -Path <dds> [-Out <png>] -CellWidth 441 -CellHeight 114 [-Scale 0.45] [-MaxRows 24] [-Label]
Sync-File -Source <dds> -Target <dds>                                 # 字节复制 + MD5 校验；同步测试库用
```

- `Copy-DdsRect` 省略 `-Target` 即本文件内搬移；重叠搬移用两阶段缓冲，安全。改完若文件 `mips>1` 会提示该重建链。
- `Compare-DdsRows -Columns 2` 用于 buttons 这种左右半格；返回值可直接 `-join ','`。
- `Export-DdsPreview -Label` 在每个格子上画 `r{行}c{列}`，定位格子最快。
- 内核附带 `[CnDds]::CompareTail(a,b)`（比对镜像面之后的链字节）与 `[CnDds]::Md5File(p)`。

## 工具库 2：IconCompose.ps1（渲染图合成行 + 描边/色调统一）

`. "<工程根>\.qoder\skills\cnbalance-ui-texture\scripts\IconCompose.ps1"`（自动 dot-source 同目录 DdsTools.ps1）。

```powershell
Compose-IconRow -Png <png> -Target <dds> -Row 12 [-RowHeight 319] [-MaxWidth 430] [-MaxHeight 250] [-Gain 1.0] [-Offset 0.0] [-LevelsGain 1.0] [-LevelsOffset 0.0] [-SkipRim]
Unify-IconRow   -Target <dds> -Baseline <dds> -Rows 15,17 [-RowHeight 319] [-Levels @{ 15 = @(1.30,-12.0) }] [-SkipRim]
Measure-IconRow -Target <dds> -Rows 1,12,13 [-RowHeight 319]
```

- `Compose-IconRow`：纯黑底渲染图 → 图集一行。四边 flood fill 抠底 → 封闭纯黑孔洞清理 → alpha 加权 contain 居中 → Levels → Hue → Rim → 整链重建写盘，一步到盘并打印长度/mip/md5。
- `Unify-IconRow`：从基线图集把原始行取回（抹掉此前加工）再统一施加 Levels/Hue/Rim；每次重算都从基线开始，天然幂等。
- `Measure-IconRow`：打印 `perim/semi/ratio/rim/body/G-R/B-R/P10-P50-P90`，验收用。
- 风格集中在该脚本的 `$script:IconRimProfile`（`Alphas` / `Edge` / `Line` / `Inner` / `W1..W3`），调描边只改这一张表。

改动后至少自检这几项：mip 重建后镜像面不变且链长精确、搬移可完整还原（含重叠区）、底部扩画布后旧行原样、PNG 导入落位、MD5 校验。

mip 内核：2×2 盒式 + alpha 加权（防透明边发黑）；不透明区与原版链完全一致，近全透明像素 RGB 有 ±5 浮动（alpha 平均差 0.1/255），视觉等价。

## 渲染源图合成图标行（描边剖面与色调统一）

触发：新行只有渲染图（纯黑底、无 alpha），或同图集内各行描边粗细/光照观感不一致。

### 描边用实测剖面定，不靠观感

逐圈统计「距轮廓第 N 圈」的平均 alpha 与平均 RGB（`Measure-IconRow` 同源算法）。`armory_bigicons.dds` 原版行实测：

| 圈 | alpha | 颜色 | 含义 |
|---|---|---|---|
| d1 | ≈82 | 暗青 (56,80,82) | 外侧 1px 半透明边 |
| d2 | ≈245 | 亮青 (146,205,213) | 内侧 1px 不透明描边线 |
| d3 | 255 | (107,140,148) | 向内渐隐的过渡 |

配套两条指标：

- **环厚比** = `semi`（alpha 8..250 的像素数）÷ 轮廓周长。原版 1.0–2.0；做到 3 以上说明成了多层外发光，观感必然「又粗又虚」，且与内圈脱节。
- **主体光照** = 亮度 P10/P50/P90 + 色相 `G-R` / `B-R`（原版约 16/16）。色差只剩个位数的那一行发灰，这是「光照颜色不统一」的主因，靠调描边救不回来。

### 流程

1. **素材**：渲染图放 `%TEMP%`，`-MaxWidth/-MaxHeight` 按该行原图宽高比给定显示盒，等比 contain 不拉伸。
2. **亮度**：`-LevelsGain/-LevelsOffset` 线性对齐原版行的 P10/P50/P90 区间。不要用 gamma 提亮——gamma 抬暗部会让整行发灰、对比度塌掉。
3. **色调**：`-TargetGR/-TargetBR` 默认 16/16，只对偏差 >5 的像素施加 50% 权重，避免把本来有风格的像素抹平。
4. **已合成行重算**：`Unify-IconRow -Baseline <基线图集>`。Rim/Hue/Levels 都非幂等，**绝不能在已加工的产物上再叠一层**，否则一次比一次亮、描边一次比一次粗。
5. **验收**：`Measure-IconRow` 与相邻原版行同屏预览，ratio/rim/色偏/亮度四项都落进原版区间即通过。

### 素材与基线来源

- 基线图集：发布库 `output` 的 git HEAD 版本，或落盘库 3673681380（只读，未经本轮改动）——取原始行用。
- 渲染图抠底：`max(R,G,B) <= 20` 从四边 flood fill 判背景；被枪体包围的纯黑孔洞（扳机护圈一类）需二次清理（`max <= 12` 且连通面积 ≥ 64px 才判背景）。

## 标准流程

1. **取证**：`Get-DdsInfo -RowHeight -ColumnWidth` 看清画布与行数；比较两个版本用 `Compare-DdsRows` 逐行定位，先定位再动手，禁止整文件回退。
2. **改内容**：
   - 搬格：`Copy-DdsRect`（保留原像素，零重绘）。
   - 清格：`Fill-DdsRect`（全透明）。
   - 补美术：`Import-DdsPng`（1:1 或 `-Fit` 缩放贴入，含 alpha）。
   - 扩画布：`Resize-DdsHeight`（只允许底部追加行，旧行原样搬运）。
3. **重建 mip**：文件 `mips>1` 且改了像素时执行 `Update-DdsMips`；`mips=0` 的图集不用管；改了高度时 `Resize-DdsHeight` 已自动重排。
4. **预览确认**：`Export-DdsPreview ... -Label` 输出到 TEMP，肉眼核对格子位置与图标是否错位。
5. **只落发布库**：改完 `git status` 应只看到目标 `.dds`（及配套 `.lua`）。落盘库一律只读比对（`Compare-DdsRows` / `Get-FileHash`），绝不手写；测试库按 `ns2-mod-workflow` 的默认口径逐文件同步并用 `Sync-File` 做复制 + MD5 校验。
6. **DDS 不热加载**：改完必须重启服务器/客户端或换图才生效。

## 硬约束

- 不在工作区内落临时脚本、中间 DDS、预览图；一律 TEMP，用完 `DeleteFile` 删除。
- **PowerShell 变量名大小写不敏感**：逐像素循环里写 `$B=$b[$i]` 会把数组 `$b` 覆盖成标量，随后整片 `NullArray`、循环变量 `$r` 也被同一行覆盖。像素分通道一律用 `$vB/$vG/$vR/$vA`，循环行号用 `$row`。
- `[CnDds]::ImagePlane` 只支持未压缩 32bpp BGRA 图集；DXT1/DXT5 的 `*display.dds` 会报 truncated image plane，不能当素材源。
- 图集处理是 `ns2-mod-workflow` 里“取证优先直接读源码”的正当例外：读 DDS 头、按网格搬像素、重建 mip 必须走 `DdsTools.ps1` 的函数；但临时脚本仍限 `%TEMP%`、当轮删除。单行命令里的 `$` 在终端工具内是安全的，只有再套一层双引号的 `powershell -Command "...$x..."` 才会被父 shell 展开成空串——那种场合改单引号或 `-File`。`.ps1` 里单引号字符串内不能再出现撇号（`mip'd` 会把字符串截断）。
- 图集行数变化前先确认 `GUIMarineBuyMenu.lua` 的 `ButtonTextureIndex` 最大值，索引指向画布外会直接显示异常。
- 不要用「整行复用别的格子」伪造缺失图标：那是假图标，用户会要求还原。缺美术就留空格并说明。
- 改完在发布库 `git status` 里应当只看到目标 `.dds`（以及配套 `.lua`），出现 png/ps1 说明流程走错了。
