# 345 → 344 → CN / NS2.0

> **三层链条**：**345 本体**（引擎与 `ns2\lua` 源码面）→ **344 钉版**（`CNBalance\344Reforge\`，把 344 的数值与行为钉回来）
> → **CN / NS2.0 玩法**（社区版增量 + ns2.0 目标）。游戏跑 345，玩家吃到的是 344 的数值与行为 + ns2.0 玩法。
>
> 本目录在 Booting 仓 `D:\Collaborate\NS2-Community-Booting\.qoder\docs\`，**不在 mod 包内、不随包上传**。
> 文中相对路径：Balance 仓的文件一律以 `D:\Collaborate\NS2-Community-Balance\output\` 为根。
> 全部文档统一 **CRLF、无 BOM、无 U+FFFD**，改完按字节核 CR==LF 与 md5。

## 四栏 + 两个面

| 栏 | 入口 | 管哪一仓 | 什么时候查 |
|---|---|---|---|
| **balance** | [`balance.md`](balance.md) | Balance 仓 `output\lua\CNBalance\`（344Reforge 钉版 179 replace + 1 post，含 2 份 345 雾正文 / ns2.0 增量 / bishop 152 件）+ **NS2.0 玩家向更新清单（U 编号）** | 动 `kTechId`、Balance 常量、blip id、`344Reforge\*` 钉版正文时；查 / 改 NS2.0 更新清单条目时 |
| **booting** | [`booting.md`](booting.md) | Booting 仓 `output\lua\`（`CNBooting` / `CNLocalize` / `CNCommunityRank` / `CNBugFixing` / `CNArtRes` / `CNVoices` / `CNExoBoombox` / `CNSpectator` / `shine` / `libs` / `entry`） | 动汉化、结算页、徽章、语音菜单、地图轮换、Shine 命令、`entry\` 时（`shine\extensions\botmanager\` 两件只查文件面，**bot 人数机制归 bot 栏**） |
| **bot** | [`bot.md`](bot.md) | 横跨两仓的 `lua\bots\` 层（20 钉 344 / 21 loose / 37 叠加 / 1 跑 345）+ **bot 人数控制链路**（`sh_maxbots` / `!maxbots` → bishop `botManager.manage`，落点 `shine\extensions\botmanager\` 两件） | 动 `lua\bots\`、`344Reforge\bots\`、`bishop\`、`CNBot\`、改 bot 人数 / `sh_maxbots` 时 |
| **QoL** | [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md) | 结算页 / 记分板 / **Options 与高级页**（常用页 + 高级页开关的唯一权威，含底账 §8 · §10 原件）/ 345 新增 GUI / **NS2.0 更新清单里的 UI 条目（U07、U10–U12）** | 动选项开关、分类与类内顺序、结算页与记分板时；查 / 改 HUD · 地图类 U 条目时 |
| 工具 / 流程面 | [`acceptance-and-process.md`](acceptance-and-process.md) | 跨两仓 | 验收复跑（§5 八项）、变更规程（§7 四步 / 该钉还是该 post / 禁止清单 / 发布前对账）时 |
| **Balance 底账** | [`344Reforge-README.md`](344Reforge-README.md) | Balance 仓 `CNBalance\344Reforge\`（344 钉版正文 + 2 份 345 雾正文） | 动钉版正文、replace 注册、判断某个 345 文件该不该钉、查回归分桶与发布前检查时 |

## 三条硬口径

1. **名单只在 balance 栏维护**：entityname / `kTechId` / `kMinimapBlipType` / Balance 键的完整名单与逐个引用点，
   只写进 [`345-balance-keys-reference.md`](345-balance-keys-reference.md) 的 §2 / §3 / §4；
   别处（含本文件与 Balance 底账）不列名、不重复核验，确需点名时用**英文原名**。
2. **一个事实只写一处**：Booting 侧文件账进 `booting.md`，bot 覆盖档与 **bot 人数链路**（`sh_maxbots` → bishop `botManager.manage`）进 `bot.md`，Balance 侧进 `balance.md`，
   选项开关的读者与生效性、高级页分类与类内顺序进 `qol-endscreen-scoreboard.md`。
   跨栏只写指针 + 锚点，不复制正文。
3. **章节编号不重编**：`§4-A8` / `Q-7` / `§5 第 3 项` / `§12.9 <id>` / `PIN-B01` 这些编号在任何一栏都不改，
   跨文档引用按编号解析；搬走一节时原处留同号指针。

## 编号索引（任何编号一跳到位）

> 编号全局唯一、永不重用；下表「正文位置」是它**唯一正文所在**，其余地方只有指针。
> 玩家只看 `U` 那两张表（「改了什么」），不必往维护者账里走。

| 编号形态 | 含义 | 正文位置 |
|---|---|---|
| `A1`–`A14` | 钉版层有意偏离（锚点表，含是否计入钩子数与真差异数） | 底账 §4-A |
| `§4-B` / `C` / `D` / `E` / `F` / `G` | 行为差异 / 已排除嫌疑 / 已撤销的钉版三批 | 底账同号 |
| `E-1`–`E-6` | 撤钉审计分档 | 底账 §4-E |
| `P-1`–`P-29` | 待勾选提案（勾了才动；已执行的保留编号只写结论） | 底账 §6 |
| `Q-1` | 硬阻塞：游戏内实测 | 底账 §11-A |
| `Q-2`–`Q-19` | 跨仓联动与已结案命题 | 底账 §11-B |
| `§12.9 <id>`（如 `robotics-fog-ghost-live`） | 未闭合 / 待实测 / 已作废项 | 底账 §12.9 |
| `PIN-B01` … | 扩展方案勾选表（46 条） | 键名参考 §7.2 |
| `A01`–`A18`（**两位数字**） | G1 补钉清单的条目号，**不是** §4-A 锚点 | 底账 §3 表 → 键名参考 §7.2 |
| `U01`–`U22` | NS2.0 玩家向变化 | `balance.md` U 表（`U07` / `U10`–`U12` 在 `qol-endscreen-scoreboard.md`） |
| `C1`–`C8` / `#1`–`#19` | 345 未接的结算页面、Options 19 条重排表 | `qol-endscreen-scoreboard.md` |
| `§8.1`–`§8.5` / `§10` | 选项生效性与高级页分类布局 | `qol-endscreen-scoreboard.md`（底账只留同号 stub） |

## 三种读法（都从上一节起步）

1. **查一条事实**（“这个数值/行为在哪、为什么”）：本文件四栏表按「什么时候查」选栏 → 栏内表找到条目 → 拿它的编号按上一节定位 → 正文那一行必定给出**文件 + 行号**，直接打开该文件核那几行即可。
2. **核验一条结论**（“文档说 180 条钩子，我怎么确认”）：① 先按第 1 步找到它说的文件与行号，确认正文与描述一致；② 编码类按 [`acceptance-and-process.md`](acceptance-and-process.md) §5-2 数 CR/LF、看首三字节、记 md5；③ 钩子类按 §5-3 的正则数目标，再用闭合式 `179 replace = 177 份 344 正文 + 2 份 345 雾正文`、`+ 1 post + FileHooks.lua = 181 个 lua` 对账；④ 295 侧按 §5-8 逐文件 MD5；⑤ 实测与文档不一致时**先信实测**，就地把那一行改成现值并标注复核日期。
3. **改一处并过验收**：按 §7 判「该钉还是该 post」→ 用内置编辑工具改（禁止 PowerShell 写正文）→ 跑 §5 的 1/2/3/5/6 → 同轮同步 295（§5-8）→ 回写台账：钉版新偏离进 §4-A、提案状态改 §6、待实测进 §12.9、玩家向变化进 `balance.md` 的 `U` 表。

## 编码与校验

- 全部 md 都是 **CRLF**（`CR == LF`）、**无 BOM**、**无 U+FFFD**。
- 改完逐文件按字节核：`CR`/`LF` 计数相等、首三字节不是 `EF BB BF`、`U+FFFD` 计数为 0，并记 md5。
- 相对链接必须可达：8 份 md 一律并排在 `docs\` 下（不建子目录），互相引用只写文件名，不写 `../`。
