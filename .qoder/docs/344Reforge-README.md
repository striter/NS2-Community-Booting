# 344 Rebase（`lua/CNBalance/344Reforge/`）

> Balance 仓 Build 344 基线层的**现状账**。游戏跑 345 引擎，mod 目标 = **344 的数值与行为 + ns2.0 玩法**。
> 本文件在 Booting 仓 `.qoder\docs\`，**不在 mod 包内、不随包上传**（P-12）；文件路径一律以 Balance 仓 `output\` 为根。
> 只写现状与判据：已撤销的钉版、已结案的提案各留一行结论，取证过程不在此保存。
>
> **本层 180 条钩子 = 179 replace + 1 post**：**179 个 replace 正文全部指向 `344Reforge\`**（177 份 344 正文 + 2 份 345 雾正文），0 指向别处；
> 0 缺失、0 孤儿、0 同目标重复。磁盘 `344Reforge\` = **181** 个 lua（`FileHooks.lua` + 177 份 344 replace 正文 + 2 份 345 雾正文 + 1 份 post 正文），
> 原 `Base345` 目录已并入本目录、不再单独存在。`344Reforge\FileHooks.lua` = **355 行 / 35,109B / md5 `4F9962DB…`**，BAL ↔ 295 同哈希。
> 与 344 的等价度（归一换行后比 `build_344.zip`）：**167 个逐行等**、**10 个 replace 有意偏离**（§4-A 的 A1-A5、A7-A10、A12）、
> **1 个 post**（A6）、**2 个整体跑 345 正文**（§3b）；另有 1 个正文钉的是 `core\lua` 层（`Mixins/ControllerMixin.lua`，§12.4）。
>
> 章节：§0 原则 · §1 权威源 · §2 生效链路 · §3 已钉内容 · §4 锚点表 · §5 验收（→ `acceptance-and-process.md`）· §6 待勾选 ·
> §7 规程（→ `acceptance-and-process.md`）· §8 选项生效性（正文 → QoL 栏）· §9 CBM 暴露面 · §10 分类布局（同上）· §11 发布前检查表 · §12 回归总账。
>
> **分面文档（同在包外）**：
> ① [`345-balance-keys-reference.md`](345-balance-keys-reference.md) —— 平衡面：Balance 三文件键（§1）/ `kMinimapBlipType`（§2）/
> `kTechId` 44（§3）/ entityname 10（§4）/ 复跑口径（§5）/ 46 条平衡候选（§7）。本文 §4-A4、§8、§9、§12.5、§12.8 以它的现测为准。
> ② [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md) —— QoL 面：结算页与记分板 C1-C8、5 个 GUI widget / controller、
> **Options 与高级页**（19 个新键 + 分类与类内顺序）；它**承接本文 §8 / §10 的全部正文**，原处只留同号 stub。
> ③ [`bot.md`](bot.md) —— bot 面：`lua\bots\` 覆盖档与 bot 人数链路，并**承接本文 §4-A8/A9/A10/A13 的逐项行锚与 §12.9 里的 25 条 bot id**；**bishop 暴露面权威仍是本文 §9.4**。
> ④ [`acceptance-and-process.md`](acceptance-and-process.md) —— 验收复跑（原 §5 八项）与变更规程（原 §7）；本文 §5 / §7 留同号 stub。

---

## 0. 基础原则

1. **基础锚定块永远在最前**（`FileHooks.lua` L9-L14，先于本层其余 174 条钩子）：`Balance`、`BalanceHealth`、`BalanceMisc`、
   `TechTreeConstants`、`TechData`、`TechTree` 由本层 replace 钉成 344。**任何层不得再 replace 这六个目标**
   （ns2.0 侧对应 `CNBalance/FileHooks.lua` L21-24 + L108-110，全部 post）。数值与 techId 一旦回落到 345 正文，整个平衡口径就不可信。
2. **分层顺序**：`345 vanilla → 344Reforge(344 正文) → ns2.0 增量 → 其它 mod`（§2）。
3. **审批边界**：本层的 `replace`（钉版）不需逐项审批；**replace 以外的一切动作**（新增 post、解钉、改自研文件、动资源、迁移增量）都必须先在 §6 勾选。
4. QoL / 表现层 / 纯接口补全可按需补；**含 kTechId 或 balance 数值的差异**必须列 344/345/mod 三方对照定档。
5. 钉版正文 = 344 原样，**不在钉版里做玩法**。允许的两类例外：① 补回「345-only 且被未钉文件引用的接口」→ 写进钉版正文并登记 §4-A；
   ② 「344 根本没有该功能」→ 在 `lua/CNBalance/344Reforge/` 内放**官方 345 正文**（与 344 正文同目录，带 CBM 标记的先逐行剃净），登记 §3b。
6. **硬约束**：不允许任何未经允许的 CBM 内容进 344Rebase 或 ns2.0（审计 §9，复跑口径 §5 第 5 项）。
7. **未经允许，运行时正文不得出现任何 345 新增的 entityname / TechID**：名单只在该栏 §3 / §4 维护，**本文不列名**。
   **口径只算实体类**（有 `Xxx.kMapName`、能被 `CreateEntity` 建出来）；GUI widget / controller 不算，归 QoL 面放行。
   344 没有该类 → `Xxx.kMapName` 直接抛 nil，`entity:isa("Xxx")` **静默返 false**。已登记例外见该文 §4.1。

---

## 1. 权威源与路径

| 用途 | 路径 |
|---|---|
| 344 权威源 | `D:\Program Files (x86)\Steam\steamapps\common\Natural Selection 2\builds\build_344.zip`（lua 在 zip 内 `lua/` 根下；1373 条目、1310 lua） |
| 344 解包缓存 | `%TEMP%\cnb344\lua\`（抽查与 zip 逐字节一致，可当 344 现场用） |
| 345 现场源码 | `...\Natural Selection 2\ns2\lua\`（游戏逻辑，1271 lua）、`...\core\lua\`（引擎 / ModLoader） |
| 345 字符串表 | `...\ns2\gamestrings\enUS.txt` / `zhCN.txt`（34 个语言，`KEY = "值"` 一行一条；**没有 `locale\*.locale` 目录**） |
| 345 引擎二进制 | `...\Natural Selection 2\x64\NS2.exe`（2.0MB，配置键字面量在这里）；根目录那个 45KB 的 `NS2.exe` 是启动壳 |
| 发布库（唯一源） | `D:\Collaborate\NS2-Community-Balance` |
| 本层 | `output\lua\CNBalance\344Reforge\`（**181** 个 lua = `FileHooks.lua` + 177 份 344 replace 正文 + 2 份 345 雾正文 + 1 份 post 正文） |
| 同目录内的非 344 正文 | `output\lua\CNBalance\344Reforge\MapBlip.lua` / `MapBlipMixin.lua`（2 份去 CBM 的雾正文，§3b） |
| ns2.0 增量层 | `output\lua\CNBalance\`（59 replace + 173 post） |
| 落盘库 / 测试库 | `...\workshop\content\4920\3673681380`（禁手改）/ `...\4920\2950556522` |
| 本文档 | `.qoder\docs\344Reforge-README.md`（不在包内，§11 Q-9） |
| 技能库（7 个） | `D:\Collaborate\NS2-Community-Booting\.qoder\skills\` |

---

## 2. 生效链路（全部在 `core\lua\ModLoader.lua` 里核实过）

- entry 加载顺序：`table.sort(modEntries, SortByModPriority)` 按 Priority **降序**，**字段缺省 = 10**。
  Balance 仓：`CNBlackout` / `CNRagdoll` / `CNTiny` = 500 → `Bishop` 无字段 = 10 → **`CNBalanceReforge` = 1** → `CNBalance` = 0。
- `Script.Load`（L157-188）：`halt` → `pre` 列表 → **`replace` 命中则完全不加载原文件** → `post` 列表（按注册先后追加，可多个，**在 replace 之后仍触发**）。
- `replace` 每目标只有一个槽（L73-79），**后注册者覆盖前者**。344Reforge 的 Priority(1) 比 ns2.0(0) 大、先注册 →
  **ns2.0 的 replace 会赢过本层** → 绝不允许 ns2.0 对已钉目标用 replace（实测两侧 replace 目标**交集 = 0**）。
- 同一条规则也管跨 mod：**Priority 最小者最后注册、占住 replace 槽**。Booting 侧 `CNLocalize`(49) 对
  `lua/GUIUnitStatus.lua` 的 replace 被本仓 `CNBalance`(0) 同目标 replace 压掉 → 那条只在「只装 Booting」时生效（见 `booting.md` §4.1）。
- 目标文件已被加载过再挂钩 → 返回 `false, "File is already loaded"`，静默失效。
- **VFS loose 覆盖**（不走 FileHooks）：`output\lua\bots\*.lua` 21 个与 `ns2\lua\bots\` 同相对路径，直接顶掉原版。
  `Combat\`、`Prowler\`、`shine\` 是 mod 自己的命名空间，**不是**覆盖。
- 生效条件：lua 改动需重启服务器或换图；loose 文件与 `.dds` / `.surface_shader` 都不热加载。

---

## 3. 已钉内容（179 replace + 1 post，按注册块分组）

**179 replace = 177 份 344 血统正文（167 纯 344 + 10 份见 §4-A）+ 2 份 345 正文（§3b）**。
之所以有后者：build 344 完全没有战争迷雾，也完全没有结构放置辅助 —— 这两个目标钉成 344 就不可能提供对应功能。

| 块 | 数量 | 文件 |
|---|---|---|
| **基础锚定** | 6 | Balance, BalanceHealth, BalanceMisc, TechTreeConstants, TechData, TechTree |
| **菜单层（Options / Advanced）** | 3 | menu2/MenuData(A4), menu2/AdvancedMenuData(A5), AdvancedOptions(**post**, A6) |
| **非 344 正文（跑 345）** | 2 | **344Reforge/**MapBlip, **344Reforge/**MapBlipMixin（§3b） |
| 核心与 tech 链其余 | 22 | NetworkMessages, Alien, AlienUpgradeManager, Gorge, LOSMixin, Observatory, PhaseGate, RoboticsFactory, Weapons/Weapon_Server, Weapons/Marine/{Minigun,PulseGrenade,Rifle}, Weapons/Alien/{HydraAbility,BabblerEggAbility}, CommAbilities/Alien/EnzymeCloud, CommanderHelp, PrototypeLab_Server, NanoShieldMixin, Armory_Server, GUIExoEject, GUIClassicAmmo, MarineOutlineMixin |
| 全局与加载器 | 8 | Shared, Globals, NS2Utility, NS2Utility_Server, NS2Gamerules, NetworkMessages_Server, AmbientSound, HitSounds |
| 玩家侧 | 7 | Player, Player_Client, Player_Server, PlayingTeam, MarineTeam, LiveMixin, PlayerHallucinationMixin(A12) |
| 陆战与机甲 | 5 | Marine, Marine_Server, Exo, Exosuit, ExoVariantMixin |
| 异形生命体 | 9 | Alien_Client, Alien_Server, Babbler, BabblerClingMixin, BabblerOwnerMixin, Clog, Crag, Drifter, Hydra |
| 结构与命令 | 7 | ARC, ARC_Server, Cyst, Cyst_Server, InfantryPortal, CommAbilities/Alien/{HallucinationCloud,ShadeInk} |
| HUD | 9 | GUIExoThruster, GUIFirstPersonSpectate, GUIInsight_Graphs, GUIRailgun, Hive_Client, Hud/GUINotificationItem, Hud/HelpScreen/HelpScreenContent, Hud/Marine/{GUIExoHUD,GUIMarineHUD} |
| 地图 / 杂项 | 5 | Insight, Location, MinimapMappableMixin, PropDynamic, VoiceOver |
| Mixin 与科技服务 | 15 | DigestMixin(A7), PathingMixin, PrototypeLab, SentryBattery, ServerAdminCommands, Shade, Shell, Shift, SleeperMixin, Spur, TechTree_Server, Tunnel, UmbraMixin, Veil, WeaponOwnerMixin |
| 武器基类与陆战武器 | 17 | Weapons/Alien/{Ability,BabblerAbility,Gore,Spit,StompMixin,Web}(6), Weapons/Marine/{Axe,Claw,ClipWeapon,ExoWeaponHolder,ExoWeaponSlotMixin,LayMines,Shotgun,Welder}(8), Weapons/ViewModel, Whip, Whip_Server(3) |
| **bot 层** | 20 | 逐件名单与覆盖档见 [`bot.md`](bot.md)「覆盖档」（20 钉 344 / 21 loose / 37 叠加 / 1 跑 345）。**`bots/BotTeamController.lua` 故意不钩**（跑官方 345 正文，理由在 `FileHooks.lua` L160-167） |
| 指挥按钮 / 科技面板 | 15 | TechTreeButtons, Commander_Buttons, GUICommanderButtons, GUICommanderTooltip, Commander_Client, NetworkMessages_Client, BuildUtility, MarineTechMap, AlienTechMap, AlienCommander, ResearchMixin, Hud/GUIEvent, Armory, Marine_Client, GUISensorBlips |
| 伤害与能力补丁 | 10 | Weapons/Alien/SpitSpray, DamageMixin, DisorientableMixin, Weapons/Alien/Shockwave, CommAbilities/Alien/{BoneWall,MucousMembrane}, MarineCommander_Server, PowerPoint, WhipBomb, Hydra_Server |
| 移动与生命体主干 | 8 | Skulk, Lerk, Onos, Fade, JetpackMarine, SprintMixin, Mixins/ControllerMixin, WallMovementMixin |
| **回归补齐（纯 344，零偏离，§12）** | 6 | CombatMixin, Weapons/Alien/StabBlink, Weapons/Alien/SpikesMixin, AmmoPack, PointGiverMixin, MarineActionFinderMixin |
| **G1 补钉（纯 344，零偏离，§12.5b）** | 6 | ScoringMixin(A04), ResourceTower_Server(A05), CorrodeMixin(A07), DropPack(A13), Weapons/Alien/Spores(A14), Weapons/BulletsMixin(A18) |

加总 = 180 条钩子（179 replace + 1 post），与 `FileHooks.lua` 正则实测一致。**孤儿 0、重复 replace 目标 0、钩子目标缺文件 0**，
且没有任何别的 mod 层在同一键上声明 replace（§5 第 3 项复跑）。现文定位锚：post 那条在 **L246**，两份 345 雾正文在
**L256 / L257**，唯一 `core\lua` 正文在 **L232**，`PlayerHallucinationMixin` 在 **L240**，回归补齐 6 条在 **L298-326**，
G1 补钉 6 条在 **L340-355**；解钉 / 撤钩的反向说明注释分别在 **L220-231**（GroundMove）、**L235-239**（A12）、
**L259-261**（`isp_*`）、**L270-282**（§4-F 四件）、**L284-290**（ObstacleMixin）、**L59-62 / L97-100 / L102-104 / L132-135**（§4-G 四件）
—— 都是注释，不计入钩子数。

**为什么钉 bot 整层**（不是随手扩面）→ [`bot.md`](bot.md)「钉版加料与行锚」：345 在 `lua/bots/` 新增了 108 个函数，
而 ns2.0 自研 bot 文件是 344 血统，两套符号集混跑会直接 nil；另有约 20 个 bot 文件在两 build 里逐字节相同，**故意不钉**。

**原 Booting 仓 `CNHumanTweaks` 层（Priority 400）已并入本层**：消化时长 → A7；雾的数值 → §3b；`GMSBGameModeFilters`
的替换体去掉自有死代码后与官方 345 逐行等 → **不钩**（345 正文自带 `GetGameModeOptionName` 净化器，344 没有）。
唯一代价在「只装 Booting 不装 Balance」的单发场景：消化回落 345 的 `2`、雾 blip 回落 `1`。

### 3b. `lua/CNBalance/344Reforge/` 内的两份 345 雾正文（非 344 正文）

两份正文都取自官方 345 `ns2\lua`，是**逐字节切片**：只在原文行边界上按字节删区间再回写，未删部分与 345 逐字节等。
去掉的主体是社区 mod（CBM）内容；**例外是 `MapBlip.lua` 里的 21 行颜色自定义，那是有意的功能裁剪**。

| 文件 | 345 行数 | 本副本 | 删的行 | 加的行 |
|---|---|---|---|---|
| `MapBlip.lua` | 757 | 738 | **28 行**：L225-229（`kRotationExcludedFogBlipTypes` 里 5 个 `Hive*` 键）、L367（`kFastMoverTypes[kMinimapBlipType.BattleMAC]`）、**L379-389 + L405-414 + L441**（颜色自定义） | **9 行**：L422 的替换行 1 行 + **L371-378 的 8 条补色**（`kDefaultWeaponColors` 5 → 13 条） |
| `MapBlipMixin.lua` | 690 | 575 | **131 行**：L492-621 即 `-- %%% CBM Blips %%% --` 整条覆盖链（`isPlayer` 早退 + `CommandStation`/`Whip`/`Hive`/`Armory:GetIsAdvanced()`/`DIS`/`ARC`/`Observatory`/`RoboticsFactory`/`PrototypeLab`/`Sentry.batteryBound` 共 10 个分型分支）130 行 + `OnInitialized` 里被改写掉的 1 行 | **16 行**：L17-20 雾数值 4 行 + L44-51 类名别名表（§12.6 `blip-alias-live`）8 行 + L181-183 三行守卫（替掉原 1 行） |

**颜色自定义的 21 行**：L379-389 的 `kCustomWeaponColorOptions` 与 `local playerStatusWeaponColors = kDefaultWeaponColors`（含空行 11 行）
以及 L405-414 的 `if GetAdvancedOption("weaponblipscustom") then … end`（10 行）整段删掉，只留 `kDefaultWeaponColors` 固定色板。
原因：345 的取色器只能命名 5 把原版枪，ns2.0 武器远超 5 把 → 面板命名不全。这 21 行**不含任何 CBM 标记**，跟 345 原版 diff 时要能认出这一组。
菜单侧配套（post nil + 排序表删行）见 [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md)「Options 与高级页」§8.2 / §10；`weaponblips` 本体保留。

**补的 8 条补色**：345 原版 `kDefaultWeaponColors` 只命名 5 把原版枪，ns2.0 武器远不止这些 → 未收录的回落
`MapBlip.kCustomMarineColor`（L441），小地图上看不出对面拿什么枪。补到 **13 条 L366-378**，覆盖 `Marine:GetPlayerStatusDesc()`
全部取值：LMG/SMG 青（同 Rifle）、Cannon 橙、Pistol/Revolver 纯蓝（刻意不用青，否则与 `playercolor_m` 默认友军点撞色）、Axe/Knife/Welder 白。
这 13 条是**小地图**取色表，与 HUD 弹药条的 `GetColorForWeapon`（只给 `ClipWeapon` + `Welder` 上色）是两套。

**为什么这 136 行非删不可**：`Globals.lua` 已钉 344 → `kMinimapBlipType` 只有 344 的 54 个成员（345 有 70 个，且从 index 17 起两边已错位）。
345 引用的 16 个枚举在 344 不存在（名单见该栏 §2a），`self:GetIsAdvanced()` / `self.batteryBound` 344 也没有 → Lua 里 `[nil] = true` 就是 `table index is nil` 开局崩。

**`OnInitialized` 的 3 行守卫**（L181-183，替掉原来的 1 行 `UpdateEntityForTeamBrains(self)`）：雾幽灵不能进 team brain 的已知实体表，
否则 bot 会追玩家看不见的目标。这是**实体初始化即刻登记**那一路；另一路 `bots/BotUtils.lua` 的轮询补登记靠 A9 那一行豁免（本副本 L452）。**两处都要保留**。

**雾数值**（`MapBlipMixin.lua` L15 `Script.Load("lua/FogOfWarEntity.lua")` 之后插的 4 行 L17-20）：

| 常量 | 344 | 345（`FogOfWarEntity.lua`） | 我们 |
|---|---|---|---|
| `kFogPlayerBlipLifetime` | 无该文件 | L11 `= 1` | **5** |
| `kFogDrifterMACBlipLifetime` | 无 | L12 `= kFogPlayerBlipLifetime` | **同上（重赋）** |
| `kFogBlipLifetime` | 无 | L10 `= 30` | 不改 |

必须写在 L15 之后：L15 是官方原文，也是**全安装唯一**加载 `FogOfWarEntity.lua` 的入口，它自己会把 `kFogPlayerBlipLifetime` 设回 1；
`kFogDrifterMACBlipLifetime` 也要重赋，因为 345 在 `FogOfWarEntity` 内用旧值赋过一次。这两个值就是**写死在这里**（本副本 **L18-19**）：
雾 blip 时长的唯一来源，改雾时长只改这一处，不新增钩子、不写 post。`FogOfWarEntity.lua` **不建副本**（它对 344 符号零要求）。

**结构放置 `isp_*`（跑官方 345 正文）**：344 的 `Commander_GhostStructure.lua` 只有 203 行，四个 `isp_*` 开关、`GetImprovedPlacingEnabled()`、
`raySearch`（5 层 ±4/±2/±1 试探）、shift 定向与吸角在 344 **一个都不存在**；345 是 562 行，逻辑全在 `GetCommanderGhostStructureCoords`
函数体内 → post 无法往不存在的实现里插分支 → 只能换正文。反向依赖门逐个闭合（34 个科技名在钉版 `TechTreeConstants` 里全在、
`math.round` 在 `Utility.lua:2142`、`Copy` 两版都有、`commander.shiftDown` 在钉版 `Commander_Client.lua:315`）。
四个开关的读取点在 L520-523（每选一次科技重读一次 → 改完不用重启）。官方 345 的 `menu2/MenuData.lua` 本身就有这六个
`wd_*` / `isp_*` optionPath → **官方特性不是 CBM**。该目标现**直接加载官方正文**，`isp_*` 功能零变化，本层无孤儿、无悬空引用。

**两处已知不完整（均已闭合）**
1. `ServerAdminCommands.lua` 钉 344 → 原本没有 `sv_fog` 控制台命令，服务端雾只能改 config 里的 `fogofwar_enabled`；
   代码默认值本来就是开的（345 L45 `kFogOfWarEnabled = true`），与上游一致。→ **P-19 已补**：`ToggleFogOfWar` + `Console_sv_fog` 追加在该副本文件尾。
2. `RoboticsFactory.lua` 钉 344 → 缺 345 L472-479 的雾幽灵豁免。→ **P-20 已补**，落点**不是**本副本正文，而是 ns2.0 的 post
   （`CNBalance\Structures\Marine\RoboticsFactory.lua` L56，全账 §4-A A14）。本副本那一份保持逐字 344（`#ents == 0`，半径 3）：
   post 在 replace 之后执行且自己重定义同名全局 → 本副本那份对这个全局是死代码；解钉时钩与副本一起删、改跑官方 345 正文（它自带豁免）→ 无需同步。
   `TechData.lua:1159` 的
   `[kTechDataBuildRequiresMethod] = GetRoboticsFactoryBuildValid` 写在 `BuildTechData()`（L227-4829）**函数体内** → 全量 lua 载完之后才求值。

---

## 4. 锚点表

### A. 已落地的有意偏离（10 个 replace + 1 个 post；另有 §3b 的 2 份 345 正文与 A13 这条 loose fork 偏离；其余 167 个 replace 与 344 逐行等）

> A8 / A9 / A10 / A13 的**逐项行锚**已移入 [`bot.md`](bot.md)「钉版加料与行锚」（编号不重编），本表只留一行摘要与字节口径。§4 的小节按 A–G 编号，跨文档一律写作 `§4-A` … `§4-G`（`§4-A8` 即 A 表第 8 行），下文 `### A.` … `### G.` 即对应小节。

| # | 锚点 | 不处理会怎样 | 处置（现文落点） |
|---|---|---|---|
| A1 | `AmbientSound:ResumeIfStopped()` | 未钉的 `ns2\lua\Client.lua:798-837`（失焦后恢复环境音）调到 nil → **真崩溃** | `344Reforge/AmbientSound.lua` = 344 正文 + **L100-107** 补该函数（+10 行），保留 344 的 `StartPlayingAgain` |
| A2 | `kUpscaler*OptionsKey` | 未钉的 345 图形 / 渲染代码索引到 nil 键 | `344Reforge/Globals.lua` **L382-386** 补 5 行，值与 345 逐字相同，`kUpscalerDefaultSharpness = 0.9` |
| A3 | `presGraphData` 网络消息 | 345 侧发送 / 监听报 "wasn't registered" | `344Reforge/NetworkMessages.lua` **L148-152** 补注册块（+6 行） |
| A4 | `menu2/MenuData.lua`（常用页正文） | 钉成 344 正文会让 345 新增的画质 / 音效行全消失，且行结构跟未钉的 `OptionsWidgetsData` / `GUIMenuOptions` 对不上 | **故意跑 345 正文**，只删 **11 个条目**（2 条 `wd_*` + 3 条 `isp_*` + 2 条 `ExoA_duallock_*` + `fogOfWarGroup` 父项及其 4 个子项，物理 **294 行**）→ `git diff --no-index 345/MenuData.lua 钉版` 实测 **0 增 / 294 删**，钉版是 345 的严格子集。这 11 条里 **9 条由 §8.3 的 post 搬进高级页且实测真生效**（含雾 4 条），只有 **2 条**双臂开火同步是真死。Controls 页与 345 一致（86=86） |
| A5 | `menu2/AdvancedMenuData.lua`（高级页正文） | 原版用 `pairs(AdvancedOptions)` 灌条目：搬家 + 新增后类内顺序变成「定义顺序 + 追加的尾巴」，子项与父项分两端、折叠联动失效 | 在 344 正文上 **+140 / −18**：`kAdvancedOptionDisplayOrder`（**81 键**显式排序，12-13 实测，父项紧邻子项）、`AddAdvancedOptionEntry()`、未列键按字母序兜底。分类顺序 通用→游戏→UI→HUD→DAMAGE→MAP→GRAPHICS→指挥（`STATS` / `CROSSHAIR` / `MISC` 三栏已清空，预置栏 10 → 8），重置按钮挂「通用」。分类栏与条目顺序的完整清单见 [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md)「Options 与高级页」§10 |
| A6 | `AdvancedOptions.lua`（**post**） | 345 正文要跑（Hud2 顶栏、exo 武器条靠它），不能钉 | post 新增 9 条（1 进 HUD = `weaponDisplay`；4 进指挥 = `commWeaponDisplay` + 3 条 `isp_*`；4 进地图 = 雾 `fogOfWar` 父项 + `fogOfWarFadeout` / `fogOfWarOpacity` / `fogOfWarGrayness`，**L84-88**）+ 23 条搬家（12→游戏、5→指挥、2→通用、4 准星→HUD）+ **nil 掉 8 条**（`weaponblipscustom` + 5 个 `weaponcolor_*` + `hiveresearchdisplay` / `teamcooldowns`）。终态 **76 键**（345 正文 75 − 8 nil + 9 新增），排序表 **81 键**（行数 ≠ 条目数，判空的会被跳过）。**雾 4 条的唯一来源就是这份 post**：4 个键的 `immediateUpdate` 统一挂 `SyncFogOptions`（**L70**，写 `GUIMinimap.kFogBlipsEnabled` 与 `MapBlip.kFogFadeoutEnabled` / `kFogTransparency` / `kFogGrayness`）→ 改完即时生效、不用重启；`menu2/MenuData.lua` 对这 4 个 optionPath 零引用。逐条读者与生效性见 [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md)「Options 与高级页」§8.2 / §8.3 |
| A7 | `kDefaultDigestDuration` | 它是 `DigestMixin.lua` 的**文件级 local**，post 够不着 | `344Reforge/DigestMixin.lua` = 344 正文，唯一改动 L14 `= 0.35`（只 1 个 hunk）。这是 clog 实际用的消化时长（345 的 `Clog.lua:356` 自带 `GetDigestDuration() → 1`，随钉 344 的 Clog 一起排除）；Hydra 走 `kHydraDigestDuration = 1`，不受影响 |
| A8 | `bots/BotMotion.lua` 的 Bishop 增量 + 345 管道面（本体见 A10） | 我们是 replace → Bishop 的 816 行正文不加载，bot 会退回「每 tick 重复 `Shared.TraceRay`」与「飞行单位在竖几何图上取到错点」 | 本副本 **1309 行 / 58,182B**（vs 344 语料 **+648 / −33**，含 A10 管道面）。**逐项行锚**（缓存三件套 / flier 重取 pathing 点 / off-navmesh 门 / 三个 setter 与 `overridePathing` 门 / `shouldCrouch` 与 `cosPitch` / snap 视线 / 与 344 逐字一致的三函数 / bishop 侧已删钩说明）**见 [`bot.md`](bot.md)「钉版加料与行锚」A8** |
| A9 | `bots/BotUtils.lua` 的雾幽灵豁免 | 跑 345 正文的 `344Reforge/MapBlip*.lua` 会把每个雾幽灵喂进来；它以 `ScriptActor` 身份报 `CommandStation` + team −1 却没有 `LiveMixin` → 任何 `:GetIsAlive()` 消费者每 tick 报错 | 本副本 **933 行 / 33,033B / CR=LF=932 / md5 `4C3CC88C…`**（vs 344 语料 683 行 / 20,406B = **+256 / −6**）。豁免那 1 行与 345 同源、逐字相同（不是自研）。**余下加料的逐项行锚**（pathing 家族 / gateway nil 守卫 / `BotVentLinks` 加载 / 近战四改落点）**见 [`bot.md`](bot.md)「钉版加料与行锚」A9** |
| A10 | 345 的自适应管道面（vent-link）移植进钉版 `bots/`（正文落在 A8 / A9 两件 + `AlienTeamBrain`） | 不做 → bot 看不见 duct：lerk 不钻管、fade 不对着 vent 口 blink、skulk 卡在爬梯下不跳、认不出 blocker。「摘掉这三件的 replace 直接跑 345 正文」**已取证作废**：345 正文依赖 345 `Globals` 的 70 项 `kMinimapBlipType`，钉住的 344 只有 54 项且从 17 号起错位 → `table index is nil` | **钉版加料 + 能力门**：`344Reforge/bots/BotUtils.lua` 的 `kHasBotVentPathing` 逐条探测 14 个 `Pathing.*` + `bit.band` + 5 个 `BotVentLinks_*` 全局，一行 `Log("CNBalance: bot vent pathing %s on this engine", ...)` 把门状态打进日志；门假 → `BotMotion` 的 `currPathInfo` 恒 nil → 整套 vent 面熄火，行为与移植前等价。**门 / 家族逐函数落点 / 四处刻意偏离 / 刻意没抄的 juke 与 lerk-cruise / 碰撞面 / 「今天是加装不是激活」的完整清单见 [`bot.md`](bot.md)「钉版加料与行锚」A10** |
| A11 | 345 `NS2Gamerules:OnClientDisconnect` 首行的 nominee 清理转发被 344 正文顶掉，而未钉的 `PlayerRanking_Server.lua` 仍在缓存 `ServerClient` | bot 断线留下**死句柄** → 下一次上椅在 L137 抛 `Attempt to access an object that no longer exists (was type ServerClient)`，且抛点在 `commanderId` 赋值之前 → hive 停在 `occupied=true / commanderId=-1`，被 0.25s 定时器与 `CommanderBot` 反复重放、**不可自愈**（一局 2000+ 条，异形队此后无指挥） | **post 侧补钩，不动 344 正文**：`CNBalance/NS2Gamerules.lua` 末尾（**L423-435**）`Event.Hook("ClientDisconnect", ClearCommanderNomineeOnDisconnect)` 转发 `playerRanking:OnClientDisconnect(client)`，带 `gameRules` / `playerRanking` / `OnClientDisconnect` **三重 nil 守卫**（+14 / −0）。用 `Event.Hook` 而非就地清表：死句柄来自 bot 断线，`ClientDisconnect` 事件对 bot 与玩家同源，覆盖面才与 345 等价。**未补 345 L326 的 `SetCommanderExitTime`**（属 score 口径，且该函数已被 bishop 的 post 改写）→ 待点选，实测项 §12.9 `comm-nominee-cleanup-live` |
| A12 | `PlayerHallucinationMixin` 的大脑 senses 接线 | 原先一条 post 无条件调 `senses:SetTeamNumber(...)` / `SetParentSenses(...)`，而这两个方法**只有 bishop 的 `global/BrainSenses.lua` 提供** → bishop 缺席时每个幻觉第一次 `OnUpdate` 就抛 `attempt to call method 'SetTeamNumber' (a nil value)` | **摘 post，改钉版 replace**：`344Reforge\PlayerHallucinationMixin.lua` = 344 正文 + **L79-95 四层存在性守卫** + L142-146 消音块 → **154 行 / 4,819B / md5 `A9E433F8…`**（纯追加）。守卫只能写在 `OnUpdate` 函数体内 → post 够不着。钩在 `FileHooks.lua` **L240**；原 post 正文 `CNBalance\PlayerHallucinationMixin.lua` 已双侧删除，说明注释在 `CNBalance\FileHooks.lua` **L89-90** |
| A13 | **bot 近战四改**（现象：bot skulk 冲到近身后 DPS 极低）—— loose fork 偏离，不是钉版偏离 | ① 近身开火零兜底：`UpdateAim` 视锥外直接 `return false` → 近战根本开不了枪；② 换目标白等满 acquisition delay；③ 转向 1.1 rad/s ≈ 63°/s，6Hz 决策下每 tick 只走 10.5° | 四改全落地（转向 1.8 / 近战豁免视锥 / reacquire 回填 / `GetBotLocationHint` 链）+ **近战视线一步到位**。**逐处行锚（`BotAim` / `BotMotion` / bishop `BotUtils` / loose `SkulkBrain_Data`）/ 见 [`bot.md`](bot.md)「钉版加料与行锚」A13**。A13 不新增 §5 第 1 项的「真差异」条目（10 条不变），加料已计入 A8 / A9 的行数 |
| A14 | `GetRoboticsFactoryBuildValid` 的雾幽灵豁免（345 L472-479） | 开雾后每个离开视野的实体都留一个 `FogOfWarEntity` ghost（建筑 / 资源点 30 s，玩家与 Drifter / MAC 1 s）；旧写法 `#GetEntitiesWithinXZRange("ScriptActor", origin, N) == 0` 把 ghost 当占用 → 雾区里机器人工厂成片**放不下去**，ghost 一消失又忽然能放 | **改 ns2.0 post，不动钉版正文**：`CNBalance\Structures\Marine\RoboticsFactory.lua` L56 换成 345 的遍历式（范围内任一实体不是 `FogOfWarEntity` 就 `return false`），半径 **2** 是定档值（12-12 用户定：2 为预期，**不对齐** 344 / 345 正文的 3；该 post 的口径早于本轮）。之所以落 post：`CNBalance\FileHooks.lua:152` 的 post 在 replace 之后执行，且自己重定义同名全局 → 改 `344Reforge\RoboticsFactory.lua` 那份会被它覆盖。`FogOfWarEntity` 类由官方 `lua/FogOfWarEntity.lua` 提供，与 A9 同源用法 |

**A11 / A14 不参与 §5 第 1 项与第 3 项的任何计数**：它们改的是 ns2.0 层的 post 正文，不在 `344Reforge\` 的钉版正文里，也没新增钩子。

### B. 已核实的 344 行为差异（不改，但要记住）

| 锚点 | 差异 | 现状 |
|---|---|---|
| `Armory:GetItemList()` | 344 每次返回新建字面量表；345 返回共享静态表并加 `forPlayer` 形参 | 钉 344 后**安全**；哪天解钉 345，我们的 post（`table.insert` 6 项）会往静态表累积重复 |
| Armory 升级不换类 | 344 只 `SetTechId(kTechId.AdvancedArmory)`；345 额外设网络变量 `advanced` 并提供 `GetIsAdvanced()` | 全 mod **无 `GetIsAdvanced()` 调用**，判定一律走 `GetTechId()` |
| `MapBlipMixin:GetMapBlipInfo` | 345 有 `Armory → GetIsAdvanced() → AdvancedArmory` 分型；344 没有 Armory 分支 | sense 已按 `GetTechId()` 判定；**图标分型未补** → P-1 |
| `CommonMarineActions` | 345 的 `FilterNearbyMarineEntity` 有相位门跨房间可达集合；344 无 | **已随 P-7 换正文（12-12）**：`344Reforge\bots\CommonMarineActions.lua` 现为 345 正文 → bot 找 armory / 目标的可达面按相位门放宽；见 §6 P-7 |
| 344 zip 自身的换行 | 现存 178 个钉版正文对应的 344 源里 **152 个 CRLF、26 个纯 LF**（无混合；G1 六件与回归补齐六件全部是 CRLF） | 逐字节比对会假报差异 → **验收必须先归一换行**（§5 第 1 项） |
| 受击方向指示器的喂数位置 | 344 在 `CombatMixin:OnCombatUpdate` L137 调 `AddTakeDamageIndicator`；345 整行删掉、改到 `Player_Client.lua:4273` | 已钉 344 `CombatMixin`（`Player_Client` 也钉了 344，只钉一边列表永远为空）。未钩的 `GUIDamageIndicators.lua` 只读 `PlayerUI_GetDamageIndicators()`，无 nil 风险 |
| Fade 半径伤害衰减 | 345 在 `Entity.lua` L676 新增 `RadiusDamageMultiPoint` 与 L737 `kMaxRadiusDamageDepth = 8` | **未钉**（`Entity.lua` 580 行差异，我们只有 post）→ 现在跑 345 衰减版。钉门已过：唯一调它的 `Mine.lua` 被 replace 顶掉，两仓 mod 正文 0 引用 |
| `GetUseMaxRange()`（PrototypeLab / Armory） | 345 带 `player` 形参、`isa("Exo")` 分派到 **2.4**；被 replace 的 344 正文恒返回 1.15 / 1.185 | **不依赖它**：新目标 `bishop/marine/exo/ExoObjectives_BuyDual.lua` 自带 `kTouchDistance = 2.4` / `kStandoffDistance = 3.2`，判距走钉版 `GetDistanceToTouch`。解钉 345 时也不用改代码（345 版是 `if player and player:isa("Exo")`，无参调用不踩 nil） |
| loose `TeamBrain` / `BotAim` 的命中率橡皮筋 | 345 有八个 `kRubberBand*` 常量 + `UpdateSkillTier` / `GetBotSkillTier`，我们的 loose 正文原本一个都没有 | **已补齐**：`TeamBrain` **L792-799** 八常量 + **L801-857** `UpdateSkillTier` + **L859-861** `GetBotSkillTier` + **L874-877** 10s 门（+83 行）；`BotAim` 侧 **L377-384** 出口叠 `kBotSkillTierFloor = 2`（`CNBalance/Balance.lua` **L346**，运行时读全局不做 chunk 捕获）→ 橡皮筋仍跑，但 tier 不再掉到 1 档。`GetBotSkillTier` 目前 0 读者（官版读者在未钉的 `MarineCommanderBrain_Data`）→ 补的是符号面 |

### C. 已排除的嫌疑（别重复查）

- loose bot 文件**没有**被钉版顶掉：344Reforge 的 **179** 个 replace 目标 ∩ 两仓 loose 覆盖 = 0。反向读法：那 21 个 loose 件
  **就是运行时正文**（无 FileHooks 参与）→ 改 `output\lua\bots\*` 直接改到活的那份；也正因如此**没有任何机制保证它们是 345 正文**。
- ns2.0 的 59 个 replace 目标与 344Reforge 的 replace 目标**交集为 0**。
- 344 与 345 的 TechData 里 `HeavyMachineGun` / `FlameThrower` / `GrenadeLauncher` 条目逐字段一致；
  三个 kTechId 与 `kMinimapBlipType.AdvancedArmory` 枚举在 344 里都在（`Globals.lua:212`）。
- **钉 344 不会让未钉文件调到缺失的引擎绑定**：把 344Reforge 用到的全部标识符去 345 的 `ns2\lua` + `core\lua`（14.65M 字符、260 个
  `function X.Y`）里找，39 个「345 未声明」里只有 `Client.GetRenderDeviceName` 在 344 声明集里 —— 而 345 自己的 `menu2\MenuData.lua:3200`
  同样在调，`x64\NS2.exe` 里有该字面量 5 次 → 是 C++ 注册绑定，正则把行首调用当声明的假阳性（`Server.SetStaticData` 同理）。
- **钉版没有引入 345 不存在的 locale 键**：344Reforge 请求 317 个键，enUS 缺 25 / zhCN 缺 28，**全部集中在 `menu2/MenuData.lua`**，
  且 345 原版照样请求（`in345 == inPinned`）→ vanilla 自己就在显示这些原始串。汉化 → P-17。
  `menu2/AdvancedMenuData.lua` 只用 4 个键，en/zh **零缺失**；新分类「通用」的 en/zh 在 Booting 侧补（§10）。
- **高级页分类顺序是确定的**：`CreateAdvancedOptionsMenu()` 用 `OrderedIterableDict` 预置分类顺序，`pairs()` 走 `__pairs`；
  条目顺序由 `kAdvancedOptionDisplayOrder` 定 → 完整清单与归属要点见 [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md)「Options 与高级页」§10。
- **345 雾正文没有悬空符号**（`GetEntitiesInSightRect` / `kMaxFogUpdateRadiusXZ` 是讹传，345 里出现次数全 0）：
  实际查询走 `GetEntitiesWithMixinForTeamWithinXZRange("LOS", …)`，344 有 7 处 → **雾可以直接移植**。
- **字符串表不在 `locale\`**：只有 `ns2\gamestrings\*.txt`。22 个高级页新键在 en/zh 两侧都存在且有文本。
- **`ns2\.hashes` 不能用来判 `ns2\lua` 有没有被篡改**：1271 条记录按内容算 MD5 后 match 0 / mismatch 1271 → 不是内容哈希语义。

### D. 已撤销的钉版（一）：`lua/ObstacleMixin.lua` —— 现跑官方 345 正文

**状态**：那条 `replace` 已删，钉版正文（158 行 / 4,423B / md5 `7987EB5F…`，与 344 语料逐字节等）发布库与 295 双侧已删；原钩位留反向说明注释（现文 **L285-291**，不计钩子数）。

**为什么不钉**：344 的 `_GetPathingInfo()` 把障碍写成 `origin + Vector(0,-100,0)` 且 **`local height = 1000.0`**（L118）→ 345 引擎整条拒收（`log.old.txt` 里 776 条 `Rejected obstacle with radius …, height 1000.000000`，横跨 17 种半径）⇒ 真实后果不是「形状不同」，而是**每条建筑障碍都被丢掉、bot 寻路面完全没有建筑阻挡**，与「钉 bot 层」的初衷相反。

**345 正文给的四件**（`ns2\lua\ObstacleMixin.lua` 6,385B / 204 行）：

| 面 | 344 | 345（现值） |
|---|---|---|
| 障碍高度 | 写死 `1000.0` | **L157-167** 走 L151 `GetObstacleSpan()`：`floorY = math.min(origin.y, Pathing.GetClosestPoint(origin).y)`，跨度 `floorY − 1.5 → origin.y + 2.5`（L147 / L148 两个常量） |
| 登记调用 | `Pathing.AddObstacle(pos, radius, height)` | **L102** `AddObstacleWithArea(pos, radius, height, area)`；有盒形实现时走 **L99** `AddBoxObstacleWithArea(center, halfExtents, yaw, area)` |
| area 标记 | 无 | **L71-82** `GetObstacleArea()`：己队打 `PolyArea_StructureTeam{1,2}`、幽灵态打 `PolyArea_BlueprintTeam{1,2}`、无队回 `0` —— 队伍障碍是**标记**不是切割，bot 仍能穿过被对面封死的建筑 |
| 换队重登记 | 无 | **L137-141** `OnTeamChange`（唯一派发点 `TeamMixin.lua:68` 带存在性守卫，该文件未钉） |

钉版 `344Reforge/bots/BotUtils.lua` **L374-376** 的能力门探测 `PolyArea_*`、**L415** 的 vent 判定、**L485** 的取点早就按这套 area 过滤 → 撤钉后 A10 那套管道 / 障碍面才拿到它假设的输入。

**四道门（实测）**：① **成员只增不减** —— 345 是 11 个 = 344 的 9 个 + `GetObstacleSpan` + `OnTeamChange`；② **调用方零改动** —— 其余调用方（`AlienStructureMoveMixin` / `GhostStructureMixin` / `RepositioningMixin` / `TeleportMixin`）都未钉，形参表两版一致；③ **引擎绑定齐全** —— `x64\NS2.exe` 里 `AddObstacleWithArea` 3 / `AddBoxObstacleWithArea` 3 / `PolyArea_*` 与 `PathInfo_AreaMask` 各 1；④ **mixin 契约门不可达** —— 两侧都无 `networkVars` 表，`core\lua\MixinUtility.lua` L107-108 那个硬 `error()` 进不去。另：`bishop\fixes\ObstacleMixin.lua` 是 post（只包 `AddToMesh`，对 `TunnelEntrance` / `InfantryPortal` 早退）→ 撤钉后照常叠在 345 正文上。

**唯一已知不完整**：盒形障碍只在 `if self.GetObstacleBox then`（L95-96）启用，全树**唯一**定义在 `CommAbilities\Alien\BoneWall.lua:138`，而 `BoneWall` 我们钉的是 344（`GetObstacleBox` 0 命中）→ 骨墙回落成圆形障碍（**仍有 area、仍是真高度**，不崩、不是回归），只拿不到长方体贴合。要补得动钉版正文（属 A 类加料）→ 待点选。

**live 未证** → §12.9 `obstacle-unpin-live`。

### E. replace 的「还原必要性」审计（结论面）

一次性审计，**只报不改**；判据三轴，处置已全部落成实际动作（E-2a → §4-F、E-2b → §4-G、E-4 → §3b）。**这 8 件不要再当候选**。

**判据三轴（脚本只读、可复跑）**：
1. **三方归一对齐**：钉版正文 ↔ `%TEMP%\cnb344\lua`（344 语料）↔ 345 `ns2\lua`（找不到回退 `core\lua`），trim 后行集合求双向差 + 数值行独有数 → 179 条 replace **全部在 345 找得到对照**。
2. **层叠面**：两仓 **11** 个 `FileHooks.lua` + bishop 声明式 **37** 条 + loose 覆盖 **21** → 被钉目标上另有钩子的 **104** 件（以 post 为主）。
3. **符号门（决定性）**：候选件的 345-only 符号在**运行世界**由谁定义 —— 定义方若也被钉成 344，撤钉就取到 nil。逐符号扫 345 `ns2\lua` + `core\lua`、两仓 `output\lua`、以及 `x64\` 与根目录 **47** 个 exe/dll 的字面量。

**结论**：`344==345` 的钉只有 **3** 件（A5 / A7 / A12），全是往同一正文上加料 → **不存在「基线本来没差却钉着」的纯冗余钉**。
> ⚠ **行数会骗人**：`L≤7` 那 12 件每件都扛着真实数值或枚举耦合；只看行数筛撤钉会一次撤掉 6 个 nil 崩溃点和 4 处玩法数值。

#### E-1 建议撤、仍维持钉着（P-25 未勾）

| 件 | L/N | 345 多出来的是什么 | 符号门 |
|---|---|---|---|
| `lua/bots/BotDebuggingManager.lua` | 2/2 | 把 `table.insert(clientId)` 修成 `table.insert(succeededClientIds, clientId)` + 补 `specPlayer:isa("Spectator")` 守卫 | `GetBotDebuggingAllowed` 在未钉的 `bots/BotDebuggingNetworkMessages.lua:11` → **钉版是在恢复一个 bug** |
| `lua/bots/BotDebug.lua` | 4/1 | 给 `GetTeamBrain(teamNum):DebugDump()` 补 `if teamBrain then` + 一条 Print | 无新符号 → 钉版在 team brain 缺席时报错 |
| `lua/bots/BotDebuggingNetworkMessages_Server.lua` | 3/2 | `SetClientFollowing` 前加**两道**授权门 | 两者都取得到 → **钉版把第二道授权校验关掉了** |
| `lua/bots/LocationContention.lua` | 1/0 | 只多一行 `PROFILE("LocationContention:ResetAllGroups")` | 纯空转钉 |
| `lua/MinimapMappableMixin.lua` | 6/0 | 新增 `OnInitialized`：清 `currentFogBlipColor` / `currentMapBlipColor` + 调 `minimap:UpdateBlipActivityForEntity(self)` | 读者在未钉的 `GUIMinimap.lua:818` → 本层已是「新 `MapBlip`（§3b）+ 旧缓存失效」的**半套**，改雾不透明度 / 灰度后实体侧颜色缓存不失效 |

#### E-2 两组 8 件：全部已撤

- **(a) `GetCanSkipPhysics` 家族 4 件** → 已撤，全账 §4-F。
- **(b) StatsUI 遥测 4 件** → 已撤，全账 §4-G。前置是 `ServerStats.lua` 换 345 基线，让两个 `StatsUI_Register*` 真正存在（自研版里 0 命中、四个调用点无守卫 → 直接撤就是 nil 崩溃）。

#### E-3 不可撤的 12 件（每件都扛着真实数值或符号耦合）

| 件 | 撤钉的后果 |
|---|---|
| `lua/Weapons/Alien/HydraAbility.lua` | 344 `return 40` vs 345 `kDropHydraEnergyCost` = 30，该常量两仓 `output\lua` **0 处** → 撤 = **nil 能量价** |
| `lua/Weapons/Alien/BabblerEggAbility.lua` | 344 `kDropStructureEnergyCost`(15) vs 345 `kDropBabblerEggEnergyCost` = 10，常量两仓 0 处 → 撤 = nil |
| `lua/CommAbilities/Alien/EnzymeCloud.lua` | 344 `kRadius = 6.5` vs 345 `kEnzymeCloudAbilityRadius` = 7.5，常量两仓 0 处 → 撤 = 半径 nil |
| `lua/CommAbilities/Alien/MucousMembrane.lua` | 344 `kLifeSpan = 2.5` vs 345 `kMucousShieldCooldown − 0.1` = 4.9（常量在钉版 `Balance.lua:751` = 5，不崩）→ 撤 = 黏液盾时长近乎翻倍，**玩法数值** |
| `lua/DisorientableMixin.lua` | `kDisorientIntensity` 4 vs 1.2、`kUpdateInterval` 0.5 vs 0.25 |
| `lua/DigestMixin.lua` | A7 加料：`kDefaultDigestDuration` 0.35 vs 基线 2 → 撤 = 删掉我们自己的功能 |
| `lua/AmmoPack.lua` | 344 发 `AmmoPack.kNumClips` 夹 vs 345 `math.max(kNumClips, child:GetMaxClips())` → 发放量差 |
| `lua/Weapons/Alien/SpikesMixin.lua` | 345 多传 `doBoxTrace = true` → 命中体积从点变盒 |
| `lua/Weapons/Alien/StabBlink.lua` | 344 有 `GetIsAffectedByFocus` / `GetMaxFocusBonusDamage`，345 删了 → 撤 = 聚焦加成消失 |
| `lua/MarineActionFinderMixin.lua` | 345 给 Exo 看军械库补 `EXO_REFIT` 提示（回归补齐批有意为之） |
| `lua/CombatMixin.lua` | 345 把 `GetTeamNumber()` 收成 team1/2 限定；钉版保 344 的受击指示器喂数写法（§4-B） |
| `lua/bots/MinigunBrain.lua` + `lua/bots/RailgunBrain.lua` | 345 正文调 `InterruptGoalOnNewOrder`（只定义在 345 `bots/CommonActions.lua:657`），而该件我们钉 344、两仓 0 处 → **单撤 = 每帧 call nil**；要撤得与 `CommonActions` + `MarineBrain` / `PlayerBrain` 同进同退 |
| `lua/AlienTechMap.lua` | 345 引用 `kTechId.NutrientMist` / `BabblerBombAbility`，后一个名两仓 0 命中 → 撤 = nil techId 进科技树（§12.8） |
| `lua/Commander_Buttons.lua` | 345 引入第 **5** 个 `buttonStatus` 值 + `techNode:GetAvailable()`，渲染方 `GUICommanderButtons.lua` 钉 344 |
| `lua/bots/ManyToOne.lua` | 345 收成共享 `kNoItems` 常量表（注释警告调用方不得改）→ 撤前要先证明无人改返回值 |
| `lua/Weapons/Alien/Ability.lua` | 345 加 `GetHasPendingWeaponSwitch`，提供方 `WeaponOwnerMixin.lua` 钉 344 且无该方法 → **守卫恒假，单撤白撤** → P-29 |
| `lua/ResearchMixin.lua` | 345 对 W1/W2/W3/A1/A2/A3 提前 `return` → 行为差，不是零收益 |

另 `TechTree`(9/0)、`Location`(7/1)、`Tunnel`(7/3)、`ResourceTower_Server`(7/4)、`Spores`(2/3)、`SpitSpray`(2/0)、`GUIFirstPersonSpectate`(8/0)、`PropDynamic`(11/0)、`Hive_Client`(11/0)、`VoiceOver`(8/1)：各自另有 §4 / §12.8 / 345 独占理由，不动。

#### E-4 逐字节空转的那一条（已撤 → §3b）

`lua/Commander_GhostStructure.lua` 的原钉版正文与官方 345 **逐字节等** → 该 `replace` 对内容零影响，唯一作用是**挡第三方对同目标的 loose 覆盖**。`isp_*` 功能现由官方 345 正文本身提供 → 撤钩删件后功能零变化，代价只是不再占槽挡覆盖。`344Reforge\` 里的 345 正文现只剩 `MapBlip.lua` + `MapBlipMixin.lua` 两件。

#### E-5 加料面已排除

审计候选 **49** 件逐个比「钉版 vs 344 语料」行集合差：除 `DigestMixin`（A7）与那份 345 正文外全部 **0/0** → 按这几档撤钉不会误删我们的加料。真差异件就是 §4-A 那 10 件（+ A12 同族的 `PlayerHallucinationMixin`）。

#### E-6 现有取证环境的限制

能拿到的 `log.txt` **不加载本层**（局内只挂 `NSL Badges` / `UWE Hotfix 345` / `[CN] Community Booting` / `[CN] Natural Selection 2.0`，连公网服；落盘库 `3673681380` 里 `CNBalance.entry` 是 `Priority=1` 且**无 `CNBalanceReforge.entry`、无 `344Reforge\`**）→ CNBalance / 344Reforge / `vent pathing` / `Bishop:` / `Pack:` / `Weapons:` / `Goal:` / `Vents:` 八个标记命中全 0。它既验不了 §4-D 撤钉（那 1508 条 `Rejected obstacle …` 与钉版无关），也验不了 §4-F（skip-physics 无日志签名）→ §12.9 `live-log-env`。

### F. 已撤销的钉版（二）：`GetCanSkipPhysics` 家族四件（P-26 已执行）

**撤了什么**：四条 `replace` 声明 + 四份 344 正文（发布库与 295 双侧删除；落盘库本来就没有 `344Reforge\` 层）。被删正文指纹：

| 件 | 被删正文 | 字节 | 行数 | md5 |
|---|---|---|---|---|
| `lua/Door.lua` | `344Reforge\Door.lua` | 7,177 | 257 | `CDBE604A17D0BE6BABB1DFC15276D4FC` |
| `lua/CommandStructure.lua` | `344Reforge\CommandStructure.lua` | 6,687 | 206 | `3785B4170FD96E8D957ED0C8F71EA1DA` |
| `lua/ResourcePoint.lua` | `344Reforge\ResourcePoint.lua` | 4,404 | 149 | `34037FA3C9690F623AE31E0EAEE03BBE` |
| `lua/ResourceTower.lua` | `344Reforge\ResourceTower.lua` | 3,577 | 121 | `950742D2DC9B325A8DE813EC057F0A7E` |

四份都是「**内容与 344 逐行等、只有换行 + 结尾换行不同**」件：验算 **`工作区字节 = git 索引 blob 字节 + blob 的 LF 数`** 四件全等 → 钉版就是索引内容的 CRLF 版，**零自有内容**，删掉不丢加料。

**为什么撤（决定性理由）**：345 给这 4 类结构加了空闲物理跳过（Door 走 `self:GetAnimationSettled()`，其余走 `GetCanSkipIdlePhysics`），钉着等于**由我们把官方改进关掉**；而 344↔345 的差是**纯增方法**（344 侧被删 0 行，`networkVars` 4/4、14/14、5/5、14/14 逐条对齐）→ 钉着换不到任何 344 语义。

**五道门（逐件实测）**：
1. **调用方有存在性守卫** —— 唯一调用点 `core\lua\Mixins\BaseModelMixin.lua:1348` 写的是 `if self.GetCanSkipPhysics and self:GetCanSkipPhysics() then`。
2. **依赖符号在未钉文件** —— `GetCanSkipIdlePhysics` 在 `ScriptActor_Server.lua:201`。
3. **引擎侧无字面量** —— `x64\` 与根目录 47 个 exe/dll 扫 `GetCanSkipPhysics` / `GetAnimationSettled` / `GetCanSleep` / `SkipPhysics` 全 0。
4. **零加料** —— 上面字节验算成立，且不在 §4-A 真差异名单。
5. **`ResourceTower` 的休眠模型单判**（四件里唯一非纯增方法：344 多 `Script.Load("lua/SleeperMixin.lua")` + `GetCanSleep → false`）→ 放行：全 345 树里睡眠 API 只被各类 `GetCanSleep` 定义、仍钉着的 `344Reforge/SleeperMixin.lua` 与带守卫的 `TeleportMixin.lua:86` 调用；两侧 `ResourceTower_Server` 正文零 Sleep 命中；344 里塔本来就永不睡。**已知残余**：塔自己的 `GetCanSleep` 定义随之消失，将来若新增读者需显式补。

**唯一已知不完整**：家族 12 件只撤 4 件 → **不对称**。仍钉 344 的 8 件（`InfantryPortal` / `Observatory` / `PhaseGate` / `PropDynamic` / `PrototypeLab` / `RoboticsFactory` / `Tunnel` / `Weapons/ViewModel`）拿不到 skip-physics：它们行差 11-58、混着真实 344 玩法差，不该只为这一条撤。收敛只有两条路 —— 往钉版正文里补 `GetCanSkipPhysics`（要单独点选），或逐件重跑三轴审计。
注意区分：`lua/ResourceTower_Server.lua`（G1 批，`FileHooks.lua:343`）**仍钉**，是另一回事（89→91 行、无睡眠依赖、我们的 `Structures/ResourceTower_Server.lua` post 仍压在它上）。

**live 未证** → §12.9 `skip-physics-unpin-live`（四件都是 `AD` 态，commit 由用户做）。

### G. 已撤销的钉版（三）：StatsUI 遥测四件（P-27 已执行，前置 = `ServerStats.lua` 换 345 基线）

**一句话**：四件遥测钉版已撤、零玩法差 —— 前提是 `CNBalance/ServerStats.lua` 已由自研版换成 **345 官方基线**（相对 344 增量很小），让 `StatsUI_RegisterLost` / `StatsUI_RegisterTSS` 真正存在；前提不换，撤钉就是 nil 崩溃。

#### G-1 撤了什么

四条 `replace` 声明 + 四份正文（发布库与 295 各删一次，删后 `344Reforge\` 全树逐文件 MD5 对账 `differ=0`；落盘库本来就没有该层）。被删正文指纹（均 CRLF、无 BOM）：

| 件 | 被删正文 | 字节 | 行数 | md5 |
|---|---|---|---|---|
| `lua/JetpackOnBack.lua` | `344Reforge\JetpackOnBack.lua` | 10,415 | 330 | `31BD4D7D…` |
| `lua/MedPack.lua` | `344Reforge\MedPack.lua` | 2,743 | 84 | `CEEA1643…` |
| `lua/ParasiteMixin.lua` | `344Reforge\ParasiteMixin.lua` | 9,174 | 319 | `3F7BEEA8…` |
| `lua/Weapons/Marine/GasGrenade.lua` | `344Reforge\Weapons\Marine\GasGrenade.lua` | 7,256 | 263 | `5CE9AEB5…` |

桶位：`GasGrenade` 与 `ParasiteMixin` **逐字节等** → 第一桶；`JetpackOnBack`（344 源 10,413B，末行无换行）与 `MedPack`（2,741B）属第三桶（换行 + 结尾换行不同）。

#### G-2 前置：`CNBalance/ServerStats.lua` 换 345 基线

345 官方正文 54,614B / 1702 行（纯 LF）+ ns2.0 自己的 **6 处**增量 → 终态 **58,073B / 1731 行 / md5 `7D9D790B…`**。

**为什么撤**：345 在这四件新增的行**全是** `StatsUI_RegisterLost` / `StatsUI_RegisterTSS` 上报；原先撤不得，是因为 `lua/ServerStats.lua` 被我们 replace 顶成自研版（1155 行 / 34 个 `StatsUI_*`，而那两个全局 0 命中），四个调用点又都无存在性守卫（`JetpackOnBack:OnDestroy` / `ParasiteMixin` 两处裸调 / `GasGrenade` 的 `if Server` 块）→ 直接撤 = `attempt to call global 'StatsUI_RegisterLost' (a nil value)`。前提换掉后四件才成为「纯增量」。

**守住的面**：① 两个全局在 345 正文各有 1 处定义；② 四个调用点全在 `if Server` 块或服务端回调内；③ 四件 345 正文过 CBM 六模式双扫 0/0；④ `MedPack` 的 post 只重定义 `OnTouch`，与遥测行无交集；⑤ 295 全树对账 `differ=0`。

**「半套遥测」口径仍在（不静默）**：同族另有 6 件钉版也压着遥测（`Exo` / `LiveMixin` / `ClipWeapon` / `Welder` / `LayMines` / `PulseGrenade`），但行差大、不在撤钉面；社区记分板是否吃这条通道**未证** → §12.9 `statsui-telemetry-suppressed`。

**live 未证** → §12.9 `statsui-telemetry-unpin-live`。现值统一看 §3 抬头与 §12.3。

---

## 5. 验收方法（每条都可复跑）

**整节在 [`acceptance-and-process.md`](acceptance-and-process.md) §5**：正文、判据与每轮证据块（字节 / 行数 / md5 / 295 对账）都在那份文件里。本底账与同目录两份分面里所有「§5 第 N 项」照旧解析得动，编号没重编。

1 内容等价（CRLF 归一后比 `bodies=178`）· 2 编码与 CRLF 指纹 · 3 钩子完整性（180 = 179 replace + 1 post）· 4 孤儿检查 · 5 CBM 六模式残留 · 6 引用完整性 · 7 git 陷阱 · 8 测试库 295 全树对账

---

## 6. 待勾选提案（**勾了才动**）

> 在 `[ ]` 里打 `x`，或直接说「P-1、P-19 做」。**发布相关的勾选不在本节；已定档的条目保留编号、只写结论。**
> §4-E「还原必要性」审计落成 **P-25 … P-29** 五条撤钉提案：**未勾一律维持钉着**。

| 编号 | 事项 | 状态 |
|---|---|---|
| P-1 | 小地图高级军械库分型（post 返回 `kMinimapBlipType.AdvancedArmory`；附带异形 bot 7 处 urgency 表补键） | 未做。风险低：枚举与图集行都在 344 |
| P-2 | A1-A3 的补法换成独立 post 层（让钉版回到「344Reforge = 纯 344」） | 未做。移出后仍是 **167 逐行等**（A12 与 A7 同族属摘不掉的 graft） |
| P-3 | 资源层 344/345 漂移面（dds / shader 是否也回退 344） | **已定档：资产层不再动**（`prototypelab_background.dds` 已还原 344，`armory_bigicons.dds` 保留 345，其余不动 → §12.7） |
| P-4 | —（已落地） | ✅ 已落地 |
| P-5 | 仍跑 345 正文的文件 | **已并入 §12.2**（不再是提案） |
| P-6 | 跨仓 replace 冲突（`PlayerInfoEntity` / `Spectator` 增量迁到 344 骨架） | 未做 |
| P-7 | `CommonMarineActions` 相位门可达性 | ✅ **已执行 12-12**：**整份正文换成 345**（新增 `GetWalkTargetLocationHint` / `GetPhaseDistanceWithNearestGate` / `GetPhaseGateLinkedLocations`，`FilterNearbyMarineEntity` 加 `gateRooms` 并把 `if not nearby` 收紧成 `#nearby == 0`）。改动全在文件级 local，post 够不到；三个依赖符号在钉版运行时都在（`GetBotWalkDistance` 四参 `344Reforge/bots/BotUtils.lua:109`、`ientitylist` in `Entity.lua:126`、`GetLocationForPoint` `344Reforge/NS2Utility.lua:1456`），且 runtime `bots/MarineBrain_Data.lua` 仍是 344 正文、不依赖 345-only 符号 |
| P-8 | ns2.0 replace 文件里多余的 345 正文副本收敛 + 同步钩子路径 | 未做 |
| P-9 | 6 个 loose bot 覆盖文件的增量迁成 post（或确认无需动） | 未做 |
| P-10 | 清钉版的尾换行，做到全部逐字节等于 zip | 未做。现值：**20 仅 CRLF/LF + 44 还差结尾换行** |
| P-11 | `%TEMP%` 历史临时脚本的清理许可 | ✅ 已执行（保留 `cnb344\` / `cnb344_check\` / `ns2_344\` 三个目录） |
| P-12 | 底账不随包上传 | ✅ 已执行（包内两仓 `output\` 实测 md=0 / ps1=0） |
| P-13 | 摘 GAME 页余下 5 条死开关 | ✖ 作废：`wd_*` 与 `isp_*` 已全部生效（§8.3） |
| P-14 | — | ✖ 作废 |
| P-15 | 摘 Controls 页 `isp_shift_enabled` 行 | ✖ 作废：读者是官方 345 `Commander_GhostStructure.lua` L522，行与选项都有用 |
| P-16 | 隐藏 345 自带、怎么解钉也活不了的死键 | ✅ **已执行 12-12**：`344Reforge\AdvancedOptions.lua` post 里 `nil` 掉两键 + 从 `kAdvancedOptionDisplayOrder` 删两行 |
| P-17 | 补 mod 汉化（语言名 / `TAA` / `FXAA` / `SERVERBROWSER_CREATE_BOT_DIFFICULTY*`） | ✅ **已执行 12-12**：`CNBooting\Locale.lua` 中/英两区各补 21 个语言名 + `TAA` / `FXAA` + `SERVERBROWSER_CREATE_BOT_DIFFICULTY` / `_AUTO` / `_RUTHLESS`（这批官方 gamestrings 本来就全缺 → 控件显示原始键名） |
| P-18 | 回补 344 独有的 `graphics/textureManagement` 行 | **建议不做**：345 引擎（exe 0）与 345 lua（命中 0）都不读它 |
| P-19 | 补 `sv_fog` 服务端命令 | ✅ **已执行 12-12**：`ToggleFogOfWar` + `Console_sv_fog` 追加在 `344Reforge\ServerAdminCommands.lua` 文件尾（该路径被 replace 独占，post 叠不上）；读者 `kFogOfWarEnabled` 与 `MapBlipMixin.SetFogOfWar` 都在该 mod 的 `MapBlipMixin.lua` 的 `if Server` 块内 |
| P-20 | 补 `RoboticsFactory` 的雾幽灵豁免 | ✅ **已执行 12-12**：改的是 ns2.0 的 post `CNBalance\Structures\Marine\RoboticsFactory.lua` L56（该 post 在 replace 之后执行、自己重定义同名全局 → 只改钉版正文会被它覆盖），换成 345 语义「范围内任一实体不是 `FogOfWarEntity` 就 `return false`」，半径 **2** 为定档值（12-12 用户定：不改 344 / 345 正文的 3）；钉版正文保持逐字 344（解钉时跑官方 345 正文自带豁免）。全账 §4-A A14 |
| P-21 | 7 个自研替换体的 CBM 血统审 | **已降级**：文本实测已证伪原文拷贝（§9.3），余下无法用文本裁决 → 默认不动 |
| P-22 | `Team.lua` 是否连带钉 344 | 未做。低收益：命中的只是一行注释（§9.2 C 组） |
| P-23 | 与 Bishop 的钩子组合（要不要允许 13 个 Bishop post 叠在我们的钉版正文上） | 未做。现值：Bishop **37 条目 = 50 次 = 49 post + 1 replace**（§9.4） |
| P-24 | 汉化 §8.2 里活下来的那 1 项（`ADVANCED_OPTION_WEAPON_BLIPS*` 的 label + tooltip + 3 个下拉项） | ✅ **已执行 12-12**：写进 `CNBooting\Locale.lua` 两区；tooltip 去掉了已被摘除的「自定义武器颜色」那一句 |
| P-25 | 撤 E-1 那 5 件（钉版严格劣于 345、零玩法收益） | **保留（用户 12-12：「后续还要用」）**，五件继续钉着（逐件理由见 §4-E E-1） |
| P-26 | 撤 `GetCanSkipPhysics` 家族 4 件 | ✅ 已执行 → §4-F |
| P-27 | 撤 StatsUI 遥测 4 件（前置 `ServerStats.lua` 换 345 基线） | ✅ 已执行 → §4-G |
| P-28 | 撤那条逐字节空转的 `Commander_GhostStructure` replace | ✅ 已执行 → §3b / §4-E E-4 |
| P-29 | `Ability.lua` 与 `WeaponOwnerMixin.lua` 成对评估 | 未做。单撤 `Ability.lua` 等于白撤（守卫恒假）→ §4-E E-3 |

---

## 7. 变更规程

**整节在同目录那份流程文档 §7**（[`acceptance-and-process.md`](acceptance-and-process.md)）：新增钉版四步 / 该钉还是该 post 的判据 / 禁止清单（含 SearchReplace 与 PowerShell 的已知缺陷）/ 发布前对账四步。
改任何钉版前先读那份文件；本条只留指针。

---

## 8. 选项生效性总表（整节已移入 QoL 栏，编号不重编）

> 常用页与高级页全部开关的**读者、生效性、实测依据**已搬到 [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md)
> 「Options 与高级页」：§8 判据三步 / §8.1 常用页 345 独有 7 条 / §8.2 高级页 345 自带键 / §8.3 我们 post 的 9 条 /
> §8.4 三个易误判 / §8.5 汇总。本节只留结论与仍然挂着的手续。

- **结论**：常用页被引用的 **132** 个路径全部生效；高级页除 `hiveresearchdisplay` / `teamcooldowns` 外全部生效。
- **两条死壳的死因单一**：345 独有的 HUD widget 从未被创建 → **解钉也不会活** → P-16。
- **三个集合不可加减**：`132`（常用页被引用路径并集）/ `119`（钉版 distinct `optionPath`）/ `78`（钉版高级页键）。
- 处置状态：P-16 / P-19 / P-20 已执行（12-12）、P-18 建议不做；本节不再挂待办 → §6。

---

## 9. 社区内容（CBM）暴露面

> 硬约束：不允许任何未经允许的 CBM 内容进 344Rebase 或 ns2.0。六个区分大小写的模式见 §5 第 5 项。

### 9.1 钉层自身：零携带

| 语料 | 六模式 |
|---|---|
| `build_344.zip` 的 1310 个 lua | **0 / 0 / 0 / 0 / 0 / 0** |
| `344Reforge\` **181** 个 lua（**180** 正文 + `FileHooks.lua`） | **0** |
| `344Reforge\` 里的 **2** 份 345 雾正文（`MapBlip` + `MapBlipMixin`；第三份已撤钩删件） | **0**（删的行逐行在 §3b） |

⇒ 344 源本身不含 CBM，「钉进 344Reforge」在定义上不可能引入社区内容。

### 9.2 带标记的是官方 345 树（`ns2\lua`，1271 个 lua）

总量 **CBM 49 / `%%% ` 27 / Balance Mod 8 / fork-only 1**（NS2.0 两侧 0），分布在 **36 个文件**。按「345 正文还跑不跑」分三组：

- **A 组（33 个）有 replace 钩子 → 345 正文不加载**：**25** 个钉 344Reforge（`AlienCommander` / `Armory` / `Balance` / `BalanceHealth` / `bots/BotUtils` / `Clog` / `Crag` / `Exo` / `Hydra` / `Marine` / `NetworkMessages` / `NS2Utility` / `Player_Client` / `PrototypeLab` / `Shade` / `Shared` / `Shell` / `Shift` / `Spur` / `TechTreeButtons` / `TechTreeConstants` / `Veil` / `Weapons/Weapon_Server` / `Whip` / `Whip_Server`）；**1** 个改跑 345 正文（`MapBlipMixin`，§3b）；**7** 个被 ns2.0 自研替换体顶掉（`AlienTeam`(14) / `CloakableMixin`(2) / `FireMixin`(1) / `GUIMarineBuyMenu`(3) / `GUIMinimap`(2) / `GUITechMap`(6) / `MAC`(3)）→ 后 7 个属玩法层 → **P-21**。
- **B 组（2 个）无 FileHook 但有 loose 覆盖 → 345 正文也不跑**：`bots/MarineCommanderBrain_Senses.lua`（L291 `-- %%% CBM Building %%% --`）与 `bots/MarineCommanerBrain_TechPath.lua`（L27 `[kTechId.ExoPrototypeLab] = …--Balance Mod`），覆盖体六模式 + 那行新增 techId **0 命中**。若不确认这两处是 loose 件接管，345 那行 `[kTechId.ExoPrototypeLab]` 在钉 344 的 `TreeConstants` 下就是 `table index is nil` 开局崩。
- **C 组（1 个）仍跑 345 CBM 正文：`Team.lua`（只有 post）** → 唯一命中是 L519 一行注释，无行为影响 → **P-22**。
注：`DigestMixin.lua` 两侧都 0 标记，A7 不在这 36 个里。

### 9.3 替换体的「345-only CBM 窗口」逐行复制检测

做法：在每个标记行取 345 下方 34 行窗口，丢弃注释与短行，**再用 344 同路径文件过滤掉两侧都有的行**，再看这些 345 特有行是否原文出现在替换体里（trim 后精确匹配）：

| 替换体 | 345-only 行数 | 被抄进替换体 |
|---|---|---|
| `AlienTeam` / `CloakableMixin` / `FireMixin` / `GUIMarineBuyMenu` / `GUIMinimap` / `GUITechMap` / `MAC` | 30 / 9 / 3 / 41 / 22 / 9 / 16 = **130** | **0** |

过滤有效性的反例：345 `AlienTeam.lua` L871 是 `self.techTree:AddMenu(kTechId.ShiftEcho, kTechId.None) -- CBM: hive requirement removed`，而 344 与 `CNBalance/AlienTeam.lua` 都是 `AddMenu(kTechId.ShiftEcho, kTechId.ShiftHive)` → 替换体用的是 **344 的 hive 前提形式**。
两个局限：① 只能证「不是原文拷贝」，改写过的同功能代码抓不到；② 窗口只盖住带注释标记的位置。

### 9.4 反向暴露面：与 Bishop（打包在同一个 `output\lua` 里，152 个 lua）

> 本节只谈「谁在跑谁的正文」；`lua\bots\` 每个文件的覆盖档与改 bot 的落点判据 → [`bot.md`](bot.md)。

- **replace 已无竞争**：Bishop 唯一的 replace 目标 `lua/bots/BrainSenses.lua` **我们没钩** → Bishop 正文照常生效。原先撞槽的 `lua/bots/BotMotion.lua` replace 已删、816 行副本一并删除，增量并入 A8（重 diff 提醒在 `bishop\FileHooks.lua` L88-94）。
- **post 不是被压掉，而是照跑**：**13 个 post 目标正好是我们 replace 的文件**（11 个既有 replace + G1 补钉的 `ScoringMixin` + `bots/PlayerBrain.lua`）→ 加载顺序是 replace 之后跑 post，所以这些补丁叠在 344 正文上仍然执行。逐个扫 28 个已知 345-only / 非 344 符号（16 个 `kMinimapBlipType` 枚举、`GetIsAdvanced`、`GetBotMapBlipType`、`BotPathing_`、`FogOfWarEntity`、`GetDigestDuration`、`batteryBound`、`GetObstacleSpan` / `AddObstacleWithArea` / `PolyArea_*` 等）→ **全部 0 命中**。
- **无基线冲突**：`344Reforge` ↔ `CNBalance` 两侧 0 个重叠目标。
- 要不要继续允许 Bishop 的 post 叠在 344 正文上 → **P-23**。

### 9.5 结论

- **344Reforge 层：零 CBM 携带**（344 源本身干净；§3b 两份雾正文已逐行剃并在 §3b 留档）。
- CBM 进 ns2.0 剩下的唯一真实通道是「自研文件血统」那 7 个 → 文本已证伪原文拷贝，余下交给 **P-21**。
- 仍跑 345 CBM 正文的文件全安装只剩 **1 个（`Team.lua`）**，命中的是注释 → **P-22**。
- 反向面：BotMotion 的 replace 冲突已消除（增量入 A8），其余 Bishop 补丁照跑 → **P-23**。

---

## 10. 高级页分类布局（整节已移入 QoL 栏，编号不重编）

> 三处同步落点、`kAdvancedOptionDisplayOrder`（83 键）、分类顺序与归属要点、已摘除入口、「通用」新分类的跨仓依赖、
> 295 的 9 个裸路径死件、两条缺译键 → 全部见 [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md)「Options 与高级页」。
> 本节只留两条硬结论：**改分类必须三处同步**（post 的 `category` / `AdvancedMenuData` 的映射与顺序 / Booting 的 locale 键），
> 漏一处就会出现「条目落进未登记分类」或英文客户端显示裸键；**`MISC` 无条目而整栏不出现**，空分类只打 Warning 不崩。

---

## 11. 发布前检查表

> 发布 / commit / 上传由**用户**在 Rider 手工做，本底账不代执行；发布面不再留时点快照（见 §11-D）。§11 的小节按 A–D 编号，跨文档一律写作 `§11-A` … `§11-D`，下文 `### A.` … `### D.` 即对应小节。
> `pin-exec` 逐项勾选表已搬到 [`345-balance-keys-reference.md`](345-balance-keys-reference.md) §7.2（46 条，勾了才动）。

### A. 硬阻塞：游戏内实测（Q-1；其余待实测项见 §12.9）

起一局重点看这些面（静态面已全闭合，缺的只是运行证据）：

- **雾 4 条**（§3b）、**`weaponblips`**（§8.2）、**`isp_*` 结构放置**（换正文）、**`wd_*` 弹夹条**（graft）、**失焦后环境音恢复**（A1 补的 `ResumeIfStopped`，崩溃点是未钉的 `ns2\lua\Client.lua:798-837`）。
- **G1 六件的新盯点**（§12.6）：结算面板与指挥官时长（`ScoringMixin` 退回按上下椅分段跟踪 —— 六件里唯一真实行为变化）、能量塔采集、地虫隧道腐蚀判定、背包落地与拾取、孢子、霰弹散布。
- **管道面**（§4-A10）：先在日志里找 `CNBalance: bot vent pathing available on this engine`（门为真才谈得上管道），再看异形 bot 会不会钻管 / 上爬梯、pack leader 是否前压（`leads a pack of N toward`）、小跟班是否还在家低头转圈。
- **exo 买双臂**（bishop `ExoObjectives_BuyDual.lua`）：日志先要有一句 `Weapons: Debug enabled.`，再看 `moving to buy DualMinigunExosuit` / `reached the lab to buy …` / `gave up on buying …`；八道拒绝各有 `<名字> skipped dual buy: <reason><detail>`（同一 reason 只打一次、换原因或放行时复位）。`BuyExoLayoutUpgrade` 恒 `return false` → **`replaced=true` 才是买成的唯一硬依据**。链已取证是通的（§12.9 `exo-dual-buy-live`），卡的是研发时机（`DualWeaponTech` 在 bot 指挥科技路径最后一组）与人数。
- **bot 枪法**：`bot_debugselected` 的 BotAim 段里 `Skill Tier` 应只在 **2..7** 动（下限 `kBotSkillTierFloor` 详 §4-B）、`Accuracy Goal` 跟着变、低档时 `Missing` 更常为真；控制台 `botskilltier <1-8>` 可强制覆盖（走 `gSkillTierOverride` 短路，不经过橡皮筋）。**生效前提同其它 lua：重启服务器或换图。**
- **前提**：只能挂 `2950556522` 起局（§12.9 `live-log-env`），或把 295 的挂载顺序调到 367 之后 —— 落盘库仍是不含本层内容的已发布版。

### B. 跨仓联动与已结案命题（索引，编号不重编）

| 编号 | 结论现状 | 详账 |
|---|---|---|
| Q-2 | `CNCommunityRank/GUIScoreboard.lua:807` 的 nil 索引已在发布库与 295 修好（两道守卫）；报错只来自落盘库的陈旧副本 → 发布即修 | — |
| Q-7 | Booting `CNLocalize/GUIUnitStatus.lua` **保留**：优先级 0 < 49 使它成死代码，但「只装 Booting 不装 Balance」的服务器上它是唯一正文，删不得；`344Reforge\` 侧无需补钩 | [`booting.md`](booting.md) §4.1 |
| Q-8 | `CNStringsMenu.lua` 的耦合是**单向**的 —— Booting 可单发，Balance 单发不行（会露键名） | [`booting.md`](booting.md) §4.2 |
| Q-9 | 底账不随包（= P-12） | §6 |
| Q-10 | 「仍跑 345 正文」的计数口径已统一 → 回归债 = 44 + 145 = **189** | §12.2 |
| Q-11 | `core\lua` 与 `ns2\lua` 分开重算（目录迁移会造出「无 345 件」的假象） | §12.4 |
| Q-12 | 295 侧死件已删；lua 侧残留 **0**，其余 ~90 件是资源、按「不关心、每轮清」口径不入库 | — |
| Q-13 | 两仓同名 `lua\entry\CNSpectator.entry` 冲突已删件结案 | [`booting.md`](booting.md) §4.3 |
| Q-15 | `CNHumanTweaks` 整层退役（两条 post 都与已有正文重复 → 零行为差） | [`booting.md`](booting.md) §4.4 |
| Q-16 | 字体回退层 80 件资产不入库、已删；4 份孤儿 lua 同批删除 | [`booting.md`](booting.md) §4.5 |
| Q-17 | bot 枪法三份 `BotAim` 收成一份：**唯一权威 = `bots/BotAim.lua`**（9 键 × 8 宽，505 行 / 18,650B / `6D2345A4…`）；机甲两键定稿 `ExoMinigun {22,25,28,31,34,37,39,40}` / `ExoRailgun {24,27,30,33,35,37,39,40}`（**最高档封顶 40**）；第 8 档只作 `botskilltier 8` override（三条自动路径全 clamp 7，`math.min` 兜底防 nil）；`bishop\global\BotAim.lua` 收成 11 行只留加载链 | §4-B / §12.9 `bot-aim-rubberband-live` / `bot-aim-exo-accuracy-live` |
| Q-18 | bot 层个案留档属技能范畴（只写原则与判据），本底账不再重复个案数字 | `ns2-bot-layer` 技能 `KNOWN-ISSUES.md` |
| Q-19 | **minigun 单持 12 / 双持 10**（差 2 点），靠原版自带条件倍率实现：`CNBalance\Balance.lua` L259-261 `kMinigunDamage = 12` + `kExoDualMinigunModifier = (kMinigunDamage − 2)/kMinigunDamage`；倍率只在 `344Reforge\Exo.lua:373-387` 的 `if self.hasDualGuns` 分支生效 → Claw 单持天然不过倍率。件 829 行 / 24,701B / `72D03090…` | §12.9 `minigun-dual-damage-live` |

> **Q-19 的一条读表教训（对 nil 类疑点通用）**：post 是把 modded 文件当**独立 chunk** 加载、只覆盖自己赋值的全局名，**不清空全局环境**。`CNBalance\Balance.lua`（829 行，删改版）里搜不到 `kExoDualRailgunModifier` 不代表运行时是 nil —— 它由 replace 正文的 `344Reforge\Balance.lua:320`（= 1）提供。查 nil 必须回到 replace 正文那份再确认一次。

### C. 底账校准（三条已全部闭合）

1. 「仍跑 345 正文」的计数只在 §12.2 一处（回归债 **189** / 含独占 **217**）。
2. `core\lua` 与 `ns2\lua` 分树算（§12.4）。
3. 测试库 295 的 lua 侧残留 = **0**；其余资源件按「不关心、每轮清」口径不入库（Q-12）。

### D. git 与发布面（现值，不留快照）

- **执行人 = 用户**：本底账不写落盘库、不 commit、不 push。
- **git 可执行文件**（不在 PATH）：`C:\Users\letsb\AppData\Local\GitHubDesktop\app-3.7.0\resources\app\git\cmd\git.exe`。`git status --porcelain` 不带 `-uall` 会把未跟踪目录折成 1 条 → **两种口径的总数不可混用**。
- 两仓 `.gitattributes` = `* text=auto` → 入库统一归 LF；底账 CRLF、技能 LF 都不影响提交。`.gitignore` L8 的 `*.ps1` 被 L10 的 `!.qoder/skills/**/scripts/*.ps1` 放回（`git check-ignore -v` 逐件确认过）。
- **落盘库干净判据** = 目录实测字节数与 `steamapps\workshop\appworkshop_4920.acf` 里逐件 `"size"` **精确相等**（`3673681380` = 254,493,929 / `2707698282` = 295,647,636）；**不是** `appmanifest_4920.acf`（那是 depot size）。
- 落盘库 `3673681380` 里 `lua\CNBalance\344Reforge\` / `lua\entry\CNBalanceReforge.entry` **全部不存在** → 整层 rebase 只在发布库与测试库。
- 测试库 `2950556522` 是多开共享的测试面，不作一致性判据；每轮改动完成后默认逐文件同步。

---

## 12. 全量对照与回归总账

### 12.1 口径

决定「某个 345 正文到底跑不跑」的是三条**独立**通道：

1. `replace` —— 原文件完全不加载（一个目标只有一个槽，后注册者赢，§2）；
2. `post` —— 原文件照常加载，补丁追加在后面；
3. **VFS loose 覆盖** —— `output\lua\<rel>` 与 `ns2\lua\<rel>` 同相对路径时直接顶掉，不走 FileHooks。

统计必须先解 `lua\entry\*.entry` 的 Priority（降序、缺省 10）再解钩子；`lua\bishop\FileHooks.lua` 是声明式表
（`vanilla = "...", modded = {"..."}, mode = "..."`），`SetupFileHook` 正则抓不到 → 单独解。
内容比对一律用相对路径（大小写不敏感）+ CRLF 归一后的哈希。

### 12.2 全量总账（345 `ns2\lua` = 1271 个 lua）

| 分类 | 个数 | 含义 |
|---|---|---|
| 与 344 归一后相同 | **806** | 钉不钉都一样 |
| 有差异、被 replace 中和 | **230** | 跑我们的正文（本层 **179** replace 里有 **1** 件目标是 `core\lua` 文件，不计入本表） |
| 有差异、被 loose 顶掉 | **18** | 跑我们的 loose 件（loose 共覆盖 **21** 个 vanilla 路径，另 3 件与 344 归一后同哈希 → 落 806 桶） |
| 有差异、只有 post | **44** | **仍跑 345 正文** |
| 有差异、完全未钩 | **145** | **仍跑 345 正文** |
| 344 无对应（345 独占） | **28** | §12.8 |
| **合计** | **1271** | 806 + 230 + 18 + 44 + 145 + 28 |

- **回归债 = 44 + 145 = 189** 个文件在跑 345 正文（28 个独占件不算债 —— 344 没有对应正文可钉）。
- 「仍跑 345 正文」含独占件 = 44 + 145 + 28 = **217**。
- 反方向：**344 有而 345 已删 = 67 个**；钉版无一来自这 67 个（§5 第 3 项 `missing=0`）→ 不存在「钉了 345 世界加载不到的文件」。
- 函数级切块比对（193 件口径）：**416 个函数体有差异 / 131 个只在 345 / 33 个只在 344**。
  33 个已逐个定性与调用方：典型情形是 345 把 `PlayerRanking.lua` 的方法群整体挪进了独占的 `PlayerRanking_Server.lua`
  （我们 `NS2Gamerules.lua` L121 / L1554 / L308 / L1246 / L1309 调的正是它，仍解析得到；前提是 `PlayerRanking.lua` 不钉，
  该前提的副作用由 §4-A A11 关掉）；其余调用方都在不加载的正文里 → **落空调用 0**。

### 12.3 两仓钩子面（现值）

| 项 | 值 |
|---|---|
| `FileHooks.lua` 文件数 | **11**（两仓 `output\lua` 全树：Balance **6** = `bishop` / `Blackout` / `CNBalance\344Reforge` / `CNBalance` / `CNTiny` / `Ragdoll`；Booting **5** = `CNBooting` / `CNBugFixing` / `CNCommunityRank` / `CNExoBoombox` / `CNVoices`） |
| 两仓合计声明 | **536 条 → 去重 replace 254 / post+pre 218 / loose 21，halt 0**。拆法：11 个 FileHooks 里字面 `SetupFileHook` **488** 处 = **486** 条活语句（replace **253** + post-pre **233**）+ 1 条注释 + 1 条 bishop 运行时泛化调用；再加 bishop 声明式表展开 **50** 次（**49 post + 1 replace**）= 536 |
| 本层 `344Reforge\FileHooks.lua` | **180 条 = 179 replace + 1 post**；**355 行 / 35,109B / CR=LF=355 / 无 BOM / md5 `4F9962DB...`** |
| 本层 replace 正文指向 | `344Reforge\` **179**（177 份 344 正文 + 2 份 345 雾正文；post 那条正文也在这里 → 正文合计 **180**，含 `FileHooks.lua` 自身 = **181** 个 lua） |
| 钩子目标缺文件 / 同目标重复 / 孤儿正文 | **0 / 0 / 0** |
| `344Reforge` / `CNBalance` / `bishop` 的 replace 目标交集 | **0** |
| bishop 侧 | **37 条目 = 50 次 = 49 post + 1 replace**（`modded` 是数组，7 个条目带 2-4 个文件 → 条目数 ≠ 钩子数，运行时 `bishop\FileHooks.lua:236-239` 双层展开）。那 1 个 replace 是 `bots/BrainSenses.lua`，故意不钩 |
| 全树（含 ns2.0 与 loose） | 字面 `SetupFileHook` **516** = 三参 **514**（活 **513** = replace **262** + post **251**，pre 0）+ 注释 1 + 非三参 2；按字面三参去重 replace **260** / post **198**；同目标双 replace **2** 处（`lua/GUIUnitStatus.lua`、`lua/TeamMessenger.lua`） |
| 与 12.2 对得上的口径式 | **254 = 230 + 22 + 2**（22 = 344 与 345 归一后同哈希的 replace 目标；2 = `core\lua` 迁移件 `Mixins/ControllerMixin.lua` + `MapCycle.lua`） |

⚠ 五个数不是同一件事：**本层钩子 180 / replace 179 / replace 正文 177 / 正文合计 178 / 目录 lua 179**。引用必须带口径。

### 12.4 `core\lua` 层（只剩 `ControllerMixin`）

- 现值：`core\lua` 侧被钉的只有 `Mixins/ControllerMixin.lua`（344 442 行 / 345 647 行 / diff 485），钩在 `344Reforge\FileHooks.lua` **L232**；`GroundMoveMixin` 已解钉、跑官方 345。
- 目标串不用改：`core\lua\ModLoader.lua` L84-274 按传进来的 fileName 字符串查表，不碰文件系统。
- 不能解钉：`ControllerMixin` 是功能必需件 —— 344-only 的 `SetIgnorePlayerCollisions` / `GetPlayerCollisionsIgnored` 被 `PhaseGateUserMixin.lua:37`（原版与我们各一份）双双调用，345 `core\lua` 树 0 定义 → 解钉即崩。
- 移动 / 喷包数值 344 == 345 逐项（`kStepHeight 0.5`、`kJumpForce 8.22`、`kGravity -21.5`、`kJetpackGravity -16`、`kFlySpeed 9` 等）；唯二差是 `kJetpackTechResearchCost` 25→40 与 `kJetpackTechResearchTime` 90→130，已被 TechData 钉版覆盖。
- 重量链四层已核：公式层 344 L165 / 345 L170 同值（0.13 / 0.8）；累加器 `WeaponOwnerMixin:GetWeaponsWeight` 逐字相同；十九个 `GetWeight()` 生产者一致；345 唯一翻倍的是机甲三件 `kRailgunWeight .045→.09` / `kClawWeight .01→.04` / `kMinigunWeight .06→.12`，我们 `344Reforge\BalanceMisc.lua` L321-323 取 0.01 / 0.06 / 0.045 → 已还原。
- 残余手感差异只能来自引擎 MoveController → §12.9 `core-pin-feel`。

### 12.5 平衡候选分层 / 12.5b 勾选表 / 12.5c `Entity.lua` 实测

整节已搬出 → [`345-balance-keys-reference.md`](345-balance-keys-reference.md) **§7.1**（46 条分层）/ **§7.2**（逐项勾选表 46 条）/ **§7.3**（A02 `Entity.lua` 四道可钉性门）。编号未重编。

### 12.6 双向悬空门

- **正向**（344 有、活世界无）：这类名字 **94** 个 → 钉版对它们 **0 调用**；钉版 `Script.Load` 的目标全部仍在 345 树 → **0 悬空**。`kMinimapBlipType` 不补 `appendtoenum`（运行正文 0 引用、344 原版同机制）。
- **反向**（活世界引用、定义方缺）：18 个候选 → 2 个假警报 + 16 个全在 345 孤儿 legacy menu（`ns2\lua\menu\`）；唯一真崩溃是 `Client.lua:808`，已由 A1 补 `ResumeIfStopped` 关掉。
- 新钉 7 件回归正文 + G1 六件双扫：正向全属注释词 / C++ 绑定 / 内置，反向悬空 **0**（唯一风险点：345 新增 `BulletsMixin:ApplyBulletStats` 的调用方已被钉 → 死代码）。`OnCommanderStructureLogout` 的唯一调用点带 presence 守卫。

### 12.7 引擎 / 枚举 / 资产

- 39 个「345 未声明」全是正则假阳性（`Client.GetRenderDeviceName` 在 345 自己的 `menu2\MenuData.lua:3200` 也调，exe 里 5 次）；`isa("未注册类名")` 返回 false、不报错。
- `kMinimapBlipType` 钉 344 只剩 **54** 成员（345 有 70，从 17 号起错位）→ 处理方式是删掉引用 16 个 345-only 枚举的行，**不补枚举**。
- 资产层：`prototypelab_background.dds` 已还原 344，`armory_bigicons.dds` 保留 345，其余不动。

### 12.8 345 独占 28 件

| 类 | 件数 | 实体与判据 |
|---|---|---|
| 死件 | **16** | `BattleMAC` / `DIS` / `DIS_Server` / `ExoLoadoutCues` / `GUIExoWeaponBars` / `GUITeamCooldowns` / `GUIPlasma` / `GUILeftPlasmaDisplay` / `GUIRightPlasmaDisplay` / `GUIRightClawDisplay` / `Weapons:Alien:BabblerBomb` / `BabblerBombAbility` / `Weapons:ModularExo_Data` / `Weapons:Marine:PlasmaLauncher` / `Weapons:PlasmaBallT3` / `Weapons:PierceProjectile` —— 规律是加载方全是被钉掉的 344 正文（唯一例外 `GUIExoWeaponBars` 见 §12.9 `exo-weaponbars-live`） |
| 仍加载生效 | **12** | `ServerConfig` / `SteamAccount` / `MapAnnotations_Server` / `ConsoleCommands_Progression`（`Server.lua` L12/34/40/42）、`RichPresence` / `SteamTimeline`（`Client.lua` L57/58 + `Main.lua` L24/25）、`PlayerRanking_Server`（`PlayerRanking.lua` L107）、`ProgressionUnlocks_Server`、`GUIChatBox`、`GUI/FontFallback`（汉化 → §12.9 `fontfallback`）、`FogOfWarEntity`（我们 `344Reforge/MapBlipMixin.lua` L15）、`BotVentLinks` |

- `BotVentLinks` 的加载方是我们自己的正文 → 逐处落点见 [`bot.md`](bot.md)「钉版加料与行锚」末段；bishop 的 lua 对 `BotVentLinks_*` / `BotPathing_*` / `kHasBotVentPathing` **0 命中**。
- 两仓自有代码对这 28 件的引用原本只有 `CNCommunityRank/CallingCards/DeathMessage_Client.lua` L316-317 的 `if SteamTimeline_OnDeathMessage then` —— **有 nil 守卫**。
  （shine `tournamentmode/server.lua` 的 `ServerConfig` 字样是它自己的字段与 `://ServerConfig.json`，不是 `lua/ServerConfig.lua`。）

### 12.9 未闭合项与作废项（现值）

**已结案 = 现状不改**：`blip-enum`（不补枚举）· `advdoor` / `asset-open`（都不动）· `corrupt345`（官方 depot，345 自身已合入 CBM）· `base345-recheck` · `provenance`（159 个标记件全在 `bishop/`）· `dangling-rev`（16 条在孤儿 legacy menu）· `q2-scoreboard`（守卫已在）· `mixrest`（`ObstacleMixin` 已改跑官方 345，§4-D）· `pin-exec`（**不扩钉**：46 条勾选表终值 = 6 条已钉 + 40 条不钉）· `cnhuman-merge`（`CNHumanTweaks` 整层退役，零行为差）· `halluc-guard`（守卫并入 `344Reforge\PlayerHallucinationMixin.lua` L79-95，§4-A A12）· `walkdist-guard`（补进 `344Reforge\bots\BotUtils.lua` L160-166）· `bs-dead`（loose `BrainSenses.lua` 保留，一行注释改英文）· `bot-skill-tier-floor` 的第 8 档（维持不改 `Clamp(...,1,7)`）。

> bot 相关 25 条（`bot-*` / `alien-pack-*` / `exo-dual-buy-live` / `exo-brain-rebuild-live` / `marine-buy-*-live` /
> `cnbot-aim-merge` / `bishop-botmanager-manage` / `bishop-debug-off`）已搬入 [`bot.md`](bot.md)「底账 §12.9 里的 bot 项」，编号不重编；
> 本表只留非 bot 项与 bot 不直接相关的计数项。

| id | 现状 |
|---|---|
| `entities-tagrange-nan` | 同局日志 **23 条** `GetEntitiesWithTagInRange origin is not finite #nan(ind)` + 3 条网络变量报错；已立案，只报不改 |
| `guiminiimapframe-replace-attribution` | `CNBalance\FileHooks.lua` **L40** 把 `lua/GUIMinimapFrame.lua` 由 `post` 改成 `replace`，归属未证，只报不改 |
| `core-pin-feel` | `core\lua` 只剩 `ControllerMixin` 一件；静态面已闭合（§12.4），玩家碰撞 / 相位门手感仅剩实测 |
| `comm-nominee-cleanup-live` | `CNBalance/NS2Gamerules.lua` 末尾的 `ClientDisconnect → ClearCommanderNomineeOnDisconnect` 已接（§4-A A11）；待实测确认刷屏归零 |
| `fontfallback` | 345 独占 `GUI/FontFallback.lua` 是唯一还没被我们接住的 345 特性面（四个钩子目标在 345 全在、344 全无）；lua 侧 4 件已迁入 Booting 仓但**未挂钩**，配套 80 件 `fontsOverride\` 资产未入库 |
| `blip-alias-live` | 缺项走**类名别名表**（`344Reforge\MapBlipMixin.lua`，17,731B / 575 行 / `FFB64C5B...`），不往钉住的枚举里加键（§12.6） |
| `clog-ishealable-override-drop` | 随 `CNBot` 整层退役落定：`CNBot\` 工作区已空、`Clog` 的 `IsHealable` 覆盖不再存在，零行为差 |
| `obstacle-unpin-live` | 已解钉、跑官方 345 正文（§4-D）；唯一不完整是骨墙回落圆形障碍（不崩）；待起服实测 |
| `robotics-fog-ghost-live` | 雾幽灵豁免已在 ns2.0 post 落地（§4-A A14）：`FogOfWarEntity` 是本安装已加载的官方类（唯一 `Script.Load` 入口在 `344Reforge\MapBlipMixin.lua` L15），`isa` 恒有定义；判据半径 = **2**（定档值，见 §4-A A14）；待起服在开雾局里试「雾区放机器人工厂」 |
| `live-log-env` | 取证环境本身可能不加载本层：公网服 log 不作判据；判据 = log 出现 `[CN] Arms Lab Researching failed consistency checking and will be disabled` |
| `rejected-obstacle-source` | 那份公网服 log 里 **1508 条** `Rejected obstacle ... height 1000.000000` 与本层无关（本层未加载）；真正源头未证 |
| `statsui-telemetry-suppressed` | 至少 **10** 件钉版在压官方 StatsUI 上报；撤钉面 4 件已撤（§4-G），同族 6 件（`Exo` / `LiveMixin` / `ClipWeapon` / `Welder` / `LayMines` / `PulseGrenade`）仍在钉 |
| `statsui-telemetry-unpin-live` | §4-G 四件 + `ServerStats.lua` 换 345 基线已落地；静态面已证（两个全局在 345 正文各有 1 处定义、四件的调用点全在 `if Server` 块或服务端回调内）；待实测 |
| `skip-physics-unpin-live` | §4-F 四件已撤，四类结构空闲时走 `core\lua\Mixins\BaseModelMixin.lua:1348` 的 `GetCanSkipPhysics` 门；家族 12 件仍钉 8 件 |
| `cnrank-scoreboard-nil-live` | 同局唯一带行号的报错 `CNCommunityRank/GUIScoreboard.lua:807: attempt to index local 'player' (a nil value)`；守卫已在（§11 Q-2） |
| `bishop-pin-overlay-count` | 「命中钉版正文的 bishop post」严格扫出 **12** 件，`§9.4` 记 **13** 件 → 差 1 件未对齐；撤钉判据不依赖该数 |
| `bishop-log-format-live` | **57 条** `bad argument #8 to 'StringFormat' (number expected, got string)` 已修（`DebugUtility.Log` 把每个实参 `ToString` 成带千分位逗号的字符串）；待实测 |
| `minigun-dual-damage-live` | minigun 单持 **12** / 双持 **10**：`kMinigunDamage = 12` + `kExoDualMinigunModifier = (12 - 2) / 12`，倍率只在 `344Reforge\Exo.lua:373-387` 的 `if self.hasDualGuns` 分支生效 |
| `exo-weaponbars-live` | `CNBalance\ClientUI.lua` 的 `kShowAsClass["Exo"]` 已补 `GUIExoWeaponBars = true`（9 → 10 条），两处断点补齐；显示门另由 `CNBalance\FileHooks.lua` 的 **replace**（`CNBalance\GUI\GUIExoWeaponBars.lua` 是 345 正文副本，去 `Client.kHideViewModel`、删原 plasma 分支换成 `Claw` 的动画循环进度（`Shared.GetAnimationLength(… "attack_l")` 当挥击周期，实测 0.8667 s，按住 100%→0% 循环、松手回满），并清掉 plasma 专用的 tick 刻度）去掉；静态面已闭，待起服或换图实测 |
| `insight-ammo-bar-overflow` | 观战名牌弹药条溢出已修：`CNBalance\GUI\GUIInsight_PlayerHealthbars.lua` L307 的 `GetClip() / GetClipSize()` 加 `math.min(…, 1)`。根因是 `GetHasTech` 客户端忽略 callingEntity、只读**本地玩家**队伍的科技树（`TechTree_Client.lua:14`），观战者 / demo 回放拿不到 marine 树 → `Shotgun:GetClipSize()` 回落 `kShotgunBaseClipSize = 6`，而 network 的 `clip` 可为 `kShotgunClipSize = 7`（判据 `kTechId.StandardStation`）→ fraction 1.17 撑宽条体；待实测 |

