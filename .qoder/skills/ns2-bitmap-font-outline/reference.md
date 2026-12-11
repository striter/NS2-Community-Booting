# 参考：fnt 结构、生成脚本骨架与验证命令

## 1. fnt 文本结构

```
info face="Arial" size=27 bold=0 ... padding=0,0,0,0 spacing=1,1 outline=0
common lineHeight=27 base=21 scaleW=1024 scaleH=1024 pages=1 packed=0 alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0
page id=0 file="Arial_Small_0.png"
page id=1 file="Arial_Small_1_0.png"      ← 汉化版才有
chars count=3070
char id=65   x=320  y=404  width=17 height=17 xoffset=-1 yoffset=4 xadvance=15 page=0 chnl=15
```

字段含义（渲染时全部要用）：

| 字段 | 用途 |
|---|---|
| `width` / `height` | **既是图集源矩形尺寸，也是字形显示尺寸**，改它等于裁字 |
| `xoffset` / `yoffset` | 相对笔位/基线偏移；绘制顶 `y = base - height + yoffset` |
| `xadvance` | 笔位前进量（字距） |
| `page` | 取哪个图集文件 |
| `scaleW/scaleH` | 常与实际贴图尺寸不符，引擎按贴图实际尺寸，**不要据此改** |
| `common pages` | **权威页数**，必须等于实际 `page id=` 行数，否则整页 char 被丢弃（汉字全失效） |
| `padding` / `spacing` | 决定 char 框外留白，膨胀描边时不能超出，否则被裁 |

第一分钟就该查的加载报错（客户端 `%APPDATA%\Natural Selection 2\log.txt`）：

```
ClientGame::LoadComplete : Error: Font <path>: char 40722 is on page 1, which is out of range
ClientGame::LoadComplete : Error: Font <path>: page id 1 is out of range
```

出现即 `common ... pages=` 写小了。汉化字体普遍带 `page id=1` 却仍声明 `pages=1`，逐个文件都要查。

拉丁字距的经验关系：`xadvance ≈ width + 1`。若某页的 `xadvance` 明显大于 `width+1`，八成是重复定义的放大套。

## 2. 描边字库生成（核心片段）

```csharp
// 每个 char 矩形独立处理
double[] seed = new double[w * h];
for (int j = 0; j < h; j++)
  for (int i = 0; i < w; i++)
    seed[j * w + i] = Lit(sb, stride, c.X + i, c.Y + j) ? 1.0 : 0.0;   // max(R,G,B) > 90

// 内部孔洞：从四边 flood fill 背景，得到"外部可达"
bool[] outside = new bool[w * h];
// 用 Stack<int> 从四边 seed==0 的像素出发，只走 seed==0 且 !outside 的 4 邻域

// 膨胀 grow 遍（4 邻域，不取对角）
for (int pass = 0; pass < grow; pass++)
{
    double[] d = (double[])m.Clone();
    for (...) if (d[idx] == 0 && (上下左右任一 m > 0)) d[idx] = 1;
    m = d;
}

// 清掉被围死的内腔
for (int k = 0; k < w * h; k++)
    if (seed[k] == 0 && !outside[k]) m[k] = 0;

// 3x3 平均柔化后写 R=G=B=A
byte v = (byte)Math.Round(255.0 * sum / n);
ob[oi] = v; ob[oi + 1] = v; ob[oi + 2] = v; ob[oi + 3] = v;
```

要点：

- `Lit()` 用 `max(R,G,B) > 90`。原图笔画 RGB=255、背景 RGB=0、抗锯齿在中间。
- 输出图集尺寸必须与源一致，只覆盖 char 矩形内像素，其余保持 0。
- `LockBits` 取 `stride` 后按 `y*stride + x*4` 定位；目标位图要自己锁一次拿 `ds`，不能假设与源 stride 相同。
- 生成完用文本替换产出 `.fnt`（只改 `page ... file=` 两行），并核对字节数差值 = 两个新名字长度差。

## 3. fnt 去重复 ASCII（可直接改路径复用）

```powershell
$p = '<fontsOverride>\Arial_Small.fnt'
$text = [System.Text.Encoding]::UTF8.GetString([System.IO.File]::ReadAllBytes($p))
$lines = $text -split "`n"
$kept = New-Object System.Collections.Generic.List[string]
$removed = 0
foreach ($l in $lines) {
    if ($l -match '^char id=(\d+)' -and [int]$Matches[1] -lt 128 -and $l -match 'page=1') { $removed++; continue }
    $kept.Add($l)
}
$out = ($kept -join "`n")
$count = ([regex]::Matches($out, '(?m)^char id=')).Count
$out = $out -replace 'chars count=\d+', "chars count=$count"
[System.IO.File]::WriteAllText($p, $out, (New-Object System.Text.UTF8Encoding($false)))
```

改完必须验：

```powershell
"page1 ascii=" + (Select-String -Path $p -Pattern '^char id=(\d+).*page=1' |
    Where-Object { [int]$_.Matches[0].Groups[1].Value -lt 128 }).Count
"page0 ascii=" + (Select-String -Path $p -Pattern '^char id=(\d+).*page=0' |
    Where-Object { [int]$_.Matches[0].Groups[1].Value -lt 128 }).Count
Select-String -Path $p -Pattern '^char id=65 ' | ForEach-Object { $_.Line }
```

判据：`page1 ascii=0`、`page0 ascii=95`、`id=65` 只剩一行。行尾要保持原样（先数 `LF` 与 `CRLF`，改完要求 `loneLF=0`）。

## 4. 真实链路验收渲染

流程：

1. 解析 fnt 得 `id → {x,y,w,h,xoff,yoff,adv,page}`；同 id 多行时按 `page` 过滤（想验证"被覆盖"就取后写者）。
2. 图集读进 `byte[]`（`Format32bppArgb`，内存序 B,G,R,A），覆盖率取 `max(R,G,B)`（或 R，因为图集已 flatten）。
3. **必须双线性插值，禁止最近邻**：`Z = Scale * Zoom`（`Scale=1.15` 对应游戏内 1.15 倍缩放），屏幕像素 `X` 反算源坐标 `gx = X / Z - pen`，在源图上做 4 点双线性；`pen += adv * Scale`。用最近邻会把二值图集放大成锯齿台阶，误导你弃用正确方案。
4. 合成颜色按**实机像素反推**，不要用“颜色 × alpha”：先取截图里正文与背景的实测亮度作为最终色，即 `lerp(dst, color, cov)`、alpha 固定 1。
5. **分两趟**：先全部描边层，再全部正文层；逐字交替会让后一字的描边盖住前一字的正文。
6. 输出图用 `$Zoom=4` 左右（双线性放大）给用户看，并同时统计 `cov=255` 像素数（描边图必须明显多于主图）。

不要做的三件事：

- `new Font("Arial", 31)` + `Graphics.DrawString` 冒充游戏文字；
- 把用户截图里的原字用矩形区域盒式模糊擦掉再重画；
- 用 `ColorMatrix.Matrix33` 调图集色调（那是 alpha 缩放，会让整层变透明）。

## 5. PowerShell 5.1 内联 C# 坑

| 坑 | 现象 | 处理 |
|---|---|---|
| `int[,]` 与 `int[]` 混用 | "无法将 int[] 隐式转换为 int[*,*]" | 统一用一维 `int[]`，自己算 `y*w+x` |
| 缺 using | "当前上下文中不存在名称 InterpolationMode" | 加 `using System.Drawing.Drawing2D;` |
| 未使用变量/字段 | `Add-Type` 报 warnaserror 编译失败 | 删干净，别留占位 |
| 类名重复 | 同一会话二次 `Add-Type` 同名类报错 | 每版换类名（带递增后缀） |
| LockBits 期间 `GetPixel` | 抛异常/脏读 | 锁定后只用缓冲字节 |
| 中文进脚本 | 无 BOM UTF-8 被按 ANSI 解析 | 脚本纯 ASCII，中文用 `[char]0x897F` |
| 再套一层双引号的跨进程调用 `powershell -Command "...$x..."` | 父 shell 先把 `$x` 展开成空串，报 CommandNotFoundException 或「字符串缺少终止符」 | `-Command` 改单引号包裹，或落 `.ps1` 走 `-File`；终端工具直接执行的整行命令里 `$` 安全，不必拆成无变量长串 |

## 6. 收尾校验（同步到测试库）

```powershell
$files = @('output\lua\<本轮改动的 lua>',
           'output\fontsOverride\<本轮改动的 fnt>',
           'output\fontsOverride\<本轮改动的 png>')
foreach ($f in $files) {
    $a = (Get-FileHash (Join-Path $repo $f) -Algorithm MD5).Hash
    $b = (Get-FileHash (Join-Path $test $f) -Algorithm MD5).Hash
    "{0,-58} {1}" -f $f, $(if ($a -eq $b) { 'SAME' } else { 'DIFF' })
}
```

期望全部 `SAME`。不写死基线字节数与 MD5：每次以发布库当前文件的哈希为准，双侧相等即通过。

`fontsOverride\` 目录里未发布的自制中间件（多余的 `_0.png`、`_outline*` 之类）必须不存在；fnt 里 `page id=` 行只能有 1 条且 `pages=` 必须等于它。
