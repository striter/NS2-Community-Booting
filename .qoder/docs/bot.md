# bot 栏（`lua\bots\` 的分档与覆盖面）

> 本栏回答两件事：① **bot 层每个文件现在跑的是谁的正文**；② **bot 人数由谁决定**（`sh_maxbots` → bishop `botManager.manage`）。
> 要改 bot 先在这里定位覆盖档（或人数链路），再决定动哪儿。
> 配套：本栏「钉版加料与行锚」承接底账 **§4-A8 · A9 · A10 · A13**（逐项行锚以本栏为准），「底账 §12.9 里的 bot 项」
> 承接底账同号表里的 25 条 bot id；底账只留 **§9.4**（Bishop 反向暴露面，权威）/ **§4-A11 · A12**
> （nominee 清理、幻觉大脑钉）/ **§3 末段**（为什么整层钉 344）的摘要。
> 平衡面 [`345-balance-keys-reference.md`](345-balance-keys-reference.md) **§7.2 PIN-B01**（`BotTeamController`
> 要不要补钉，未勾）；工作流 [`../skills/ns2-bot-layer/SKILL.md`](../skills/ns2-bot-layer/SKILL.md)。

文件面（`bots\` 并集 68 件，345 侧 63 / 344 侧 67）：**改 40 / 新增 1 / 删 5 / 逐字节同 22**；方法名定义 **345 = 420 / 344 = 347（+73）**。

| 覆盖档 | 件数 | 具体文件（谁在跑正文） |
|---|---|---|
| `344Reforge` replace 钉 344 | **20** | 纯 344 复刻 7：`Bot_Server`、`BotDebug`、`CommanderBrain`、`CommonActions`、`ManyToOne`、`MarineBrain`、`PlayerBrain`；344 正文 + 我们加料 13：`AlienTeamBrain`、`BotAccuracyTracker`、`BotDebuggingManager`、`BotDebuggingNetworkMessages_Server`、`BotMotion`、`BotUtils`、`CommonAlienActions`、`CommonMarineActions`、`LocationContention`、`LocationGraph`、`MarineTeamBrain`、`MinigunBrain`、`RailgunBrain` |
| loose VFS 覆盖（无 FileHooks） | **21** | `AlienCommanderBrain`(+_Data/_Senses/_TechPathData)、`BotAim`、`BrainSenses`、`CommanderBot`、`ExoBrain_Data`、`FadeBrain_Data`、`GorgeBrain_Data`、`LerkBrain_Data`、`MarineBrain_Data`、`MarineCommanderBrain`(+_Data/_Senses/_Utility)、`MarineCommanerBrain_TechPath`、`OnosBrain_Data`、`PlayerBot_Server`、`SkulkBrain_Data`、`TeamBrain` |
| 叠加层 | bishop 30 个 bots 目标（**29 post + 1 replace**）+ CNBugFixing 3 条 post | bishop 唯一 replace = `lua/bots/BrainSenses.lua`；合计 **36 post + 1 replace = 37**（底账 §9.4） |
| 未覆盖，真跑 345 正文 | **1** | ⚠ `bots/BotTeamController.lua`（344 5,598B → 345 **12,954B**，新增 12 个方法名）→ **bot 层唯一一处 345 特性泄漏** |
| 345 新增件 | **1** | `bots/BotVentLinks.lua` —— **我们主动请回来**（`344Reforge\bots\BotUtils.lua:9` 照抄 345 同条 `Script.Load`），运行面全在 `kHasBotVentPathing` 能力门后 |
| 345 删掉的旧件 | **5** | `AIBlackBoard.lua`、`BrainParams.lua`、`MinigunBrain_Data.lua`、`PerceiverMixin.lua`、`RailgunBrain_Data.lua` → 四语料 10,265 条 `Script.Load` 全反查 **0 加载方** |
| 逐字节同 | **22** | 345 没动，无需处置 |

功能面就三块：① **自适应管道 / 寻路**（`BotVentLinks` + `BotPathing_*` + `BotMotion` 的 vent/climb/blocker/drop）→ 已移植进钉版正文 + 能力门；
② **命中率橡皮筋**（`TeamBrain` 的 `UpdateSkillTier`/`GetBotSkillTier`、`BotAim` 的 `GetSkillSource`/`GetServerSkillTier`）→ 已补进 loose；
③ **其余 37 件的改动** → brain data 类由 344 loose 正文吃掉，只有 `BotTeamController` 原样跑 345。

## 钉版加料与行锚（承接底账 §4-A 的 A8 · A9 · A10 · A13）

> 底账只留编号与一行摘要，**逐项行锚以本栏为准**，行号均为磁盘现值。A8 / A9 / A10 改的是钉版正文
> `CNBalance\344Reforge\bots\`；A13 改的是 loose `output\lua\bots\`（无 FileHooks）。

| # | 锚点 | 不处理会怎样 | 处置（现文落点） |
|---|---|---|---|
| A8 | `bots/BotMotion.lua` 的 Bishop 增量 + 345 管道面（本体见 A10） | 我们是 replace → Bishop 的 816 行正文不加载，bot 会退回「每 tick 重复 `Shared.TraceRay`」与「飞行单位在竖几何图上取到错点」 | 本副本 **1309 行 / 58,182B**（vs 344 语料 **+648 / −33**，含 A10 管道面）= 344 正文 + Bishop 三项补丁 + 345 vent 面 + 近战视线一步到位（A13）。锚：缓存三件套 `GetCachedTraceTable` **L546** / `GetGroundTrace` **L556** / `GetTargetTrace` **L567**（共用 `player.bishopCache.trace`）；flier 重取 pathing 点 **L604-609**；off-navmesh 门 **L874**；三个 setter **L1170 / L1191 / L1208**（`overridePathing` 门在 **L1172 / L1193 / L1210**）；`shouldCrouch` **L951**、`cosPitch` **L1117-1118**；snap 视线 **L33 / L1100-1102 / L1208 / L1215**。`GetRotateSpeed` / `ComputeLongTermTarget` / `GetCurPathLook` 与 344 逐字一致；bishop 私有 local `GetPathDirection` 未抄（0 引用）。Bishop 侧的 replace 钩子与副本已同批删除（说明在 `lua\bishop\FileHooks.lua` L88-94） |
| A9 | `bots/BotUtils.lua` 的雾幽灵豁免 | 跑 345 正文的 `344Reforge/MapBlip*.lua` 会把每个雾幽灵喂进来；它以 `ScriptActor` 身份报 `CommandStation` + team −1 却没有 `LiveMixin` → 任何 `:GetIsAlive()` 消费者每 tick 报错 | 本副本 **933 行 / 33,033B / CR=LF=932 / md5 `4C3CC88C…`**（vs 344 语料 683 行 / 20,406B = **+256 / −6**）。豁免那 1 行在 **L695**（与 345 L692 逐字相同，不是自研）；余下 = A10 的 pathing 家族 **L373-559** + gateway nil 守卫 **L163-168** + **L9** 的 `Script.Load("lua/bots/BotVentLinks.lua")` + 近战四改落点（`GetBotWalkDistance` **L109** 加可选第 4 参 `botLocationHint`、**L116-120**、`GetBotLocationHint` **L182-188**、`GetDistanceToTouch` **L224 / L239**） |
| A10 | 345 的自适应管道面（vent-link）移植进钉版 `bots/`（正文落在 A8 / A9 两件 + `AlienTeamBrain`） | 不做 → bot 看不见 duct：lerk 不钻管、fade 不对着 vent 口 blink、skulk 卡在爬梯下不跳、认不出 blocker。「摘掉这三件的 replace 直接跑 345 正文」**已取证作废**：345 正文依赖 345 `Globals` 的 70 项 `kMinimapBlipType`，钉住的 344 只有 54 项且从 17 号起错位 → `table index is nil` | **钉版加料 + 能力门**。门：`344Reforge/bots/BotUtils.lua` **L362-384** 的 `kHasBotVentPathing` 逐条探测 14 个 `Pathing.*` + `bit.band` + 5 个 `BotVentLinks_*` 全局，**L388** 一行 `Log("CNBalance: bot vent pathing %s on this engine", ...)` 把门状态打进日志；门假 → `BotMotion` L325 的 `currPathInfo` 恒 nil → 整套 vent 面熄火，行为与移植前等价。家族落点：`BotUtils` **L407-559**（`GetBotPathingAgent` L407 / `BotPathing_GetPathPoints` L444 / `BotPathing_FindPathBlocker` L493 / `BotPathing_GetClosestPoint` L539 / `BotPathing_GetIsVent` L550 等）；`BotMotion` `kVentLookahead` **L98** + 七个取数函数 **L121-273** + `GetOptimalMoveDirection` **L314** + `UpdateWallPin` **L432** + `UpdateVentClimbWatch` **L461** + `OnGenerateMove` 的 vent 块 **L638-692** + 爬梯 bail **L1137-1146** + fade blink 朝向 **L1148-1155** + 五个 getter **L1243-1260**；`AlienTeamBrain` **L34-36** `if kHasBotVentPathing then BotVentLinks_Reset() end`（唯一 hunk，**+10 / −0**，209 行 / 6,585B）。四处刻意偏离：复位不清 `unstickAnchor`、复位块加注释、vent 块入口叠 `handDriven` + 门、`UpdateWallPin` 用 `not (self.bot and self.bot.offNavMesh)`。刻意没抄 345 `BotMotion` L37-65 的 juke / lerk-cruise 常量与函数体（读者在未钉的 brain 正文里）。碰撞面：bishop 目录对 `BotPathing_*` / `BotVentLinks_*` / 五个 getter **0 引用**。**今天是加装不是激活**：loose brain data 是 344 era，不调用任何 vent getter → 那几个 getter 现为死件，作用是升版时 brain 换 345 正文不必回头补方法 |
| A13 | **bot 近战四改**（现象：bot skulk 冲到近身后 DPS 极低）—— loose fork 偏离，不是钉版偏离 | ① 近身开火零兜底：`UpdateAim` 视锥外直接 `return false` → 近战根本开不了枪；② 换目标白等满 acquisition delay；③ 转向 1.1 rad/s ≈ 63°/s，6Hz 决策下每 tick 只走 10.5° | 四改全落地：**A** `kBotTurnSpeeds["Skulk"] = 1.8`（`bots/BotAim.lua` L138）≈ 103°/s；**B** 近战豁免视锥（`kMeleeWeaponGroups` L104-110 / `kMeleeAimDistance = 3.0` L112 / `GetIsMeleeAim` L285-295 / `UpdateAim` L271-273）；**C** 回填 reacquire 三件套（L34-35 / L163 / L308-318）→ 1.5s 内换目标只等 30% 延时；**D** `GetBotLocationHint` 链（钉版 `BotUtils` L182-188 + `GetBotWalkDistance` L109 / L116-120 + `GetDistanceToTouch` L224 / L239 + bishop `global/BotUtils.lua` L55-58 + loose `bots/SkulkBrain_Data.lua` L263）。另加**近战视线一步到位**（`BotMotion` L33 / L1100-1102 / L1208 / L1215，由 `BotAim.lua` L337-341 `SetDesiredViewTarget(..., true)` 触发；`Slerp` 是绝对弧度步长，diff=π 即一步到位）。A13 不新增底账 §5 第 1 项的「真差异」条目（10 条不变），加料已计入 A8 / A9 的行数 |

**为什么钉 bot 整层**（不是随手扩面）：345 在 `lua/bots/` 新增了 108 个函数（`BotPathing_*`、`GetBotLocationHint`、
`GetBotMapBlipType`、controller update lock …），而 ns2.0 自研 bot 文件是 344 血统，两套符号集混跑会直接 nil。
另有约 20 个 bot 文件在两 build 里逐字节相同，**故意不钉**（只增加载开销）。

**`BotVentLinks.lua`（345 独占件，底账 §12.8）的加载方是我们自己的正文**：`344Reforge/bots/BotUtils.lua` L9 / L373-377 / L444、
`BotMotion.lua` L463 / L492 / L501、`AlienTeamBrain.lua` L35；bishop 的 lua 对 `BotVentLinks_*` / `BotPathing_*` / `kHasBotVentPathing` **0 命中**。

## bot 人数控制链路（`sh_maxbots` / `!maxbots` → bishop `botManager.manage`）

**谁在决定 bot 人数**：不是 shine 插件，而是 `%APPDATA%\Natural Selection 2\shine\plugins\Bishop.json` 里的
**`botManager.manage`**（出厂 `bishop\system\BishopSettings.lua` 是 false，运行时被 json 覆盖为 **true**）→ bishop 的
`system\BotManager.lua` 在 manage 为真时自己填员，shine botmanager 的 `UpdateBots` 被顶成空转 ⇒ `sh_maxbots` /
`!maxbots` / 投票切练习模式 / `sv_rookieonly` 这批入口全部失效。未闭合项 → 本栏「底账 §12.9 里的 bot 项」`bishop-botmanager-manage`。

**落点文件（两件，住 Booting 仓）**：`lua\shine\extensions\botmanager\{server,shared}.lua`。

**薄桥（现行做法）**：`server.lua` 的局部 `BishopTeamSize` 在 `botManager.manage` 为真时不再自己算，而是**转调**
`Bishop.SettingUpdater.SetVariable("botManager", "marineTeamSize" / "alienTeamSize" / "marineCommander" / "alienCommander", tostring(v))`，
失败（无 Bishop / 无 Shine）返回 false 走原路径。两条接口事实：**`SetVariable` 是 3 参**（组名 / 项名 / 值）、
**boolean 必须 `tostring`**（只接字符串）。这层桥只覆盖 `sh_maxbots` / `sh_enablecombots`，`sv_maxbots` / `sv_rookieonly` 不经它。

**`maxbots` 是全场总数**：原版 345 `ns2\lua\bots\BotTeamController.lua` **L147 / L287**
`local maxTeamBots = math.floor(self.MaxBots / 2)`、**L401-403** 注释原句 "Sets the amount of maximal allowed bots
totally (without considering the amount of human players)"、**L293** `teamCount = teamBotsNum + teamHumanNum`（人类占位置）。
bishop 的两个设置是**各队规模**（`BishopSettings.lua:22-23` 默认 `marineTeamSize = 10` / `alienTeamSize = 10`，
`bishop\system\BotManager.lua:189` `gameSize = settings.marineTeamSize + settings.alienTeamSize` 是全场总闸）
⇒ 桥里按 vanilla 同规则拆 `local perTeam = math.floor(number / 2)` 后写两条 `SetVariable`；fallback 走
`Gamerules:SetMaxBots` —— **它本身就是总数语义**，动它反而制造不一致；`shared.lua` 的 `EvenWithBots` 分支
`maxBots = math.max(mostHumans * 2, Plugin.MaxBots, 2)` 也是总数语义 → 不动。

**练习模式连带**：`CNBooting\VotingSwitchPracticeMode.lua` L26 `sh_maxbots 0 false` / **L28 `sh_maxbots 16 true`**
在总数语义下变成「每队 8」⇒ 练习模式 bot 强度减半，**已知并接受**，该文件不动（不改 `32`）。

**`sv_maxbots` 不持久，换图即归零**：它是原版 `ns2\lua\ServerAdminCommands.lua` L264-284 的 `CreateServerAdminCommand("Console_sv_maxbots", ...)` 拦截器，不是 ConVar；`BotTeamController:SetMaxBots`（L404-407）只写 `MaxBots` / `drainPending` / `commanderCleanupPending` 三个内存字段，全链路无 `SaveConfigFile`，`ServerConfig.json` 默认表里也没有这个键。换图后 `NS2Gamerules:Initialize` 新建 controller（`MaxBots` 回类默认 0）并被两条开局路径覆盖：dedicated 走 L224-232 读 `ServerConfig.json` 的 `rookie_only_bots` / `filler_bots`（默认各 12，**监听服不吃**）；`shine\extensions\botmanager` 的 `Plugin:OnFirstThink` L51-53 读 `BotManager.json` 的 `MaxBots`（默认 12）。三条持久路径：改 `ServerConfig.json` 那两个键；`sh_maxbots N <even> true`（第三参 `_save` 为真才写 `BotManager.json`，L166-170）；Bishop 面板走 `UpdateSetting` → `WriteConfig` → `SaveConfig`（`bishop\system\SettingUpdater.lua` L181-187），`SetVariable` 只改内存 + 广播不写盘。

**件现值**：`server.lua` **8,905B / 242 行 / md5 `BB11C006733355010509578D78624571`**（BOOT ↔ 295 同哈希）；
`shared.lua` **2,965B / 87 行 / `DF582216…`**。
⚠ **未定档**：295 里那份 `shared.lua` 与落盘库已发布版不同（295 **2,965B / `DF5822167FDFC33467F68CD29F0AECDF`**，
落盘库 `2707698282` 是 **1,727B** 的已发布旧版）→ 服务端一致性检查会**整层禁用**该 mod（表现为通道零输出）。

## 改 bot 的三条落点判据

1. **在钉版档（20 件）** → 正文在 `NS2-Community-Balance\output\lua\CNBalance\344Reforge\bots\`，钩子登记在 `344Reforge\FileHooks.lua`；
   改正文要同步本栏「钉版加料与行锚」的 A8/A9/A10 与「与 344 语料的 numstat」（A12 在底账 §4-A12）。
2. **在 loose 档（21 件）** → 正文在 `output\lua\bots\`，**没有 FileHooks**，改它就是改运行时；反过来说，也**没有任何机制保证它是 345 正文**。
3. **在 345 原样档（`BotTeamController.lua`）** → 要补钉得先在键参考 §7.2 **PIN-B01** 勾选；钉了会丢 345 的 12 个新方法
   （`GetNumCommanderBots` / `GetCanRunBotAction` / `MarkBotActionRun` …），Bishop 的 `botmanager/{server,shared}.lua` 有引用 → 一律先实测。

## 复跑口径

- 文件面：`ns2\lua\bots\` vs `build_344.zip` 的 `lua/bots/` 逐条目取并集后分类（改 / 新增 / 删 / 逐字节同）。
- 方法名：两侧各扫 `function\s+[\w.]+[:.](\w+)` 去重取并集，得 **420 / 347 / +73**。
- 覆盖档：以两仓 11 个 `FileHooks.lua` 的 replace/post 声明 + `output\lua\bots\` 的 loose 同名清单求交，命不中任一档的才是「真跑 345 正文」。
- bishop 叠加面：bishop 的 `FileHooks.lua` 是声明式表，必须按 `vanilla/modded/mode` 三字段解析，`SetupFileHook` 正则抓不到
  （[`acceptance-and-process.md`](acceptance-and-process.md) §5 第 3 项）。

## 底账 §12.9 里的 bot 项（编号不重编）

> 底账同一张表里仍留非 bot 项；这 25 条的行锚（哪个文件、哪一行、怎么验）以本栏为准。共同前提：都是**只能起服实测**的运行项。

| id | 现状 |
|---|---|
| `bot-vent-pack-live` | 管道面移植（§4-A A10）+ bishop 侧 A/B（`alien/AlienObjectives_Pack.lua` 的清空 view target 与 pack leader 前压）已落地；只能起服实测，日志开关见 `bishop-debug-off` |
| `bot-aim-rubberband-live` | 底账 §11 Q-17 四件已落地；`bots\BotAim.lua` / `bots\TeamBrain.lua` 是 loose 覆盖件、无 FileHooks，生效前提是**重启或换图**；待实测 |
| `bot-skill-tier-floor` | 下限档 `kBotSkillTierFloor = 2`（`CNBalance/Balance.lua` L346）+ loose `bots/BotAim.lua` L373-380；第 8 档只能靠 `botskilltier 8` override 进（三条自动路径仍 `Clamp(...,1,7)`）—— 定档不改 |
| `exo-dual-buy-live` | claw 机甲买双臂（bishop 五件）已落地；enum `BuyDual` 权重 **7** > `MoveWithFireteam` **4**；提早 `DualWeaponTech` / 放宽 `kMaxAttempts` 与 `kMaxTouchDistance` / 连带换脑三项定档不动，只留限频日志 |
| `marine-buy-weapon-live` | `ValidateBuyWeapon` 漏 `return true`（bishop 全树 13 个 validator 里唯一漏的）已修；最近一局仍是 `moving to buy` **92** / `bought` **24**、burst 间隔 1.0-1.1s → 目标未达成 |
| `exo-brain-rebuild-live` | exo 分脑判据已换成 345 的 nil 安全双槽写法（新增局部 `GetExoHasWeapon`，与原版同位）；待起服实测 |
| `cnbot-aim-merge` | `CNBot` 整层已退役；枪法表唯一权威 = `bots/BotAim.lua`（9 键 × 8 宽，505 行 / 18,650B），`bishop\global\BotAim.lua` 只剩 11 行加载链 |
| `alien-pack-lead-blind-live` | `bishop\alien\AlienObjectives_Pack.lua` 的 pack leader 前压白名单 + 5m 位置桶键已落地；「目标选择有固定点」这条根因**已被实测推翻**，降为待验假设 |
| `alien-pack-lead-freeze-live` | 同批改动仍在（visited 过滤 + 最小距离 10m + 随机兜底）；根因未证，待实测 |
| `marine-buy-goal-interrupt-live` | 新建 `bishop\global\PlayerBrain.lua` 的插桩 R1 已落地；待实测 |
| `bishop-botmanager-manage` | 人数归属按 **C 薄桥**落地：运行时读 `%APPDATA%\Natural Selection 2\Bishop.json` 的 `botManager.manage`；`maxbots` 是**全场总数**（345 `BotTeamController.lua` L147 / L287 `math.floor(MaxBots / 2)`）—— 机制全文见本栏「bot 人数控制链路」 |
| `bot-aim-exo-accuracy-live` | 机甲两键定稿 `ExoMinigun {22,25,28,31,34,37,39,40}` / `ExoRailgun {24,27,30,33,35,37,39,40}`，最高档封顶 **40**；第 8 档只靠 override |
| `bot-skulk-melee-live` | 近战四改（抬 skulk 转向档 / 近战豁免视锥门槛 / 回填 345 `require` / 补 `GetBotLocationHint`）已落地；只能起服实测 |
| `alien-pack-lead-stall-live` | 「开局一队虫在家挂机」的观测 + 兜底已落地；**兜底已被下一局判为有害并删除** → 见下一行 |
| `alien-pack-lead-stall-revert` | 兜底已删、`kLeadTimeout` 不动；该现象仍开着 |
| `alien-pack-move-diag-2` | 第三局 `move diag` 28 条已把卡点缩到「路径推进器」；待继续收数据 |
| `alien-pack-pathdir-fallback` | `GetPathMoveDir` 退化兜底已落地（`unstuck` 列精确等于 `-now` ⇒ `motion.unstuckUntil` 恒为 0 这条已定位）；待实测 |
| `bot-netstuck-lead-swap` | leader 带群已证（follower 的 action `target = pack.leader.player`，`MoveWithPack` L511）；「卡住就换路径或自杀」的处置已落地，待实测 |
| `bot-skulk-turn-345-restore` | `kBotTurnSpeeds` 全仓唯一处在 `bots/BotAim.lua` L132；该件只是「能对上 345」的对照，**不是我们要跟的基准** |
| `bot-skulk-turn-back-18` | Skulk 转向停在 **1.8**（1.1 实测太温吞、不猛）—— 定稿 |
| `bot-skulk-lock-miss-offset` | 锁人链是通的，它锁的是「故意打偏」那个点；落地补偿已随 `bot-skulk-spread-revert` 撤销 |
| `bot-leader-wallpin-stall` | 两条独立缺陷（`bishop/alien/AlienObjectives_Pack.lua:419` 的 nil 方法调用 + 卡死机制）已修落地，待实测 |
| `bishop-debug-off` | `bishop\BishopDebug.lua` L43-90 的六个 Server 开关（`stuck` / `bodyBlock` / `pack` / `fireteams` 等）全部关闭，代码未删 |
| `bot-skulk-spread-revert` | `kWeaponGroupSpreads[BiteLeap]` 回退到原版 **1.2**（出处：原版 345 `ns2\lua\bots\BotAim.lua` L86-88） |
| `bot-debugall-off` | 344 出厂默认开着的 `gBotDebug:AddBoolean("debugall", true)`（`344Reforge\bots\PlayerBrain.lua:10`）已关 |

## 配套锚点（本栏不复制正文，按锚去查）

| 主题 | 位置 | 一句话 |
|---|---|---|
| bot 枪法 / 目标选择 / 诊断日志 | 底账 §11-B Q-17 · Q-18 | 橡皮筋 2..7 档、`kBotSkillTierFloor = 2`、三份 `BotAim` 收成一份、pack leader 兜底、买枪 `return true` 修复 + 四类出口日志 |
| 三份 `BotAim` 合成一份 | 底账 §11-B Q-17 | 谁先跑谁后跑、`kBotTurnSpeeds` 必须搬的 nil 原因、`Predator` 差集、机甲两键封顶 40 |
| 机甲分脑与 `GetExoHasWeapon` | 本栏 §12.9 `exo-brain-rebuild-live` | railgun 且无持续火力 → `RailgunBrain`，否则 `MinigunBrain` |
| `BotTeamController` 不钩的理由 | 本栏「覆盖档」末行 + `344Reforge\FileHooks.lua` L160-167 | 跑官方 345 正文，12 个新方法保住 |
| bot 人数 | 本栏「bot 人数控制链路」+ §12.9 `bishop-botmanager-manage` | 薄桥 + maxbots 总数语义；机制全文见本栏 |
| 未闭合的 bot 实测项 | 本栏「底账 §12.9 里的 bot 项」（25 条） | `bot-aim-rubberband-live`、`bot-skill-tier-floor`、`alien-pack-lead-stall-live` / `-revert`、`bot-netstuck-lead-swap`、`bot-skulk-melee-live` … |
| 技能面 | `../skills/ns2-bot-layer/SKILL.md` | 现象 → 判据 → 落点的操作手册 |
