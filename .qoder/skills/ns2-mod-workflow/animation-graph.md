# NS2 二进制资源：animation_graph（ANG）

从资源层修复 view model 行为（而非 lua 兜底）时用本文件。ANG 没有公开格式说明，字段布局只能靠同族文件对齐反推；下文出现的偏移与数值都是某一次样本值，动手前必须现场 dump 重新定位。

## 覆盖机制

- mod 根目录放与游戏同路径的文件即覆盖原版：`<modid>\models\marine\exosuit\exosuit_cm_view.animation_graph` 覆盖 `ns2\models\...` 的同名文件。
- **不要改游戏安装目录**；成品只写发布库 `output\models\...`。落盘后按 `ns2-mod-workflow` 的默认口径逐文件同步测试库，双侧 `Get-FileHash` 校验。
- 回退 = 删掉 mod 内该文件。
- 引擎按 lua `GetAnimationGraphName()` 返回的路径加载 graph，与 `.model` 是"同名约定"而非内嵌引用：`findstr /C:"animation_graph" <model>` 无命中，说明 model 不校验 graph 哈希，单换 graph 是安全的。

## ANG 布局（小端，全部 u32 对齐）

```
"ANG" | u8 version | u32 paramSectionLen | u32 paramCount
参数项 × paramCount      : u32 type(2=enum 参数, 3=float 参数) | u32 len | name
u32 2 | u32 sectionLen | u32 nodeCount | 节点记录...
u32 4 | u32 sectionLen | u32 ? | u32 count | 枚举项(name) × count
u32 5 | u32 sectionLen | u32 count | 动画名 × count
u32 6 | u32 sectionLen | u32 count | 事件名 × count
```

- 字符串统一 `u32 len + ASCII 字节`，**无 NUL 结尾**，故可在文件尾直接追加事件名。
- 名称表段长公式：`sectionLen = 4 + Σ(4 + 名字长度)`；追加名字后段长与数量两处都要写回，公式对不上就是数错了。
- 参数段长度可用同族 graph 交叉验算：每个参数项占 `4(类型) + 4(名字长度) + 名字`，两文件的差值应正好等于多出参数项的字节数之和。

## 动画记录里的 tag 槽位

尾部"动画名表"的每一项在**前部节点记录区**对应一条记录，记录内含：

```
... | u32 startEventIndex | u32 endEventIndex | u32 1 | u32 1 | u32 animIndex | ...
```

- `-1`（0xFFFFFFFF）= 该动画不触发 tag；否则是**事件名表的下标（0 基）**。
- 定位技巧：先按动画名表拿到 `animIndex`，再在前部按 `u32 animIndex` 反查记录尾部，往前 12/16 字节即 start/end 槽位。用同一 layout 的兄弟 graph（如 mm_view 修 cm_view）对齐偏移最省事。
- `-1,-1` 且事件表里也没有对应 tag 名 → 运行时该 tag 永不出现，依赖它的 lua 状态机会卡死（例：Minigun `overheated` 只由 `right_overheat_end` 清零）。

## 给动画补事件 tag（三处联动，缺一不可）

原版某些 graph 的事件表里根本没有 lua 状态机依赖的 tag（例：claw 布局用的 `cm_view` 缺右臂过热事件，而 Minigun 的 `overheated` 只由结束事件清零 → 过热后永久停火）。补一个事件要同时改三处：

1. 事件名表尾追加名字项，新下标 = 追加前的数量；
2. 目标动画记录的 start/end 槽由 `-1` 改成对应下标；
3. 事件名表段的 `sectionLen` 加上本次追加的字节数、`count` 加上条数。

名字表在文件尾，追加只让文件变长，前面所有偏移不动——打完必须重新 dump 做差异比对确认。

## 补丁脚本骨架（%TEMP% 临时用，纯 ASCII）

```powershell
param([string]$Source, [string]$Out)
$b = [IO.File]::ReadAllBytes($Source)
# 先断言结构，任一不符立即抛错，避免在错位数据上硬写（下面的偏移/数值全是样本，换个文件必然不同）
if ([BitConverter]::ToUInt32($b, 0x8A4) -ne 70) { throw "event section length mismatch" }
if ([BitConverter]::ToUInt32($b, 0x8A8) -ne 4) { throw "event count mismatch" }
$extra = New-Object System.Collections.Generic.List[byte]
$extra.AddRange([BitConverter]::GetBytes([uint32]20))
$extra.AddRange([Text.Encoding]::ASCII.GetBytes("right_overheat_start"))
$extra.AddRange([BitConverter]::GetBytes([uint32]18))
$extra.AddRange([Text.Encoding]::ASCII.GetBytes("right_overheat_end"))
$outBytes = New-Object byte[] ($b.Length + $extra.Count)
[Array]::Copy($b, 0, $outBytes, 0, $b.Length)
$extra.CopyTo($outBytes, $b.Length)
[BitConverter]::GetBytes([uint32]4).CopyTo($outBytes, 0x6D2)   # start 槽
[BitConverter]::GetBytes([uint32]5).CopyTo($outBytes, 0x6D6)   # end 槽
[BitConverter]::GetBytes([uint32]116).CopyTo($outBytes, 0x8A4)
[BitConverter]::GetBytes([uint32]6).CopyTo($outBytes, 0x8A8)
[IO.File]::WriteAllBytes($Out, $outBytes)
```

先写 `%TEMP%` 再校验、再复制：`Copy-Item -LiteralPath <temp> -Destination <目标> -Force` 两条，最后 `Get-FileHash -Algorithm MD5` 显式列三路径比对。

## 操作流程

1. 临时 ps1 放 `%TEMP%`（纯 ASCII；逐字节滑窗属二进制处理，必须走脚本，用完即删）：逐 4 字节滑窗做启发式 dump —— 窗口值 `1..64` 且后续字节全可打印即视为 `len+name`，否则打印 `u=` 与 `f=`，输出到 txt 后用 Select-String/Read 分析。
2. 同目录同族 graph 并排 dump 对比结构（对齐锚点：节点数、`layer` 类节点名、常量播放速度、`0xFFFFFFFF` 哨兵）。
3. 打补丁前先断言：源大小、各段段长/数量、目标记录 `animIndex`、待改槽位当前值；全部命中才写。
4. 打完重新 dump，与原始 dump 做 `Compare-Object`：差异必须**只有**预期字段 + 新增字符串行，任何其他偏移漂移都说明结构假设错了。
5. 成品只落发布库 `output\models\...`，原版安装目录保持只读不动；落盘后逐文件同步测试库，双侧 `Get-FileHash` 校验。
6. 进游戏验证；同时保留 lua 兜底（graph tag 先到时计时自动让位，互不冲突），graph 加载失败也不至于锁死玩法。
7. 用完删除 `%TEMP%` 下脚本与 dump txt。

## 同族 graph 的事件表差异

| graph | 布局 | 原版 overheat 事件 |
|---|---|---|
| exosuit_cm_view | claw + minigun | 缺右臂 `overheat_start/end`（左槽是 claw，也没有 `attack_l_heat` 动画），要补 |
| exosuit_cr_view | claw + railgun | 无过热机制，不需要 |
| exosuit_mm_view / exosuit_rr_view | 双枪 / 双轨 | 左右两套齐全，原版完整 |
