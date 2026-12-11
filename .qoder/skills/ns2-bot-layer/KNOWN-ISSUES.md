# bot 层：方案依据与已知问题

配合 [SKILL.md](SKILL.md) 使用：那份写"怎么改"，这份写"为什么是这个形状"和"哪里还是坏的"。
**本文件只写判据与状态。**一次性实测数字（字节 / 哈希 / 行号 / 日志计数 / 时间戳）、`file:line` 锚点与逐条取证过程
一律在底账 `D:\Collaborate\NS2-Community-Booting\.qoder\docs\344Reforge-README.md`：bot 层个案 → §11 **Q-17**
（BotAim 只有一份定义）与 §11 **Q-18** A–J（开局挂机 / 头看地 / 换脑 / 开局异形聚在 hive 旁 / 日志刷屏这些个案的
数字与锚点），未收尾实测项 → §12.9。
原版行为一律以 `<game>\ns2\lua\` 的正文为准核对，别信这里的转述。

## 已知问题一览（先查这张表，只读对应那一条）

行号是本表定稿后的位置（文件从 242 行变为 268 行）；一旦再编辑就整体漂移，**要定位一律按编号搜 `^N\. \*\*`（`N` 为编号）**，别按行号翻。

| # | 一句话 | 状态 | 行号 |
|---|---|---|---|
| 1 | 精度表只允许一份定义；判谁生效永远看 entry Priority 注册先后 | 判据 | 108-111 |
| 2 | `bots/BotAim.lua` 跑 loose 正文；第 8 档只有 override 能取到 | 现状约束 | 112-116 |
| 3 | bishop 升级无护栏，拉上游必须手比 BotMotion | 判据 | 117-119 |
| 4 | `BrainSenses.lua` 的基线是 344 还是 345 没核 | 未闭合 | 120-121 |
| 5 | ghost 守卫只证了不报错，没证决策没变保守 | 未闭合 | 122-123 |
| 6 | 枚举缺项刷提示但不影响 bot（收口见 15） | 已知现象 | 124-127 |
| 7 | 钉版从未做版本重评，接缝数随本体版本单调增长 | 长期风险 | 128-132 |
| 8 | `CommonAlienActions` 不报错全靠 bishop 的 loose `_Data` 撑着 | 静默风险 | 133-139 |
| 9 | 头看地 = 上游喂了点，不是钉版接缝 | 根因已定位 | 140-145 |
| 10 | 344 钉版缺 345 给 Lerk juke 的两道门 | 已知缺陷，未修 | 146-149 |
| 11 | marine 开局站桩：判据已定，待拍板改经济还是只加日志 | 待决策 | 150-156 |
| 12 | 买枪目标每 tick 被清 → `moving to buy` 每秒刷屏 | 已修，待实测 | 157-162 |
| 13 | 买完机甲不动 = 换脑重建分支对空槽裸索引 | 已修 | 163-169 |
| 14 | 开局异形贴 hive = leader 前压目标只认记忆 | 判据+修法，live 待验 | 170-181 |
| 15 | blip 缺项走类名别名，禁止往枚举里 append | 判据/口径 | 182-188 |
| 16 | 「同一个目标每秒被清」只能靠运行时插桩定调用点 | 方法 | 189-196 |
| 17 | 队长冻结 = 前压目标有固定点（先按 18 排除代码没跑） | 判据+修法，live 待验 | 197-209 |
| 18 | 一致性检查把测试库整层禁用 → 通道零输出 | 环境处置，必查 | 210-220 |
| 19 | `Log()` 数值 ≥1000 会炸；探针要 `"nSl"` 才有 file:line | 判据/长期 | 221-236 |

## 方案依据

### 1. bot 层基线整层钉在 344

判据是两个 baseline **不共享符号集**：345 的 bot 层多出上百个函数（`BotPathing_*`、`GetBotLocationHint`、
`GetBotMapBlipType` 等）。345 的 bot 文件跑在 344 的 `BotUtils` 上会索引到 nil，反过来则要求 345 的 `BotUtils`
自己活着——所以只能整层同向钉，不能逐个挑。逐字节相同的 bot 文件不钩，免得白加加载量。
**只有"344 有而 345 无"或"同名方法语义相反"的文件才必须钉**：`BotTeamController.lua` 因此故意留白跑 345，
差别只在填员的下发节奏（步长上限、动作间隔、防 `PostJoinTeam` 重入、残留逐个清），不影响可用性。件数与清单见底账 §3。

### 2. replace 槽位只有一个，bishop 不碰 `BotMotion`

ModLoader 对每个目标文件只保留**一个** replace 槽位，按 Priority 降序注册 → Priority 1 的 344 钉版压得住
Priority 10 的 bishop。bishop 的移动 / 视线调校因此只有 `344Reforge/bots/BotMotion.lua` 一个载体，bishop 侧那份
`global/BotMotion.lua` 连同它的 replace 钩子都不存在。**判据：动任何跨 mod 的 replace 之前，先确认它抢不抢得到
槽位；抢不到的话改它等于改死代码。** bishop 的钩子表是声明式的（`vanilla` / `modded` / `mode`），正则抓不到，
统计碰撞面必须单独解。

### 3. 并入 bishop 增量的判据与两处刻意没照抄

**replace 一个文件时，必须列出所有写入"它消费的字段"的那些 post 钩子，确认消费端还活着。** `overridePathing` /
`offNavMesh` 的写入方是 bishop 的 `Stuck.lua` / `Vents.lua`（走 post，一直在跑），消费方在被 replace 掉的正文里；
不并正文，线上就等于"Bishop 的大脑 + 344 的腿"。并进来的内容是三个 setter（`SetDesiredMoveTarget` /
`SetDesiredMoveDirection` / `SetDesiredViewTarget`）的 `overridePathing` 门控、navmesh 微调前的 `offNavMesh` 门禁、
`motion.shouldCrouch` 的写入、飞行单位落地前的 ground trace、Lerk juke 重写、Fade / Lerk 抬升高度、
`distToTarget <= 1.01` 的到位判定、视线合成改用 `cosPitch` 保证是单位向量。

地面 / 目标 trace 没有去 `Script.Load` bishop 的 utility，而是按 bishop 相同的缓存键（`object.bishopCache["trace"]`）
和相同的 `kPlayerBrainTickFrametime` 节流在本文件内复刻，避免钉版层反过来依赖 bishop 的加载顺序。

两处刻意偏离 bishop：① **pitch 符号**——bishop 同时翻 `atan2` 与 `sin` 的负号，但 slerp 的起点是
`player:GetViewAngles().pitch`，而引擎的 `GetPitchFromVector(vec) = -asin(clamp(vec.y,-1,1))` 对向上向量返回负
pitch，所以只有 344 的 `-atan2 / -sin` 与引擎一致；bishop 的写法会让已抬到位的视角几乎不动、已低头的冲过头。
② 屋顶反向那行要加 `groundPoint` 非空判断——bishop 原样在飞行单位 unstuck 分支里会索引 nil（该分支把
`groundPoint` 置空）。

### 4. 人数归 botmanager、AI 归 bishop，但运行时归谁看 json

判活**不能看 `BishopSettings.lua`**：出厂值是 `botManager.manage = false`，但装机后跑的是
`%APPDATA%\Natural Selection 2\shine\plugins\Bishop.json`，且 `bishop/system/SettingUpdater.lua` 的
`DestringSetting` 会把字符串 `"true"` 转回真布尔。`manage` 为真时 bishop 的 `BotManager()` Think 不早退，
`UpdateBots` / `UpdateBotsForTeam` 被包成空函数 → **所有走 `BotTeamController:SetMaxBots` 的入口集体空转**
（`sh_maxbots` / `!maxbots` / `sv_rookieonly` / 投票切练习模式），症状是"指令回显了但人数不动"；日志里开局那两条
`OnConsoleAddBots botType=com` 正是 bishop 自己加的。只有 `manage` 为假时才原样透传、两边不抢填员，其它 shine
扩展对同一方法下的 ActivePre 钩也只在这条前提下才共存。
`manage` 只决定填员与指挥官归属，不参与 AI 决策，**bot 站基地不动跟它无关**（见已知问题 11）。
**不要把填员逻辑写进 bishop**；要联动就在 botmanager 侧做薄桥转调 `Bishop.SettingUpdater.SetVariable`
（只广播、不写盘，区别于 `UpdateSetting`）。三档方案在底账 §12.9。

### 5. 迷雾 ghost 的根因链

为保住战争迷雾，`MapBlip.lua` / `MapBlipMixin.lua` 跑 `344Reforge/` 的 345 正文（344 完全没有迷雾，钉不动），
而 `bots/BotUtils.lua` 钉在 344，接缝就在 `UpdateEntityForTeamBrains`：

1. 345 原版的守卫是 `if not HasMixin(entity, "MapBlip") or entity:isa("FogOfWarEntity") then return end`；
   344 正文只有前半句——344 时代没有迷雾，这句话不存在。
2. `FogOfWarEntity` 是 `class 'FogOfWarEntity' (ScriptActor)`，自己 `InitMixin(self, MapBlipMixin)`，**没有 LiveMixin**。
3. 345 的 `MapBlipMixin` 每造一个 ghost 就调 `UpdateEntityForTeamBrains`，344 的判据只看 `HasMixin(entity, "MapBlip")`，照收。
4. `FogOfWarEntity:SetFogEntMapBlipInfo` 的 stash 分支**故意**把 `blipType` 强设成 `kMinimapBlipType.CommandStation`、
   team 留 `-1`（原注释：*"Set the type and active to something big, so if anything messes up we will see it instantly"*）。
5. `bots/TeamBrain.lua` 的 `UpdateMemory` 用 `mem.btype = select(2, ent:GetMapBlipInfo())` 把它记成幽灵记忆。
6. 任何对这类记忆调 `x:GetIsAlive()` 的消费者每 tick 抛错（bishop 的 `AComActions_OffensiveTunnel` 就是，
   同文件找 shade 的那处也是同类写法）。

**修法是把那句原样补进 `344Reforge/bots/BotUtils.lua`（345 的原文，逐字），不是给 bishop 的调用点加
`x.GetIsAlive and`**——bishop 的写法是对的，错在上游喂了垃圾实体。`UpdateEntityForTeamBrains` 是 team-brain 侧
全部调用方的唯一收口点（`LOSMixin`、`MapBlipMixin`、`ParasiteMixin`、`TeamMixin` 都走它），单点修即全覆盖。
顺带核过：`kMinimapBlipType` 定义在 `Globals.lua` 不是 `MapBlip.lua`，两版 `CommandStation` 同值，不存在错键；
345 的 `GetBotMapBlipType` 只是把新变体并回基型，与 ghost 无关，**不移植**。

## 已知问题

1. **精度表只允许一份定义；判"谁生效"永远看注册先后。** 跨仓 post 的胜负只看 `.entry` 的
   Priority（降序注册、大的先跑、最后写的覆盖前面），**数值写得一样不代表没被覆盖**——整表替换与逐键赋值叠加时，
   后跑的逐键赋值会盖掉先跑的整表。精度表的键、宽度与合并过程见底账 §11 Q-17。表里的数字是命中率百分比
   （`BotAccuracyTracker:GetBotAccuracy` 返回 `(hits/total)*100`），越大越准。
2. **`bots/BotAim.lua` 没被钉到 344，跑的是 mod 自己的 loose 正文。** 两个后果：改它就直接改到运行时那一份
   （无 FileHooks 参与），但也**没有任何机制保证它是 345 正文**——判某符号在不在必须直接读该文件。
   第 8 档平时取不到：三条自动路径全部 clamp 1..7，原版 `GetPlayerSkillTier` 本身只返 1..7，只有
   `botskilltier` 这条 override 路能取到；而 `1 - tier/7` 这类按第 7 档归一化的式子在 tier=8 时为负，
   **放开第 8 档之前要先改这类式子**。缺越界兜底的是官版 345 正文，我们的表有 `math.min` 兜底。
3. **bishop 升级时没有护栏。** 上游若带回自己的 `global/BotMotion.lua`，不会跟任何东西冲突（344 钉版占着
   replace 槽位），只靠 `bishop/FileHooks.lua` 里的注释提醒人工重 diff。拉 bishop 上游必须手动比对其
   BotMotion 与 `344Reforge/bots/BotMotion.lua`。
4. **`BrainSenses.lua` 的基线没核。** 那条 replace 仍在 bishop 手里，本层不钩它，也没逐行确认它基于 344 还是
   345 正文。
5. **ghost 守卫只证了"不报错"，没证"决策没变保守"。** 复跑日志的计数与两条未闭合尾项（含"异形开局不外出"
   其实还有一个不依赖幽灵记忆的隧道来源）见底账 §11 Q-18 H。Fade / Lerk 的走位质量从来没有肉眼看过。
6. **`Element 'Xxx' doesn't exist in the kMinimapBlipType enum` 会刷屏，但不影响 bot。** 同一条接缝的轻量版：
   枚举被钉成 344，而跑 345 正文的 `MapBlipMixin` 按**类名**反查 blip 型，345 新增的那批变体 key 在 344 表里
   不存在 → 落到 `Shared.Message` 分支刷提示，那些实体也拿不到独立地图标记。它不指向任何不存在的实体方法，
   **别误算到 bishop 头上**。缺哪些项见底账 §3b；收口方式见下面第 15 条（走类名别名，**不要补枚举**）。
7. **钉版目标从未做过版本重评，混层接缝数随本体版本单调增长**——现在踩到的 ghost 与枚举缺项都是这么来的。
   升版三必做：① 跑 `git diff --no-index --stat` 量出被钉文件与新版正文的真实差额，据此决定继续钉旧版还是改钉
   新版 + 逐项回退行为；② 穷举 `InitMixin(..., MapBlipMixin)` 的类补 ghost 守卫；③ 把新版会走到类名回退的实体类
   逐个加进 `344Reforge/MapBlipMixin.lua` 的别名表（按第 15 条，**不是**往 `Globals.lua` 追加枚举成员）。通用流程见
   `ns2-mod-workflow` 的 version-upgrade.md。
8. **`CommonAlienActions.lua` 钉 344 却不报错，全靠 bishop 那批松散 `_Data` 覆盖文件撑着（静默风险）。**
   bishop 在 mod 的 `lua/bots/` 下按原版路径整份复刻了各 brain 的 `_Data` 与 `TeamBrain` / `BotAim` /
   `PlayerBot_Server` —— **这不是 `SetupFileHook`，是 VFS 挂载优先级覆盖**，运行期根本加载不到原版那批。
   345 把 skulk 的 DefendHive 改成了只存在于 345 `CommonAlienActions.lua` 的工厂调用，344 钉版没有它们却没有任何
   `attempt to call`，就是这批覆盖在生效。**风险：它们一旦漏同步、被 bishop 上游删掉、或被同路径 `replace` 抢走，
   345 的 `_Data` 会在加载期直接索引 nil 全局，整套异形 objective 数组建不起来，表现是 bot 完全不行动而不是
   报错刷屏。** 重评钉版时要把这批松散文件与被钉清单放在一起数；清单与工厂名见底账 §11 Q-18 G。
9. **bot"杵在原地头看地"来自上游喂的点，不是我们的钉版接缝。** `BotMotion` 的视线合成有两条入口：
   `desiredViewTarget` 非空时 `desiredDir = (target - eyePos):GetUnit()` 就直接结束，**344 与 345 这段逐行相同、
   都没有俯仰夹限**；只有"没视线目标、靠移动方向看"那条分支才给地面单位把 `desiredDir.y` 归零。所以上游一旦喂
   脚底高度的点，bot 就会死盯地面。**判据：先查是谁喂了 `SetDesiredViewTarget`、喂的是 origin 还是
   engagement/eye point，不要去翻 pitch 符号**（pitch 已按引擎核过自洽）。喂点的具体文件与各处的偏移见
   底账 §11 Q-18 A。
10. **344 钉版少了 345 给 Lerk juke 加的两道门**——落地的、正在钻管的 Lerk 照样摆头，而摆头正弦的负半周直接把
    视角按向地面，这是"头看地"的第二个来源。钉版里保留的是 bishop 的频率 / 幅度重调，**压的是幅度，没压"该不该
    摆"**。条件式、计时器与常数见底账 §11 Q-18 B；要清就在钉版补那两道门，补之前先确认 `lerkGrounded` 与
    `GetJukeTime` 的来路。
11. **marine bot 开局成群站在基地里什么都不做。** 三条可复用判据：① **`moving to buy X` 是终闸之后的日志**，
    出现过一次就当场证明建筑 sense、`techTree`、`GetTechAvailable`、资源四条全过；`wants to buy X` 只说明重摇到了
    这个需求，两者的判据强度完全不同。② **"没有高级军械库也想买喷火"是 bishop 编成表的设计而非漏判**——
    `GetRequiredWeapon` 只按人数配额选枪、全程不读建筑与科技树，它回答的是"这支队伍将来该有个 FT"。
    ③ **"bot 的 want 是发给指挥官的需求信号"这个假说不成立**，`desiredWeapon` 没有跨文件的消费者。
    退阶门阈值、枪价、个人被动爬升速度、实测时间窗、已排除的误判路线与作废的改法全在底账 §11 Q-18 C / I；
    **要拍板的是改经济侧还是只加日志，别再翻编制逻辑**。
12. **`moving to buy X` 每秒刷屏 = 买枪目标每 tick 被清掉后重建（upstream bug，已修，待实测）。**
    `PlayerBrain` 每 think 会跑当前目标的 `validate`，**validator 必须返回真值才保得住目标**；漏返值时目标每
    tick 被清、只在 objective 边界重选并 perform 一次，表现为"走一秒停两秒" + 同一个买枪目标每秒一条日志。
    这条契约在 vanilla 与 bishop 里逐字相同，**不是我们的钉版接缝，别算到 `344Reforge` 头上**。判据：给一个
    validator 加出口时，先跟同目录其它 validator 对齐返回值。契约原文、全表与占空比测算见底账 §11 Q-18 F；
    **下局验收口径是同一个买枪目标只出现一条**。
13. **步兵 bot 买到机甲后不动 = 换脑重建分支里对空槽裸索引，不是"没人重建 brain"。** 换类本身有自愈入口：
    `PlayerBrain:Update` 开头的期望类守卫（不匹配就清 `bot.brain` + 清 `player.botBrain` + `UnassignPlayer`）会让
    下一次 `_LazilyInitBrain` 重建正确的 brain，靠实体替换实现的购买不需要手写重绑。**但重建分支一句都不能抛错**：
    `_LazilyInitBrain` 每帧从 `GenerateMove` 进来，抛错时 `self.brain` 仍为 nil → 每帧重抛、bot 穿着机甲一步不动。
    机甲双槽一律走 nil 安全的取槽函数（空槽返回 nil，直接 `:isa()` 就炸），且只看左槽会把右槽 Railgun 误判成
    Minigun。已按原版 345 的双槽判据移植；`bought` 日志里的 `brainOnNew=false` 属预期、**不能当判据**。取证链、
    钩子面与同类未修的裸索引位置见底账 §11 Q-18 E 与 §12.9。
14. **开局异形成群贴在 hive 旁 = pack leader 的前压目标只认记忆，不是卡住也不是卡地形。** 三条可复用判据：
    ① **先分「没目标」与「走不到」** —— `Bishop.debug.stuck` 整局零触发就是**根本没目标**（真被卡住时卡住检测会
    介入并刷日志），两者修法相反，别看现象就猜地形。② **`Vents` 刷屏常常是旁证不是病根** —— `exitDistance` 算的是
    「管口到目标」的距离、**与 bot 自身位置无关**，它在同一条固定 `Vent`/`Path` 下单调上涨只说明**目标在越走越远**
    （follower 在管里追一个跑掉的 leader），不指向管道面坏了。③ **兜底目标不能也只依赖记忆** —— 一个只在
    「已知道敌情」时才返值的目标函数，开局必返 `kNilAction`；而 `Explore` 权重最低、判据又是「进房即完成 +
    visited 有时限 + 无未访邻居时随机回选已访房」，只够带着包在出生点相邻几房里来回蹭，而 follower 的跟随权重
    高于它，于是全黏在 leader 身上。**地图事实（未占领 TechPoint、敌方出生点）不依赖记忆，适合当最末一档；
    但兜底必须排在记忆档之后**，否则情报永远盖不住它。另两个容易误算成 bug 的开局现象：`Max pack size set to 1.`
    是按存活人数现算的，开局只有一只异形时就是正常值；DefendHive 只给了少数 bot 且要求 hive 刚掉过血，
    开局不可能是它。**marine 侧同一个函数早就修过这个洞（多层不依赖记忆的落点）——两侧必须对称，抄一半就是
    把已修掉的洞搬到另一边。** 取证链、频道计数与两个刻意没动的常量见底账 §11 Q-18 J，实测项 → §12.9。
15. **blip 缺项要在类名回退处做别名，不要往枚举里 append。** 判定只看两份表的归属：`kMinimapBlipType` 与
    `NS2Utility` 的 `ClassToGrid` **都留在钉住的 344 正文里**，客户端取图标是按**类型名**查 `ClassToGrid`，
    查不到就 `Print("No sprite defined…")` **再打一遍 traceback**（每次绘制一条）→ 只补枚举等于把服务端一句
    创建期提示换成客户端每帧 traceback。别名要指向**已有 344 键且已有 grid 行**的那一项（蛋类 → `Egg`）。
    所以升版时要穷举的是「会走到类名回退的 345 实体类」，不是「新版枚举多了哪些 key」——后者会带进一批
    根本没有实体的名字（游戏目录那份 345 `Globals.lua` 还混着社区内容，不能当差集基准）。这也修正第 7 条 ③
    的口径。落点、别名表与 344 两份表的键数对账见底账 §12.9 `blip-alias-live`。
16. **「同一个目标每秒被清」这类问题只能靠运行时插桩定死调用点。** 候选调用方是数个（brain 数据文件里的
    immediate-threat 分支、攻击类 objective 的自中断、指挥命令变化、目标校验失败、完成、强清），静态读码
    只能给出**嫌疑最大的一条**（那里的节流常量正好等于观察到的 1.0~1.1s 节奏），常量吻合不是证据。
    有效做法是两层插桩：包 `PlayerBrain:Update` 比较 `goalAction` 的**身份**（不是名字）并带出
    `validated` / `lastGoalActionType` / `ret` / 距上次 objective 的年龄，包 `InterruptCurrentGoalAction` 用
    `debug.getinfo(2, "nl")` 打调用点 file:line。判读口径见「读日志」一节的 `Goal:` 通道。
    **写诊断串的坑**：这套 lua 按 5.1 算，`string.format("%s", <boolean>)` 不保证能用，nil 更是直接 bad argument；
    布尔与可能为 nil 的字段一律 `tostring`；预算（每 brain 固定条数）要在插桩入口就扣，否则刷屏会把要看的行冲掉。
17. **「目标有了但队长还是不动」有两种成因，先用第 18 条排除掉「代码压根没跑」再谈固定点。**
    pack leader 的前压目标若按「最近」挑选一张**成员永不消失**的列表（未占领 TechPoint），就会锁死：
    到达即完成 → 目标被清 → 重选仍是同一个 → 距离仍在到达判据内 → 再次完成 → 队长原地冻结，follower 围着它转。
    三条可复用判据：① **先看重选结果变不变** —— 目标完成或超时后必然重选，重选结果不变即函数有固定点，与
    「移动目标设不上」无关（设不上时 `Stuck:` 会刷，两者症状不同）。② **到达判据与重选判据要一起看** ——
    「到达即完成」叠加「重选条件与到达条件同源」= 冻结；给已到达的目标留记忆（visited）能破。
    ③ **看列表里的对象会不会消失** —— 异形不在中立 TechPoint 建巢，所以它永远在未占领列表里；marine 侧用随机
    挑选就没有这个洞，两侧不对称时先查「谁在挑最近」。
    **兜底层必须有「实在没地方去」的出路**（随机取一个仍值得走的点，并按最小距离过滤掉脚下的点），否则 visited
    集吃完后 leader 会退化成 `kNilAction` 站着不动 —— 把「冻结」换成「站桩」不算修好。记忆型目标（敌人位置、
    建筑位置）要用**位置桶键**而不是对象 id：会动的东西换了桶就重新可打，不动的建筑则天然只去一次。
    **本条的成立前提**：以上全部推理**要求那局真的加载了我们的新 bishop**。
    若 `Pack:` 通道零输出而现象仍在，**先走第 18 条** —— 那是「代码没跑」，不是「代码有 bug」。
18. **服务端会因一致性检查把测试库整层禁用 —— 那样连一条 `Pack:` 都不会有。** 判据（log 里的字面量）：
    `Error: Mod [CN] Arms Lab Researching failed consistency checking and will be disabled ('<文件>' failed)`，
    **前缀是 `Worker NN`**（服务端线程，不是客户端），且每次都紧跟 `ModMounter::Mount(N)` 之前 ⇒ 该 mod 被剔除。
    后果：局里只挂得到落盘库的正式版，于是跑的是**旧 bishop**（老版 `AlienObjectives_Pack.lua` 的 leader 分支
    直接 `return kNilAction`，且它的 `BishopDebug.lua` 把 `pack`/`bodyBlock`/`stuck`/`fireteams` 全关）⇒
    `Pack:` / `leads a pack` / `reached` **命中全为 0**。**根因**：测试库是「多仓合并」形态，装的是**发布库未发布
    的内容**，与 Steam 发布清单天然不一致（体积都对不上）⇒ 必然判不一致。
    **处置**：本地服 `%APPDATA%\Natural Selection 2\ServerConfig.json` 的 `consistency_enabled` 与
    `hiveranking` 改 `false` → 引擎不再对 mod 做发布清单校验，测试库可挂载；代价 = 该本地服不申请 hive 排名。
    **起服后第一件事**：`Mounting mod '[CN] Arms Lab Researching'[2950556522]` 必须出现在挂载列表里，
    再看 `Pack:` 有没有行 —— **两者缺一，所有 live 判据都判不了，别把「零输出」当成「代码没生效」或「已修好」**。
19. **日志通道不是 `string.format`：数值占位符在 `Log` 里会炸，而炸不炸取决于数值大小。**
    引擎 `core\lua\DebugUtility.lua` 的 `Log(formatString, ...)` 先把**每个实参**经 `ToString` 转成字符串，
    再交给 `HPrint` → `string.format`；bishop 的 `Bishop.Log` 与全部 `Bishop.debug.*Log` 都走这一条。于是：
    ・`%f` / `%d` 收到的是**字符串**，能不能过取决于该串能否被 `lua_tonumber` 解析；
    ・`ToString` 对 number 会加**千分位逗号**（`1496.87` → `"1,496.871010988"`），带逗号的串**解析不了** ⇒ 抛
      `bad argument #N to 'StringFormat' (number expected, got string)`；
    ・**小于 1000 的数不带逗号、能被解析，所以平时不炸**（小数值、小距离都照常打出来）。
    ⇒ **触发条件是「数值 ≥ 1000」，不是「用了数值占位符」这件事本身** ⇒ 小规模跑测根本看不出这条，
    一旦有距离 / 年龄 / 计数 / 资源数上到千位就整段日志变成报错。
    **写法**：数值一律先 `string.format` 预格式化、再用 `%s` 传（或 `tostring` 后用 `%s`，不带逗号同样安全）。
    **扫描口径**：查 `Log(` 同一行里带 `%.\d+f` / `%d` 的调用点 —— 但**纯 `string.format` 直传 number 是安全的**，
    别把两者一起改；死代码里（整块被注释掉）与只在 cheats 分支里的命中可以不改。
    这类报错是**自伤型**的（插桩自己打崩），且签名里的**参数编号直接对应占位符序号**（`#8` = 第 7 个占位符）
    ⇒ 拿编号反查格式串即可定位，不用逐行猜。
    **配套探针坑**：`debug.getinfo(level, "nl")` **拿不到 `short_src`**（没请求 `'S'`）⇒ 调用点恒打成 `?:行号`，
    必须写 `"nSl"`（或 `"S"`）才打得出真实 file:line；这条是第 16 条那套插桩能否取证的前提。

## 读日志（bot 层专有）

`Pack:` 通道（`Bishop.debug.pack`）里前压目标行是 `X leads a pack of N toward <房间> [<source>] from (x,y,z) to (x,y,z) (NNm)`，
source ∈ `contact` / `building` / `tech point` / `marine natural`：前两个来自记忆、后两个是地图事实，
**开局那段只该看到后两个**；一条都没有才是 leader 在返 `kNilAction`。到达后另有一行
`X reached <房间>, the pack moves on.` —— 它出现说明队长换目标了；**只有 `leads` 反复刷、房间名恒定、又没有
`reached` 行，就是队长被固定点冻在原地**（见第 17 条）。超时未达另有一行
`X failed to reach <房间> in 10s, still at (x,y,z) (target (x,y,z), NNm)` —— **位置不动 = 走不动（卡住/卡地形），
位置在变但到不了 = 走不到（目标不可达）**，两者修法相反。另两个易误读者：`Max pack size set to 1.`
是按存活人数现算的开局正常值；`overwritten` / `invalidated` 大量共存在开局段属于目标在动，不是管道坏了。
**零输出先别当成「没生效」**：先确认测试库 mod 真的挂上了（第 18 条），否则跑的是落盘库旧 bishop。

`Weapons:` 通道（`Bishop.debug.weapons`，入口在 `BishopDebug`）的诊断词表：`X wants to buy Y` /
`X moving to buy Y` / `X skipped weapon buy: <reason>` / `X considering weapon buy: want …, res …` /
`X bought Y: res A -> B, replaced=.., brainOnNew=.., holding ..` / `X dropped buy of Y: building gone` /
`weapon quota: size N, …  -> 选中项`。五种拒绝 reason：`no building sense for tech` / `no building` /
`no tech tree` / `tech unavailable` / `not enough resources`。
**判读三分法**：整段时间连 `considering` 都没有 → objective 压根没被调到，往上查权重与绑定，别查买枪内部；
有 `considering` 没 `moving to buy` → 必有对应的 `skipped weapon buy:`，直接读 reason；出现
`tech unavailable (枪, N adv armory)` 且 **N > 0** → 科技侧真坏了，按底账 Q-18 I 的遗留项查科技挂载。
`!!! REMOVE ME !!!` 是 bishop 自带的待删调试行，只要队里有 exo 就会出现，**别当成我们的诊断**。
限频参数、节流槽名与行号见底账 §11 Q-18 D。

`Goal:` 通道（`Bishop.debug.goal`，插桩在 `bishop/global/PlayerBrain.lua`）三种行：
`X interrupt <goal> by lua/<文件>:<行>` 直接给出清目标的调用方；`X goal A->B same=.. validated=.. last=.. age=.. ret=.. combat=..`
是身份变了但没人调 interrupt，按 `validated=false` → 无校验强清、`validated=true` 且 `last=` 等于旧名 → 校验失败清、
`ret=true` 且 `last=` 未变 → 目标完成；`X fresh brain.` 说明脑被重建（期望类守卫那条路）。
每个脑固定条数，读第一段就够，**不要因为后面没有就判断「不再发生」**。
**interrupt 行打成 `?:行号` = 探针没请求 `'S'`**（`debug.getinfo(level, "nl")` 取不到 `short_src`）⇒
那一列调用点数据无效，先修探针再取证（第 19 条）。
