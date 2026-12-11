# balance 栏（Balance 仓 / `CNBalance`）

> 本栏管 Balance 仓 `D:\Collaborate\NS2-Community-Balance\output\lua\CNBalance\`：344 钉版层（179 replace + 1 post）、
> 344Reforge 里的 345 雾两份、ns2.0 增量层（59 replace + 173 post）、bots 的 loose 与钉版正文、bishop 152 件，以及表现层。
> 总纲见 [`README.md`](README.md)；Booting 侧 → [`booting.md`](booting.md)；
> bot 覆盖档 → [`bot.md`](bot.md)；工具 / 流程面 → [`acceptance-and-process.md`](acceptance-and-process.md)。

## 本栏两份文件

| 面 | 文件 | 管什么 | 什么时候查 |
|---|---|---|---|
| **底账** | [`344Reforge-README.md`](344Reforge-README.md)（675 行 / 86,708B） | 344Reforge 层的全量底账：§1 权威源与路径 · §2 生效链路 · §3 已钉内容（§3b = 345 雾正文两份）· §4 锚点表（A 有意偏离 / B 行为差异 / C 已排除 / D–G 已撤销的钉版）· §5 验收索引（→ 工具面）· §6 待勾选提案 P-1…P-29 · §7 变更规程（→ 工具面）· §8 选项生效性（正文 → QoL 栏，此处留 stub）· §9 CBM 暴露面（§9.4 Bishop 权威）· §10 分类布局（同上）· §11 发布前检查表 · §12 回归总账 | 动 `344Reforge\` 钉版正文、replace 注册、判断某个 345 文件该不该钉、查回归分桶与未闭合项时 |
| **平衡面** | [`345-balance-keys-reference.md`](345-balance-keys-reference.md)（557 行 / 52,178B） | 345 新增键参考总表：§1 Balance 三文件（169 新键 + 75 项同键改值 + `收纳 0` 硬判据）· §2 `kMinimapBlipType` 16 个新成员 · §3 `kTechId` 44 个（注册 0）· §4 entityname 10 个玩法实体（4.1 例外登记 / 4.2 反向 10 个）· §5 复跑口径 · §6 命中后判定四步 · §7 平衡候选分层（7.1 分层 / 7.2 勾选表 46 条 / 7.3 A02 `Entity.lua` 实测） | 动 `kTechId` / Balance 常量 / blip id，或要判断某个 345 新增名能不能用时 |

**不在本栏**：QoL 面（结算页 / 记分板 / **Options 与高级页开关**，底账 §8 · §10 的原件都在那边）→
[`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md)；`lua\bots\` 的覆盖档 → [`bot.md`](bot.md)；
Booting 仓的汉化 / 结算页改造 / 徽章 / 语音 / Shine 命令 → [`booting.md`](booting.md)。

## NS2.0 更新清单（玩家向，U 编号）

> 本节只写**玩家能感觉到的变化**，每条一个 `U` 编号；编号与台账的 `A*` / `P-*` / `Q-*` / `C*` 分开，永不重用。
> 三列分工：玩家向 = 对外文案的唯一出处；实现落点 = Balance 仓 `output\` 下的文件；台账锚点 = 技术判据所在的既有编号（标「本节」者表示该条没有独立锚点，实现判据就在本节与代码里）。
> 新增条目一律追加在组末，不重编；撤销的条目保留编号并在玩家向一列标「已撤销」。
> **HUD / 地图 / 世界显示类条目（U07、U10–U12）不在本表**：它们在 [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md) 的「玩家向 UI 条目」维护，编号沿用、本表只留指针。

### 科技树与购买

| U | 玩家向 | 实现落点 | 台账锚点 |
|---|---|---|---|
| U01 | 轻机枪改为「军事协议」自带的免费主武器，不再单独计价售卖 | `lua\CNBalance\MarineTeam.lua` · `Balance.lua` · `Player.lua` | 本节 |
| U02 | 新被动「战斗背心」：补给站建成后，步枪 / 轻机枪 / 冲锋枪各多一个备用弹匣 | `lua\CNBalance\Weapons\Marine\ClipWeapon.lua` · `lua\Combat\SubMachineGun.lua` · `LightMachineGun.lua` | 本节 |
| U03 | 爆炸补给站第四个按钮改为「集束爆燃装药」 | `lua\CNBalance\Structures\Marine\CommandStation.lua` | 本节 |
| U04 | 清理四个废弃科技项，科技树对应格子腾空 | `lua\CNBalance\TechTreeConstants.lua` · `TechData.lua` · `MarineTechMap.lua` | `345-balance-keys-reference.md §3` |

### 机甲

| U | 玩家向 | 实现落点 | 台账锚点 |
|---|---|---|---|
| U05 | 双持重机枪单发 12 点、双持 10 点；双手电磁炮可同时蓄力开火 | `lua\CNBalance\Balance.lua` · `lua\CNBalance\Weapons\Marine\Railgun.lua` | `344Reforge-README.md §11-B Q-19` |
| U06 | 实验室买机甲时大图右移，不再压住说明文字 | `lua\CNBalance\GUI\GUIMarineBuyMenu.lua` | 本节 |

### 图标与大图

| U | 玩家向 | 实现落点 | 台账锚点 |
|---|---|---|---|
| U08 | 科技树图标重绘：轻机枪与战斗背心各用独立图标 | `output\ui\buildmenu.dds` · `lua\CNBalance\TechTreeButtons.lua` | `344Reforge-README.md §12.7` |
| U09 | 强化装甲库购买大图换用官方素材 | `output\ui\buymenu_marine\armory_bigicons.dds` | `344Reforge-README.md §6 P-3` |

### 机器人

| U | 玩家向 | 实现落点 | 台账锚点 |
|---|---|---|---|
| U13 | 机器人强度随局势自动升降，最低 2 档 | `lua\bots\TeamBrain.lua` · `lua\CNBalance\Balance.lua` | [`bot.md`](bot.md) 改 bot 的三条落点判据 |
| U14 | 机器人枪法重新标定为 8 档，刺蜂与近战明显更收敛 | `lua\bots\BotAim.lua` | `344Reforge-README.md §11-B Q-17` |
| U15 | 异形机器人队伍会集体推进，不再围着领队原地转 | `lua\bishop\alien\AlienObjectives_Pack.lua` | [`bot.md`](bot.md) |
| U16 | 陆战机器人买枪不会再因为找不到建筑而卡住 | `lua\bishop\marine\soldier\SoldierObjectives_BuyWeapon.lua` | [`bot.md`](bot.md) |
| U17 | 旧版 bot 移动层整体移除，由 bishop 层接手 | `lua\bishop\global\BotMotion.lua`（删除） | `344Reforge-README.md §4-A8` |

### 稳定性与底层

| U | 玩家向 | 实现落点 | 台账锚点 |
|---|---|---|---|
| U18 | 修复指挥官机器人断线后，下一任登录卡在蜂巢反复重试 | `lua\CNBalance\NS2Gamerules.lua` | `344Reforge-README.md §4-A11` |
| U19 | 修复机器人工厂在迷雾里误判位置、无法建造 | `lua\CNBalance\Structures\Marine\RoboticsFactory.lua` | `344Reforge-README.md §6 P-20` |
| U20 | 电磁炮的辅助瞄准不再吸附到隧道口 | `lua\CNBalance\Structures\Alien\TunnelEntrance.lua` | 本节 |
| U21 | 回合统计上报链路补齐 | `lua\CNBalance\ServerStats.lua` | `344Reforge-README.md §4-G` |
| U22 | 数值与行为整体回到 344 基线（179 处钉版） | `lua\CNBalance\344Reforge\`（179 replace + 1 post） | `344Reforge-README.md §3` |

## 读写约定

- **名单只在本栏维护**：entityname / `kTechId` / `kMinimapBlipType` / Balance 键的完整名单与逐个引用点，只写进
  [`345-balance-keys-reference.md`](345-balance-keys-reference.md) 的 §2 / §3 / §4；别处不列名、不重复核验，确需点名时用**英文原名**。
- **一个事实只写一处**：钉版正文与判据写本栏底账；Booting 侧文件账进 `booting.md`；bot 覆盖档与人数链路进 `bot.md`；
  选项开关的读者与生效性、高级页分类与类内顺序进 `qol-endscreen-scoreboard.md`（底账 §8 · §10 只留同号 stub）。
- 8 份 md 一律并排在 `docs\` 下（不建子目录）：底账 `344Reforge-README.md`、平衡面 `345-balance-keys-reference.md`、
  QoL `qol-endscreen-scoreboard.md`、Booting `booting.md`、bot `bot.md`、工具面 `acceptance-and-process.md`、总纲 `README.md`。
- 本栏两份 + `qol-endscreen-scoreboard.md` + `README.md` + `booting.md` + `bot.md` + `acceptance-and-process.md`
  统一 **CRLF、无 BOM、无 U+FFFD**；改完按字节核 CR==LF 与 md5。
