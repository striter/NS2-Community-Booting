# NS2 原版源码导航（只读参考）

游戏安装根：`D:\Program Files (x86)\Steam\steamapps\common\Natural Selection 2`（下称 `<game>`）。全部在 IDE 工程外：内置 Read/Glob 可只读访问，编辑工具会报 45405。**永不修改游戏目录**（不受 git 管，且会被 Steam 校验覆盖）。

两个可查根 + 一个官方 mod 样例，够用 99% 的场景：

| 根 | 内容 | 规模与布局 |
|---|---|---|
| `<game>\ns2\lua` | 游戏逻辑：实体、Mixin、Gamemanager、科技树、指挥菜单、HUD、武器、平衡数值 | 1254 个 lua，**顶层平铺 637 个**；子目录只有 12 个：`entry`（仅 readme.txt）、`GUI`、`Hud`、`hud2`、`menu`、`menu2`、`Weapons`、`bots`、`challenge`、`container`、`graphs`、`thunderdome`。**没有 `ns2\lua\ui`**（图集在 `ns2\ui`） |
| `<game>\core\lua` | 引擎层：类/枚举/Mixin/脚本加载/钩子/调试/字符串/tweener | 60 个 lua（顶层 37 + `Mixins` 15 + `FFI`、`jit`、`tweener`）；`core` 下另有 `fonts`、`icons`、`renderer`、`shaders` |
| `<game>\localmods\thunderdome\lua` | 官方 Thunderdome mod，作"一个完整 mod 该怎么组织"的样例（自带 `DebugUtility.lua`、`Utility.lua` 覆盖与 `container`、`thunderdome` 子包） | — |

`<game>` 下其余目录 `bootcamp`、`challenges`、`DeluxeEdition`、`assets`、`utils`、`x64`、`docs` 不含逻辑 lua（`bootcamp`/`challenges` 只有地图与资源）。

## FileHooks 路径 → 磁盘路径

`ModLoader.SetupFileHook("lua/Hud/Marine/GUIMarineHUD.lua", ...)` ⇒ `<game>\ns2\lua\Hud\Marine\GUIMarineHUD.lua`。即：**去掉 `lua/` 前缀，前接 `ns2\`**。大小写不敏感但拼写须一致（mod 里写 `lua/Hud2/topBar/...`，磁盘目录名是 `hud2`）。

## 双端拆分惯例

`Xxx.lua` 两端共享 + `Xxx_Server.lua` 仅服务器 + `Xxx_Client.lua` 仅客户端。最要紧的几组：

- 科技树三件：`TechTree.lua`（共享查询/判定）、`TechTree_Server.lua`（**所有 `Add*Node` 只在这里，客户端根本没有这些函数**）、`TechTree_Client.lua`。**不存在 `TechTreeManager.lua`**。
- 同一 API 在两端签名可能不同（如 `GetTechTree` 服务端带 team 参数、客户端忽略参数返回本地 `gTechTree`）。

## 检索命令

检索规则（三档取舍、内置 Grep/Glob 恒 0 命中的定调口径、中文 pattern 被吞时的退路）**只在 [SKILL.md](SKILL.md) 的「编辑准入」写一次，本文件不重复**。这里只留两样本文件专属的东西：工程外全树扫描的**唯一命令模板**（属于第三档“必须写脚本”），以及 PS 5.1 的踩坑清单。

按内容找定义（先用 `-Filter` 收窄目录，再 `Select-String`）：

```powershell
Get-ChildItem -LiteralPath "D:\Program Files (x86)\Steam\steamapps\common\Natural Selection 2\ns2\lua" -Recurse -Force -Filter *.lua | Select-String -Pattern "function TechTree.AddResearchNode" -List | Select-Object -ExpandProperty Path
```

按文件名找 / 直接读：`Get-ChildItem -LiteralPath <目录> -Recurse -Force -Filter *TechData*.lua -File`，或 `Read` 传绝对路径（路径已知就不要检索）。

已知坑：

- **`-LiteralPath` 会让 `-Include` 静默失效**（会把整棵树全量吐出来，输出爆量）。按名过滤只能用 `-Filter`（单模式）或改用 `-Path`。
- **`Select-String` 后接 `Select-Object -First N 属性,属性`（属性当位置参数）会静默返回空**，看上去像“代码里没这个串”。要属性就用 `-ExpandProperty Line` / `-ExpandProperty Path`，或显式 `-Property LineNumber,Line`。命中真为空时再怀疑 pattern（缩短、去掉空格与 `|` 交替）。
- 重定向 `2>$null` 在终端工具直接执行的命令里可用；只有再套一层双引号的 `powershell -Command "..."` 才会把 `$null` 吞成 `2>` 报 ParserError。

## 磁盘上读不到的东西（别再花时间找）

- **vanilla 的 `.entry`**：`ns2\lua\entry` 只有 `readme.txt`。entry 的字段与解析看 `core\lua\ModLoader.lua`（`Shared`/`Client`/`Predict`/`Server` 都以 `post` 挂钩，Priority 排序也在该文件）。
- **GUI 框架基类**：全盘无 `*Component*.lua`，`GUIComponent`/`GUIScaledComponent` 等未以 loose lua 落盘。需要其行为时读既有用法：`ns2\lua\GUI\`（`GUIObject.lua`、`GUIText.lua`、`GUIGraphic.lua`、`GUIUtils.lua`、`widgets\`、`layouts\`、`style\`）、`ns2\lua\Hud\`、`ns2\lua\hud2\topBar\`。
- **`ns2\lua\Locale.lua` 不存在**：vanilla 英文原文串表在打包资源里（`ns2\gamestrings` 等），改不到。`core\lua\Locale.lua` 只是给 `Locale.ResolveString` 加了 `Locale.substitutions` 覆盖层（仅客户端）。

## 看什么去哪

| 需求 | 文件 |
|---|---|
| 文件钩子、entry/Priority、Script.Load 重载 | `<game>\core\lua\ModLoader.lua` |
| `debug.appendtoenum` 等枚举/调试扩展 | `<game>\core\lua\DebugUtility.lua`（不在 `Debug.lua`） |
| `defineClass` / Mixin 机制与顺序 | `<game>\core\lua\Class.lua`、`MixinUtility.lua`、`MixinFinalizer.lua`、`core\lua\Mixins\*` |
| 科技 id 与类型常量 | `ns2\lua\TechTreeConstants.lua` |
| `kTechDataXxx` 字段名全集 + 每类科技的标准字段组合 | `ns2\lua\TechData.lua`（顶部即 key 定义） |
| 节点注册 API 签名 | `ns2\lua\TechTree_Server.lua` |
| 可用性/准入判定 | `ns2\lua\TechTree.lua`、`ScriptActor.lua`、`ResearchMixin.lua`、`TechMixin.lua` |
| 指挥按钮图标索引 | `ns2\lua\TechTreeButtons.lua` 的 `GetMaterialXYOffset` |
| 科技树视图坐标与连线 | `ns2\lua\MarineTechMap.lua`、`AlienTechMap.lua` |
| 指挥菜单按钮表 / 按钮状态与置灰 | `ns2\lua\MarineCommander.lua`（`gMarineMenuButtons`）、`Commander_Buttons.lua` |
| 玩家购买菜单 | `ns2\lua\GUIMarineBuyMenu.lua`、`MarineBuy_Client.lua` |
| 建筑面板按钮 | `ns2\lua\PrototypeLab.lua`、`ArmsLab.lua`、`Armory.lua` 等（各自的 `GetTechButtons`） |
| GUI 脚本创建路径（`CreateGUIScript` 双分支） | `ns2\lua\GUIManager.lua`、`ns2\lua\GUI\GUIUtils.lua`（`CreateGUIObject`）、`ns2\lua\GUI\GUIObject.lua` |
| 平衡数值 | `ns2\lua\Balance.lua`、`BalanceHealth.lua`、`BalanceMisc.lua`、`ns2\lua\thunderdome\ThunderdomeBalance*.lua` |
| 武器/机甲 | `ns2\lua\Weapons\Marine\*`、`Weapons\Alien\*`、`ns2\lua\Exosuit.lua`、`Weapons\Marine\ExoWeaponHolder.lua` |

skill 里引用的行号、文件数量与目录规模都可能随游戏版本漂移，一律以磁盘当前内容为准。
