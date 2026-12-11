---
name: ns2-add-tech-button
description: NS2 新增或修改科技并接通指挥研发按钮与陆战购买按钮的十环链路——kTechId 枚举追加、Balance 常量、TechData 字段、TechTree Add*Node、8 格按钮表、图标图集偏移（kTechIdToMaterialOffset / buttons.dds / prototypelab_bigicons.dds）、双语 Locale、科技树坐标、服务端准入与客户端置灰。API 签名与字段名一律现查原版 lua（ns2\lua 游戏逻辑、core\lua 引擎层），不靠推断。Use when 往科技树加科技/武器/机甲/空投/建筑，研发或购买按钮缺失、置灰、错位、图标错，或用户提到 加科技/购买按钮/研发按钮/科技树/TechData/GetTechButtons/ProtosMenu。
---

# NS2 添加科技与购买/研发按钮

在 NS2 mod 里新增一个科技（研发项）并让它出现在指挥菜单/建筑面板/玩家购买菜单上，是一条**十环链路**，漏任一环都会表现为"没按钮 / 置灰点不动 / 买了不解锁 / 图标错位 / 显示英文或缺字"。以 CNBalance 的 `DualWeaponTech`（副臂搭载系统）为完整跑通的样本，照它的形状抄最省事。

前置：发布库/落盘库/测试库的定位与同步规则见 `ns2-mod-workflow` skill（只改发布库；落盘库只读比对；每轮改动完成后默认逐文件同步测试库 `2950556522`）。下面未加目录前缀的路径都相对 `lua/CNBalance/`。原版参考（只读）有两个根：游戏逻辑 `...\Natural Selection 2\ns2\lua\`、引擎层（`ModLoader.lua` 钩子实现、`DebugUtility.lua` 里的 `appendtoenum`、`Class.lua`/`MixinUtility.lua`）在同级 `core\lua\`。FileHooks 写的 `"lua/X.lua"` 去掉 `lua/` 前缀拼到 `ns2\lua\` 就是磁盘路径。**API 签名、字段名、状态判定一律去原版文件里现查，不要背本 skill 的示例**；导航表与可直接复制的检索命令见 `ns2-mod-workflow\vanilla-source.md`。

## 十环链路清单

| # | 文件 | 作用 | 漏掉的后果 |
|---|---|---|---|
| 1 | `FileHooks.lua` / `entry/CNBalance.entry` | 钩住 vanilla 文件；`Client = "...Locale.lua"` 让文案只在客户端加载 | 文件根本没被执行 |
| 2 | `TechTreeConstants.lua` | `debug.appendtoenum(kTechId, "XxxTech")` 造 id | 后面全部 nil |
| 3 | `Balance.lua` | 成本/时间常量集中定义 | 数值散落各处难调 |
| 4 | `TechData.lua` | `table.insert(techData, {...})` 定义科技属性 | 无名称/无消耗/无 tooltip |
| 5 | `MarineTeam.lua` | `self.techTree:Add*Node(...)` 把节点挂进队伍科技树 | 按钮永远置灰（`GetAvailable` 为 false） |
| 6 | 按钮槽：`Structures/Marine/*.lua:GetTechButtons`、`MarineCommander.lua` 的 `gMarineMenuButtons`、`GUI/GUIMarineBuyMenu.lua` 的 `Create*UI` | 决定按钮出现在哪 | 科技存在但点不到 |
| 7 | `TechTreeButtons.lua` + `ui/buildmenu.dds`；`GUIMarineBuyMenu.lua` 的 `kTechIdInfo` + `ui/buymenu_marine/*.dds` | 图标 | 无图标并刷 `did not define kTechIdToMaterialOffset` 警告 |
| 8 | `Locale.lua` | 中英文标题/tooltip/购买描述 | 中文环境显示大写 key 或 `<missing display ...>` |
| 9 | `MarineTechMap.lua` | 指挥科技树视图的坐标与连线 | 科技树图上找不到它 |
| 10 | 实体/武器/Mixin 等 | 科技真正生效的行为（机甲类先看第 7.5 节的模型映射） | 能研发但没效果 |

## 1-2 钩子注册与造 id

第 1 环：确认你要改的文件已被 `FileHooks.lua` 钩住，没钩上的文件写了也不执行。CNBalance 在这条链路上的用法：

- `post`（在原文件执行后追加，只改表/只加函数）：`TechTreeConstants.lua`、`TechData.lua`、`TechTreeButtons.lua`、`Balance.lua`、`MarineTeam.lua`、`MarineTechMap.lua`、`Structures/Marine/PrototypeLab.lua`。
- `replace`（整个接管 vanilla 文件）：`MarineCommander.lua`、`GUIMarineBuyMenu.lua`、`GUITechMap.lua`。**新增一个科技往往绕不开 replace 文件**（要改按钮表/购买菜单列表），改前先看仓库版本与 vanilla 的差异有多大。
- 一个文件对多个 vanilla 目标可以多次 `SetupFileHook`（如 `ClipWeapon.lua` 同时被三个 mod 武器 post）；但**同一目标只能有一个 replace**，且目标已被加载时注册失败。
- **post 钩子文件的顶层禁止在表构造里索引还没加载的类全局**（写 `Minigun.kMapName`、`Railgun.kMapName` 这类）。`Exo.lua` 早于 `Weapons/Marine/*` 被 Script.Load，那一行直接 `attempt to index global 'Minigun' (a nil value)`，**整个 chunk 从此中断——本文件后面所有覆写全部静默失效**，症状还会跑到别的文件上去（典型表现：买了新布局机甲仍给默认武器配置，vanilla `InitWeapons` 走 else 分支并刷 `Warning: incorrect layout set for exosuit`，同时无关 mixin 文件按定时器刷屏报错）。改法：惰性构造（首次调用时才建表）或把表放进函数体内。`kTechId.Xxx` 在顶层可用（`TechTreeConstants.lua` 比这些文件早），武器/实体类不行。

第 2 环，造 id：

```lua
debug.appendtoenum(kTechId, "DualWeaponTech")
```

- **只能往末尾追加**，绝不在中间插行：kTechId 的枚举值按声明顺序排，中间插入会让后面所有 id 前移/后移，与服务器存档、网络下发、其他 mod 的硬编码值错开。
- 一次只加一行的风格（CNBalance 全文件如此）便于对齐 vanilla 版本升级时的漂移排查。
- 命名惯例：研发项 `XxxTech`；可放置建筑 `Xxx`；空投降落版 `DropXxx`；激活型菜单 `XxxMenu`。同一功能常需 2~4 个 id（研发 + 购买 + 空投）。

## 3 常量（`Balance.lua`，post 钩子）

```lua
kDualWeaponTechResearchCost = 15
kDualWeaponTechResearchTime = 60
kClawExosuitCost = 40
kClawExosuitDropCost = 28
```

成本单位：研发/购买花**队资源**（`kTechDataCostKey`），激活/掉落花**电力或资源**看节点类型；时间单位秒（`kTechDataResearchTimeKey`）。

## 4 TechData：按节点类型给字段

```lua
table.insert(techData, {
    [kTechDataId] = kTechId.DualWeaponTech,
    [kTechDataCostKey] = kDualWeaponTechResearchCost,
    [kTechDataResearchTimeKey] = kDualWeaponTechResearchTime,
    [kTechIDShowEnables] = false,
    [kTechDataDisplayName] = "DUALWEAPON_TECH",
    [kTechDataResearchName] = "DUALWEAPON_TECH",
    [kTechDataTooltipInfo] = "DUALWEAPON_TECH_TOOLTIP",
})
```

字段组合**直接在 vanilla `ns2\lua\TechData.lua` 里搜同类型条目照抄**（Research/Buy/Drop/Build/Upgrade 各有现成样板），`kTechDataXxx` 字段名常量都在该文件顶部定义，别自造。只有三条在样板里看不出来：

- `[kTechIDShowEnables] = false` 关掉按钮 tooltip 里自动拼的 "Enables:" 列表，新研发项通常需要。
- 机甲类 Buy 条目的 `[kTechDataMapName]` 是占位实体名，统一写 `"exo"`；`kTechDataLayoutKey` 只在逻辑侧用。
- `kTechDataResearchAllowedMethod` 只拦服务端，不会自动置灰按钮（见第 9 节）。

## 5 挂进科技树（`MarineTeam.lua` / `AlienTeam.lua`，仅服务器）

`Add*Node` 全部定义在 vanilla `ns2\lua\TechTree_Server.lua`——**客户端没有这些函数**（客户端的科技树靠网络同步得到 `gTechTree`）。签名与参数顺序直接读那个文件（`AddBuildNode`、`AddManufactureNode`、`AddBuyNode`/`AddTargetedBuyNode`、`AddResearchNode`、`AddUpgradeNode`、`AddActivation`/`AddTargetedActivation`、`AddAction`、`AddMenu`、`AddTechInheritance`，以及异形侧的 `AddEnergy*`/`AddPlasmaManufactureNode`/`AddSpecial`/`AddPassive`/`AddOrder`），别背。非显然的就下面几条：

样本（`MarineTeam.lua`，先 `AddUpgradeNode`/`AddBuildNode` 造出入口，再挂具体项；最后必须 `self.techTree:SetComplete()`）：

```lua
self.techTree:AddResearchNode(kTechId.DualWeaponTech, kTechId.ExosuitPrototypeLab, kTechId.None)
self.techTree:AddBuyNode(kTechId.DualMinigunExosuit, kTechId.DualWeaponTech, kTechId.None)
self.techTree:AddTargetedActivation(kTechId.DropDualMinigunExosuit, kTechId.DualWeaponTech, kTechId.None)
```

- 第二个参数是**前置**（prereq1），写科技 id 或 `kTechId.None`；前置没满足时按钮置灰，文案由 `TechTree:GetRequiresText` 自动拼前置的 DisplayName。
- 机甲这类"Buy + Drop"要成对注册：Buy 节点给玩家购买菜单，Drop 的 Activation 节点给指挥空投按钮。
- `AddMenu` 有 vanilla 笔误：内部是 `Initialize(techId, kTechType.Menu, prereq1, prereq1)`，第二个前置被忽略——需要双前置时别依赖它。

## 6 三种"按钮"分别在哪（关键区分）

1. **建筑面板的研发槽**（指挥官点建筑后右侧那 8 格）：改该建筑的 `GetTechButtons()`，返回**定长 8** 的 techId 数组。
   ```lua
   function PrototypeLab:GetTechButtons()
       local techId = self:GetTechId()
       local techButtons = { kTechId.None, kTechId.None, kTechId.None, kTechId.None,
                             kTechId.None, kTechId.None, kTechId.None, kTechId.None }
       if techId == kTechId.PrototypeLab then
           techButtons[1] = GetResearchAllowed(self, kTechId.JetpackProtoUpgrade)
       else
           techButtons[1] = PrototypeLab.kStationResearchNodes[techId] or kTechId.None
       end
       return techButtons
   end
   ```
   **必须静态返回 techId**：这个函数客户端每帧调用，严禁在里面用 `self:GetTeam()`（`TeamMixin:GetTeam()` 带 `assert(Server)`）等 Server-only API，否则客户端刷 `TeamMixin.lua:86 assertion failed`。要不要显示/置灰由上层判（见第 9 节）。vanilla `ns2\lua\PrototypeLab.lua` 的 `GetTechButtons` 就是纯静态返回，照它写。
2. **指挥快捷菜单**（Build/Advanced/Assist 三菜单 + 自定义子菜单）：`MarineCommander.lua` 的 `gMarineMenuButtons`，每个菜单**定长 8**；子菜单要同时登记三处——`AddMenu` 节点、`GetIsInQuickMenu` 里 `or techId == kTechId.ProtosMenu`、以及某个菜单的槽位里放上它（如 `AssistMenu` 的第 8 格）。动态换按钮只在 `GetQuickMenuTechButtons` 里做（CNBalance 在此按 `DualWeaponTech` 是否已研发把 Claw 双臂换成 Dual 空投）。注意该文件是 **replace** 钩子，改它等于接管整个 vanilla MarineCommander。
3. **玩家购买菜单**（在建筑里按 P/点菜单买枪、机甲）：`GUI/GUIMarineBuyMenu.lua`（replace 钩子）。在 `CreatePrototypeLabUI` / `CreateArmoryUI` / `CreateWeaponCacheUI` 里把 techId 加进 `_InitializeWeaponGroup(buttonGroup, buttonPositions, { ... })` 的列表。
   - `buttonPositions` 取自 `kWeaponGroupButtonPositions[...]`，框类型决定槽数（`_Unlabeled_x2`=2、`_Labeled_x3`=3、`_Labeled_x4`=4），列表长度超了会 assert `Not enough button positions for purchasable tech ids!`。
   - 想按玩家当前形态给不同项，用局部变量算（样本：`isExoNow and kTechId.DualMinigunExosuit or kTechId.ClawMinigunExosuit`）。
   - 每一项都必须在 `kTechIdInfo` 里登记（见下节），否则 `assert(index, "Could not find index for techid")` 直接报错。

## 7 图标

**指挥菜单/科技树图标**：`TechTreeButtons.lua`（post 钩子）里往 vanilla 的局部表注入偏移量——表拿不到全局引用，必须用 `debug.getupvaluex`：

```lua
local kTechIdToMaterialOffset = debug.getupvaluex(GetMaterialXYOffset, "kTechIdToMaterialOffset")
kTechIdToMaterialOffset[kTechId.DualWeaponTech] = 25
```

- 索引 → 图集格子的换算权威在 vanilla `ns2\lua\TechTreeButtons.lua` 的 `GetMaterialXYOffset`：`columns = 12`，`x = index % 12`、`y = floor(index / 12)`，图集是 `ui/buildmenu.dds`。
- 没登记索引时游戏不崩，但会刷 `Warning: %s did not define kTechIdToMaterialOffset` 且按钮无图。取新索引前先扫一遍 `TechTreeButtons.lua` 现有最大值：mod 的索引早已超出 vanilla 行数，`buildmenu.dds` 是扩行重绘过的，新索引必须落在图集真实行数内（见 `cnbalance-ui-texture` skill）。
- 想复用别人的图，直接指向同一个 index 即可（`DualWeaponTech` 与 `ExosuitPrototypeLab` 都是 25）。

**购买菜单图标**：`kTechIdInfo` 表，两项索引分别指向两张不同图集。

```lua
[kTechId.DualMinigunExosuit] = {
    ButtonTextureIndex = 14,          -- ui/buymenu_marine/buttons.dds 的行号
    BigPictureIndex = 0,              -- 原型实验室用 prototypelab_bigicons.dds 的行号
    Description = "DUALMINIGUN_BUYDESCRIPTION",
    Stats = GetStatsForTechId(kTechId.DualMinigunExosuit),
    Special = kSpecial.Massive,       -- 可选：右侧特性栏，需在 kSpecialDefinitions 里定义文案 key
},
```

- `buttons.dds`：每格 **441×114**，左列未悬浮、右列悬浮，`index` = 行号（`_GetButtonPixelCoordinatesForTechID`）。
- 大图画集：PrototypeLab 用 `prototypelab_bigicons.dds`，每行 **403×424**；Armory/WeaponCache 用 `armory_bigicons.dds`，每行 **651×319**（`_GetPigPicturePixelCoordinatesForTechID` 按 `hostStructure:isa("PrototypeLab")` 切换尺寸）。
- 改/加索引**必须同时改 DDS**（直接编辑发布库 `output\ui\*.dds`，不再走 PSD/PNG 母版，细则见 `cnbalance-ui-texture` skill）。只改 lua 不动 DDS 的结果是图标整体错位或缺失；行序变化时在 `kTechIdInfo` 上方留一行布局注释（现有注释：`0=DualMinigun 1=DualRailgun 2=Jetpack 3=Cannon 4=ClawMinigun 5=ClawRailgun`），否则下次没人知道哪行是哪个。
- 战力条数据在 `kTechIdStats`（`LifeFormDamage`/`StructureDamage`/`Range`，0~1）。

## 7.5 机甲 layout → 模型：三张表彼此独立，容易只改一张

新增一个 `kTechDataLayoutKey` 布局时，同一个机甲在三种场景下读的是三套各自独立的代码，漏哪个都会“有时对有时不对”：

| 场景 | 在哪选模型 | 怎么覆盖 |
|---|---|---|
| 人骑在里面（Deployed） | `Exo:InitExoModel`（vanilla 按 `self.layout` 分支） | post 钩子里直接重写该函数（CNBalance 用 `kClawModels[self.layout]`，否则 `baseInitExoModel(self)`） |
| 弹射/空投出来的地上机甲 | vanilla `Exosuit.lua` 顶部的 **`local kLayoutModels`**，`SetLayout` 里 `kLayoutModels[layout] or Exosuit.kModelName` | 局部表拿不到引用，必须 `debug.getupvaluex(Exosuit.SetLayout, "kLayoutModels")` 再往里补项 |
| 准备室里那台 | `ReadyRoomExo:InitExoModel` 用自己的 `self.lastExoLayout` 重建一套分支 | 它是子类表上自己的定义，**类表派发不走继承**，改 `Exo.InitExoModel` 对它无效；要覆盖得单独给 `lua/ReadyRoomExo.lua` 登记钩子 |

- 地上机甲的动画：vanilla `SetLayout` 硬写 `exosuit_spawn_animated.animation_graph`（只登记 `equip` + `exo_jumpout` 两条状态，mm/rr 共用）。**别用 mod 同名资源去覆盖它**——这张图被原版双枪/双轨布局共用，同名覆盖会连带改掉它们的落地动画；而 `.animation_graph` 是 ANG 二进制，要改只能走 `ns2-mod-workflow\animation-graph.md` 的偏移补丁流程。正确做法：每个 claw 布局 vanilla 本来就有自己的图（`exosuit_cm`/`exosuit_cr.animation_graph`，内含 `spawn`/`equip`/`deploy`/`idle`/`run`/`exo_jump`/`exo_jumpout`/`deploy_end`/`death_end`），所以同时覆写 `SetLayout`，把 graph 也按 layout 选（默认图用 `debug.getupvaluex(Exosuit.SetLayout, "kAnimationGraphEject")` 取）——零新增资源。覆写时直接写全函数体，不要先调 base 再第二次 `SetModel`。
- `Exosuit` 的 layout→登入函数映射（`kLayoutGiveFuncs`）与 `Marine:GiveXxxExo` 也要成对补，否则地上机甲能被坐进去但变成默认布局。
- 漏第二张表的典型症状：“进去是 claw 模型，跳出来掉在地上变成双枪壳子”。

在机甲里直接买“换成另一布局”（覆写 `Exo:AttemptToBuy` 走 `Replace`）时的两条：

- 签名 `Player:Replace(mapName, newTeamNumber, preserveWeapons, atOrigin, extraValues, isPickup)`（`ns2\lua\Player_Server.lua`）；布局走 `extraValues = { layout = "..." }`，`preserveWeapons` 传 false 才会触发新的 `InitWeapons`。
- `Replace` 内部的 `CopyPlayerDataFrom` 已经搬了 angles / origin / viewAngles，**不要再自己拼 Coords**——`Coords` 没有 `CloneCoordSystem`（vanilla 全树零命中），写了会在运行时报 `attempt to call method 'CloneCoordSystem' (a nil value)`；报错点在 `Replace` 之后，旧机甲已销毁、资源已扣，只是缺了 `spawn_exo` 特效。`health` 不在 `CopyPlayerDataFrom` 里，要保血量得自己 `SetHealth` 回填。

## 7.6 机甲贴图分格错位的真实成因，以及怎么靠 mod 资源覆盖修

- 现象：第一人称爪子贴图错位、像被切成四格。根因：vanilla 官方遗留的 `claw.material` / `claw_view.material` 写了 `numColumns = 2` / `numRows = 2`，但它们用的 shader（`exosuit.surface_shader`、`ExosuitWeaponView.surface_shader`）代码里全是 `tex2D(albedoMap, input.texCoord)`，**不做任何图集偏移** → 一张 2×2 四宫格被当整张画在模型上。`exosuit` 目录下只有这两个材质带分格字段，其余（`exosuit`/`exosuit_view`/`forearm`/`minigun_view`/`railgun_view`/所有 panel）都没有，据此可判定是官方错配而不是设计。
- 查贴图是否真的是图集：读 dds 头——字节 12~15 = height、16~19 = width（小端），再和 `numColumns/numRows` 乘回去看单格尺寸与 normal/spec 的比例关系是否合理（对不上就是错配）。
- 修法是 mod 里放**同路径同名资源覆盖**（`<mod>\output\models\marine\exosuit\`），把自洽的一整套一起带走：材质 + 配套 dds（albedo/normal/spec）+ 引用它们的 `.model`。只带 claw 专属文件（`claw*`、`exosuit_cm/cr(_view).model`），**共用文件一律不碰**，否则连带改掉原版 mm/rr 外观。
- `.animation_graph` 是 ANG 二进制：整文件替换，或按 `ns2-mod-workflow\animation-graph.md` 的偏移流程补事件 tag。带资源前先比 MD5——游戏没更新时原版 graph 本来就没变，一致就不要带。
- `.material` / `.surface_shader` 是纯文本，可以直接新建而不照搬解包版：保留 installed 的高清贴图与 shader，只删 `numColumns`/`numRows` 两行也是一种改法（代价：得先确认贴图不是真图集）。mod 的 `models` 目录往往不存在，部署前 `New-Item -ItemType Directory -Force` 先建。
- 资源只落发布库；落盘库只做只读比对：`Get-FileHash`，或批量 `Compare-Object (Get-ChildItem 目录A | Get-FileHash -Algorithm MD5).Hash (Get-ChildItem 目录B | Get-FileHash -Algorithm MD5).Hash`，不输出就是全一致（不需 `$` 变量）。测试库按 `ns2-mod-workflow` 的默认口径逐文件同步。

## 8 文案（`Locale.lua`）

key 就是 `kTechDataDisplayName` / `kTechDataResearchName` / `kTechDataTooltipInfo` / `kTechDataHint` / 购买菜单 `Description` 里写的那个字符串，两张表分别补：

```lua
Locale.kTranslateMessage["DUALWEAPON_TECH"] = "副臂搭载系统"          -- 中文
Locale.kTranslateMessage["DUALWEAPON_TECH_TOOLTIP"] = "解锁双臂同型武器机甲.\n*转轮/磁轨双臂配置.\n*研发后可购买双手机甲."
Locale.kLocales["DUALWEAPON_TECH"] = "AUXILIARY ARM SYSTEM"          -- 英文
Locale.kLocales["DUALWEAPON_TECH_TOOLTIP"] = "Unlock dual-wield exosuits.\n*Minigun/Railgun dual config.\n*Research to purchase dual exosuits."
```

- `kTranslateMessage` 与 `kLocales` **都要写**：前者是中文覆盖，后者是英文兜底；只写一张，切语言就露馅。
- 该文件由 `entry/CNBalance.entry` 的 `Client = "lua/CNBalance/Locale.lua"` 加载（**不是 FileHooks**），只在客户端执行；别在里面写服务端逻辑。
- vanilla 的 `Locale.lua` **不在磁盘上**（英文原文串在打包资源里，读不到也改不到），别去 `ns2\lua` 找它。`core\lua\Locale.lua` 只是给 `Locale.ResolveString` 加了 `Locale.substitutions[key] = 新key` 覆盖层（仅客户端），临时改某个 key 的指向可以用；常规文案仍写 mod 自己的两张表。
- tooltip 排版：`\n` 分行、行首 `*` 做项目符、句末 `.`，同一 tooltip 内各行中文字数尽量拉齐；`|词|` 会被渲染成高亮色（如 `|磁轨炮|`）。
- 只改已有 tech 的文案时，**只改 Locale 即可**，不用动 TechData（vanilla 条目本来就有 Tooltip key）。

## 9 状态与门控：谁能点、点了会怎样

状态**不要在 `GetTechButtons` 里算**，交给下面几层：

- 服务器拦截：`ns2\lua\ScriptActor.lua` 的 `GetTechAllowed` → research 分支走 `ns2\lua\ResearchMixin.lua` 的 `GetResearchTechAllowed`，判据是 `not (self.researchingId ~= kTechId.None or techNode.researched or techNode.researching)` —— 已在研发/已研发就点不动（同队同时只能研发一个 research 项，`AddUpgradeNode` 类型不受此限）。
- 自定义准入：TechData 里给 `[kTechDataResearchAllowedMethod] = "函数名"`，函数签名 `(techId, position)`，在 vanilla 资源校验**之后**执行，返回 false 即拦截并弹提示。它只管服务端逻辑，**不会自动置灰按钮**，UI 侧要另外读同一份配置做禁用。
- 客户端显示：`ns2\lua\Commander_Buttons.lua` 的 `CommanderUI_MenuButtonStatus` —— `researching` 且不是 upgrade 类型 → status 0（**隐藏**）；`not GetAvailable()` 或 `not allowed` → status 3（**置灰**并显示前置）。
- 购买菜单显示：`GUIMarineBuyMenu` 的 `kButtonShowState`（`Unresearched`/`InsufficientFunds`/`Occupied`/`Equipped`/`RankRequired`/`Disabled`…），每个状态自带错误文案 key 与颜色；想加硬禁用就覆写 `GUIMarineBuyMenu:GetTechIDDisabled(techID)`（默认 `return false`）。人数限制用 `kTechDataPlayersRestrictionKey`。
- 全局 `GetTechTree` 两端签名不同：服务器 `GetTechTree(teamNumber)` 转发到 team，客户端 `GetTechTree()` 无参返回本地 `gTechTree` 并忽略入参。跨端代码用 `GetTechTree(entity:GetTeamNumber())` 形式安全，但**每帧调用的结构函数里干脆别查科技树**。

## 10 科技树视图（`MarineTechMap.lua`，post 钩子）

```lua
{ kTechId.DualWeaponTech, 12, 5.5 },                     -- { techId, x, y }
GetLinePositionForTechMap(kMarineTechMap, kTechId.ExosuitPrototypeLab, kTechId.DualWeaponTech),
```

不登记的话科技树图上看不到它（不影响功能，只影响可读性）。连线表 `kMarineLines` 里每个新节点都要接一条，否则图上孤立。第 10 环（科技真正生效的实体/武器/Mixin 行为）不在本 skill 范围内。

## 自检顺序（改完按这个顺序看，一次定位问题）

1. `log.txt`（`C:\Users\letsb\AppData\Roaming\Natural Selection 2\log.txt`）有无 `assertion failed` / `did not define kTechIdToMaterialOffset` / `Could not find index for techid` / `Not enough button positions`。**先看 `attempt to index global 'Xxx' (a nil value)` / `attempt to index ... (a nil value)` 指到 mod 文件顶层的那一行**——它会让该文件后半段全部失效，后续其他文件的奇怪报错很可能都是它的二级症状，先修它再看其他。
2. 指挥菜单里按钮**出没出**→ 第 6 环（`GetTechButtons` / `gMarineMenuButtons` / 购买菜单列表）。
3. 按钮**置灰不**→ 第 5 环前置（`Add*Node` 的 prereq、建筑是否被支持）；门控一节。
4. 点了**没反应**→ 服务端拦截（已在研发中 / 资源不足 / `kTechDataResearchAllowedMethod`）。
5. 名称显示成 `DUALWEAPON_TECH` 这种大写 key → 第 8 环 Locale 漏了。
6. 图标空白或串位 → 第 7 环索引 + DDS 是否同步。
7. 局内改了 lua 不生效是**正常**的：loose lua 只在服务器重启或换图时重新加载，局内/重连无效。
