# 参考：ncm 解密 / 转码 / fdp 片段

## `.ncm` 解密（可选，仅当源文件是 ncm）

已封装为 `scripts\ncm2mp3.ps1`（解密 + 128k + 去 ID3 + 首字节自校验，工作目录在 `%TEMP%` 自动清理）。正常加歌直接调用它，**不要照下面算法重写脚本**；只有它报错时再用本节内容排查。

算法来源：开源实现 `taurusxin/ncmdump`（`src/ncmcrypt.cpp`）。文件头 `CTENFDAM`。以下偏移与 keybox 写法逐条对齐该源码，解出的音频首字节应为 `49 44 33`（ID3）。

### 密钥

| 用途 | 值 |
|---|---|
| AES core key（keybox 生成） | 字符串 `hzHRAmso5kInbaxW`，hex `68 7A 48 52 41 6D 73 6F 35 6B 49 6E 62 61 78 57` |
| meta 段 key | `#14ljk_!\]\&0U<'(` |

### 文件结构

```
magic(8) = "CTENFDAM"
gap(2)
keyLen(4 LE)             -- 长度字段全部小端
key(keyLen)              -- 逐字节 XOR 0x64 → AES-128-ECB/CoreKey 解密 → 去 PKCS7
                           明文前 17 字节 = "neteasecloudmusic"，其后才是音频 key
metaLen(4 LE)
meta(metaLen)            -- 前 22 字节 "163 key(Don't modify):" 去掉后 base64 解码，
                           再用 meta key AES-ECB 解密，明文去 "music:" 前缀 → JSON
crc32(4) + imgVersion(1) -- 共 5 字节
coverLen(4 LE)           -- 图片字节 + 填充，不含 n 字段
n(4)                     -- 实际图片字节数
image(n) + padding(coverLen - n)
audio                    -- 起点 = 读完 n 之后的偏移 + coverLen
```

封面段长度各文件不等（可能没有填充），**不要硬算偏移**：按候选值逐个试解前 4 字节，命中 `49 44 33`（ID3）或 `FF` 且 `(b1 & 0xE0) == 0xE0`（帧同步）即为正确起点，再整体 XOR。猜错偏移的表现是"长度像 MP3、内容全噪声"，比报错更难定位。

### keybox 与音频 XOR（唯一正确写法）

```
box = 0..255
lastByte = 0; keyOffset = 0
for i in 0..255:
    swap = box[i]
    c = (swap + lastByte + key[keyOffset]) & 0xFF
    keyOffset = (keyOffset + 1) % key.Length
    box[i] = box[c]; box[c] = swap
    lastByte = c              -- 记的是下标 c，不是 box[i]
```

音频按 0x8000 分块，块内复合索引：

```
for chunk of data, size n:
    for i in 0..n-1:
        j = (i + 1) & 0xFF
        out[i] = data[i] ^ box[(box[j] + box[(box[j] + j) & 0xFF]) & 0xFF]
```

解出的音频通常就是 ID3v2 MP3，仍需按下面剥头。

### 已知失败路径（勿重蹈）

- 把 core key 记成字符串 `"neteasecloudmusic"` → 所有推导全错，解出乱码。
- 长度字段按**大端**解析 → 得到负数或荒谬长度（"数组维度超过了支持的范围"）。三个长度字段都是小端。
- 封面段偏移上把 `n(4)` 算进 `coverLen`（或反之）会让音频起点偏 4 字节，解出错位噪声；用候选偏移自校验，别手算。
- keybox 里 `lastByte` 取成 `box[i]`，或 XOR 简化成 `box[i % 256]`（外加 `pos += pos % 16` 之类的旧说法）→ 解出的文件"长度像 MP3、内容全噪声"，比直接报错更难定位。
- 加密格式一律以权威源码为准，不要凭记忆推；凭记忆推导出的文件往往"长度像 MP3、内容全噪声"，比直接报错更难定位。

## 转码到 128kbps

**首选 ffmpeg**（本机在 `D:\Program Files\JiJiDown\OrderEXE\ffmpeg.exe`）。该构建不支持 `-write_id3v2`，改用：

```
ffmpeg -y -i "<源>" -vn -b:a 128k -id3v2_version 0 -write_id3v1 0 -map_metadata -1 "<目标>.mp3"
```

一次性去掉 ID3v2 与 ID3v1，输出直接以 `FF FB` 开头，无需再剥头。

无 ffmpeg 时退化到系统 Media Foundation（WinRT）。PowerShell 5.1 注意：

- 无法加载 `IAsyncActionWithProgress`1` 这类泛型类型，异步操作要**轮询 `IAsyncInfo.Status`**。
- 不支持三元运算符。
- 脚本内容纯 ASCII，放 `%TEMP%`，`-File` 执行，用完删除。

```powershell
Add-Type -AssemblyName System.Runtime.WindowsRuntime
# MediaTranscoder + MediaEncodingProfile.CreateMp3(AudioEncodingQuality.Mid)
# profile.Audio.SampleRate       = 44100
# profile.Audio.BitsPerSample    = 16
# profile.Audio.ChannelCount     = 2
# profile.Audio.Bitrate          = 128000
```

MediaTranscoder 输出带 ID3v2 头（约 570 字节），必须再剥。

## 剥 ID3v2 头

仓库现有 mp3 直接以帧同步 `FF FB` 开头：

```
前 3 字节 "ID3" → byte[6..9] 为 synchsafe size（每字节 7 位有效）
总头长 = 10 + synchsafeSize（若 byte[5] 的 0x10 位置位，再 +10 的 footer）
尾部若有 "TAG" 标记，再截掉最后 128 字节
```

剥完确认首字节是 `0xFF` 且 `(byte[1] & 0xE0) == 0xE0`。

## fdp 片段模板（本工程是展开式 XML，不要手写简洁形式）

`CNBoomBox.fdp` 一行一个元素、没有自闭合标签，与 FMOD 文档里的紧凑示例完全不同。正确做法是**克隆同分类已有块，再替换少数字段**（块行数固定，见下）：

| 块 | 行数 | 需替换的内容 |
|---|---|---|
| `<sounddef>` … `</sounddef>` | 39 | `<name>/__simpleevent_sounddef__/<事件>_<id></name>`、内层 `<filename>`、块内唯一 `<guid>` |
| soundbank 内 `<waveform>` … `</waveform>` | 54 | `<filename>`、`<guid>` |
| eventgroup 内 `<simpleevent>` … `</simpleevent>` | 204 | 事件 `<name>`、`<sound>` 下的 `<name>/__simpleevent_sounddef__/<事件>_<id></name>`、`<guid>` |

要点：

- 层级路径全小写：`sounds/ost/...`、`sounds/jp/...`；文件名保留磁盘原名（含空格、撇号），全部 ASCII。
- `<sounddef>` 名里的 `_<id>` 取 `<sounddef_nextid>` 当前值，用后自增（`<sounddef_nextid>200</sounddef_nextid>` → 203 表示占用 200/201/202）。
- 三处缺一即失败：漏 soundbank waveform → `resolveSoundBankReferences() failed` + `Couldn't find sound file`。
- 事件名 = soundinfo 路径最后一段 = `PrecacheAsset("sound/CNBoomBox.fev/<分类>/<事件名>")` 最后一段。
- 插入位置：sounddef 段末尾（某 `<sounddef>` 的 `</sounddef>` 与紧随的两个 `</sounddeffolder>` 之间）、soundbank 最后一个 `</waveform>` 之后、目标 eventgroup 内任意位置（通常取其第一个 `<simpleevent>` 之前）。**fdp 内的先后不影响播放列表顺序**，列表顺序只由 FileHooks 的 `kTracks` 数组下标决定。
- 改 fdp 的脚本坑：`[IO.File]::ReadAllText($f).Split($nl)`（$nl 是 "\r\n" 字符串）会被解析成 `Split(char[])`，把 CRLF 拆成两个分隔符，行数翻倍、块间全是空行。必须：

```powershell
if ($text.Contains("`r`n")) { $nl = "`r`n" } else { $nl = "`n" }
$lines = $text.Split([string[]]@($nl), [System.StringSplitOptions]::None)
# 写回： [IO.File]::WriteAllText($f, ($out -join $nl), (New-Object System.Text.ASCIIEncoding))
```

- 写坏后的判定与回滚：先 `git cat-file -s HEAD:<path>` 与工作区字节数比，差异恰为行数即纯换行问题，`git checkout -- <path>` 恢复（仓库 autocrlf 会自动转回 CRLF）。

## 构建命令

**用 `D:\FMOD Designer\fmod_designercl.exe`（4.44.63，目录内自带 x86 `libmp3lame.dll`）**。Steam 的 `...\Natural Selection 2\utils\fmod_designercl.exe` 同版本但缺 lame，直接构建会 `Encoder initialization failed`。

```powershell
# 工作目录必须是 fdp 所在目录，否则相对路径 sounds/... 找不到
Set-Location '<工程目录>'
& 'D:\FMOD Designer\fmod_designercl.exe' -pc '<fdp 绝对路径>'
```

- 成功标志：`Summary of build: SUCCESS ...fev`、`SUCCESS: CNBoomBox_bank.fsb`、exit 0；每次加 3 首约 fev +1.2 KB、fsb +4.7 MB、耗时十几秒（`.fsbcache` 命中时）。
- 构建会改写工程目录下的 `undo-log.txt`（git 里有此文件），收尾 `git checkout -- CNBoomBox/undo-log.txt` 清掉噪声。
- `*.fsb` 被 `.gitignore` 排除（`CNBoomBox/CNBoomBox_bank.fsb`、`output/sound/CNBoomBox_bank.fsb`），只有 `.fev` 进版本库；回填输出仍必须复制 fsb 到 `output\sound`。
- 崩溃 `0xC0000005` 优先怀疑 fdp 文本被写坏（截断的标签、错位的闭合符）。

## soundinfo 格式

```
/EN/Existing
-1
/EN/NewSong
-1
```

路径 = `/` + 分类 + `/` + 事件名，参数行固定 `-1`。CRLF、无 BOM；追加位置取该分类最后一条之后即可（查询表，顺序不影响播放）。写完核对：`CR 数 == LF 数`、行数为偶数、无 BOM，否则整个分类会静音。

## 收尾校验清单

1. `git status --short` 只应出现 fdp / fev / soundinfo / FileHooks.lua 与新增 mp3。
2. fdp 用「行多重集」比对 HEAD，确认唯一减少的行是旧的 `sounddef_nextid`（替换所致），其余全是新增；`git diff` 里的成对增删多为插入大块重复内容后的对齐假象。
3. `Output/sound/CNBoomBox.fev` 与工程根 `.fev` MD5 相同；fsb 同理比对 `Get-FileHash`。
4. `BoomBoxMixin.lua` 的 `selectedTrackIndex = "integer (0 to 64)"` 要大于各分类曲目数最大值。
5. 临时脚本与 `%TEMP%` 下的解密产物、源码克隆全部删除。
