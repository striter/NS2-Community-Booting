---
name: ns2-bot-layer
description: NS2 bot 层现状与工作流——用 FileHooks 把 lua/bots/ 整层 replace 回 Build 344、bishop 只留 AI 行为层（唯一 replace 是 BrainSenses）、人数归属看运行时 Bishop.json 的 botManager.manage、BotAim 精度表只许一处定义、钉 344 与 344Reforge 里 345 雾正文的两处接缝（FogOfWarEntity ghost 守卫、kMinimapBlipType 缺项走类名别名而非补枚举）、日志取证与未收尾实测项。Use when 改 lua/bots/、344Reforge/bots/、bishop/、CNBot/ 下任何文件，或诊断 bot 不动/开局在基地挂机/开局异形贴 hive（Pack: 通道）/不上楼/瞄不准/不买双臂机甲/买枪没动静（Weapons: 通道）/目标每秒被清（Goal: 通道）/买完机甲不动/人数指令不生效/报 attempt to call method 'GetIsAlive' (a nil value)/Element 'Xxx' doesn't exist in the kMinimapBlipType enum/Error: Unable to load 'lua/Xxx/FileHooks.lua'/Mod [CN] Arms Lab Researching failed consistency checking and will be disabled/2950556522 没挂上导致通道零输出，或用户提到 bot、钉 344、bishop、迷雾 ghost、TeamBrain、bot 枪法、skill tier、橡皮筋、本体升版后 bot 异常、要不要改钉新版本。
---

# NS2 bot 层

跨两个仓库，改动前先看清归属：

| 归属 | 位置 |
|---|---|
| bot 文件 344 钉版 | `D:\Collaborate\NS2-Community-Balance\output\lua\CNBalance\344Reforge\bots\` |
| bishop 接入（AI 行为层） | `D:\Collaborate\NS2-Community-Balance\output\lua\bishop\` |
| 保迷雾用的 345 副本 | `D:\Collaborate\NS2-Community-Balance\output\lua\CNBalance\344Reforge\` 内的 `MapBlip.lua` / `MapBlipMixin.lua`（与 344 正文同目录） |
| bot 人数管理 | 默认 `D:\Collaborate\NS2-Community-Booting\output\lua\shine\extensions\botmanager\`，但**运行时归谁管看 `%APPDATA%\Natural Selection 2\shine\plugins\Bishop.json` 的 `botManager.manage`**（见下面「人数与 AI 分权」） |
| bot 枪法精度表 | `D:\Collaborate\NS2-Community-Balance\output\lua\bots\BotAim.lua` —— 定义只允许在这一份里；Booting 侧的 `CNBot\` 层已整层退役（不再对 `BotAim` 下钩） |

## 接手前必查的三件事

1. **目标文件是否被 replace 钉在 344。** 查 `Balance\output\lua\CNBalance\344Reforge\FileHooks.lua`（`CNBalanceReforge.entry` 是 Priority 1）。被钉的文件，运行时正文来自 `344Reforge\`，改 `output\lua\bots\` 下的同名副本或去查原版 345 正文都没用。
2. **bishop 对同一文件下了什么钩。** 查 `Balance\output\lua\bishop\FileHooks.lua`。它是表驱动：只有 `lua/bots/BrainSenses.lua` 一条 `replace`，其余全是 `post`。
3. **replace 槽位会不会被抢。** `core/lua/ModLoader.lua` 对每个目标文件只保留**一个** replace 槽位，按 Priority **降序**注册，后注册的覆盖前面的。Priority 1 的 344 钉版压得住 Priority 10 的 bishop——所以 bishop 对同一文件下的 replace 是死代码，不要去改它（bishop 侧不留 `global/BotMotion.lua`，移动 / 视线调校只活在 `344Reforge/bots/BotMotion.lua` 里）。

post 是叠加执行，Priority 大的先注册先跑。

## 已建立的不变量（改 bot 层时不要破坏）

- **钉版不依赖 bishop 的加载顺序。** bishop 的地面/目标 trace utility 没有用 `Script.Load` 拉进来，而是按 bishop 相同的缓存键（`object.bishopCache["trace"]`）和相同的 `kPlayerBrainTickFrametime` 节流在 `344Reforge\bots\BotMotion.lua` 内复刻。
- **`344Reforge\bots\BotUtils.lua` 的 `UpdateEntityForTeamBrains` 里那句 `or entity:isa("FogOfWarEntity")` 不能删。** 它是 345 原句、逐字照搬，而 344 正文里根本不存在，见 [KNOWN-ISSUES.md](KNOWN-ISSUES.md) 「迷雾 ghost」一节。
- **人数与 AI 分权。** 判活**不要看 `BishopSettings.lua`**（出厂是 `botManager.manage = false`），运行时它被 `%APPDATA%\Natural Selection 2\shine\plugins\Bishop.json` 里的同名键覆盖 —— 装机后跑的是 json。`manage` 为真时 bishop 的 `system/BotManager.lua` 自己填员，**所有走 `SetMaxBots` 的入口集体空转**（`sh_maxbots` / `!maxbots` / `sv_maxbots` / `sv_rookieonly` / 投票切练习模式），症状是「指令回显了但人数不动」。不要把填员逻辑塞回 bishop，要联动就在 botmanager 侧做薄桥转调 `Bishop.SettingUpdater.SetVariable`（只广播、不写盘，区别于 `UpdateSetting`）。
- **命中率 tier 的出入口是分开的。** 精度表索引、debuff/索敌 lerp 全走 `bots\BotAim.lua:GetServerSkillTier`（可调下限 = `Balance.lua` 的 `kBotSkillTierFloor`）；而 `GetReactionTime` 吃的是 `GetSkillSource` 的**第一个返回值（skill 连续值）**。抬/压命中率只动 `GetServerSkillTier` 出口，别改 `GetSkillSource`。另：三条自动路径（`enemyHumanSkill` / `adaptiveSkillTier` / 服务器均分）全部 clamp 到 1..7，而原版 `GetPlayerSkillTier` 本身只返 1..7 → **定长 8 宽的精度表第 8 值只有 `botskilltier 8` 这条 override 路能取到**；用第 7 档归一化的 `1 - tier/7` 在 tier=8 时为负，放开第 8 档前要先改这类式子。
- **精度表只有一处，别再开第二路。** `bots\BotAim.lua` 的 `BotAim.kAccuracies`（9 个武器组 × 8 档）是唯一权威；`bishop\global\BotAim.lua` 只保留 `Script.Load` 链、不再覆盖任何键。要调命中率只改这一张表，改完记住 `BotAim:GetAccuracyGoal` 里有 `math.min(serverSkillTier, #accuracies)` 兜底（官版 345 没有），所以表宽度不足不会踩 nil，但**也不要把键数不一致的第三份覆盖加回来**。
- **`kBotTurnSpeeds` 每新增一个 bot 类名必须补键。** 取值处 `self.aimTurnRate = BotAim.kBotTurnSpeeds[className]`（在 `bots\BotAim.lua` 里按符号名检索，行号见底账 §11 Q-17 的行号对照）**没有 `or Default` 兜底**，而消费者 `344Reforge\bots\BotMotion.lua:GetRotateSpeed` 是裸乘 `aimTurnRate * kAimStateToRotateSpeeds[...]` → 缺类名 = 该 bot 每帧 `attempt to perform arithmetic on a nil value`。官版表连 `Onos` 都没有，`Onos`/`Prowler`/`Drifter`/`DevouredPlayer` 四键都是我们的加固，删不得。

- **bishop 两侧的同名判据必须对称。** `bishop\marine\` 与 `bishop\alien\` 各有一份 `GetLeadTargetPosition`（火队 / pack 的前压目标），改一边就要去比另一边的落点档数：**只依赖记忆的兜底开局必返 `kNilAction`**，症状就是一边已修好、另一边开局成群站桩；地图事实（未占领 TechPoint、敌方出生点）才是不依赖记忆的那一档，且必须排在记忆档之后。判据见 [KNOWN-ISSUES.md](KNOWN-ISSUES.md) 已知问题 14。
- **pack leader 的前压目标必须可推进，不能有固定点。** 若目标按「最近」从一张**成员永不消失**的列表里挑（异形不在中立 TechPoint 建巢，所以它永远在未占领列表里），就会锁死：到达即完成 → 目标被清 → 重选还是同一个 → 队长原地冻结、follower 围着它转。**marine 侧用随机挑选所以没这个洞** —— 两边落点逻辑不对称时先查「谁在挑最近」。修法：给已到达的目标留 visited 记忆 + 最小距离过滤（别选脚下的点）+ 给兜底层留一条「实在没地方去」的随机出路（否则 visited 吃完后 leader 退化成站桩）。判据见 [KNOWN-ISSUES.md](KNOWN-ISSUES.md) 已知问题 17。

## 代码之外还有注册表

给 bot 加行为时逐项确认，漏一项就是静默失效而不是报错：

1. 函数/方法本体（在哪个正文里——344 钉版还是 345 原版）；
2. `FileHooks.lua` 的钩子条目与类型（post 优先，必要时才 replace）；
3. `.entry` 的 Priority（决定同目标多钩子的先后）；
4. `kMinimapBlipType` / `kBotAccWeaponGroup` 这类**枚举表**的版本一致性——`Globals.lua` 被钉成 344，而跑 345 正文的 `MapBlipMixin` 按**类名**反查 blip 型。345-only 的类名在钉住的表里是 nil，**不是「只刷一次提示」那么轻**：那条分支每次绘制都会 `Shared.Message` + `debug.traceback()`，客户端整局刷屏。**做法是给 `344Reforge\MapBlipMixin.lua` 的类名别名表加一行，把 345 类名映到 344 已有的键，不要往 `344Reforge\Globals.lua` 追加枚举成员**（追加会改 `enum()` 的序号，进而冲击按序号索引的定长数组与图集行序）；哪些键是真实类名、哪些是状态后缀，见底账 §12.9。
5. bishop 目标体系的**enum 位 + 相对权重**：`kObjectiveTypes` 加项要连带 `Script.Load` 与两处目标数组重建，且新目标的 `GetObjectiveWeight` 必须赢过它的竞争者（否则永远选不到，典型是火队类目标权重更高）。漏任一项都是静默不触发，不是报错。
6. **换类有自愈入口，别手写重绑。** `PlayerBrain:Update` 开头的期望类守卫（`GetExpectedPlayerClass()` 不匹配就清 `bot.brain` + 清 `player.botBrain` + `UnassignPlayer`）会让下一次 `_LazilyInitBrain` 重建正确的 brain——所以靠实体替换实现的购买（步兵→机甲）不需要自己重绑引用，**但重建分支一句都不能抛错**：`_LazilyInitBrain` 是每帧从 `GenerateMove` 进来的，抛错时 `self.brain` 仍为 nil → 每帧重抛、bot 穿着机甲一步不动。机甲双槽一律走 nil 安全的取槽函数（`ExoWeaponHolder:GetLeftSlotWeapon()` 就是 `Shared.GetEntity(id)`，空槽返回 nil），见 [KNOWN-ISSUES.md](KNOWN-ISSUES.md) 已知问题 12。

## 本体再升版时

通用流程见 `ns2-mod-workflow` 的 version-upgrade.md，这里只列 bot 层的特有项：

- 先跑 `git diff --no-index --stat` 比 `344Reforge\bots` 与 `<game>\ns2\lua\bots`。一条命令同时给出「哪些被钉文件被官方改了、改了多久」和「新版多出哪些文件」；前者就是决定还钉不钉 344 的依据，别凭感觉。
- 新版 bots 里新增的文件不被任何钩子挡住，直接按新版正文加载，而它们会调用被钉文件里根本没有的函数。逐个新增文件看它对 `BotUtils` / `BotMotion` / `PlayerBrain` 的哪些符号有调用。
- **ghost 守卫要穷举而不是补一个。** 把新版所有 `InitMixin(..., MapBlipMixin)` 的类列出，逐个标注有无 `LiveMixin`；凡是「有 MapBlip 无 LiveMixin」又会被 `UpdateEntityForTeamBrains` 收进来的，要么被守卫挡掉，要么给它补真判据。本体每加一个迷雾/特效类子系统就会多一种这样的实体。
- `kMinimapBlipType` 缺项升版时会再长一批（见 [KNOWN-ISSUES.md](KNOWN-ISSUES.md)）。做法是先把两版枚举做键集差，再按「该键名是否有同名实体类文件 / 子类声明」筛出真会走类名反查的那几个，逐个进 `344Reforge\MapBlipMixin.lua` 的别名表；**带状态后缀的键（`*Occupied` / `*Deployed` / `Hive*`）不是类名，不要白映射**；344 里找不到语义同类键的（如 `DIS`）要先定映射目标再动，别顺手往 `344Reforge\Globals.lua` 追加。
- 先确认 bishop 跟没跟上本体版本。bishop 落后而本体升版时，它的 post 会按旧假设改新正文，症状与我们的钉版接缝一模一样，别全算到 `344Reforge` 头上。

## 验证流程

语法和运行期错误**只能靠起服确认**，本机没有 lua 解释器。

日志：`%APPDATA%\Natural Selection 2\log.txt`（上一局是 `log.old.txt`）。

**起服后第一件事：确认测试库 mod 真的挂上了。** log 里必须出现
`Mounting mod '[CN] Arms Lab Researching'[2950556522]`。若出现
`Error: Mod [CN] Arms Lab Researching failed consistency checking and will be disabled ('<文件>' failed)`
（**前缀是 `Worker NN`** = 服务端线程，紧跟 `ModMounter::Mount(N)` 之前），说明**服务端把整个 mod 剔除了**，
局里跑的是落盘库的旧 bishop ⇒ `Pack:` / `Goal:` / `Weapons:` 通道**一条都不会有**。
**零输出 ≠ 代码没生效，也 ≠ 已修好。** 处置：本地服 `%APPDATA%\Natural Selection 2\ServerConfig.json` 的
`consistency_enabled` 与 `hiveranking` 改 `false`（测试库是「多仓合并」形态，与 Steam 发布清单天然不一致），
代价是该本地服不申请 hive 排名。详见 [KNOWN-ISSUES.md](KNOWN-ISSUES.md) 第 18 条。

```powershell
$t = Join-Path $env:APPDATA "Natural Selection 2\log.txt"
$lines = [IO.File]::ReadAllLines($t)
($lines | Where-Object { $_ -match "LUA ERROR|attempt to" }).Count
$lines | Where-Object { $_.Contains("lua/bots/") -or $_.Contains("bishop/") } |
    Group-Object | Sort-Object Count -Descending | Select-Object Count, Name -First 20
```

四条踩过的坑：

- **别用 `Select-String -SimpleMatch` 配合 `[regex]::Escape`**，会给出假的 0 命中；用 `ReadAllLines` + `.Contains()`。
- **`log-CrashHandler.txt` 只有 connected / exited / "shutting down" = 正常退服**，不是崩溃，别拿它当"没崩"的正面证据去反推代码没问题。
- **旧日志没有某条错误 ≠ 无罪**，先确认那一局 bishop 到底加没加载（在旧日志里搜 `bishop/` 命中数）。
- **bot 通道零输出，先查 mod 挂载面再查代码**：`Mounting mod '…'[id]` 给出实际挂载集合，而
  `failed consistency checking and will be disabled`（`Worker NN` 前缀）表示服务端把该 mod 整层剔除了 ——
  这时跑的是落盘库旧版本，我们的改动一条都没执行。

判读口诀：`attempt to call method 'X' (a nil value)` = 对象非 nil 但缺该方法，通常是拿到了"有 MapBlip 但没有 LiveMixin 的 ScriptActor 壳"。`GetIsAlive` 在全原版只定义在 `LiveMixin.lua:279`。

### 日志通道的两条红线

写 bishop 的 `Log` / `Bishop.Log` / `Bishop.debug.*Log` / `PackLog` / `GoalLog` / `WeaponsLog` 时：

- **数值不要直接放进格式串。** 这些通道最终落到引擎 `core\lua\DebugUtility.lua` 的 `Log()`，它把**每个实参**
  `ToString` 成**带千分位逗号**的字符串再交给 `string.format` ⇒ `%f` / `%d` 收到的是字符串，**数值 ≥ 1000 时必抛**
  `bad argument #N to 'StringFormat' (number expected, got string)`；小于 1000 的数不带逗号、能被解析，**所以平时不炸**。
  数值一律先 `string.format` 预格式化、再用 `%s` 传；纯 `string.format` 直传 number 是安全的。
  扫描口径：查 `Log(` 同行里带 `%.\d+f` / `%d` 的调用点（死代码与 cheats 分支可不动）。根因与判据见
  [KNOWN-ISSUES.md](KNOWN-ISSUES.md) 第 19 条。
- **要打调用点就用 `debug.getinfo(level, "nSl")`。** 只写 `"nl"` 取不到 `short_src`，调用点会打成 `?:行号`，
  那一列数据直接作废。

取证约束：

- **先看本局到底起没起服**：日志里零行 `Server : ` 前缀 = 这个会话没建本地服务器，所有 bot 通道（`Weapons:` / `Pack:` / `Goal:` / `Vents:` / `Stuck:` / `Fireteams:`）必然 0 条，拿它当「改动无效」的证据是错的；再比日志时间戳与文件的 `LastWriteTime`，改动晚于会话结束 = 根本没吃到。同理 `ModMounter::Mount(N)` 与 `Mounting mod '…'[id]` 给出实际挂载面（只挂测试库时，落盘库里的改动一条都不跑）。
- **`Goal:` 通道（`bishop\global\PlayerBrain.lua` 的 post 包 `PlayerBrain:Update`）** 是定「目标每秒被清」的唯一手段：静态读码列不出调用方（任何一处 `InterruptCurrentGoalAction` / 重选 objective 都能造成同症状），插桩直接打 `X interrupt <goal> by lua/<文件>:<行>`。开关在 `BishopDebug.lua` 的 `Bishop.debug.goal`，**关了就整段死码**（不报错也不产出），所以「日志里没 Goal 行」先查开关再查插桩本身。
- **上面的 `ReadAllLines` 在 ns2.exe 还开着时会抛 IOException**（log.txt 被占）—— 要读活日志用 `[IO.File]::Open($t,'Open','Read','ReadWrite')` 从尾部取。
- **报「bot 没做 X」先分清三态**：目标没被选中 / 选中了但被判据静默拒 / 执行了但结果不可观测。判据是给每个拒绝分支与执行结果各补一条**限频**日志（同一 reason 只打一次），然后读上一局日志的动词行序列（`wants to buy` → `moving to buy` → `reached …` → 结果行）；有 `reached` 没结果 = 不是没接通。尤其注意：**靠实体替换实现的购买（exo 换 layout）其 `ProcessBuyAction` 返回值恒为 false**，判成功只能看替换后的新实体字段。
- **`Bishop.debug.XxxLog` 大多不内部门控**（`WeaponsLog` 就是无条件转发 `Log("Weapons: "..)`），新增诊断行必须自己 `if not Bishop.debug.xxx then return end`；`kDebug` 在文件顶捕获一次，运行期改开关不会回头影响已加载的文件。同理 `BrainSenses:Get(未注册键)` 不 assert、直接对 nil 调用（`bishop/global/BrainSenses.lua:90`，上面的 `assert(func)` 被注释了），拼 sense 键前先确认在 `senses:Add` 里注册过。

改完逐文件同步测试库 2950556522 并给 MD5 对账表；落盘库 2707698282 / 3673681380 只读。

## Additional resources

- [KNOWN-ISSUES.md](KNOWN-ISSUES.md) - **顶部有 19 条已知问题的一览表（编号 / 一句话 / 状态 / 行号），按编号只读那一条，别整读 242 行。** 里面是为什么整层同向钉、`BotTeamController.lua` 为什么留白、并入 bishop 增量的判据与两处刻意没照抄 bishop 的理由、人数归属的判活口径、迷雾 ghost 那条根因链的逐步推导，以及已知问题的现状与买枪日志的读法
- bot 面权威：`D:\Collaborate\NS2-Community-Booting\.qoder\docs\bot.md` —— 覆盖档（20 钉 344 / 21 loose / 37 叠加 / 1 跑 345）、
  `BotMotion` / `BotUtils` / `AlienTeamBrain` 三条有意偏离的**逐项行锚在「钉版加料与行锚」A8/A9/A10**（A10 = 345 管道面移植与
  `kHasBotVentPathing` 能力门）、bot 近战四改 A13、bot 人数链路，以及「底账 §12.9 里的 bot 项」25 条实测 id。
- 全量底账：`D:\Collaborate\NS2-Community-Booting\.qoder\docs\344Reforge-README.md` —— 幻觉大脑钉在 §4-A12、橡皮筋与 tier 下限在 §4-B 末行、
  与 Bishop 的钩子碰撞面在 §9.4、345 独占 bot 件（`BotVentLinks.lua` 等）的死活普查在 §12.8、BotAim 合并与个案数字在 §11 Q-17 / Q-18、
  钩子清单在 §3；**行锚一律以 bot.md 为准**，本 skill 只留可复用的判据
