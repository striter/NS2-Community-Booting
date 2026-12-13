# QoL 分面（结算页 / 记分板 / Options 与高级页 / 345 新增 GUI）

配套底账 [`344Reforge-README.md`](344Reforge-README.md)。本文件是 **QoL / 表现层分面**，与平衡面 [`345-balance-keys-reference.md`](345-balance-keys-reference.md)、bot 面 [`bot.md`](bot.md) 并列；三块都不碰 `kTechId` 与 Balance 常量。

**开关归本栏**：常用页与高级页的全部选项事实（345 新增键、我们 post 的 9 条、搬家 23 条、摘除 8 条、分类与类内顺序）都写在下面「Options 与高级页」；底账 **§8** / **§10** 已整节移入，原处只留同号 stub。编号 `§8.1`–`§8.5` / `§10` / `#1..#19` 一律不重编。

**一个开关只有一个来源**：常用页的东西只写在 `344Reforge/menu2/MenuData.lua`，高级页的东西只写在 `344Reforge/AdvancedOptions.lua` + 排序表，禁止同一个 optionPath 两处并存。雾 4 条的唯一来源是 `344Reforge/AdvancedOptions.lua`（post，L84-88）+ 排序表 MAP 段；常用页那份 345 原生 `fogOfWarGroup` 已整块删除（12-13 二次改向，`MenuData.lua` 对这 4 个 optionPath 零引用）。

| 块 | 正文 / 位置 | 章节 |
|---|---|---|
| 结算页 | `GUIGameEndStats`（我们改名放在 `CNLocalize\` 下整文件 replace） | §现状指纹、§已经落地的、§345 未接面 C1–C8 |
| Tab 记分板 | `GUIScoreboard`（`CNCommunityRank\` 下 replace） | 同上 |
| 345 新增 GUI widget / controller | 5 个非玩法实体（无 `kMapName`） | 「345 新增 GUI widget / controller」 |
| Options / 高级页 | 常用页 `344Reforge\menu2\MenuData.lua`（replace，`344Reforge/FileHooks.lua` L245）+ 高级页 `344Reforge\AdvancedOptions.lua`（post，L246）+ `344Reforge\menu2\AdvancedMenuData.lua`（replace，L247）+ Booting `CNLocalize\CNStringsMenu.lua` | 「Options 与高级页」（承接底账 §8 · §10） |

## 现状指纹

| 文件 | 我们的正文 | 344 原版 | 345 原版 |
|---|---|---|---|
| `GUIGameEndStats.lua` | 137,805B / 3442 行（md5 `710E2EAE…`） | 121,450B / 3129 行 | 241,422B / 5371 行 |
| `GUIScoreboard.lua` | 86,444B / 1890 行（md5 `E905D460…`） | 71,846B / 1619 行 | 110,573B / 2376 行 |

按函数切块的集合差（比逐行 diff 可靠，行错位不会虚高）：

| 文件 | fork | 344 | 345 | fork 相对 344 多出 |
|---|---|---|---|---|
| 结算页 | 58 | 54 | 78 | `ResetPendingStats` L2092、`getPresGraphPoints` L2708、`CalculateAverageRTs` L2793、`CHUDSetPresGraphData` L3157 |
| 记分板 | — | — | — | `GetSkillGlyphEdges` L106、`PlaceSkillRowTail` L116 |

## 已经落地的

| 项 | 落点 | 说明 |
|---|---|---|
| G1 平均资源塔对比条 | 结算页 `CalculateAverageRTs` L2793 + 消费点 L2847 | 345 的算法搬到 344 骨架上 |
| G2 渗透率折线图 | 结算页 `getPresGraphPoints` L2708 + `CHUDSetPresGraphData` L3157 | `presGraphData` 消息原样保留（§4-G） |
| F1 中途退出玩家崩溃 | 结算页 `ResetPendingStats` L2092 / `xpcall` L2842 | 配合记分板 Q-2 的 nil 守卫 |
| Q-2 记分板 `player` nil | `GUIScoreboard.lua` 玩家循环 | 玩家中途退出不再报错 |
| 指挥时长悬浮汉化 | 结算页 L458 `item.commIcon.tooltip = "指挥时长: " .. timeComm` | 344 原文是 `"Commander time: "` |
| 拖拽残留复位 | 结算页 L1624/1695/1863/2029/3372 的 `isDragging` 复位 + 18 处 `hoverMenu` | 修的是原版拖完不松手 |
| 自建签名栏徽章 | 记分板 `communityRankIcon` L1641、`communityPrewarmIcon` L1649 | 两版 vanilla 都没有 |

**明确不做**（已定档）：TOP PLAYERS、EAL（装备与生命形态日志）、TSS（队伍专项统计）三个 345 新增区块。硬原因：数据源消息 `EalStats` / `TeamSpecificStats` 在钉成 344 的 `344Reforge\NetworkMessages.lua` 里 **0 命中、无任何一层补注册** → 服务端从来不发。

---

## 345 未接面逐条

### C1 结算页 TECH LOG 表头的指挥官段位徽章 —— 门是假的

345 在 L1548-1565 给 tech log 每行的指挥官加 `item.commBadge`，纹理 `ui/Scorescreen/ComSkillBadges.dds`，靠 `SetTexturePixelCoordinates(0, (skillTier+1)*32, 32, (skillTier+2)*32)` 取第 tier 行。

- **门**：整块包在 `if DIPS_EnahncedStats and commander then` 里，而 `DIPS_EnahncedStats` 的唯一置真点（345 L4122-4132）是 `equipmentAndLifeformsLogTable` 非空 —— 即 EAL 数据到达。我们不发 `EalStats` → **该变量恒假，照搬是死内容**。
- 要做得换门：改成 `commander` 存在 + 结算数据里带的 skillTier，不看 EAL。
- 成本：约 18 行，纯客户端。素材与纹理坐标语义需实测确认（32 网格、tier 从 0 起）。

### C2 结算页 presGraph 的悬浮说明 —— 便宜且自洽

我们的 G2 折线图（L2708/L3157）**没有任何悬浮文案**。345 侧的做法是表驱动：`self.toolTipCards = {}`（L2392）+ `CheckTooltipItem`（L2868-2880，13 行）遍历卡片，`GUIItemContainsPoint` 命中就 `self.tooltip:SetText/Show`；presGraph 的文本与图块在 L2459-2460 插进这个表。

- 我们已有等价的命中分支（L1883-1884 走 `row.commIcon.tooltip`），**不必搬 `toolTipCards` 整套表**——给 presGraph 文本项挂一个 `.tooltip` 并在同一处分支里加一条判断即可。
- 成本：约 6 行，纯客户端，零新状态面。

### C3 记分板指挥 / 上任指挥徽章 + 指挥段位 —— 本轮最高价值

345 `UpdateTeam_StatusAndCommIcon`（L1063-1087）：

```lua
if (playerObject.isCommander or (playerObject.isLastComm and not playerObject.isBot)) and teamObject.isPlayingTeam then
    commIcon:SetTexturePixelCoordinates(0, (comSkillTier + 1) * 32, 32, (comSkillTier + 2) * 32)
```

配套常量 L86-88：`kPlayerCommIconSize = Vector(15,15,0)`、`kPlayerCommIconTexture = ui/badges/commander.dds`、`kPlayerCommIconsTexture = ui/Scorescreen/ComSkillBadges.dds`。

- **数据链纯客户端，已证实无服务端依赖**：`comSkillTier` / `comSkillTierName` / `comSkillCapped` 在 345 自己的 L1557 就地用 `GetPlayerSkillTier(playerCommSkill, isRookie, CommAdagradSum, isBot)` 算出；`isLastComm` 在 L1560 用 `Scoreboard_GetLastMarineCommanderInfo()` / `…Alien…` 算，这对函数 **345 L38/42、344 L37/41、我们的 `CNCommunityRank\Scoreboard.lua` 三侧都有**。
- 素材由 345 本体自带（原版 lua L88/L191 直接 `PrecacheAsset`），我们不覆盖同名资源 → 运行时可得。
- 我们的 fork 与 344 侧对 `CommIcon` / `comSkillTier` **都是 0 命中** → 这是真缺口，不是被钉掉的。
- **唯一风险 = 排布**：徽章必须并进我们自建的 `GetSkillGlyphEdges` / `PlaceSkillRowTail` 图标带链（以 SkillIcon 的**可见图案**边缘为基准、`kPlayerSkillSideIconSpacing` 加宽间距），不能照抄 345 的裸 `startXupgrades` 坐标，否则与 MemberIcon / Status 重叠。
- 成本：约 30 行（常量 3 + 徽章建控件 + UpdateTeam 里一次取坐标）。

### C4 记分板的升级 / 科技图标带 —— 纯客户端但要挪位置

345 `UpdateTeam_UpgradesIcons`（L1089-1118）+ `kAlienUpgradeIcons` 表（`alienShell` row 12 = {Regeneration, Carapace, Vampirism}、`alienVeil` row 13 = {Camouflage, Focus, Aura}、`alienSpur` row 14 = {Adrenaline, Celerity, Crush}，坐标 `113*column × 114*row`），控件在 `CreatePlayerItem` L1782-1846 建（`marineWelder/marineGrenade/marineMine/marineJetpack/marineWeapon` + 三个 alien 系）。

- 数据源是记分板**已有**的 `playerObject.tech`（`GetTechSet` + `techSetCache` L949-960 做缓存）→ 不需要新消息。
- 注意纹理是 `kEalMarineTexture` / `kEalAlienTexture`（EAL 图集）—— 图集本身是本体资源、与 `EalStats` 消息无关，可用。
- 同样要过 C3 的排布关。成本：约 60 行，纯客户端。

### C5 `GetOpenUpdateInterval`（记分板省电更新门）—— 引擎门已闭合，可做

345 L590-592：

```lua
function GUIScoreboard:GetOpenUpdateInterval()
    return (self.mouseVisible or MouseTracker_GetIsVisible()) and 0 or GUIManager.kUpdateInterval
end
```

消费点 L2097 `self.updateInterval = GetOpenUpdateInterval(self)`。

- **引擎门已核实（本轮新测）**：`GUIManager.lua` **在两仓 FileHooks 里零命中** → 我们跑的是官方正文；且 `kUpdateInterval` 的四处位点（L68 定义 = 0.04、L119 / L238 / L265 消费）**344 与 345 逐字相同** → 无论怎么钉都有消费者，不是死码。
- 收益是**性能而非表现**：鼠标不动时记分板按 25fps 刷，动时才逐帧。成本 4 行。

### C6 `SetScaledFont`（高分屏字号自适应）

345 L152-153：`item:SetFont(font.family, font.size * GUIScoreboard.kScalingFactor)`。我们只做 `SetScale(... * kScalingFactor)`（整体缩放，字会糊而不是变大）。属于表现层，改动面是**逐处替换调用**（345 里有多处），不是一次性开关 → 成本中，收益小，优先级最低。

### C7 `GetSkillIconTooltip`（345 的悬浮详情）—— 不要动

345 L970-997 往 SkillIcon 悬浮里塞 Skill / Marine / Alien 分项 + `Com Tier` + `Com Skill`。**我们的悬浮详情走的是另一条链**：`GUIScoreboard.lua` 里 `UpdateTeam` 只设基础那行 `skillIcon.tooltipText`，富文本由 `shine/extensions/communityrank/client.lua` 的 `Plugin.GUIScoreboardUpdateTeam` 在基类之后覆写，承载方式是自绘图文框（不是原版 `GUIHoverTooltip`）。照搬 C7 会跟这条链打架 → 若要在悬浮里加指挥段位信息，改钩子文件而不是正文。

### C8 已排除的两条旧口径

- 「`STATUS_JETPACK` 是 345 新增」——**错**，344 与我们的 fork 都有（fork L970-974、344 L865-869），345 的 `UpdateTeam_StatusAndCommIcon` 里那半条 jetpack 状态不是新增信息。
- 「345 结算页的指挥官徽章纹理要换」——**错**，345 L190 `kCommBadgeTexture = ui/badges/commander_20.dds` 与我们 L2294/L2300 用的是同一张；真缺口只有 C1 的段位图。

---

## 345 新增 GUI widget / controller（非玩法实体，归本分面）

345 相对 344 多出的 15 个 `class` 声明里，除了 10 个玩法实体，还有 5 个 **GUI widget / controller**：没有 `Xxx.kMapName`、`CreateEntity` 建不出来，不归 [`345-balance-keys-reference.md`](345-balance-keys-reference.md) §4 的禁令面，只管表现层与 QoL。

| 类名 | 345 声明文件 | 是什么 | 血统 | 我们当前引用 |
|---|---|---|---|---|
| `GUIChatBox` | `GUIChatBox.lua` | 345 重写的聊天框 | `GUIDraggable` | **0** |
| `GUIChatBoxScrollPane` | `GUIChatBox.lua` | 上件的滚动面板 | `GUIMenuScrollPane` | **0** |
| `GUIExoWeaponBars` | `GUIExoWeaponBars.lua` | exo 武器条 HUD（`CHUD_ExoWeaponBars` 载体） | `GUIScript` | **3 处**（`ClientUI.lua:125` 表键 + `GUIAdvancedHUDBars.lua:13` 的 `Script.Load` + `FileHooks.lua` 对 `GUIExoWeaponBars.lua` 的 **replace**）→ 已接线 |
| `GUITeamCooldowns` | `GUITeamCooldowns.lua` | 队伍冷却条 HUD（`CHUD_TeamCooldowns` 载体，死壳） | `GUIScript` | **0** |
| `PierceProjectileController` | `Weapons\PierceProjectile.lua` | 上件的控制器（投掷物内部创建，无 `kMapName`） | `ScriptActor` | **0** |

判据与边界：**继承链不能当判据**（`GUIScript` 系也经 `ScriptActor` 挂到 `Entity`），只看有无 `kMapName`。这 5 个不进 entityname 禁令面，但仍有两种实际风险：① 取类表字段（`Xxx.k常量` / `Xxx.SomeMethod`）照样抛 nil；② `Script.Load("lua/Xxx.lua")` 依赖该文件在 build 里存在 —— `GUIExoWeaponBars.lua` 与 `GUITeamCooldowns.lua` 都是 345 独占件，本体升版若删掉它们，接线行会变成 `Unable to load`。开关侧归属见下文「Options 与高级页」B 组 #16（`teamcooldowns`，死壳）与 C 组 #17（`exoweaponbars`，已接线）。

---

## Options 与高级页（承接底账 §8 · §10；编号不重编）

> 开关属 QoL，不碰 `kTechId` / Balance 常量。底账 §8 / §10 已整节移入本节，原处只留同号 stub。
> **三个口径不可互相加减**：常用页「被引用到的配置路径」**132**（`§8.1`，`menu2/MenuData.lua` + `344Reforge/Globals.lua` 的并集）/ 三份 `menu2/MenuData.lua` 各自 distinct `optionPath` **130 / 117 / 119**（钉版 119 = 345 的 130 − 摘 11 个、加回 0）/ 高级页 `AdvancedOptions` 键 **345 = 75 / 344 = 70**。

### 落点三处同步（§10）

漏一处就会出现「条目落进未登记分类」或英文客户端显示裸键：

| 落点 | 管什么 |
|---|---|
| `344Reforge/AdvancedOptions.lua`（**post**，钩子 `344Reforge/FileHooks.lua` L246） | 每条的 `category`：新增 9 条（L62-66 的 `wd_*` ×2 + `isp_*` ×3，L84-88 的雾 4 条）+ 搬家 23 条 + nil 掉 8 条（6 条取色器 + `hiveresearchdisplay` / `teamcooldowns`） |
| `344Reforge/menu2/AdvancedMenuData.lua`（replace，钩子 L247）L380-393 / L399-492 / L516-523 / L563 | 分类 → locale 键映射、类内条目顺序、分类出现顺序、重置按钮挂哪个分类 |
| Booting `output/lua/CNLocalize/CNStringsMenu.lua` L432-446 | 分类显示名：zh 走 `Locale.kTranslateMessage`，en 走 `Locale.kLocales`（vanilla 无这些键，必须自己给） |

### 分类顺序与类内顺序（§10，排序的唯一出处）

**分类栏固定**：`optionsByCategory` 按 `通用 → 游戏 → UI → HUD → DAMAGE → MAP → GRAPHICS → 指挥` 预置（L510-517）。条目顺序由排序表 `kAdvancedOptionDisplayOrder` 定 —— 12-13 实测 **81 个键行**，各段键数 `通用 2 / 游戏 12 / UI 10 / HUD 24 / DAMAGE 6 / MAP 15 / GRAPHICS 3 / 指挥 9`。表里没有的键按字母序追加到本栏末尾；表里有但 345 已无或被 nil 的键被 `if AdvancedOptions[optionKey]` 跳过，所以**排序表行数 ≠ 界面条目数**。高级页实际条目 = 345 正文 **75** − nil **8** + 新增 **9** = **76 键**。

`STATS` / `CROSSHAIR` 两栏已清空并退出预置表（`deathstats` 并入通用、4 条准星并入 HUD）→ 预置栏 **10 → 8**；两条预置行一并删掉，否则空栏只 `Print("Warning: Skipping empty category.")`（不崩，纯日志噪音）。`MISC` 同样不在预置列表且无条目 → 整栏不出现。

**类内顺序不由 `AdvancedOptions` 的定义顺序决定**：`CreateAdvancedOptionsMenu()` 先按 `kAdvancedOptionDisplayOrder`（**81 键**）定序，表里没有的键按字母序追加到末尾。所以 post 里 `AddGameplayCheckbox` 的书写顺序**不影响界面**，要挪位置只能改这张表 —— 它也同时解决「父子分两端」：原版 `pairs(AdvancedOptions)` 是哈希序，父项与子项会分列两端、折叠联动看着失效。

**归属要点（谁在哪一栏）**

| 栏 | 键 | 判据 |
|---|---|---|
| HUD | `weaponDisplay` + 4 条准星（`hitindicator` / `crosshairscale` / `reloadindicator` / `reloadindicatorcolor`） | 与 `hudbars_*` / `exoweaponbars` 同属 HUD 条类控件；准星四条原来自成 `CROSSHAIR` 栏，因 `reloadindicatorcolor.parent = "reloadindicator"` 父子必须同栏 → 整组搬 |
| 指挥 | `commWeaponDisplay` + 3 条 `isp_*`（`alienStructurePlacement` / `marineStructurePlacement` / `improvedRotationPlacement`）+ 5 条 345 自带（`marinecommselect` / `commqueue_playeronly` / `researchtimetooltip` / `commhighlight` / `commhighlightcolor`） | 只在指挥界面生效、或只影响指挥体验 |
| 地图 | `minimap` 等 10 条 + `weaponblips` + 雾 4 条（`fogOfWar` 父项 + 3 个子项；排序表 MAP 段共 15 键） | 雾 4 条的唯一来源是 post 的 `AddGameplayCheckbox` / `AddGameplaySlider`（§8.3 · D），常用页无副本；`commhighlight` / `commhighlightcolor` 被 post 从 MAP 挪到指挥 |
| 游戏 | `alien_weaponslots` / `drawviewmodel` 及 8 个形态子项 / `autopickup` / `autopickupbetter`（12 条） | 只影响本地操作与观感，不改对局判定 |
| 通用 | `deathstats`（原 `STATS` 栏唯一一条，界面名「统计界面」）+ `castermode` + 重置按钮 | 单人 / 观战向，无对局归属；原 `STATS` 栏只此一条，并栏省一次点选 |
| UI | （10 键，本组键一条也不在） | `hiveresearchdisplay` / `teamcooldowns` 两条死壳已按 P-16 nil 摘除，不再出现在任何栏（见下表 B 组 #15 / #16） |

重置按钮仍 `table.insert` 进通用栏末尾（L563），而通用栏现在是**第一栏** → 按钮落在整页第一条（误点要过 `ResetPopup` 确认）；要挪到末栏改这一行即可。

### 19 个 345 新键，按落点重排（编号不重编）

**A. 常用页保留（3 条，全部生效）**

| # | optionPath | 界面名 | 生效性 | 依据 |
|---|---|---|---|---|
| 8 | `isp_shift_enabled` | Shift 微调朝向 | 生效 | 唯一没搬的 `isp_*`：钉版 `344Reforge\menu2\MenuData.lua:2187` 保留 + 官方件 L522 等 8 处读写 |
| 13 | `graphics/low-latency` | 低延迟呈现 | 生效 | `x64\NS2.exe` 字面量 1 次；lua 侧除定义行 0 读者属正常 |
| 14 | `sound/voice-normalize` | 语音音量标准化 | 生效 | exe 字面量 1 次 |

**B. 高级页 · UI（2 条，345 自带、我们没动）**

| # | optionPath | 界面名 | 生效性 | 依据 |
|---|---|---|---|---|
| 15 | `hiveresearchdisplay` | 蜂巢研发进度 | **不生效** | 读者 `GUIHiveStatus.lua:128`（被 replace 顶掉）+ `Hud\GUIEvent.lua:83`（钉 344）；数据源 `AlienTeamInfo` 的 5 个网络变量在 replace 版里不存在 |
| 16 | `teamcooldowns` | 队伍冷却条 | **不生效** | 唯一读者 `GUITeamCooldowns.lua:333`，而该件是 345 独占、无任何加载方 |

**C. 高级页 · HUD（2 条）**

| # | optionPath | 界面名 | 生效性 | 依据 |
|---|---|---|---|---|
| 1 | `wd_enabled` | 武器弹药条 | 生效（即时） | 摘常用页 → post 登记 `344Reforge\AdvancedOptions.lua:62`；读者 `CNBalance\GUI\GUIUnitStatus.lua:974` + `CNBalance\Player_Client.lua:106` |
| 17 | `exoweaponbars` | exo 武器条 | **已生效** | 读者 `GUIExoWeaponBars.lua:161`；两道断点已补（`kShowAsClass["Exo"]` 9 → 10 条、`Script.Load` + `hideRight` 避让）；显示门已摘掉 `Client.kHideViewModel` |

**D. 高级页 · 地图（5 条）**

| # | optionPath | 界面名 | 生效性 | 依据 |
|---|---|---|---|---|
| 18 | `weaponblips` | 小地图武器图标 | 生效（即时） | `344Reforge\MapBlip.lua:395`（13 条色板 L404-429）；`immediateUpdate` 调 `UpdateWeaponBlipMode` |
| 9 | `fogofwar_enabled` | 战争迷雾 | 生效（即时） | 注册点 `344Reforge\AdvancedOptions.lua` **L84**（`hideValues = { false }` 在 L85）；`immediateUpdate`（L90）→ `SyncFogOptions`（L70）写 `GUIMinimap.kFogBlipsEnabled`（`GUI\GUIMinimap.lua:31/789`）；服务端另读 `344Reforge\MapBlipMixin.lua:60/101` |
| 10 | `fogofwar_fadeout_enabled` | 雾边缘淡出 | 生效（即时） | **L86**，`parent = "fogOfWar"` → 折叠/隐藏由 `hideValues` 机制管；写 `MapBlip.kFogFadeoutEnabled`（读者 `344Reforge\MapBlip.lua:20/492/616`） |
| 11 | `fogofwar_opacity` | 雾不透明度 | 生效（即时） | **L87**（slider 0-1，步进 0.01，默认 0.8，`parent = "fogOfWar"`）；写 `MapBlip.kFogTransparency`（读者 `MapBlip.lua:18/490`） |
| 12 | `fogofwar_grayness` | 雾灰度 | 生效（即时） | **L88**（slider 0-1，默认 0.75，`parent = "fogOfWar"`）；写 `MapBlip.kFogGrayness`（读者 `MapBlip.lua:19/476`） |

唯一来源：`344Reforge/AdvancedOptions.lua` **L84-88** + `menu2/AdvancedMenuData.lua` 排序表 MAP 段（`"weaponblips"` 之后 4 行）；常用页 `344Reforge/menu2/MenuData.lua` 对这 4 个 optionPath 零引用（345 原生 `fogOfWarGroup` 已整块删除，`git diff --no-index` 现为 **0 增 / 294 删**）。optionPath 全部沿用 345 原生 `fogofwar_*`，所以 `MapBlip.lua:18-20` 与 `GUIMinimap.lua:31` 的加载期取值不变，`immediateUpdate` 只负责改完立即推送。

**E. 高级页 · 指挥（4 条，全部生效）**

| # | optionPath | 界面名 | 生效性 | 依据 |
|---|---|---|---|---|
| 2 | `wd_comm_enabled` | 指挥看弹夹 | 生效（即时） | L63；`GUIUnitStatus.lua:975` → L1015-1018 |
| 5 | `isp_alien_enabled` | 异形结构放置 | 生效 | L64；官方 345 `Commander_GhostStructure.lua:520` → L102 |
| 6 | `isp_marine_enabled_2` | 陆战结构放置 | 生效 | L65；同上 L521 → L124 |
| 7 | `isp_orientation_enabled` | 建造朝向改进 | 生效 | L66；同上 L523 → L371 吸角试探 |

**F. 已摘除（3 条，有意）**

| # | optionPath | 界面名 | 生效性 | 依据 |
|---|---|---|---|---|
| 3 | `ExoA_duallock_mini_enabled` | 双臂米尼冈开火同步 | 不生效（有意） | 整条摘除：唯一读者 `Weapons\Marine\ExoWeaponHolder.lua:70` 已被 replace 成 344 正文 |
| 4 | `ExoA_duallock_PL_enabled` | 双臂等离子开火同步 | 不生效（有意） | 同上 L73 |
| 19 | `weaponblipscustom` + 5 个 `weaponcolor_*` | 武器图标颜色自定义 | 不生效（有意） | post 里 nil 掉 6 条 + 排序表删 + 取色分支删净；345 取色器只能命名 5 把原版枪 |

### §8 生效判据（三步，可复跑）

1. **生效语料**：解两仓 `lua\entry\*.entry` 的 Priority（降序、缺省 10）+ 全部 `FileHooks.lua` 的 `SetupFileHook`（bishop 那份声明式表需单独解）→ 现值 **254 distinct replace / 218 distinct post / 21 loose**。被 replace 掉的 vanilla 正文**不算读者**。
2. **读者三类**：常用页 `Client.GetOption*("<path>")` / `OP_*` 的 `immediateUpdate`；高级页 `GetAdvancedOption("<key>")`（**可能间接引用**，如 `advOption = "topbar_m"`）；画质 / 音效类由引擎直读 config 字面量。
3. **引擎侧计数**：在 `x64\NS2.exe` 里数路径字面量。纯 lua 选项命中 0 是正常的（`advanced/topbar_*` / `CHUD_*` / `wd_*` / `isp_*` / `fogofwar_*` 全为 0）。

### §8.1 常用页 —— 345 独有 7 条

| 路径 | exe | 345lua | 344lua | 结论 |
|---|---|---|---|---|
| `graphics/low-latency` | 1 | 1 | 0 | **生效**（引擎直读，钉版保留这行） |
| `sound/voice-normalize` | 1 | 1 | 0 | **生效**（同上） |
| `graphics/display/upscaler` | 2 | 3 | 0 | **生效** |
| `graphics/display/upscaler_quality` | 1 | 1 | 0 | **生效** |
| `graphics/display/upscaling` | 0 | 1 | 0 | **生效**（lua push） |
| `graphics/display/upscaler_sharpness` | 0 | 1 | 0 | **生效**（同上，默认 `kUpscalerDefaultSharpness = 0.9`） |
| `isp_shift_enabled` | 0 | 9 | 0 | **生效**：读者是**官方 345** `ns2\lua\Commander_GhostStructure.lua` L520-523（四条 `Client.GetOptionBoolean` 与其余 `isp_*` 一并读取） |

超分这一组能活靠三件事同时成立：① `344Reforge/Globals.lua` L382-386 补 5 键（A2）；② **`Render.lua` 故意不钉**，跑 345 正文（53 处 upscaler 逻辑）；③ `MenuData.lua` 跑 345 正文（A4，55 处）。显卡 / 驱动不支持时由 `Client.GetSupportsUpscaling(technique)` 自己隐藏 —— vanilla 行为。
其余 125 个路径双侧都有 → **生效**。唯一 344 独有的是 `graphics/textureManagement`，345 引擎本来就不读 → P-18 建议不做。

### §8.2 高级页 —— 345 自带、我们没动的键

| 键 | optionPath | 现状 |
|---|---|---|
| `hiveresearchdisplay` | `CHUD_HiveResearchProgress` | **不生效**：两个 mod 版文件 + 全 mod 语料对该键 0 引用；数据源也断了（345 `AlienTeamInfo.lua` 的 5 个 `locationXHiveResearchProgress` 网络变量在 replace 版里不存在） |
| `weaponblips` | `CHUD_MarineWeaponBlips` | **生效且即时**：读者是 `344Reforge/MapBlip.lua` L395 → L400-429 `GetWeaponBlipColor`；`immediateUpdate` 调的正是 `MapBlip.UpdateWeaponBlipMode`。取色走写死的 **13 条**色板（L366-378），未收录的状态回落 `MapBlip.kCustomMarineColor` |
| `weaponblipscustom` + `weaponcolor_{rifle,shotgun,gl,hmg,flamethrower}` | `CHUD_MarineWeaponBlipsCustom` / `CHUD_WeaponColor_*` | **已摘除**（共 6 行 nil + 排序表删 1 行 + 删 `MapBlip` 的自定义取色分支）：345 的取色器只能命名 5 把原版枪，ns2.0 武器远超 5 把 → 命名不全的面板不如不要（§10） |
| `teamcooldowns` | `CHUD_TeamCooldowns` | **不生效**：**没人加载它**（344 无此文件，`CNBalance/ClientUI.lua` 的 `kShowOnTeam/kShowAsClass` 里也没有；喂数据的 `NetworkMessages_Client.lua` 也钉了 344） |
| `exoweaponbars` | `CHUD_ExoWeaponBars` | **已接线、待实测**：两道断点均已补 —— ① `CNBalance/ClientUI.lua` 的 `kShowAsClass["Exo"]` 由 9 条补到 10 条（引 `Client.lua:1619` 的 `PreLoadGUIScripts` 只按这张表 `Script.Load` + 建实例）；② `CNBalance/GUI/GUIAdvancedHUDBars.lua` 补 345 L13 的 `Script.Load("lua/GUIExoWeaponBars.lua")` 与 L261/264/325/387 的 `hideRight` 避让（+9/−3）；③ 显示门 + 爪条：`CNBalance/FileHooks.lua` 对 `lua/GUIExoWeaponBars.lua` 挂 **replace** → `CNBalance/GUI/GUIExoWeaponBars.lua` 是 345 正文的本地副本（已删原版 plasma 分支及其专用的 tick 刻度，故该件零 plasma 关键字），两处改写：`GetExoWeaponBarsHolder` **删掉 `Client.kHideViewModel` 判据**（高级选项 `drawviewmodel` 默认「全部显示」时也照样出条），只留 Exo / 存活 / `ExoWeaponHolder` / `exoweaponbars` 四门；`UpdateBar` 把原 plasma 分支换成 `Claw` —— 爪臂没有热/充能/药池任何数值状态（`Claw.lua` 只有私有的 `clawAttacking` 布尔，靠动画 tag 出伤害），故改取 `Shared.GetAnimationLength("models/marine/exosuit/exosuit_cm_view.model", "attack_l")`（模型里左臂只有这一段挥击序列，实测 0.8667 s；`attack_l_loop` 只是动画图状态名，序列不存在）作一个挥击周期的秒数，按住时条按 `1 - ((now - t0) % T) / T` 由 100% 滚到 0%（滚一圈 = 一次真实挥击），松手回满（灰白 0.72，`clawAttacking` 时转白）；换回枪械时 `fraction` / `percent` 触发重算，不会残留。起服实测 → 底账 §12.9 `exo-weaponbars-live` |

⇒ 教训：**「文件还在跑 345 正文」≠「功能生效」**，必须追到「谁创建这个 widget」—— 而且判据要**两道都查**（`kShowAsClass` 里有没有这个名字、加载方有没有 `Script.Load`），只看第二道会把 `exoweaponbars` 误判成死壳。仍不生效的 2 条与钉版无关（344 压根没该 HUD），**解钉也不会活** → **P-16**。
⇒ 折叠联动可用：`CreateAdvancedOptionPostInit_HideValues` 在 344 / 345 / 钉版三份 `menu2/AdvancedMenuData.lua` 的 L23 都存在，机制与正文版本无关。

### §8.3 高级页 —— 我们 post 进去的 9 条：**全部生效**（含雾 4 条）

| 分类 | 键 | 读者 | 现状 |
|---|---|---|---|
| HUD | `weaponDisplay`（`wd_enabled`） | `CNBalance/GUI/GUIUnitStatus.lua` L974 + `CNBalance/Player_Client.lua` L106 | **生效、即时**。345 的 `GetColorForWeapon` / `GetWeaponInfo` 是文件级 local → post 够不到，所以在两个 mod 文件里各带一份（与 A7 同机制） |
| 指挥 | `commWeaponDisplay`（`wd_comm_enabled`） | `GUIUnitStatus.lua` L975 → L1015-1018 | **生效、即时**（指挥看陆战兵弹夹条走这条） |
| 指挥 | `alienStructurePlacement`（`isp_alien_enabled`） | 官方 345 `Commander_GhostStructure.lua` L520 → L102；注册点 `344Reforge\AdvancedOptions.lua` **L64** | **生效**（选科技时重读） |
| 指挥 | `marineStructurePlacement`（`isp_marine_enabled_2`） | 同上 L521 → L124；注册点 **L65** | **生效** |
| 指挥 | `improvedRotationPlacement`（`isp_orientation_enabled`） | 同上 L523 → L371 吸角试探；注册点 **L66** | **生效** |
| 地图 | `fogOfWar`（`fogofwar_enabled`） | `GUIMinimap.kFogBlipsEnabled`（`GUI/GUIMinimap.lua:31` 加载期读 + L789 消费）；服务端 `MapBlipMixin.lua:60/101` | **生效、即时**：post **L84** 注册 + `hideValues = { false }`（L85）+ `immediateUpdate`（L90）→ `SyncFogOptions`；3 个子项随父项收放 |
| 地图 | `fogOfWarFadeout`（`fogofwar_fadeout_enabled`） | `MapBlip.kFogFadeoutEnabled`（`344Reforge/MapBlip.lua:20/492/616`） | **生效、即时**（post **L86**，`parent = "fogOfWar"`） |
| 地图 | `fogOfWarOpacity`（`fogofwar_opacity`） | `MapBlip.kFogTransparency`（`MapBlip.lua:18/490`） | **生效、即时**（post **L87**，slider 0-1 / 0.01 / 默认 0.8） |
| 地图 | `fogOfWarGrayness`（`fogofwar_grayness`） | `MapBlip.kFogGrayness`（`MapBlip.lua:19/476`） | **生效、即时**（post **L88**，slider 0-1 / 默认 0.75） |

雾这 4 条以前全死，是因为 345 的 6 个环节除 `FogOfWarEntity.lua`（344 无此文件）外都是钉版。解法不是解钉三个文件（那会连 CBM 一起带进来），而是把 `MapBlip` + `MapBlipMixin` 换成去 CBM 的 345 正文（底账 §3b）+ `GUIMinimap` 补门控。**入口几经改向**：4 条最早写成 `AddGameplayCheckbox` / `AddGameplaySlider` 进高级页地图栏、只靠 `GetAdvancedOption()` 拉取 → 只能重启（换图）生效；12-13 一度整块撤掉、把 345 原生 `fogOfWarGroup` 插回常用页；同日又按「还是放 Advanced 栏」改回高级页，并补上先前缺的那一环 —— `AdvancedMenuData` 的 `CreateCheckboxEntry` / `CreateSliderEntry` 会把 `option.immediateUpdate` 透传给控件（L155 / L187），`menu2/wrappers/Option.lua:98-99` 挂 `OnValueChanged`，所以 post 里给 4 个键挂同一个 `SyncFogOptions`（`GetAdvancedOption` 取值 → 写类字段）就能即时生效；折叠与隐藏仍由 `parent` + `hideValues = { false }` 负责（机制见 §8.2 末）。**唯一来源**：`344Reforge/AdvancedOptions.lua` + 排序表；常用页 `MenuData.lua` 对这 4 个 optionPath 零引用。23 条搬家（12→游戏、5→指挥、2→通用、4 准星→HUD）**不改变生效性**，只改 `category`。
`wd_*` 两条以前是死壳（读者在 345 `GUIUnitStatus.lua` 与 345 `Player_Client.lua` 的文件级 local 里），而 345 `GUIUnitStatus.lua` 另有 34 处 `GUI_SetIsVisible`，`NS2Utility.lua` 已钉 344（该函数为 nil）→ **不能换正文，只能 graft**。`isp_*` 三条则相反：逻辑在函数体内且依赖文件级 local → graft 不可行，走换正文。

### §8.4 三个容易误判的

- **`topbar_m` / `topbar_a` = 生效**：读者是 `hud2/topBar/GUIHudTopBarForLocalTeam.lua:36/38` 的 `advOption = "topbar_m"/"topbar_a"`（**间接引用**，纯 `GetAdvancedOption("topbar_m")` 字符串扫会误判成死），且 `CNBalance/ClientUI.lua` L79 + L233 preload 仍在 → widget 会被创建。
- **`crosshairscale` / `hudbars_m` / `hudbars_a` / `minimap` = 生效**，读者是 mod 自己的 HUD 文件。`crosshairscale` 的读者清单里含 `GUIExoWeaponBars.lua`，该件接线后已可达 → 现在算数。
- 判定一律以「至少有一个可达读者」为准。

### §8.5 汇总

- **生效**：常用页 **132/132** 路径（含 345 新增的 `low-latency`、`voice-normalize`、整套超分与 `isp_shift_enabled`）；高级页 344 原生 70 键 + `topbar_m/a` + `castermode` + 底账 §3b 复活的 `weaponblips` + §8.3 复活的 9 项（2 条 `wd_*` + 3 条 `isp_*` + 4 条雾）+ §8.2 接线的 1 项（`exoweaponbars`）。颜色自定义 6 键与两条死壳 HUD 键已摘除。
- **不生效（2 条，已于 12-12 按 P-16 隐藏）**：`hiveresearchdisplay` / `teamcooldowns`，死因只有一类 —— 345 独有 HUD widget 从未被创建。`exoweaponbars` 起服实测前不算闭合 → 底账 §12.9。
- 处置进度：**P-16 隐藏 ✅ / P-19 补 `sv_fog` ✅ / P-17 与 P-24 汉化 ✅**；P-18 建议不做；P-20 未勾（本轮已说明内容）。
- 反向一条：344 独有的 `graphics/textureManagement`（GPU 显存档）被 345 删了，exe 字面量 0 → 345 引擎本来就不读，不补。
- 「常用页摘了 12 项」要按 §8.1 读：**12 行 / 11 个 distinct 键**（有一条 `isp_*` 占两行），其中 **9 条搬到高级页且全部真生效**，只有 2 条（双臂开火同步）是真死；#17 已接线生效（两道断点都在 ns2.0 层、与钉版无关）。

### §10 余下的四条

- **「通用」是新建分类**：`advancedOptionsCategoryLocale` 里没登记的分类会让 `AddAdvancedOptionEntry()` 打 `Warning: Adding new category, locale is unlikely.` 且解析不到译文 → 必须三处一起加。**跨仓依赖**：`ADVANCED_CATEGORY_GENERAL` 的 en/zh 只在 Booting 仓 → 只装 ns2.0 不装 Booting 时该栏显示原始键名（与「游戏」「指挥」既有行为一致）。
- **已摘除的菜单入口**：`dualMinigunFiringSync`（`ExoA_duallock_mini_enabled`）、`dualPlasmaLauncherFiringSync`（`ExoA_duallock_PL_enabled`）—— 只删菜单入口（`AdvancedOptions.lua` 2 行 + 排序表 2 行），底层客户端选项没动；两仓 + 工坊 8906 个 lua 里对 `FIRING_SYNC` 0 命中。颜色自定义 6 键同批摘除，三处同步：post 6 行 nil + 排序表删 1 行 + `344Reforge/MapBlip.lua` 删自定义取色分支。
- **测试库 295 另有 9 个迁移前的裸路径旧件**（如 `CNBalance\AdvancedOptions.lua`）：295 的 14 个 FileHooks 里无一条指向这些路径 → 不在 VFS 覆盖位上，不加载，是死件 → P-8。
- 两条 dual 的 label / tooltip 键（`DUAL_MINIGUN_FIRING_SYNC` / `OPTION_DUAL_PLASMA_LAUNCHER_FIRING_SYNC`）两个发布库里都没有 en/zh 串；同批 `WEAPON_DISPLAY` / `COMM_WEAPON_DISPLAY` 也一样没译 → P-17。
  **12-12 复核更正**：这 4 个键官方 `zhCN.txt` 本身就有（`WEAPON_DISPLAY` L3917 / `COMM_WEAPON_DISPLAY` L743 / `DUAL_MINIGUN_FIRING_SYNC` L971 / `OPTION_DUAL_PLASMA_LAUNCHER_FIRING_SYNC` L2160），缺的只是本地化注入层；且两个 dual 菜单入口已摘除，无需再译。实际补进 `CNBooting\Locale.lua` 的是官方 gamestrings 全缺的那批：21 个语言名 + `TAA` / `FXAA` + `SERVERBROWSER_CREATE_BOT_DIFFICULTY` / `_AUTO` / `_RUTHLESS`，以及 P-24 的 `ADVANCED_OPTION_WEAPON_BLIPS*`。

---

## 玩家向 UI 条目（U 编号，承 balance 栏更新清单）

> `U` 编号与 [`balance.md`](balance.md) 的 NS2.0 更新清单是同一套：HUD / 地图 / 世界显示类的玩家向条目记在这里，平衡栏只留指针。
> 实现落点一律以 Balance 仓 `output\` 为根；开关类条目的读者与生效性在下面「19 个 345 新键」按原编号维护，本节不复制判据。

| U | 玩家向 | 实现落点 | 本栏锚点 |
|---|---|---|---|
| U07 | 机甲武器条：显示左右手武器与过热，可用高级选项关闭 | `lua\CNBalance\GUI\GUIExoWeaponBars.lua` · `GUIAdvancedHUDBars.lua` | §8.2 / #17 `exoweaponbars` |
| U10 | 准星指向武器时显示该武器的剩余弹匣条，并按武器类型着色 | `lua\CNBalance\GUI\GUIUnitStatus.lua` · `Player_Client.lua` | §8.3 / #1 `wd_enabled` · #2 `wd_comm_enabled` |
| U11 | 小地图可关掉迷雾图标 | `lua\CNBalance\GUI\GUIMinimap.lua` + 高级页 `lua\CNBalance\344Reforge\AdvancedOptions.lua`（post，`SyncFogOptions`）+ `menu2\AdvancedMenuData.lua` 排序表 | §8.3 / D #9 `fogofwar_enabled`（4 条全在高级页地图栏） |
| U12 | 地上的落地武器按类型着色，一眼分清 | `lua\CNBalance\Player_Client.lua` | 本节（`GetColorForWeapon` 随 `wd_enabled` 链 graft） |

## 待你点选

规则照旧：勾了才动，回复编号即可。

| # | 项 | 成本 | 需要服务端 | 需要新素材 | 我的推荐 |
|---|---|---|---|---|---|
| 1 | C5 `GetOpenUpdateInterval` 省电更新门 | 4 行 | 否 | 否 | ✅ **已落地 12-12**（`GetOpenUpdateInterval` 一处 helper、`SetMouseVisible` 与 `SendKeyEvent` 两处赋值；打开且鼠标隐藏时 `GUIManager.kUpdateInterval` = 0.04，关闭态 0.2 不动） |
| 2 | C2 结算页折线图悬浮说明 | 6 行 | 否 | 否 | ✅ **已落地 12-12**（`presGraphText.tooltip` + `presGraph.graphBackground.tooltip`，命中分支并入 `UpdateRowHighlight`，未引入 345 的 `toolTipCards` 状态面） |
| 3 | C3 记分板指挥 / 上任指挥段位徽章 | 30 行 | 否 | 否（本体自带） | ✖ **不做**（见下方定稿） |
| 4 | C4 记分板升级 / 科技图标带 | 60 行 | 否 | 否 | ✖ **不做**（见下方定稿） |
| 5 | C1 结算页 tech log 段位徽章（换掉 EAL 门） | 18 行 | 否 | 否 | ✅ **已落地 12-12**：实测该徽章早已存在于 `GUIGameEndStats.lua` L853-888，用自有图集 `ui/skill_tier_icons.dds` + `textureIndex = skillTier + 10`，门只有 `if commander then`（state 来自 `DIPS_MarineCommID`/`DIPS_AlienCommID`），**不需要**改用 345 的 `ComSkillBadges.dds` |
| 6 | C6 `SetScaledFont` 字号自适应 | 逐处替换 | 否 | 否 | 不做，除非你反馈记分板字糊 |
| 7 | C7 345 悬浮详情 | — | — | — | 不做（与社区 rank 覆写链冲突） |
| 8 | EAL / TSS / TOP PLAYERS 三块 | 大 | **是**（要补注册消息） | 是 | 已定档不做，列在此处只为口径完整 |

> **12-12 定稿（记分板口径）**：记分板后续一律改我们自己的 `NS2-Community-Booting\output\lua\CNCommunityRank\GUIScoreboard.lua`（钩子 `CNCommunityRank\FileHooks.lua:8`），不引官方 345 版，也不做「同功能双份」。C3 与 C4 因此不作；如需段位/图标信息，加在我们自己的板上而不是官方板上。

## 改动落点与收尾

| 动作 | 文件 |
|---|---|
| 结算页任何改动 | `NS2-Community-Booting\output\lua\CNLocalize\GUIGameEndStats.lua`（⚠ 底账标 `MM`，改动前必须重取基线） |
| 记分板任何改动 | `NS2-Community-Booting\output\lua\CNCommunityRank\GUIScoreboard.lua`，钩子在 `CNCommunityRank\FileHooks.lua:8` |
| 悬浮文案增栏 | `NS2-Community-Booting\output\lua\shine\extensions\communityrank\client.lua`（不是正文） |
| 中文文案键 | `CNBooting\Locale.lua`，`kTranslateMessage`（中）与 `kLocales`（英）**两区都要加** |

收尾照底账口径：CRLF 无 BOM（`CR 计数 == LF 计数`）→ 逐文件同步测试库 2950556522 并验 MD5 → 底账回写（`.qoder\docs` 不进包、不需要同步 295）。生效条件：lua 改动要重启服务器或换图。
