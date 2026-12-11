---
name: ns2-bitmap-font-outline
description: NS2 位图字体（.fnt + 图集）描边与调优——引擎只把图集 RGB 亮度当覆盖率（单字形只能一色，白芯黑边必须靠 outline 图集或 8 方向偏移环）；多页 fnt 共用一个 scaleW/scaleH 且 `common pages=` 是权威页数；重做拉丁要与汉字同构（同一 pad/base/墨迹标定）；描边只在外部背景里膨胀并保护内孔；验收必须模拟引擎双线性重采样（禁 GDI 系统字体、截图擦除、ColorMatrix 调色、整数最近邻放大）。Use when 改 fontsOverride 下的 .fnt/.png 字库、做或调描边字库、字体边缘发虚/缺边/错位、字母内部发黑或成空心字、字芯发灰、拉丁字距/字形变形、拉丁与汉字粗细大小不一、fnt 里 page0/page1 重复定义同一 char，或用户提到 字体描边、字库、fnt、BMFont、outline、字重、cap、地名/按钮文字外观。
---

# NS2 位图字体描边与字库裁剪

## 三库口径（与 ns2-mod-workflow 一致）

| 名称 | 路径 | 说明 |
|---|---|---|
| 发布库 | `D:\Collaborate\NS2-Community-Booting` | git 仓库，唯一源；字体产物在 `output\fontsOverride\` |
| 落盘库 | `...\4920\2707698282` | `publish_id` 对应目录，不手改 |
| 测试库 | `...\4920\2950556522` | 多开共享，会被其他会话整写；不作判据，每轮改动完成后默认逐文件同步 + 双侧 MD5 |

`fontsOverride\` 里的同名文件会接管运行时 `fonts/*.fnt`。所以"游戏里 `Fonts.kArial_Small` 加载的是哪份"要看部署目录的 `fontsOverride\Arial_Small.fnt`，**不是** `core\fonts` 那份；`Fonts.kXxx` 不会自动读 `fontsOverride/`，要靠 lua 侧 `GetFileExists` + `PrecacheAsset` 覆盖字体名。

## 引擎渲染模型（决定一切的前提）

1. **引擎把图集 RGB 亮度当字形覆盖率**，`SetColor` 做乘法着色，alpha 通道不参与。
2. 由此两条硬结论：把黑色描边画进图集 RGB = 覆盖率 0 = 透明看不见；一个字形的最终色 = 覆盖率 × 颜色，**单字形只能一种颜色**，做不出"白芯 + 黑边"。
3. BMFont 的 `alphaChnl=1` 通道是**整块实心剪影**（字芯 ∪ 描边铺满 char 框），拿它当描边蒙版会生成黑方块。
4. **`common ... pages=N` 是权威页数**，与文件里实际有几行 `page id=` 无关。`pages=1` 却存在 `page id=1` 时，整页 char 被判 `out of range` 全部丢弃 → 汉字退回官方 Noto 细体、无描边，而 page0 拉丁照常显示（`chars count` 与实际行数不符引擎也不校验）。
5. **多页 fnt 共用一个 `scaleW/scaleH`，两页图必须同尺寸**；尺寸不同时改 `pages` 也救不了（小页按大页比例错位采样），唯一修法是**合图**：把小页贴进大页空白区、该页每个 char 的 `y += 偏移`、其余行改 `page=0`、`pages=1`、删多余 `page id` 行。合图时逐像素只搬 R 通道（引擎只看 RGB 亮度），存盘前统一 `A=R=G=B`；并删掉后写页里重复的 ASCII，否则拉丁被小号覆盖。

## 三条实现路径

| 方案 | 代价 | 适用 |
|---|---|---|
| A. 描边字库（烘焙） | 多一套图集；每处文字只多 1 个 item | 优先。要真 2px 边、item 数敏感 |
| B. 8 方向偏移环 | 每处多 8 个 item | 目标字体没有描边图集时（如官方 Arial） |
| C. `SetDropShadow*` | 0 额外 item | 只要方向性投影，不要四周环 |

B 的 8 个方向缺一不可：`{(-1,-1),(-1,0),(-1,1),(0,1),(1,1),(1,0),(1,-1),(0,-1)}`。只放两条对角副本会在另两条对角完全缺边，表现为斜笔画"断电"。细笔抗锯齿字体（笔画 1~2px）不要用方案 A：膨胀会淹掉内腔、灰边又让 flood fill 漏进内腔，直接走 B。

## 方案 A 生成工艺

对每个 char 矩形：

1. **种子**：`max(R,G,B) > 90` 判为笔画（用 RGB，**不要用 alpha**）。
2. **膨胀**：4 邻域 `max` 做 2 遍 = 2px（不走对角，避免密集字粘连），且**只在 char 矩形内**做——读到矩形外会把邻格拖进来变成 3px。
3. **内部孔洞保护**：从 char 框四边 flood fill `cov < 32` 得"外部背景"；没被访问到的低覆盖区是封闭内腔（"口""西"、D/A/0 的 counter），**膨胀只能长在外部背景里**，否则小孔被 2px 膨胀填成黑块。
4. **柔化**：3×3 平均得到抗锯齿边缘。
5. **写回**：`R=G=B=A=v`，尺寸与坐标不变，fnt 只改 `page` 文件名。

标定关系：`grow=1` ≈ 1px 边、`grow=2` ≈ 2px，`grow=3` 起笔画间隙全糊。**边宽天花板是字框 slack**（pad 决定），要更粗只能加大 pad，但 pad 超过与汉字同构的值就不再同构。图集里的像素边宽 ≠ 屏幕观感：缩到显示尺寸并叠抗锯齿后，2~3px 的汉字描边观感只有 1~1.5px，所以同批生成的拉丁用 2 遍同档，3 遍会偏重成"黑框空心字"。

## 单页化口径（现用发布形态）

发布内容是一份 fnt + 一张图：全部 char 统一 `page=0`、`page id=0` 指向实际存在的那张图、删多余 `page id` 行、`chars count` 写真实合计值。判定标准只有三条：`pages` 与实际 `page id` 行数一致、每个被引用的 png 真实存在、`page=N` 的 char 不超过 `pages`。

- 只在"确实要重置图集"时才扩成两页，且必须同尺寸（见引擎模型第 5 条）。
- 拉丁若由图内后写的重复 ASCII 提供，观感一定偏小偏灰——那是机制问题，不是字体选错。

## 重建整页图集（换西文字体）

page0 西文与 page1 汉字风格差过大时，改 `xadvance`/`yoffset` 只能调间距和基线，**消除不了字形风格差**，只能整页重做。

**先量汉字，再让拉丁与它同构（同一套 pad）**：

- 量法（只读图集，不靠猜）：对汉字页每个 char 框扫 `>32` 的墨迹包围盒，统计**墨迹高**与**四边 inset** 的众数。当前汉字档是墨迹高 18、四边 inset 3 → 框 = 墨迹 + 四边各 3px = 24，即 `Pad = 3`。**千万别把 char 框尺寸当墨迹尺寸**（差 6px，这是"拉丁做出来比汉字大 20%"的根源）。
- pad 既是留白也是**描边能长多粗的唯一空间**：pad 1 最多 1px 边，pad 3 才够 2~3px——"拉丁黑边比汉字细"的根本原因就在这。
- 基线：`base = 20`，墨迹顶在 `base - 墨迹高` 行；拉丁用同一公式，底对齐自动成立。

生成规则：

1. **size 与字重正交**：`Cap` 定字多大、字重定笔画多粗；换字重必须重新反算 em（`AddString` 取路径后迭代 `em *= Cap / h`，6 次收敛到 'H' 墨迹高 = Cap）。
2. **路径原点不是基线**：`GraphicsPath.AddString` 原点是 em 顶，`ascent = FontFamily.GetCellAscent(style) * em / GetEmHeight(style)`（参数是 `FontStyle`，传 int 编译不过）；别把 `b.Top` 当绝对行坐标，换成 `inkTopAboveBaseline = ascent - b.Top`。
3. **同构坐标**（`Pad = 3`，不加任何 hand shift）：`w = ceil(b.Width) + 2*Pad`、`h = ceil(b.Height) + 2*Pad`、`xo = Round(b.X) - Pad`、`yo = Round(base - inkTopAboveBaseline - Pad)`。用"墨迹顶相对基线"表达后，大小写/x 高/上伸部/下伸部全都不需要特判，且大写字母的 `yoffset` 会与汉字 char 完全相同。
4. **advance 沿用原 fnt 的 `xadvance`**（该值已含 +2 修连体），不要重测——重测会把 +2 抹掉。
5. **排版**：定宽 shelf packing、格间留 1px 缝、高度向上取 2 的幂。图集宽高变量别叫 `$W/$H`——PowerShell 变量不区分大小写，会在 per-glyph 循环里被 `$w/$h` 覆盖，表现为所有 char `x=0` 且纵向溢出；用 `$AtlasW/$AtlasH`。
6. **必须存 32bpp ARGB 且 `A = R = G = B = 覆盖率`**：`FillPath` 纯白填充只写 alpha、RGB 留 255，引擎按 RGB 亮度取覆盖率 → 抗锯齿边缘被当满覆盖率、笔画变硬变粗；存 `Format24bppRgb` 更糟（alpha 补 255，整格当不透明矩形贴出，每个字母背后一块黑方块）。存盘前 `LockBits(ReadWrite)` 逐像素写回并复核 `rgb != alpha` 的像素数为 0。配 `SmoothingMode=AntiAlias` + `PixelOffsetMode=Half`（不要 `HighQuality`），`TranslateTransform` 偏移量先 `Round`，否则整页被摊成半像素发糊。
7. **fnt 侧**：丢掉旧 page0 char 行、写入新行，`common`/`info`/`page` 与另一页保持不动，`chars count` 写真实合计。
8. **lua 侧缩放**：两页同构后地名用同一个 scale 系数，**不要再给纯拉丁单独乘系数**——两套系数必然带来大小不一致的观感。

GDI 只用来**生成图集**，验收仍必须读生成后的图集做双层渲染。

## 拉丁字体选型原则

- **不要自制一个与 fnt 头 `info face=` 不同的字体**：fnt 头是 `Agency FB Extended`，汉化包本来就出自 Windows 自带的 `AGENCYR/AGENCYB.TTF`；从系统字体目录重渲染，字形、字重、窄体比例才天然对得上。参考档：`Cap=18`、`Pad=3`、`base=20`，Agency FB Regular em≈23.56 / ascent≈21.73，Bold ascent≈22.74，'H' 墨迹 18 时字框 16×24、`yoffset=-1`（与汉字 char 一致）。
- **字重要原生 Bold**：Agency FB Bold 笔画约 2.4px、自带柔和灰阶，与汉字同档；Regular 偏细；Arial/Arial Bold 是方块几何、风格差最大；雅黑/黑体做拉丁时 x 高比例与汉字对不上。
- **字芯发灰靠换字重解决，不要靠调参**：二值化（`cov>=128?255:0`）会硬边发细，覆盖率 boost、gamma 提亮、4× 超采样下采样只会更灰或更胖——这些路线都不成立。保留抗锯齿灰阶 + 孔洞保护就是"中间干净"的正解。
- 汉字图集（墨迹 18）不要动：整库换粗字体重绘后叠描边会连成黑带；把现有墨迹双线性放大只会发虚。

## 字与字粘在一起（要加字距）

BMFont 的 `xadvance` 常等于墨迹宽，墨迹间隙本来就是 0，叠 2px 描边后邻字黑边直接糊成一块。

**唯一正确解法是改 `xadvance`**：`width/height` 同时是源矩形和显示尺寸，改它 = 裁字，必须重做图集；`xadvance` 只是步进，改它不动图集、不裁字，主 fnt 与 outline fnt 要逐行同改（两边 ASCII 行必须完全一致）。+2px 是平衡档，且汉字与拉丁都要加。

## 汉化 fnt 的重复 char 陷阱

汉化流程会在 page1 里**再写一遍拉丁字符**，坐标尺寸与 page0 不同；引擎按后写覆盖，于是拉丁被换成另一套，表现为**字距被拉开、字形变形**（不是"字体选错"，也不是 scale 问题）。

```powershell
$all = Select-String -Path $fnt -Pattern '^char id=(\d+)' | ForEach-Object { [int]$_.Matches[0].Groups[1].Value }
($all | Group-Object | Where-Object Count -gt 1) | Select-Object Name,Count
```

修复：删掉 `page=1` 且 `id < 128` 的行并同步 `chars count=`；改完复核 `page1 ASCII = 0`、`page0 ASCII = 95`、`char id=65` 只剩一条。

## 验收（唯一可信的画法）

必须**按游戏真实链路**渲染：读 fnt 坐标 → 从图集按覆盖率采样 → `SetColor` 语义合成 → 叠加描边/阴影层。禁止：

- 用 GDI 的 `System.Drawing.Font("Arial")` 模拟游戏文字（矢量 ≠ 位图，会给出错误预期）；
- 在用户截图上用矩形模糊擦掉原字再重绘（留下糊块和硬边）；
- 用 `ImageAttributes` + `ColorMatrix` 调暗/染色图集：`Matrix33` 是 **alpha 缩放**而非 RGB，设 0 会让整层彻底透明；RGB 缩放要用 `Matrix00/11/22`；
- 把源像素按 `Scale*Zoom` 画成整数块（最近邻）：等于把图集直接放大，**二值图集在这种预览下必现锯齿台阶**，会误导你弃用正确方案。要按 `X/Z` 反算源坐标做**双线性插值**（Z = 缩放系数 × Zoom）。

正确做法：先用 `LockBits` 把图集压成 `A = RGB 均值（覆盖率）、RGB = 目标色`，再做普通 alpha 混合。**颜色按实机像素反推**（实机正文像素亮度就是最终色，说明 `SetColor` 的 alpha 已被乘进颜色，绘制时 alpha=1），别按"颜色 255 × alpha"想当然。必须**分两趟**画——先全部描边层再全部正文层，逐字符交替会让后一字的描边盖住前一字的正文。画完用像素统计复核（描边图 `cov=255` 计数明显大于主图），别靠眼睛。

## 排错表

| 现象 | 根因 |
|---|---|
| 汉字整串消失、变成细体 Noto，拉丁却正常 | `pages=1` 却有 `page id=1`，整页 char 被判 out of range |
| 另一页整页错位/消失，改 `pages=2` 也无效 | 多页共用 `scaleW/scaleH`，两页图尺寸不同 → 只能合图 |
| 头顶名中文又小又挤、改 `Fonts.kInsight` 没反应 | 该字体是引擎原版，不自动读 `fontsOverride/`；要 lua 覆盖字体名，且 fnt 必须合法单页 |
| 描边层是黑方块 / 字被黑底框住 | 用 alpha 通道做剪影；或图集存成 24bpp（alpha 补 255） |
| 字内空隙糊成一团 | 膨胀没做孔洞保护，或 `grow` 过大 |
| 细笔字体整字膨胀成实心团块 | 抗锯齿细笔画不适用方案 A，改用 8 方向环 |
| 斜笔画黑边断开 | 偏移环只放了 2 条对角 |
| 拉丁字距被拉开、字母变胖 | fnt 里 page1 重复定义 ASCII |
| 拉丁与汉字风格差太多（窄体 vs 黑体） | page0 字形本身不搭，改 advance/yoffset 无效，只能整页重建 |
| 重建后 yoffset 多出 ~29 | `AddString` 以 em 顶为原点，漏了 `Translate(0,-ascent)` |
| 重建后汉字底边对不齐 | 基线参考取了第一个 page1 char（可能是小号拉丁）而非众数 |
| 拉丁比汉字高一截、看着又大又高 | 把 char 框尺寸当墨迹定 cap；要按**墨迹**定标（cap 18、pad 3、墨迹顶落在第 2 行） |
| 加了描边后字与字粘成一块 | `xadvance` 等于墨迹宽，统一 `+2`（主/outline 两份 fnt 同改） |
| 只有"纯拉丁"文字比汉字大 | 纯拉丁走了另一条字体路径（另一个 `Fonts.*` × 自己的 scale 系数），根本没用到本图集；统一到同一路径同一个系数 |
| 拉丁字母没有黑边，汉字却有 | 描边图集沿用墨迹等大的字框，膨胀全被裁掉；字框要含 pad 才有地方长边 |
| 拉丁黑边明显比汉字细 | 拉丁页 pad 小于汉字页 slack → 必须同 pad、同遍数 |
| 拉丁黑边比汉字重、像黑框空心字 | 膨胀遍数多给了一遍 |
| 拉丁字母内部是黑的、counter 糊成空黑 | 膨胀没做孔洞保护，孔壁各吃 1px 后闭合 |
| 笔画又细又灰、比汉字暗一档 | 字重不够，换原生 Bold 并重新反算 em；二值化只治灰不治细 |
| 拉丁整体下移、底部比汉字低 | `yoffset` 多了一个 hand shift；同构公式下大写字母的 yoffset 应与汉字 char 相同 |
| 预览图里拉丁没有描边、汉字有 | ① `ColorMatrix.Matrix33=0` 把描边层弄透明；② 汉字主图 RGB 自带黑边，直接 alpha 混合看着像有边 |
| 拉丁笔画发硬、边缘发胖 | 主图 `rgb != alpha`，抗锯齿边缘被当满覆盖率；存盘前写回 `A=R=G=B` |
| 预览好看、游戏里不一样 | 预览用了 GDI 或原版 core 字体，游戏被 `fontsOverride` 接管 |
| 改完没生效 | 图集是编译进包的，要重启客户端/换图 |
| PS 报「数组索引表达式后面缺少 ]」 | 二维下标写进方法参数（`[math]::Round($arr[$i,$j])`），逗号被当参数分隔；先落变量再调用 |

## 硬约束

- 改动只落发布库；测试库每轮默认逐文件 `Copy-Item` + 双侧 MD5 同步，落盘库不写。
- fnt 保持 LF、UTF-8 无 BOM；lua 保持 CRLF 无 BOM（改完查 `CR == LF`）。
- fnt 的 `char width/height` 同时是源矩形与显示尺寸，改数值 = 裁字；fnt 头 `scaleW/scaleH` 与贴图实际尺寸不符属正常，引擎按实际尺寸。
- 预览脚本与参数放 `%TEMP%`、纯 ASCII、跑完删除，工程内零残留（逐像素算描边属二进制处理，是“取证优先直接读源码”的正当例外）；单行命令里的 `$` 在终端工具内可用，只有再套一层双引号的 `powershell -Command "...$x..."` 才会被父 shell 吞掉，那种场合改单引号或 `-File`。

详细脚本骨架、fnt 字段与验证命令见 [reference.md](reference.md)。
