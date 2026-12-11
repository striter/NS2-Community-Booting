# booting 栏（`[CN] Community Booting` 的 12 个面）

> 本栏管 **Booting 仓** `D:\Collaborate\NS2-Community-Booting\output\lua\` 的一切：汉化、HUD 文案、记分板与结算页、徽章、
> 语音菜单、播放器、Shine 命令、启动链。Balance 仓在 [`balance.md`](balance.md)，跨仓的 bot 层在
> [`bot.md`](bot.md)，验收与规程在 [`acceptance-and-process.md`](acceptance-and-process.md)。
> 章节编号 `§11-D-3` / `Q-N` 一律不重编，跨文档引用按编号解析。

## 1. 十二个面（`output\lua\` 实测）

| 面 | 目录 | 职责 | 现值看哪 |
|---|---|---|---|
| 启动与地图 | `CNBooting\` | 地图轮换、徽章两件、练习模式投票、开局流程 | §2.1 / §2.5，`VotingSwitchPracticeMode.lua` 见 [`bot.md`](bot.md)「bot 人数控制链路」 |
| 汉化 | `CNLocalize\` | 字符串、菜单分类名、结算页、HUD 文案 | §2.1 结算页、§2.2 兜底钩、§2.3 文案 |
| ELO 计分 | `CNCommunityRank\` | 记分板、名片、死亡提示 | §2.1 两件 |
| bot 补丁 | `CNBot\` | **已整层退役**（文件全删） | §2.6、§4.4 |
| 修 bug | `CNBugFixing\` | 原版 bug 的 post 补丁（8 条字面 / 7 条活 / 1 条整行注释） | [`344Reforge-README.md`](344Reforge-README.md) §12.3 |
| 美术资源 | `CNArtRes\` | 1 条 post（`Booting.lua`） | 同上 |
| 语音 | `CNVoices\` | 语音需求菜单；1 replace + 7 post | §2.1 `GUIRequestMenu.lua` |
| 播放器 | `CNExoBoombox\` | 8 条 post、Priority **−10**（两仓 Priority 表里唯一负值 → 最后注册） | skill `cnboombox-add-track` |
| 观察者 | `CNSpectator\` | **entry 与 FileHooks 已删**，只剩 `Spectator.lua`(20084B) + `TinymanSpectatorMode.lua`(909B) 两份死正文 | §4.3 |
| Shine 插件 | `shine\` | bot 人数指令、Bishop 薄桥（`extensions\botmanager\{server,shared}.lua`）—— **机制全文归 bot 栏**，本栏只留文件面 | §2.4 + [`bot.md`](bot.md) |
| 共享库 | `libs\` | 第三方库，不进平衡面 | — |
| entry | `entry\` | 各面挂载入口（8 条；已删 `CNBot` / `CNHumanTweaks` / `CNSpectator`） | §2.6、§4.3 |

## 2. 本仓逐件账

### 2.1 结算页、记分板、名片与语音需求菜单（六件，全在 Booting）

结算页整面改造（单件最大改动）；记分板补「玩家中途退出后 `player` 为 nil」的崩溃守卫；死亡提示与称号卡、语音需求菜单、
徽章面板的显示微调。

| 件 | +/− | 现态 |
|---|---|---|
| `CNLocalize\GUIGameEndStats.lua` | **+346 / −16** | 状态 **`MM`**（add 后又改过，**commit 前必须重打**） |
| `CNCommunityRank\GUIScoreboard.lua` | **+9 / −6** | Q-2 的 nil 守卫 |
| `CNCommunityRank\CallingCards\DeathMessage_Client.lua` | **+9 / −5** | 待发布件 |
| `CNVoices\GUIRequestMenu.lua` | **+27 / −12** | 待发布件 |
| `CNBooting\Badges_Client.lua` | **+26 / −10** | 待发布件 |
| `CNBooting\Badges_Server.lua` | **+4 / −4** | 待发布件 |

### 2.2 HUD 弹药条那条钩：**保留不删**

- `lua\CNLocalize\GUIUnitStatus.lua` —— 344 版 **957 行 / 36,923B / md5 `6408092A`**（与 HEAD、落盘库 `2707698282` 逐字节相同），
  `Booting.lua:134` 的 `replace` 保持 —— 两仓同装时被 Balance 那条压死（`CNBalance` Priority 0 晚于 `CNLocalize` 的 49 注册），
  **只装 Booting 不装 Balance 时它就是唯一正文**。
- 它**不含** `wd_*` 弹药条与 `wd_enabled` / `wd_comm_enabled` 开关（选项本身由 Balance 的 MenuData 注册）；
  它保留 345 的「敌人不显示血/甲条」判定，Balance 版已注释掉 → 敌人血条这一处观感不同，属既定取向。
- **不能删也不能合并**：`CNBalance\GUI\GUIUnitStatus.lua`（1,073 行，Balance 侧严格超集）住在 Balance 包里，
  「只装 Booting」时它根本不存在，VFS 没有跳包回退 → 删掉就回落 345 原版 HUD。

### 2.3 菜单文案与分类名

- `lua\CNLocalize\CNStringsMenu.lua` —— **+7 / −0**（新分类名汉化；Balance 高级页三栏分类名 en+zh 的唯一来源 → §4.2）
- `lua\CNLocalize\CNStrings.lua` —— **+66 / −1**

### 2.4 shine botmanager 两件（bot 人数指令的落点文件）

**归属**：`sh_maxbots` / `!maxbots` / 投票切练习模式 / `sv_rookieonly` → bishop `botManager.manage` 这条链路
—— **整条账在 bot 栏** [`bot.md`](bot.md)「bot 人数控制链路」；本栏只留 Booting 仓这两件的文件面。

| 件 | +/− | 现值 |
|---|---|---|
| `lua\shine\extensions\botmanager\server.lua` | **+72 / −3** | **8,905B / 242 行 / md5 `BB11C006733355010509578D78624571`**，BOOT ↔ 295 同哈希 |
| `lua\shine\extensions\botmanager\shared.lua` | **+29 / −4** | **2,965B / 87 行 / `DF582216…`**；⚠ 未定档：295 这份与落盘库 `2707698282` 的 1,727B 已发布版不同 → 服务端一致性检查会**整层禁用**该 mod |

### 2.5 启动链与地图循环

- `lua\CNLocalize\Booting.lua` —— **+62 / −0**
- `lua\CNBooting\MapCycle.lua` —— **+7 / −3**（目录迁移适配件：`MapCycle.lua` 344 在 `ns2\lua`、345 迁到 `core\lua`；
  钩子目标串 `lua/MapCycle.lua` 不用改，机制同底账 §12.4 那两件 mixin）

### 2.6 退役与清理

- **12 件纯删除（−636 行）**：`lua\CNBot\{BotAim −33, Clog −3, FileHooks −4, PlayerBot_Server −109, Web −3}.lua` +
  `lua\entry\CNBot.entry −4`；`lua\CNHumanTweaks\{DigestMixin −102, FileHooks −2, GMSBGameModeFilters −367}.lua` +
  `lua\entry\CNHumanTweaks.entry −4`；`lua\CNSpectator\FileHooks.lua −1` + `lua\entry\CNSpectator.entry −4`
- **配置**：`.gitignore`（仓根，非工坊面）**+2 / −0**
- 另有 `AD` 1 件（`CNHumanTweaks\FogOfWarEntity.lua`，只活在索引里 → `git diff HEAD` 对它零输出）

## 3. 逐件总表（25 件：13 更新 + 12 纯删除）

| 件（相对 `output\`，除首条） | +/− | 归属 |
|---|---|---|
| `.gitignore`（仓根） | +2 / −0 | `!.qoder/skills/**/scripts/*.ps1` 那两条 → 决定 `.qoder` 件是 `??` 而非被忽略 |
| `CNLocalize\GUIGameEndStats.lua` | **+346 / −16** | 结算页改造；⚠ 状态 **`MM`**，**commit 前必须重打** |
| `CNLocalize\CNStrings.lua` | +66 / −1 | 分类名汉化 |
| `CNLocalize\Booting.lua` | +62 / −0 | §2.5 |
| `CNVoices\GUIRequestMenu.lua` | +27 / −12 | 待发布件 |
| `CNBooting\Badges_Client.lua` | +26 / −10 | 待发布件 |
| `shine\extensions\botmanager\server.lua` | **+72 / −3** | bot 栏「bot 人数控制链路」；终态 **8,905B / 242 行 / md5 `BB11C006…`**，BOOT ↔ 295 同哈希 |
| `shine\extensions\botmanager\shared.lua` | +29 / −4 | 同上（⚠ 未定档，见 §2.4） |
| `CNCommunityRank\GUIScoreboard.lua` | +9 / −6 | Q-2 的 nil 守卫 |
| `CNCommunityRank\CallingCards\DeathMessage_Client.lua` | +9 / −5 | 待发布件 |
| `CNBooting\MapCycle.lua` | +7 / −3 | 目录迁移件 |
| `CNLocalize\CNStringsMenu.lua` | +7 / −0 | 分类名 |
| `CNBooting\Badges_Server.lua` | +4 / −4 | 待发布件 |
| **12 件纯删除** | **−636** | 见 §2.6 |

小计 **+666 / −700**：更新 **13** 件 **+666 / −64**，纯删除 **12** 件 **−636** ✓

**git 口径**：mod 面 numstat **25** 条、status **27** 条已跟踪项（差的 2 = `AD` 的 `FogOfWarEntity.lua` 与目录级项）；
加上 Rider 元数据 `.idea\indexLayout.xml`（4/3，不计入 mod 面）→ 全仓 numstat **26** 条、status **28** 条（含 `?? .qoder/`）。
未跟踪 **27** 件 = `.qoder\docs\` 8 件 + `.qoder\skills\` 19 件，**不进包**。

## 4. 已结案命题（结论面，编号不重编）

### 4.1 Q-7 `CNLocalize\GUIUnitStatus.lua` 的去留 —— **保留**

- 三方 diff 已核：那份正文 = 344 版 957 行（HEAD blob `7c115e8` 是 35,966B 纯 LF，差值全是行尾）；
  与 `CNBalance\GUI\GUIUnitStatus.lua`（1,073 行）逐 hunk 比对，Balance 是**严格超集**（多 `AddWeaponClipBar` /
  `UpdateWeaponClipBar` 共 89 行、`kClipBarWidth/Height`、3 个新枪色、`wd_enabled` / `wd_comm_enabled`、
  Marine 看地面 Weapon、`showName` 敌人过滤）⇒ **两仓同装时删它零行为变化**。
- 为什么仍保留：`CNBalance\GUI\GUIUnitStatus.lua` 住在 Balance 包（`3673681380` 的 `CNBalance.entry`，Priority 1）→
  「只装 Booting」的服务器上这个文件不存在，VFS 也没有跳包回退，那时 Booting 这条 `replace` 就是唯一正文。
  「合并进 344 / 345Base」对这批人无效（`344Reforge\` 同样只在 Balance 包里，且两仓同装时会被 ns2.0 层那条 replace 压住）。
- 三条可选路线里**现状走第一条**：保留 344 版替身（代价 = 多维护一份 957 行副本）；
  「删掉 + 接受回落」曾试过并按意见回滚；「与 Balance 同源」要跳包复制 1,073 行、不建议。
- 那句「`GUI_SetIsVisible` 缺定义会崩」不成立：31 处调用本来就吃 345 `ns2\lua\NS2Utility.lua:18` 的全局版，
  把全局逐字复制成 file-local 是净值 0 → 那 +9 / −0 已丢弃，文件回到与 HEAD 逐字节相同。风险：无。

### 4.2 Q-8 `CNLocalize\CNStringsMenu.lua` 同批发布 —— **耦合单向，Booting 可单发**

三条判据：① **跨仓钩子正文 = 0**（两仓全部 FileHooks / entry 的 `SetupFileHook` 目标正文，没有一条指向只在另一个仓存在的路径）；
② 待发文件零 Balance 侧标记（对 15 件扫 `CNBalance/`、`344Reforge`、`bishop`、`isp_`、`wd_`、`ResumeIfStopped`、
`kFogPlayerBlipLifetime`、`GetEntitiesInSightRect`、`kMinimapBlipType`、`GhostStructure` → 0 命中）；
③ Balance 落盘库里根本没有 344 钉版层（`344Reforge\` repo **181** / pub **0**）→ Booting 单发时
它依赖的还是旧版，旧版自洽。

⇒ 风险方向是**反的**：Balance 单发才会让高级页「通用 / 指挥 / 游戏」三栏露原始键名（分类名 en+zh 的唯一来源是 Booting 的
`CNStringsMenu.lua`）。定档：**Balance 若发，Booting 必须同批或更早；Booting 可单独先发**。唯一致命耦合是 shine
`botmanager/{server,shared}.lua` 引用了 `BotTeamController` —— 而该件我们**故意不钩** → 两侧都是 345 正文，与 Balance 发不发无关。

### 4.3 Q-13 两仓同名 `lua\entry\CNSpectator.entry` 冲突 —— **已删件结案**

- 冲突机理：Balance 那份 82B / `546D8F41` 指向 `lua/CNTiny/FileHooks.lua`（Priority 500），Booting 那份 87B / `8172F3EA`
  指向自己的 `FileHooks.lua`（正文只有一行被注释的 hook）→ VFS 只认先挂载那份，Balance 赢时 `CNTiny` 的 15 条 post 会重复注册。
  测试库 295 是合并目录、只留一份，**这个缺陷在测试库里天然看不见**。
- 现态：删 **3 个**发布库件 —— Balance `output\lua\entry\CNSpectator.entry`、Booting `output\lua\entry\CNSpectator.entry`、
  Booting `output\lua\CNSpectator\FileHooks.lua`；**保留** Booting 的 `Spectator.lua`(20084B) 与 `TinymanSpectatorMode.lua`(909B)
  两份正文（现无挂载 = 死正文；日后复活该层需重建 entry + FileHooks，原钩子行在被删的 `FileHooks.lua:1`，git 历史可取）。
  295 侧已同步删除同名两件。
- ⚠ 两个落盘库未动 → 各带一份 `lua\entry\CNSpectator.entry`，Booting 落盘库还多一个 `CNSpectator\FileHooks.lua`；
  **手工上传时自行拉清**。

### 4.4 Q-15 `CNHumanTweaks` 层退役 —— **整层已退役，删除即合并**

- 现态：Booting 仓 `output\lua\CNHumanTweaks\{DigestMixin, FileHooks, FogOfWarEntity}.lua` + `output\lua\entry\CNHumanTweaks.entry`
  + 空目录全删，295 同批删并验不存在。
- 为什么不需要搬正文：那两条 post 的效果在 Balance 仓已完整存在 —— `lua/DigestMixin.lua` 被 `344Reforge\FileHooks.lua:268`
  以 **replace** 钉 `344Reforge\DigestMixin.lua`（**2645B / md5 `2D9572C1`**，与被删那份逐字节相同）；
  `lua/FogOfWarEntity.lua` 的 lifetime 同值重声明在 `344Reforge\MapBlipMixin.lua:18-19`，而该件的加载入口本就是
  `344Reforge\MapBlipMixin.lua:15` 的 `Script.Load`（345 独占件，从来不需要 FileHooks）。
- 删后复核：`lua/digestmixin.lua` 命中 1 条（就是上面那条 replace）、`lua/fogofwarentity.lua` 命中 **0** 条；
  两仓对 `CNHumanTweaks` 只剩 `344Reforge\FileHooks.lua:263` 一句注释 → **零断链**。
- 唯一暴露面：「只装 Booting、不装 Balance」时消化回到 345 的 `2`、雾 blip 回到 `1`。行为代价：无。

### 4.5 Q-16 字体回退层那 80 件资产 —— **不入库；4 份孤儿 lua 已删**

- 那 80 件（**61,455,374B**）= BMFont 位图字库的图集页 + 描述文件（27 `.fnt` + 49 `.png` + 4 `.dds`），
  按 family：`AgencyFB` 32 件 / `Arial` 18 / `AgencyFBExtendedBold` 3 / `NotoSansSC` 2（`NotoSansSC_distfield.png` 单件 5,365,174B）
  / `Stamp` 9 / `MicrogrammaD*Ext` 15 / `AgencyFBBold` 3 —— 是 `ns2-bitmap-font-outline` 那条技能的中间产物。
  295 侧整目录 85 件 / 70,394,544B，减去与发布库逐字节相同的 5 件 → 295-only 恰好 80 件。
- 现态：这 80 件**不入 Booting 仓**（发布库与落盘库从来不带到玩家的只有那 5 件 / 8,939,170B）；295 侧那 80 件不追删
  （按「多资源不关心、每次都清理」口径）。4 份孤儿 lua 已双侧删除（删前同哈希）：`FontFallback.lua` 1082B `1C047904` /
  `FontGlobals.lua` 2352B `C1301DC9` / `GUIAssets.lua` 1086B `B60AA06C` / `GUIMenuCategoryDisplayBoxEntry.lua` 1125B `BC7F778F`。
  删前引用面复核：全树对这 4 个名字只有 2 处 `GUIAssets`，实读都不是引用我们那份（`InsightFont.lua:1` 是注释；
  `Booting.lua:171` 的 `SetupFileHook("lua/GUIAssets.lua", "lua/CNLocalize/InsightFont.lua", "post")` 目标是原版）。
- **服役中的字体链一律未动**：`CNLocalize\InsightFont.lua`（把 `Fonts.kInsight` 指到 `fontsOverride/insight.fnt`，带
  `GetFileExists` 守卫）与 `fontsOverride\` 那 5 件 / 8,939,170B 原样保留，发布库与落盘库逐字节相同。
- ⚠ 方法论：内置 `Grep` 的「0 命中」**一律不能当「不存在」的证据**（带目录前缀、甚至最普通的 `include_pattern = "*.lua"`
  都出现过假阴性），凡「0 引用」结论都要用 `Select-String` 复跑；它给出的**命中行**可信。

## 5. 配套锚点（本栏不复制正文）

| 主题 | 位置 | 一句话 |
|---|---|---|
| 三库对账口径 | 底账 §11-D + skill `ns2-mod-workflow` §1 | `output` ↔ 落盘库 ↔ 295 的件数 / 字节 / differ 账；落盘库 `2707698282` 只读、测试库 `2950556522` 默认同步 |
| 两仓钩子面横截面 | [`344Reforge-README.md`](344Reforge-README.md) §12.3 | BOOT 逐件钩子数：`CNBooting` 17/17、`CNBugFixing` 8/7、`CNCommunityRank` 14/14、`CNExoBoombox` 8/8、`CNVoices` 8/8 |
| 未闭合项 | 底账 §12.9（非 bot 项）+ [`bot.md`](bot.md)「底账 §12.9 里的 bot 项」 | `clog-ishealable-override-drop`、`cnrank-scoreboard-nil-live` 在底账；`cnbot-aim-merge`、`bishop-botmanager-manage` 已搬 bot 栏 |
| 工坊三库路径 | skill `ns2-mod-workflow` | 发布库是唯一源；落盘库只读；295 逐文件同步 |
