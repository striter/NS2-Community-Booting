---
name: cnboombox-add-track
description: CNBoomBox 新增曲目端到端——mp3（或先解 .ncm）归一成仓库的 128kbps 无头 mp3、FMOD Designer 工程登记（sounddef + soundbank waveform + eventgroup simpleevent + nextid）、fmod_designercl 重建、回填 output\sound、追加 CNBoomBox.soundinfo、接进 FileHooks.lua kTracks 与 BoomBoxMixin 网络索引上限。Use when 往已有分类加歌、在指定位置插曲目、重建 CNBoomBox.fev / CNBoomBox_bank.fsb、FMOD 报 "Couldn't find sound file" 或 resolveSoundBankReferences 失败，或用户提到 ncm、加歌/加曲目/新增音轨/曲库、CNBoomBox.fdp、soundinfo。
---

# CNBoomBox 新增曲目

一条音轨要同时落进 **音频包** 和 **两张 lua 表**，任何一处漏掉都表现为"列表里有歌但点不动"或"构建失败"。全程只改发布库 `D:\Collaborate\NS2-Community-Booting`；落盘库只读比对、测试库每轮改动完成后默认逐文件同步，口径见 ns2-mod-workflow。

## 改动清单（缺一即失败）

| # | 位置 | 改什么 |
|---|---|---|
| 1 | `Sounds\<分类>\` | 放源 mp3（128kbps、无 ID3 头）；源若为 ncm 先解密（可选） |
| 2 | `CNBoomBox.fdp` | 四处登记：`sounddef`、`soundbank` 内 `waveform`、eventgroup 的 `simpleevent`、`sounddef_nextid` +1 |
| 3 | `CNBoomBox.fev` / `CNBoomBox_bank.fsb` | 用 fmod_designercl 重建 |
| 4 | `output\sound\` | 回填上面两个产物 |
| 5 | `output\sound\CNBoomBox.soundinfo` | 追加 `/<分类>/<事件名>` = `-1` |
| 6 | `output\lua\CNExoBoombox\FileHooks.lua` | `kTracks.<分类>` 插入 `PrecacheAsset("sound/CNBoomBox.fev/<分类>/<事件名>")` |
| 7 | `output\lua\CNExoBoombox\BoomBoxMixin.lua` | `selectedTrackIndex` 的上限（当前 64）要能覆盖分类内最大序号 |

## 工具库（`scripts\`，直接调用，不要每次重写临时脚本）

| 脚本 | 用途 | 调用 |
|---|---|---|
| `scripts\ncm2mp3.ps1` | ncm 解密 + 转 128k + 去 ID3v1/v2，自校验首字节 | `-Source <x.ncm> -Target <工程>\CNBoomBox\Sounds\<分类>\<名>.mp3` |
| `scripts\fdp-add-track.ps1` | fdp 四处登记（克隆同分类块、自动 nextid、保持换行） | `-Event <事件> -Category <分类> -SoundFile 'sounds/<小写分类>/<文件名>.mp3' [-DryRun]` |
| `scripts\build-cnboombox.ps1` | fmod_designercl 构建 + 回填 `output\sound` + 还原 undo-log + MD5 对照 | 无参（可 `-NoCopy` 只构建） |

三个脚本都是纯 ASCII、无外部依赖，退出码非 0 或断言失败即中止；验证过的行为写在各自文件头注释里。新增工具直接往这个目录加，工作区与本条 skill 之外不留任何 ps1。

## 步骤

### 1. 准备音频（按源文件类型二选一）

**分支 A：已有 mp3（默认路径）** —— 跳过解密，直接进第 2 步。只检查是否带 ID3v2 头：仓库现有音轨从帧同步 `FF FB` 直接开始，带 ID3 头会与既有条目不一致，需剥掉（含尾部 128 字节 `TAG`）。

**分支 B：`.ncm`（网易云，可选）** —— 仅当源文件是 ncm 才需要。一条命令走完解密 + 转码：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\ncm2mp3.ps1 `
    -Source 'D:\CloudMusic\VipSongsDownload\Xxx.ncm' `
    -Target '<工程>\CNBoomBox\Sounds\<分类>\<文件名>.mp3'
```

脚本内部：`CTENFDAM` 头 → AES 解出音频 key → 封面段用**候选偏移试解**定位音频起点（命中 `49 44 33` 或帧同步才继续，避免硬算偏移出错）→ 整体 XOR → ffmpeg 128k 去 ID3 → 校验输出 `FF FB` → 落到目标。工作目录在 `%TEMP%`，退出即删。算法细节与失败路径见 [reference.md](reference.md)。

### 2. 对齐码率

仓库现有音轨是 **128kbps**。高码率源必须先降，否则包体无谓变大、与其它曲目听感不一致。

本机无 ffmpeg 时用系统自带的 Media Foundation（见 reference.md 的 PowerShell 片段）。转码后会带 ID3v2 头，记得剥。

### 3. 登记 fdp（用脚本，别手写 XML）

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\fdp-add-track.ps1 `
    -Event Thriller -Category EN -SoundFile 'sounds/en/Michael Jackson - Thriller.mp3' [-DryRun]
```

脚本做的事：读 `<sounddef_nextid>` 取新 id（`<事件>_<id>`）→ 克隆同分类首个 `simpleevent`、文件首个 `sounddef`、soundbank 首个 `waveform`（因此自动继承该分类的 `volume_db`/距离/`bankname`）→ 三处插入 + nextid +1 → 按原换行、ASCII 写回并打印字节/CR/LF/nonAscii/BOM 自检。

- 先加 `-DryRun` 看计划：`Lines: X -> Y` 必须满足 `Y - X == 39 + 54 + 204`（三块各自的行数），再真写。
- 三处缺一即失败：漏 soundbank 的 `waveform` → `resolveSoundBankReferences() failed` + `Couldn't find sound file`。
- 事件名 = soundinfo 路径最后一段 = `PrecacheAsset("sound/CNBoomBox.fev/<分类>/<事件名>")` 最后一段；只允许字母数字，重名会被脚本拒绝。
- fdp 内的先后**不影响**播放列表顺序，列表顺序只由 `kTracks` 数组下标决定。
- 路径一律小写目录 + 磁盘原名（可含空格、撇号）；脚本会校验目录段与 `-Category` 一致。

### 4. 构建与回填

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\build-cnboombox.ps1
```

- 用 `D:\FMOD Designer\fmod_designercl.exe`（4.44.63，目录内自带 x86 `libmp3lame.dll`）。Steam `utils\` 那份同版本但缺 lame，会 `Encoder initialization failed`。
- 脚本切工作目录到 fdp 所在目录（相对路径 `sounds/...` 才找得到）、构建后回填 fev/fsb 到 `output\sound`、打印两侧 MD5 应相等、并 `git checkout` 还原被构建改写的 `undo-log.txt`。
- `*.fsb` 被 `.gitignore` 排除，只有 `.fev` 进版本库；但 fsb 仍必须回填到 `output\sound` 才能发布。
- 崩溃 `0xC0000005` 优先怀疑 fdp 文本被写坏（截断的标签、错位闭合符）。

### 5. 回填产物与 soundinfo

- `CNBoomBox.fev`、`CNBoomBox_bank.fsb` 由上一步的构建脚本自动复制到 `output\sound\`（构建产物在工程根，不能直接用）。
- `output\sound\CNBoomBox.soundinfo`：紧跟在同分类条目后追加两行，格式 `<事件路径>` 与 `<参数>`（`-1`）。**必须 CRLF、无 BOM**，写坏会让整个分类静音。

### 6. 接入 lua 表

`FileHooks.lua` 的 `kTracks` 表按分类排列，键就是列表显示顺序：

```lua
kTracks =
{
    EN =
    {
        PrecacheAsset("sound/CNBoomBox.fev/EN/Existing"),
        PrecacheAsset("sound/CNBoomBox.fev/EN/NewSong"),   -- 插在第几位就决定列表第几首
    },
}
```

- `name` 用歌曲英文原名，不加 `assetBattle` 之类字段（其余 EN 条目都没有）。
- `name` 里**不要带艺人名**：本地播放器会把行拼成 `name - artist`，写成 `阿黛 - 雨爱 (DJ版) - 阿黛` 就会出现三段重复。只留歌名（混音信息保留，如 `大地之子-mix`），艺人放进 `artist`。
- 想插在第 2/3/4 位就在对应下标**逐个**插入，顺序即 UI 顺序。
- 索引上限：`BoomBoxMixin.lua` 里 `selectedTrackIndex` 是网络变量，形如 `integer (0 to 64)`。分类曲目数逼近上限时先扩容，否则选到超限曲目会被网络层截断。

## 陷阱

- **`.ncm` 的 AES core key 不是字符串 "neteasecloudmusic"**，是 16 字节 `hzHRAmso5kInbaxW`（hex `68 7A 48 52 41 6D 73 6F 35 6B 49 6E 62 61 78 57`）；别照名字猜密钥，先按 reference.md 的表取。
- **PowerShell 定位 XML 插入点时，闭合标签长度按实际字符数算**（`</simpleevent>` 是 14 字符，不是 13）；少算一位会截掉 `>`，fmod_designercl 直接 `0xC0000005` 崩溃，看起来像环境问题。
- **`resolveSoundBankReferences()` 失败先查 soundbank 的 waveform 清单**，不要先去怀疑大小写、`.fsbcache` 缓存或 fsb 反查。
- fev/fsb 是二进制资产，客户端**必须重启**才加载；lua 表改动同样不热加载。
- 新增音轨后 `CNBoomBox_bank.fsb` 会到几百 MB，工坊上传与客户端下载时间都会变长，发布前确认这是预期。

## 验证

1. `Read` 复核改动行段（工具集里没有 `GetProblems`，别去调）；fdp 改动后 `git diff` 只包含预期的四处。
2. 构建退出码 0，`soundinfo` 分类条目数与 `kTracks` 长度一致。
3. 进游戏开 BoomBox，该分类能列出新曲、能播放、切歌正常，`log.txt` 无 `resolveSoundBankReferences` 或缺失素材报错。

## 参考

- `scripts\`：可复用工具（ncm2mp3 / fdp-add-track / build-cnboombox），参数与已验证行为见文件头注释。
- [reference.md](reference.md)：ncm 解密算法与偏移表、转码与去 ID3 的 PowerShell 片段、fdp 片段模板。
- ns2-mod-workflow：三库模型、CRLF/BOM、测试库同步。
