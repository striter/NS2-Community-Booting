# 345 balance keys reference（新增键参考总表）

> 配套底账 [`344Reforge-README.md`](344Reforge-README.md)。本文是底账 **§0 第 7 条**（未经允许，运行时正文不得出现 345 新增键）
> 与 **§12.5** 的**全量名单面**：判据、复跑口径、命中后判定都在本文，底账只留结论与指针。
>
> **收录面**：Balance 三文件键 → §1；`kMinimapBlipType`（minimapBlipId）→ §2；`kTechId` → §3；entityname → §4；
> 复跑口径 → §5；命中后判定 → §6；**平衡候选 46 条 → §7**。
>
> **非平衡面不在本文**：Options 19 个开关键与 5 个 GUI widget → QoL 分面
> [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md)；bot 层 → [`bot.md`](bot.md)。

## 基线与口径

| 名称 | 位置 | 规模 |
|---|---|---|
| 345 | Steam 官方 depot `<game>\ns2\lua` | 1271 个 lua |
| 344 | 官方 `build_344.zip` 解包（缓存 `%TEMP%\cnb344\lua`） | 1310 个 lua |
| 我们 | `NS2-Community-Balance\output\lua` + `NS2-Community-Booting\output\lua` | 1053 个 lua |

- 「收纳」的判据不是「文件里有没有出现过这个名字」，而是 **这个名字在我们的活正文里是否真的被读到**。三个平衡文件（`Balance.lua` /
  `BalanceHealth.lua` / `BalanceMisc.lua`）都是 `344Reforge\FileHooks.lua` 的 **replace** 目标 → 345 正文根本不加载。
- 反查方法：对全 mod 1053 个 lua 建标识符索引（整文件正则 `[A-Za-z_][A-Za-z0-9_]*` 先筛出脏文件，再只对脏文件逐行取行号），
  并区分注释行与真实引用。

---

## 1. Balance 三文件：169 个新键 + 75 项同键改值 → 收纳 0

| 面 | 数量 | 收纳 | 判据 |
|---|---|---|---|
| 新增键 `Balance.lua` | **155** | **0** | 该文件被 `344Reforge` replace，345 正文不加载 |
| 新增键 `BalanceHealth.lua` | **9** | **0** | 同上 |
| 新增键 `BalanceMisc.lua` | **5** | **0** | 同上 |
| 同键改值 `Balance.lua` | **39** | 全不采纳 | 我们生效的是 344 值 |
| 同键改值 `BalanceHealth.lua` | **20** | 全不采纳 | 同上 |
| 同键改值 `BalanceMisc.lua` | **16** | 全不采纳 | 同上（重量链单独复核见底账 §12.4） |
| 345 删掉的 344 键 | **11** | 我们保留 | 钉版正文自带这 11 个，且被同样钉成 344 的武器正文读取 → 自洽 |

### 1a. `Balance.lua` 的 39 项同键改值（全量）

| # | 键 | 344 | 345 | 归属 |
|---|---|---|---|---|
| 1 | `kSentryCost` | 5 | 9 | 哨兵 |
| 2 | `kDropMineCost` | 7 | 5 | 陆战指挥 |
| 3 | `kUpgradeRoboticsFactoryTime` | 20 | 30 | 建筑研发 |
| 4 | `kWelderDropCost` | 3 | 2 | 陆战指挥 |
| 5 | `kPulseGrenadeEnergyDamageRadius` | 4 | 6 | 手雷 |
| 6 | `kPulseGrenadeDamage` | 50 | 15 | 手雷 |
| 7 | `kClusterGrenadeDamageRadius` | 10 | 8 | 手雷 |
| 8 | `kClusterFragmentDamageRadius` | 6 | 5 | 手雷 |
| 9 | `kJetpackTechResearchCost` | 25 | 40 | 研发 |
| 10 | `kExosuitTechResearchCost` | 20 | 25 | 研发 |
| 11 | `kDualExosuitCost` | 55 | 25 | 研发 |
| 12 | `kDualMinigunTechResearchCost` | 30 | 25 | 研发 |
| 13 | `kCragCost` | 13 | 10 | 异形 |
| 14 | `kShiftCost` | 13 | 10 | 异形 |
| 15 | `kShadeCost` | 13 | 10 | 异形 |
| 16 | `kWhipCost` | 13 | 10 | 异形 |
| 17 | `kHeavyMachineGunRange` | 100 | `kRelevancyRangeCap` | 武器射程 |
| 18 | `kAxeDamage` | 25 | 27.5 | 陆战近战 |
| 19 | `kGrenadeLauncherGrenadeDamage` | 74.381 | 65 | 武器伤害 |
| 20 | `kFlamethrowerDamage` | 9.918 | 9 | 武器伤害 |
| 21 | `kExoDualRailgunModifier` | 1 | 0.6 | 机甲 |
| 22 | `kRailgunDamage` | 10 | 0 | 武器伤害 |
| 23 | `kRailgunChargeDamage` | 140 | 120 | 武器伤害 |
| 24 | `kRailgunDamageType` | `kDamageType.Structural` | `kDamageType.Normal` | 伤害类型 |
| 25 | `kSentryAttackDamageType` | `kDamageType.Normal` | `kDamageType.Light` | 伤害类型 |
| 26 | `kSentryAttackBulletsPerSalvo` | 1 | 1 → **2**（见下注） | 哨兵 |
| 27 | `kSentryDamage` | 5 | 3.5 | 哨兵 |
| 28 | `kARCDamage` | 530 | 570 | 武器伤害 |
| 29 | `kSpikesRange` | 50 | `kRelevancyRangeCap` | 异形 |
| 30 | `kStabEnergyCost` | 30 | 25 | 异形技能 |
| 31 | `kStompDamage` | 40 | 50 | 异形技能 |
| 32 | `kARCBuildTime` | 10 | 12.5 | 建筑 |
| 33 | `kSentryBuildTime` | 3 | 8 | 建筑 |
| 34 | `kJetpackTechResearchTime` | 90 | 130 | 研发 |
| 35 | `kStabResearchCost` | 25 | 35 | 研发 |
| 36 | `kNanoShieldCost` | 3 | 2 | 异形研发 |
| 37 | `kAdvancedMarineSupportResearchCost` | 20 | 15 | 研发 |
| 38 | `kHallucinationCloudAbilityCooldown` | 12 | 10 | 异形技能 |
| 39 | `kMucousMembraneAbilityRadius` | 5 | 7.5 | 异形技能 |

> **#26 的坑（345 自身缺陷）**：官方 345 的 `Balance.lua` 把 `kSentryAttackBulletsPerSalvo` 定义了**两遍**——L364 = 1、L367 = 2，
> 靠 Lua 后写覆盖才生效 2；344 只有一处 = 1。按「首次出现」比对会漏掉这一项（所以两种探针口径会给出 38 与 39 两个数，都对，差的就是这一条）。

### 1b. `BalanceHealth.lua` 的 20 项

`kBabblerEggHealth 200→225`、`kMatureBabblerEggHealth 300→350`、`kExosuitArmorPerUpgradeLevel 30→40`、`kSentryBatteryHealth 600→500`、
`kCragHealth 480→300`、`kMatureCragHealth 560→550`、`kWhipHealth 650→350`、`kMatureWhipHealth 720→550`、`kShiftHealth 600→450`、
`kMatureShiftHealth 880→800`、`kMatureShadeHealth 1200→1100`、`kHydraHealth 125→145`、`kMatureHydraHealth 160→175`、
`kHydraHealthPerBioMass 16→18`、`kClogHealth 250→275`、`kClogHealthPerBioMass 4→5`、`kBoneWallHealth 100→235`、`kContaminationHealth 1500→1725`。

另两条不是改值而是**块内搬家**：344 独有的 `kMatureSpurPointValue` / `kVeilPointValue` 被 345 挪到别处，血量本身不变。

### 1c. `BalanceMisc.lua` 的 16 项

`kElectrifiedAttackSpeed 0.8→0.7`、`kHallucinationHealthFraction 0.20→1.0`、`kHallucinationArmorFraction 0→1.0`、`kHallucinationMaxHealth 700→2000`、
`kSpitFocusDamageBonusAtMax 0.33→0.5`、`kSentriesPerBattery 3→2`、`kSentryTargetAcquireTime 0.15→0.4`、`kSentrySpread Radians(3)→Radians(7.5)`、
`kHiveMaturationTime 220→260`、`kPlayerEnergyPerEnergize 15→7.5`、`kElectrifiedEnergyRecuperationScalar .7→1`、`kWelderSentryRepairRate 150→90`、
`kClawWeight .01→.04`、`kMinigunWeight .06→.12`、`kRailgunWeight .045→.09`、`kSentryBatterySupply 25→30`。

### 1d. 155 个新增键的家族构成

| 家族 | 数量 | 代表成员 |
|---|---|---|
| BattleMAC | 20 | Cost/Health/Armor/BuildTime/Supply/PointValue/MoveSpeed/CombatMoveSpeed/ConstructEfficacy/EnergyRate/InitialEnergy/MaxEnergy/AbilityRadius/HealingWaveAmount + CatPack·HealingWave·NanoShield·SpeedBoost 四个 Duration + `kMaxBattleMACs` |
| DIS | 11+ | Cost/Health/Armor/Damage/DamageType/BuildTime/DeployTime/UndeployTime/ElectrifiedDuration/EngagementDistance/MinRange/Range/Supply/`kMaxDISs` |
| Exo 模块与弹射座椅 | 34 | `kEjectionSeat*` 5、`kExoArmor/Support/ThrusterModule*` 7、`kExoEject*` / `kExoLowHealthEjectThreshold` 4、`kExoThruster*` 4、`kExoNanoShieldField*` / `kExoRegenField*` 4、`kExoMaxTotalArmorCap`、`kExoFuelRechargeRate`、`kExosuitMaxSpeed`、`kExosuitSpeedCap`、`kExosuitDeployDuration` |
| PlasmaLauncher / PlasmaBallT3 / BabblerBomb | 20 | 345 新武器与技能标量 |
| Switch-upgrade + 幻觉 | 6 | Lerk/Skulk/Onos/Fade/Gorge 的 `SwitchUpgradeCost` + `kHallucinate*` 4 |
| 武器标量 | 12 | `kWeapons{1,2,3}DamageScalarStructure`、`kShotgunWeapons*Structure`、`kDamagePerUpgradeScalarStructure`、`kClawArmor/kClawCost/kMinigunArmor/kMinigunCost/kRailgunArmor/kRailgunCost/kRailgunRange/kRailgunTech/kRailgunPierceScalar/kRailResonance*` |
| 上限与杂项 | 其余 | `kRelevancyRangeCap`、`kBatteryLimit`、`kNestBatteryLimit`、`kSentryLimit`、`kWebMaxBabblers`、`kWebNumBabblers`、`kMaxNumBomblers`、`kBomblerLifeTime`、`kCatPackField*`、`kHealingWave*`、`kSpeedBoost*`、`kNanoShieldField*`、`kEnzymeCloudAbilityRadius`、`kHallucinationCloudAbilityRadius`、`kAdvancedObservatoryPointValue`、`kUpgradeObservatoryCost/Time`、`kExoPrototypeLab*` 2、`kCore(s)ExosuitTechResearch*` 2、`kExoAbilitiesTechResearch*` 2、`kExoRefitCost`、`kExoStructureUseSlack`、`kExoSupportAbilityCooldown`、`kExoSupportRadius`、`kExoDualPlasmaModifier`、`kMinigunMovementSlowdown`、`kMinigunTech`、`kDropBabblerEgg/HydraEnergyCost`、`kExosuitMinTimeBetweenThrusterActivations`、`kTraitsInChamberMap`、`kUpgradesGroupedByChamber`、`kStabExoRearDamageScalar` |
| `BalanceHealth.lua` 9 | 9 | `kAdvancedObservatoryArmor/Health`、`kDISArmor/Health/DeployedArmor/DeployedHealth/PointValue`、`kHiveArmorPerBioMass`、`kHiveHealthPerBioMass` |
| `BalanceMisc.lua` 5 | 5 | `kArmoryMaxStoredWeapons`、`kSentryBuildRange`、`kHallucinationDamageMulti`、`kPulseElectrifiedDuration`、`kAdditionalInitialInfantryPortalPlayerCountInterval` |

### 1e. 345 删掉的 11 个 344 键（我们保留）

`kFlamethrowerDamagePerUpgradeScalar`、`kFlamethrowerWeapons{1,2,3}DamageScalar`、`kGrenadeLauncherDamagePerUpgradeScalar`、
`kGrenadeLauncherWeapons{1,2,3}DamageScalar`（这 8 个被 345 换成 `…Structure` 变体）、`kMatureSpurPointValue`、`kStabFocusDamageBonusAtMax`、
`kStabVampirismScalar`。

### 「收纳 0」的硬判据

对 169 个 345-only 键名做全 mod 索引反查，命中 **1** 处：`CNBalance\Weapons\Marine\Railgun.lua` 的 `kRailgunRange`。
实读该行是 **L25 `local kRailgunRange = 400`**——这是 344 的写法（文件级 local，345 才把它提到 `Balance.lua` 全局），
自己定义自己用 → **假警报，真收纳 = 0**。

---

## 2. `kMinimapBlipType`（minimapBlipId）：16 个新成员

定义在 `lua\Globals.lua` 的 `kMinimapBlipType = enum({...})`（345 L212）。实测差集：

| 面 | 345 | 344 | 差 |
|---|---|---|---|
| 成员数 | **70** | **54** | 345-only **16** / 344-only **0** |
| 排列 | 前 17 项同名同序 | | 从下标 **18** 起两边错位（344[18]=`Hive`，345[18]=`Harvester`） |

⇒ 钉 344 的 `Globals.lua` 之后，这 16 个名字全是 **nil**；而且**不能用编号互换**——同一下标在两版指不同 blip。

### 2a. 345 新增的 16 个（默认禁用）

| # | 枚举名 | 345 里引用 | 干什么 | 我们 |
|---|---|---|---|---|
| 1 | `CommandStationOccupied` | 3 文件（`GUIMinimap` / `BotUtils` / `MapBlipMixin`） | 指挥站"已占用"分型 | 无（§3b 已删引用行） |
| 2 | `HiveFresh` | 4 文件（+`MapBlip`） | 蜂巢 1 档：新孵 | 无 |
| 3 | `HiveFreshOccupied` | 4 文件 | 蜂巢 1 档 + 占用 | 无 |
| 4 | `HiveOccupied` | 4 文件 | 蜂巢 + 占用 | 无 |
| 5 | `HiveMature` | 4 文件 | 蜂巢 3 档：成熟 | 无 |
| 6 | `HiveMatureOccupied` | 4 文件 | 蜂巢 3 档 + 占用 | 无 |
| 7 | `WhipMature` | 3 文件 | 成熟鞭尾 | 无 |
| 8 | `ARCDeployed` | 3 文件 | ARC 部署态 | 无 |
| 9 | `DrifterEgg` | 1 文件（`GUIMinimap`） | 浮游者蛋 | 无 |
| 10 | `ExoPrototypeLab` | 3 文件 | exo 实验室结构分型 | 无 |
| 11 | `ARCRoboticsFactory` | 3 文件 | ARC 的机器人工厂分型 | 无 |
| 12 | `NestSentry` | 3 文件 | 巢穴哨兵 | 无 |
| 13 | `DIS` | 2 文件 | 隐形爆弹 | 无 |
| 14 | `DISDeployed` | 2 文件 | 隐形爆弹部署态 | 无 |
| 15 | `BattleMAC` | 2 文件（`GUIMinimap` / `MapBlip`） | 战斗 MAC | 无 |
| 16 | `AdvancedObservatory` | 2 文件 | 高级观测台 | 无 |

**失效形态比 entityname 更硬**：`enum` 由 C 实现，`kMinimapBlipType.Xxx` 索引不到成员会在 `__index` 里抛
`Element 'Xxx' doesn't exist in the kMinimapBlipType enum` 并**中断整个 chunk** —— 该文件后续所有定义都不产生
（实测过：345 `BotUtils.lua` 在文件作用域写 `CommandStationOccupied` → 卡在 L65，同文件 681 行的 `UpdateEntityForTeamBrains`
永不定义，每帧刷 nil 一局约 2100 条）。⇒ **禁止补枚举**，也禁止靠下标偏移换算。

### 2b. 我们自研的 16 个（可自由用，不算 345 新增）

`CNBalance\Globals.lua` **L38-55** 用 `debug.appendtoenum(kMinimapBlipType, …)` 追加，全部排在 344 的 54 项之后，
不改旧值：

`HeavyMarine`、`DevouredPlayer`、`BioformSuppressor`、`Prowler`、`Vokex`、`WeaponCache`、`MarineSentry`、`BabblerEgg`、
`SporeMine`、`Pheromone_Defend`、`Pheromone_Threat`、`Pheromone_Expand`、`DeployOrder`、`ClawMinigunExo`、`ClawRailgunExo`、
`DualRailgunExo`。

### 2c. 我方现状

- `Globals.lua` 钉 344 → 16 个 345 新名全 nil；`344Reforge\MapBlip.lua` 副本已按底账 §3b 删掉 5 个 `Hive*` 键与 `BattleMAC` 键。
- 新增 blip 类型的**正确切口**不是改 `MapBlip.lua`：`MapBlipMixin:GetMapBlipInfo()` 优先调实体的 `self:GetMapBlipType()`，
  没有该方法才回落类名。我们的 16 个自研项都按这条路接（`Prowler` / `Vokex` / `Pheromone*` / `RallyMarker` 等各在自己的正文里给 `GetMapBlipType`）。
- 兜底是 `344Reforge\MapBlipMixin.lua` **L493-496** 的 `rawget(kMinimapBlipType, className)`：查不到只 `Shared.Message("Element '…' doesn't exist in the kMinimapBlipType enum")`，
  **不崩**（345-only 的 `DrifterEgg` 就是这样落进提示分支，见底账 §12.9 `blip-alias-live`）。
- 客户端 `GUIMinimap` 的 `kBlipInfo` 只登记 344 的 54 项 + 我们的自研项；`minimap_blip.dds` 是 32×32 网格、8 列 × 9 行，
  加图标要先逐格 alpha 普查再扩画布（`cnbalance-ui-texture` 技能）。

---

## 3. `kTechId`：44 个新枚举名 → 注册 0

`kTechId\.(\w+)` 全树并集：**345 = 486 / 344 = 442 / 345-only = 44 / 344-only = 0**。

| 家族 | 数量 | 成员 | 345 里干什么 | 我们的处置 |
|---|---|---|---|---|
| `SyncTech*` | 21 | One…Twentyone | 科技同步槽位节点（`MarineTeam.lua` L677-697 + `TechData` + `TechTreeButtons` + `TechTree_Server`） | **不注册**，五个引用文件全在 replace 闭包里 |
| BattleMAC | 5 | `BattleMAC`、`BattleMACCatPack`、`BattleMACHealingWave`、`BattleMACNanoShield`、`BattleMACSpeedBoost` | 新单位「战斗 MAC」及四个技能 | **不生效**：`BattleMAC.lua` 是 345 独占，唯一加载点 345 `Shared.lua:96` 已被 `344Reforge\Shared.lua` 顶掉 |
| Hallucinate | 6 | `HallucinateCloning/Egg/Random/Shell/Spur/Veil` | 幻觉系统重构 | **不注册**：`Hallucination` + `AlienTeam` + `TechData` + `TechTreeButtons` 全 replace |
| Passive | 3 | `ShellPassive`、`SpurPassive`、`VeilPassive` | 异形被动技能 | **不注册**（`Shell/Spur/Veil/AlienTeam/TechData` 全 replace） |
| 观测台 | 2 | `AdvancedObservatory`、`UpgradeObservatory` | 观测台升级链 | **不注册**；小地图侧走**类名别名表**而不是补枚举（§2c） |
| 原型实验室 | 2 | `ExoPrototypeLab`、`UpgradeToExoPrototypeLab` | exo 实验室升级 | **不注册**。引用者只有 3 个 `bots\*` 文件，三者都是我们的 loose 覆盖件，`ExoPrototypeLab` **0 命中** → 否则开局 `table index is nil` |
| Exo 科技前置 | 2 | `CoresExosuitTech`、`ExoAbilitiesTech` | exo 核心/能力科技组 | **不注册**（`Balance`/`MarineTeam`/`PrototypeLab`/`CommanderHelp`/`GUIMarineBuyMenu`/`TeamInfo` 全 replace） |
| 其他 | 3 | `DIS`、`BabblerBombAbility`、`WhipAbility` | 隐形爆弹 / 巴布勒炸弹 / 鞭击技能 | **不注册**，实体与能力文件全是 345 独占死件（底账 §12.8） |
| **我们自研** | **105** | `Prowler`、`Vokex`、`Cannon`、`Knife`、`Heavy`、`OriginForm`、`Phantom`、`TempestHive`、`Vortex`… | `CNBalance\TechTreeConstants.lua` 的 `appendtoenum(kTechId,…)` | 这才是本服实际生效的科技增量，与 345 的 44 个**零重叠** |

**「注册 0」的硬判据**：对 44 个 `kTechId.<名>` 做同样的索引反查，mod 侧命中 **1** 处 —— `CNBalance\ServerStats.lua` **L177**，实读是**注释行**
（说明 344 枚举里没有 `UpgradeToExoPrototypeLab`，引用它会让每次调用抛错并中断整个研发树收集），且该注释已从
`StatsUI_AddTechStat` 的排除条件里摘掉 → **真引用 0**。

`kTechId` 比 Balance 键更硬的地方：它是 `enum`，缺成员会 `assert` 并**中断整个 chunk**（同 §2a）——所以「补个占位 id 消音」被否过：那会点亮空壳科技节点。

---

## 4. entityname：10 个玩法实体类（345 有、344 无）

**口径**：`class` 声明**并且**带 `Xxx.kMapName` 的类 —— 能被 `CreateEntity` 建出来、能被 `entity:isa("Xxx")` 判到、
在 `TechData` 里当单位/结构登记。**继承链不能当判据**（GUI 类也经 `GUIScript → ScriptActor → Entity`），只看 `kMapName`。

声明口径：`^\s*class\s*\(?\s*"(\w+)"` → 344 = **864** 个类 / 345 = **869**，差集 **15**；再用 `kMapName` 一票筛选，剩下 **10 个是玩法实体**。
另 5 个 GUI widget / controller（`GUIChatBox`、`GUIChatBoxScrollPane`、`GUIExoWeaponBars`、`GUITeamCooldowns`、`PierceProjectileController`）
归 QoL 分面，名单见 [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md)。

| # | 类名 | 345 声明文件（相对 `ns2\lua`） | 是什么 | `kMapName` 定义在 | 我们当前引用 |
|---|---|---|---|---|---|
| 1 | `AdvancedObservatory` | `Observatory.lua` | 观测台升级体（配套 `kAdvancedObservatory*` / `kUpgradeObservatory*`） | 同文件 | **0** |
| 2 | `BabblerBomb` | `Weapons\Alien\BabblerBomb.lua` | 巴布勒炸弹投掷物 | 同文件 | **0** |
| 3 | `BabblerBombAbility` | `Weapons\Alien\BabblerBombAbility.lua` | 巴布勒炸弹技能（对应 `kTechId.BabblerBombAbility`） | 同文件 + `TechData.lua` | **0** |
| 4 | `BattleMAC` | `BattleMAC.lua` | 战斗 MAC 单位（`kBattleMAC*` 20 个键） | 同文件 + `TechData.lua` | **0** |
| 5 | `DIS` | `DIS.lua` | DIS 单位（`kDIS*` 11+ 键、`kMaxDISs`） | 同文件 + `TechData.lua` | **0** |
| 6 | `ExoPrototypeLab` | `PrototypeLab.lua` | exo 实验室升级体（同一文件里第二个类） | 同文件 + `TechData.lua` / `MarineTeam.lua` | **0** |
| 7 | `FogOfWarEntity` | `FogOfWarEntity.lua` | 战争雾幽灵实体 —— **344 完全没有雾** | 同文件 + `MapBlipMixin.lua` | **10 处代码 + 4 处注释**（§4.1，已允许） |
| 8 | `PierceProjectile` | `Weapons\PierceProjectile.lua` | 穿透投射物母类（Railgun 穿透，`kRailgunPierceScalar`） | 同文件 | **0** |
| 9 | `PlasmaLauncher` | `Weapons\Marine\PlasmaLauncher.lua` | 等离子发射器（345 新陆战武器） | 同文件 + `Weapons\ModularExo_Data.lua` | **0** |
| 10 | `PlasmaT3` | `Weapons\PlasmaBallT3.lua` | 3 级等离子球 | 同文件 | **0** |

⇒ 9 个实体类在 1053 个 lua 里**零命中**；`FogOfWarEntity` 是**唯一已登记的例外**。

**三种失效形态**（代价依次递减但都难查）：

| 写法 | 失败形态 |
|---|---|
| `Xxx.kMapName` / `Xxx.k常量` / `CreateEntity(Xxx.kMapName)` | **索引 nil 直接抛错**，`Script.Load` 期或首个调用点，整块中断 |
| `entity:isa("Xxx")` | 返回 **false，静默** → 逻辑「不报错但永不触发」，最难定位 |
| `Script.Load("lua/Xxx.lua")` / `kShowAsClass["Xxx"]` 一类字符串 | 只有**该文件在 344/345 都存在**才安全；文件被 345 删掉时抛 `Unable to load` |

### 4.1 `FogOfWarEntity` 例外登记（批准依据：底账 §3b 雾正文 + 344 无雾功能）

| 文件:行 | 用法 | 判定 |
|---|---|---|
| `CNBalance\344Reforge\MapBlipMixin.lua:15` | `Script.Load("lua/FogOfWarEntity.lua")` | 必须 —— 雾实体本体只有 345 有 |
| `CNBalance\344Reforge\MapBlipMixin.lua:150` | `self:isa("FogOfWarEntity")` | 正常判定 |
| `CNBalance\344Reforge\MapBlipMixin.lua:181` | `if not self:isa("FogOfWarEntity") then` | 早期返回守卫 |
| `CNBalance\344Reforge\MapBlipMixin.lua:292` | `assert(not self:isa("FogOfWarEntity"))` | 断言 |
| `CNBalance\344Reforge\MapBlipMixin.lua:311` | `CreateEntity(FogOfWarEntity.kMapName)` | **必须** —— 靠类表取 `kMapName`，删了就崩 |
| `CNBalance\344Reforge\MapBlipMixin.lua:380 / 387 / 558` | `assert(self:isa(...))` / `if self:isa(...)` | 判定 |
| `CNBalance\344Reforge\MapBlip.lua:119` | `owner:isa("FogOfWarEntity")` | 同上（雾正文配套） |
| `CNBalance\344Reforge\bots\BotUtils.lua:695` | `if not HasMixin(entity, "MapBlip") or entity:isa("FogOfWarEntity") then return end` | **永假守卫**：344 基线不会有雾实体；写它是为了让钉版正文在 345 存档/回放里也不把雾 blip 当瞄准目标。`isa` 对未加载类名返回 false，不抛错 → 安全 |
| 注释 4 处：`344Reforge\MapBlipMixin.lua:17`、`344Reforge\bots\BotUtils.lua:690 / 692`、`344Reforge\FileHooks.lua:254` | 说明性文字 | 不算引用 |

结论：`FogOfWarEntity` 的生命周期完全绑在 `344Reforge\` 那两份雾正文上，**只允许出现在这两份正文与该守卫里**。

### 4.2 反向：344 有、345 没有的 10 个类

| 类名 | 344 声明文件 |
|---|---|
| `AIBlackboard` | `lua/bots/AIBlackboard.lua` |
| `BrainParams` | `lua/bots/BrainParams.lua` |
| `ButtonEmitter` | `lua/ButtonEmitter.lua` |
| `GUIChangelog` | `lua/menu/GUIMainMenu_Changelog.lua` |
| `GUICredits` | `lua/menu/GUICredits.lua` |
| `GUIMainMenuNews` | `lua/menu/GUIMainMenuNews.lua` |
| `ParticleEffect` | `lua/ParticleEffect.lua` |
| `SoundEffect` | `lua/SoundEffect.lua` |
| `Ticker` | `lua/menu/Ticker.lua` |
| `TimedEmitter` | `lua/TimedEmitter.lua` |

用法：钉版正文（跑 344 原件）可以继续用它们；**任何跑 345 正文的目标、任何 345 侧 `Script.Load` 链都不得引用**，
因为 345 里这些文件已删。现状：这 10 个名字在我们的 mod 语料里没有对应 `Script.Load` 需求。

---

## 5. 复跑口径

全部纯只读（PowerShell 5.1，脚本内**不要写中文**——无 BOM 的 `.ps1` 会被按 GBK 解码，含中文字面量直接报「意外的标记」）：

| 目标 | 做法 | 期望 |
|---|---|---|
| Balance 键差集 | 对 `Balance.lua` / `BalanceHealth.lua` / `BalanceMisc.lua` 两侧全局键值正则求差（**按最后出现取值**，否则漏 `kSentryAttackBulletsPerSalvo`） | 155+9+5 新增、39+20+16 改值、11 删 |
| `kMinimapBlipType` | 读 `lua\Globals.lua` 的 `kMinimapBlipType = enum` 块，抽单引号字符串；344 侧读 `%TEMP%\cnb344\lua\Globals.lua` | **70 / 54 / 16 / 0**，首个错位下标 **17（0-based）** |
| 类名差集 | zip 逐条目 + `ns2\lua\**\*.lua`，正则 `(?m)^\s*class\s*\(?\s*["'](\w+)["']` | 864 / 869 / **15**，`GONE` **10** |
| 实体筛选 | 对 15 个差集名逐个在 `ns2\lua` 全文找 `Xxx.kMapName` 或 `kMapName = "Xxx"` | **10 个命中**（= §4 全表） |
| techId 差集 | 同两棵树，正则 `kTechId\.(\w+)` 全匹配取并集再求差 | 442 / 486 / **44** / 344-only **0** |
| 我们的引用 | 两仓 `output\lua` 全部 `*.lua`（排除 `.qoder`），对 §2a 16 名 + §4 10 名做 `(?<![\w])NAME(?![\w])` 逐行匹配 | 16 个 blip 名 **0 命中**；9 个实体 **0**、`FogOfWarEntity` **14**（10 代码 + 4 注释） |

本体升版（346+）后：先重跑差集，再对本表做增删，最后重跑「我们的引用」确认没有新泄漏。

## 6. 命中后的判定四步

1. **在注释里** → 保留，但注明它是 345-only（避免下次被当成可用符号照抄）。
2. **在 `isa("X")` 里** → 不崩（返回 false）。必须能说清「为什么要写一个永假判定」，否则删掉。
3. **`X.k常量` / `kMinimapBlipType.X` / `kTechId.X` / `CreateEntity(X.kMapName)`** → **必崩**（enum 还会中断整个 chunk），必须改 344 对应物或整段移除。
4. **纯字符串**（`Script.Load` 路径、`kShowAsClass` 表键、`GetAdvancedOption` 键名）→ 先确认目标文件在该 build 存在；345 独占件要么按 §4.1 登记，要么不走。

违反本条且未登记的，一律按「缺陷」处理而不是「风格问题」——它不会在静态检查里报，只会在某一局里静默失效。

---

## 7. 平衡相关候选分层（46 条）

> **口径提示（先读这条）**：本节正文里出现的 `§1`…`§12.9`、`FileHooks.lua:xxx`、「A 档 / B 档 / C 档」「PIN-*」「G1–G6」
> **一律指底账** [`344Reforge-README.md`](344Reforge-README.md) 的章节与行号，不是本文的 §1–§6；本文自己的章节写作 `7.1` / `7.2` / `7.3`。
> **现状结论**：46 条候选里 **已钉 6**（G1 组 A04/A05/A07/A13/A14/A18）、**已定档不钉 3**（A01/A02/A03）、
> 余 **37 条维持现状**，`pin-exec` 结案为「不扩钉」。

### 7.1 分层（**189 个债**（底账 §12.2 现值）里筛出 46 个 → 已钉 6，已定档不钉 3，余 37 条维持现状）

筛法：在「仍跑 345 正文」的文件里抓**数字常量行与 balance 关键字**（`hits`），再按性质分档。
`diff` 是归一换行后的差异行数。

**`hits` 计数定不了性质**：G1 六成员曾按 `hits` 标成「能量捕获数值 / 孢子伤害 / 背包容量 / 弹道散布 / 腐蚀强度」，
实跑 `git diff --no-index -U0` 后 `ResourceTower_Server` 与 `Spores` 的**含数字差异行 = 0**，其余四条的差异都是
守卫/循环/接口重构 → **六件全部不含 gameplay 数值差**，逐条定论见 `7.2` 行内。

**G1 六件已钉**：A04 / A05 / A07 / A13 / A14 / A18 全部钉进 `344Reforge\` 并注册 `replace`，
钩位现值 `FileHooks.lua` **L340-355**（逐件 md5 见 `7.2` 行内）⇒ A 档剩 **13 条未处置**，B/C 档 24 条不变。

**A01 / A02 / A03 定档不钉**（实测依据见 `7.2` 与 `7.3`）⇒ A 档未处置的正是这 13 条 + B/C 档已定档不动的 24 条。

**A 档（22 个，影响数值或服务端判定）**

| 文件 | hits | diff | 已核细节 |
|---|---|---|---|
| `PlayerRanking.lua` | 50 | 555 | 16 行是真正的 balance 数值；方法群已被 345 挑进 `PlayerRanking_Server.lua` |
| `Entity.lua` | 28 | 580 | 345 新增 `RadiusDamageMultiPoint`（L676）+ `kMaxRadiusDamageDepth = 8`（L737）；15 个 345-only 函数在活世界 **live 调用 0**（唯一调用方 `Mine.lua` 已被 `CNBalance/FileHooks.lua:137` replace 顶掉），两仓 mod 侧对它 **0 引用** → 符号面可钉；逐函数实测（`7.3`）**四道门全过**，但钉 = 出生点选择算法退回 344 → **不是零行为差**；**→ 定档不钉** |
| `thunderdome/ThunderdomeRules.lua` | 18 | 178 | 1774→1614 行，num 5 / fn 0（全是 344 侧的 `GetUserStat_Int` 统计行） |
| `ScoringMixin.lua` **✅ 已钉** | 18 | 38 | 扣分/助攻判定（实测无数值差，按 G1 整组补钉一并钉） |
| `ResourceTower_Server.lua` **✅ 已钉** | 11 | 28 | 能量捕获数值（实测含数字差异行 = 0） |
| `WebableMixin.lua` | 10 | 21 | 网络变量 `webDuration`/`timeWebbed` 在活世界**零消费者** |
| `CorrodeMixin.lua` **✅ 已钉** | 10 | 17 | 腐蚀强度（实测无强度数值差，只少一个 `MobileTarget` 守卫） |
| `AlienSpectator.lua` | 8 | 10 | 225→227，num 2（`timeWaveSpawnEnd` 从字段改成 local） |
| `AlienActionFinderMixin.lua` | 6 | 17 | 87→104，num 3（`kIconUpdateRate = 0.25`） |
| `AFKMixin.lua` | 6 | 16 | 212→222，num 3（`timeLastNotAFK` 哨兵值） |
| `DamageEffects.lua` | 5 | 16 | 受击特效选择 |
| `InfestationTrackerMixin.lua` | 5 | 35 | 感染占地 |
| `DropPack.lua` **✅ 已钉** | 5 | 83 | 背包容量/重量（实测差异行 = 0，是落地/拾取重构） |
| `Weapons/Alien/Spores.lua` **✅ 已钉** | 4 | 19 | 孢子伤害（实测含数字差异行 = 0） |
| `PowerConsumerMixin.lua` | 4 | 40 | 网络变量 `powerBattery`/`lastBatteryCheckTime` 零消费者 |
| `AchievementGiverMixin.lua` | 3 | 29 | 240→257：345 删了 `self:GetClient() and` 一层守卫 |
| `HiveVisionMixin.lua` | 3 | 18 | 142→154，num 2（视野变化节流 1s） |
| `Weapons/BulletsMixin.lua` **✅ 已钉** | 3 | 41 | 弹道散布（实测 4 个含数字差异行无一散布数值） |
| `Commander_Server.lua` | 3 | 60 | 869→845，num 0 / fn 0（纯结构差） |
| `MarineBuy_Client.lua` | 2 | 2 | 一行 |
| `FlinchMixin.lua` | 2 | 6 | 211 = 211 行，纯改体 |
| `Onos_Client.lua` | 2 | 11 | 表现层 |

**B 档（6 个，新增接口/能力，钉了会剥掉特性）**

| 文件 | hits | diff | 345 新增 |
|---|---|---|---|
| `bots/BotTeamController.lua` | 9 | 282 | 193→419 行、**12 个新法**（`GetNumCommanderBots`/`GetCanRunBotAction`/`MarkBotActionRun`/`GetTeamUpdateAction`/`GetTeamNeedsBotUpdate`/`GetIsActive`/`GetHasPendingBotUpdate`/`EnsureRebalanceCallback`/`AddCommanderBot`/`RemoveNonCommanderBots` …）→ **故意不钩**，理由在 `FileHooks.lua` L160-167 |
| `Commander.lua` | 9 | 94 | 518→572，**4 个新导出**：`GetTechIdCooldowns`/`SetTeamTechCooldown`/`SendTeamTechCooldowns`/`Commander:SendActiveTechCooldowns`（队伍冷却，§8.2 的 `teamcooldowns` 就是它） |
| `Utility.lua` | 4 | 428 | 3048→3228，新增 `bit_band`/`bit_bor`/`BitMask64_CreateTable`/`BitMask64_Split`/`BitMask64_Combine`；`math.round` 在 L2142（§3b 依赖它） |
| `PathingUtility.lua` | 7 | 66 | 366→430，新增 `AddVentLinkEnd`/`AddVentLinkBlocker`/`SendVentOverrides`（地图 `nav_vent_link` 覆盖） |
| `ScriptActor_Server.lua` | 4 | 30 | 195→225，新增 `GetCanSkipIdlePhysics`（空闲物理跳过） |
| `Client.lua` | 2 | 76 | 1877→1925，**A1 崩溃点就在这里**（L798-837 失焦恢复环境音）→ 永远不钉 |

**C 档（18 个，纯面板 / 表现 / 菜单）**：`GUIGameEndStats`（345/7158，3129→5371，num 195、fn 8，345 的 EAL/TSS 结算面板）、
`Hud/GUIPlayerStatus`（37/101）、`GUIInsight_PlayerFrames`（15/250）、`GUIDeathStats`（11/75）、
`GUISelectionPanel`（8/16）、`MarineCommanderTutorial`（6/6）、`GUI/GUIRenderedStatusManager`（6/307）、
`GUIDamageIndicators`（4/5，344 用 `table.icount`、345 用 `#`）、`graphs/LineGraph`（4/65）、
`menu2/QuickPlay/GUIMenuQuickPlayPopup`（4/22）、`Loading`（4/35）、`OnShadowOptionMixin`（4/5）、
`GUIAuraDisplay`（3/11）、`GUIChat`（3/113）、`AdvancedOptions`（2/164，我们只 post，A6）、
`GUIMapAnnotations`（2/156）、`GUILeftRailgunDisplay`（2/4）、`GUIRightRailgunDisplay`（2/4）。

⇒ **钉与不钉属 `pin-exec` 决策面**。已过全部门禁的只有 `Entity.lua`；G1 六件已钉且与 344 语料逐字节对齐（§3）；
其余 A 档只做了符号/调用面普查，未逐个追过数值含义。B 档一旦钉，对应的 345 能力（队伍冷却、
vent link 覆盖、bot 控制器、空闲物理）会直接消失 → **建议不钉**。

### 7.2 逐项勾选表 46 条（勾了才动）

> **勾 = 把该文件的 344 正文钉进 `344Reforge\` 并在 `344Reforge\FileHooks.lua` 注册 `replace` 钩**
> → 该文件的 345 版从此**完全不加载**。不勾 = 维持现状（继续跑 345 正文）。
> **一条都不勾 = `pin-exec` 结案为「不扩钉」**（同 §11 末尾的默认语义）。
> 行内两个数字：**`hits`** = 数字常量/balance 关键字命中行，**`diff`** = 归一换行后的差异行数；计数只作线索，定性必须看 diff 正文。
> G1 六条的钩位现值依次 **`FileHooks.lua` :340 / :343 / :346 / :350 / :352 / :355**（`§4-F` `§4-G` 撤件后整体下移，按现值引用）。
> 本表的 46 条**不计入** §11 的 Q 项计数（那是发布项），也不计入 §6 的 P 项（那是已定档问题）。
> `[x]` = 已钉（六条），`[ ]` = 不钉（40 条）：A01 / A02 / A03 已逐条实测定档，G3 十条、G5 B 档六条、G6 C 档
> 十八条未逐行实测，按 `7.1` 的分层维持现状 → **`pin-exec` 结案为「不扩钉」**。
> 钉一件的完整顺序：双向悬空门（底账 §12.6）→ `Script.Load` 目标核查 → 从 344 语料逐字节取正文 → 注册钩
> → 同步 295 → 复跑底账 §12.2 / §12.3 总账。**发布（写落盘库 / 上传）手工做**（§11 抬头）。

**A 档 —— 影响数值或服务端判定（22 条）**

- [ ] **PIN-A01** `PlayerRanking.lua`（50 / 555）—— 其中 16 行是真正的 balance 数值。**耦合**：345 把方法群整体拆进了独占的 `PlayerRanking_Server.lua`（靠 `PlayerRanking.lua:107` 加载，后者 L9 又加载 `ProgressionUnlocks_Server.lua`）。**链已实测**：344 的 `PlayerRanking.lua`（657 行）**自带**
  `SetCommanderEntranceTime`(L198) / `SetCommanderExitTime`(L209) / `EndGame`(L293) / `InsertPlayerData`(L378) /
  `EndGameStatsResults`(L223) → **钉 A01 不会让 `NS2Gamerules` 的调用落空**。
  真实代价：`PlayerRanking_Server.lua`（1026 行）失去唯一加载方 L107 → `nominatedCommander` 椅子交接记账（L133-142）、
  `OnClientDisconnect` 的 nominee 清理（L169-175）、TD 私有赛处理（`tdIsPrivate` + `CommitPrivateTDSteamStats` L275）
  全部消失，连带 `ProgressionUnlocks_Server.lua` 只剩 `ThunderdomeRules.lua` L13 一个加载方（与 A03 同勾则归零）。
  → **定档：不钉**（不崩，但等于把 345 的结算体系整体退回 344）。
  **旧记录里「共存无冲突」不成立**：不钉 A01 = L133-142 的 nominee 缓存在跑，而清理它的 345 转发在被钉掉的
  `NS2Gamerules:OnClientDisconnect` 里 → 指挥 bot 断线即留死句柄 → hive 上椅死循环刷屏（完整链路见 §4-A11）。
  现由 post 侧补钩关掉，**不改变本条「不钉」的定档**；新钩带 `playerRanking.OnClientDisconnect` 的 nil 守卫
  → 日后若改判钉 A01，它变惰件而非报错，届时 nominee 面整体消失，未补的那条 `SetCommanderExitTime` 记账也随之失效
  （底账 §12.9 `comm-nominee-cleanup-live`）。
- [ ] **PIN-A02** `Entity.lua`（28 / 580）—— **唯一已过完整可钉性门禁**：15 个 345-only 函数在活世界 live 调用 0（唯一调用方 `Mine.lua` 已被 `CNBalance/FileHooks.lua:137` replace 顶掉），两仓 mod 侧 0 引用。代价：丢 345 的 `RadiusDamageMultiPoint`（L676）+ `kMaxRadiusDamageDepth = 8`（L737）多点半径伤害。
  **逐函数实测（`7.3`）四道门全过，但「钉了无行为差」不成立**：真正该钉的不是半径伤害（那件当前是死码），而是
  ① **`GetRandomClearSpawnPoint` 选点算法两侧不同**（344 = `player:SpaceClearForEntity()` + `spawnOrigin.y + .5`，全堵时
  `return nil` + Print；345 = `GetSpawnClearance()` 按周围玩家距离打分、必返回一个点）；② 20 个 `GetEntities*` 查询函数的
  **实现换法**（345 走引擎 tag 索引 + scratch 表复用，344 走 `Shared.GetEntitiesWithClassname` + Lua 过滤）→ 性能/GC 差异，
  bot tick 路径可感知；`RadiusDamage` 签名两侧逐字相同；三个活世界调用点都带 nil 守卫 → **不崩**。
  → **定档：不钉**（第 5 道门 `SpaceClearForEntity` 未证 + 两处真实行为差，收益不够）
- [ ] **PIN-A03** `thunderdome/ThunderdomeRules.lua`（18 / 178）—— 1774→1614 行，num 5 / fn 0（差全是 344 侧的 `GetUserStat_Int` 统计行）。耦合：它 L13 是 `ProgressionUnlocks_Server.lua` 的两个加载方之一（另一个是 `PlayerRanking_Server.lua` L9，而那只靠 A01 不钉才活着）→ **A01 + A03 同勾则该件 0 加载方**。**未逐行 diff**（只做了加载方核查）→ **定档：不钉**（随 A01 一并结案）
- [x] **PIN-A04** `ScoringMixin.lua`（18 / 38）—— **已钉**。344 784 行 / 345 778 行，真实改动只三处：
  ① 345 **删了** `ScoringMixin:OnCommanderStructureLogout`（344 L292-299，下椅即关 time-set）；② `SetCommanderEntranceTime`
  加「已有 open set 就不再插入」守卫；③ `SetCommanderExitTime` 去掉两个 assert、`repeat` 改 `for`、删掉
  `Log("Warning: Did not find empty exit slot…")`。**那 18 个 `hits` 全是 `weightedCommanderTimes` 的字段访问与 time 参数，
  没有一个 gameplay 数值**（逐行实测无数值差）→ 钉回 344 = 把 345 的「提名指挥官按整局跟踪」退回成「按上下椅分段」，
  **平衡零收益**。
  崩溃面不存在，但**不是我们的功劳**：`bishop\FileHooks.lua:49-51` 以 `post` 挂 `bishop\fixes\ScoringMixin.lua`
  （29 行，L11-26 重定义 `SetCommanderExitTime`，带 `#sets == 0 → return false`），344 那两个 assert 会被它盖掉——
  因为未钉的 `PlayerRanking_Server.lua:325` 正是对**每个** Team1/Team2 玩家调它（344 的 `EndGame` L326-331 只调
  `SetExitTime`，不碰指挥官 set），真钉了也是 bishop 版在跑。另有 `CNBalance/FileHooks.lua:70` 的
  `CNBalance/Mixin/ScoringMixin.lua` post（不碰 commander time）与 `CNCommunityRank/ScoringMixin.lua` post（也不碰）
  → 本文件实为 **四层叠加**（vanilla + bishop + CNBalance/Mixin + CNCommunityRank），生效的 commander 时间逻辑是 bishop 那份。
  **正文 md5 `F32D4101`**（23254B/784CR，与 344 语料逐字节等），钩在 `FileHooks.lua:340`。
  行为变化（六件里**唯一一例**）：提名指挥官时长从「整局跟踪」退回「按上下椅分段」→ §11 Q-1 盯点。
- [x] **PIN-A05** `ResourceTower_Server.lua`（11 / 28）—— **实测：含数字差异行 = 0**（89→91 行，+17/-15，函数集 5=5 无增删）
  → 那 11 个 hits 全是文件里本来的常量，**不是差异**；无 energy capture 数值差。另 `CNBalance/FileHooks.lua:29` 已 post 我们自己的
  `Structures/ResourceTower_Server.lua`。→ **已钉（G1 整组补钉）**：md5 `4400D4E9`（2355B/89CR），钩 `FileHooks.lua:343`；我们的 post 仍在最上层覆盖 `OnUpdate`
- [ ] **PIN-A06** `WebableMixin.lua`（10 / 21）—— 网络变量 `webDuration`/`timeWebbed` 在活世界**零消费者** → 钉了无行为差
- [x] **PIN-A07** `CorrodeMixin.lua`（10 / 17）—— **实测：含数字差异行 = 2，且是同一行的改写**（220→221 行，+10/-9，
  函数集 10=10）：345 把 `Shared.GetTime()` 缓存成 `currentTime` 并给地虫隧道腐蚀判定加了 `HasMixin(self, "MobileTarget")` 守卫
  → **无腐蚀强度数值差**，钉回去 = 拿掉那个守卫。→ **已钉（G1 整组补钉）**：md5 `681DAB88`（6628B/219CR），钩 `FileHooks.lua:346`；无任何 post 叠在本件上
- [ ] **PIN-A08** `AlienSpectator.lua`（8 / 10）—— 225→227，num 2（`timeWaveSpawnEnd` 从字段改成 local）
- [ ] **PIN-A09** `AlienActionFinderMixin.lua`（6 / 17）—— 87→104，num 3（`kIconUpdateRate = 0.25`）
- [ ] **PIN-A10** `AFKMixin.lua`（6 / 16）—— 212→222，num 3（`timeLastNotAFK` 哨兵值）
- [ ] **PIN-A11** `DamageEffects.lua`（5 / 16）—— 受击特效选择
- [ ] **PIN-A12** `InfestationTrackerMixin.lua`（5 / 35）—— 感染占地
- [x] **PIN-A13** `DropPack.lua`（5 / 83）—— **实测：背包容量 / 重量的差异行 = 0**（227→212 行，+39/-54，函数集 8=8）。
  真差异是**拾取与落地检测重构**：345 新增 `self:SetRelevancyDistance(25)`、删掉 344 的 `lastOnGroundUpdate + 0.1` 节流与
  `fallSpeed = 0` 重置、改为按 `pickupRange > 1` 选目标。**接缝**：`CNBalance/FileHooks.lua:134` 已对 `lua/DropPack.lua` 挂 post，
  而 `CNBalance\DropPack.lua:33/35` 正是在重写 345 已删的那段 `lastOnGroundUpdate` 节流 → 本件已是「345 正文 + 我们的 post」混合态。
  → **已钉（G1 整组补钉）**：md5 `06E15C6B`（7149B/226CR），钩 `FileHooks.lua:350`。**反而更自洽**：
  我们的 `CNBalance\DropPack.lua` post 本来写的就是 344 口径（L33/35 的 `lastOnGroundUpdate + 0.1` 节流、L41 `fallSpeed = 0`），
  钉 344 后正文与 post 同一套语义，post 仍整体覆盖 `OnUpdate`
- [x] **PIN-A14** `Weapons/Alien/Spores.lua`（4 / 19）—— **实测：含数字差异行 = 0**（212→207 行，+8/-13，函数集 15=15）
  → **无孢子伤害数值差**。→ **已钉（G1 整组补钉）**：md5 `B61C2BFB`（5960B/211CR），钩 `FileHooks.lua:352`
- [ ] **PIN-A15** `PowerConsumerMixin.lua`（4 / 40）—— 网络变量 `powerBattery`/`lastBatteryCheckTime` **零消费者** → 钉了无行为差
- [ ] **PIN-A16** `AchievementGiverMixin.lua`（3 / 29）—— 240→257：**345 删了 `self:GetClient() and` 一层守卫** → 钉 = 把那层守卫加回来
- [ ] **PIN-A17** `HiveVisionMixin.lua`（3 / 18）—— 142→154，num 2（视野变化节流 1s）
- [x] **PIN-A18** `Weapons/BulletsMixin.lua`（3 / 41）—— **实测：含数字差异行 = 4，但无一个是散布数值**（54→77 行，+34/-10）。
  345 新增 `BulletsMixin:ApplyBulletStats(target, group, numBullets)`（霰弹逐弹粒统计）；**其唯一调用方是 345 的
  `Weapons/Marine/Shotgun.lua:392`，而 Shotgun 已被 `344Reforge/FileHooks.lua:137` replace 钉成 344** → 该新函数在活世界
  **当前就是死代码**（全仓 grep：`core\lua` / 344 语料 / 两仓 mod 侧均 0 命中）→ 钉 A18 不会造成落空调用，但也不会改变任何行为。
  → **已钉（G1 整组补钉）**：md5 `FA4F05EC`（1816B/53CR），钩 `FileHooks.lua:355`。我们叠在上面的
  `CNBalance\Mixin\BulletsMixin.lua`（post）包的是 `ApplyBulletGameplayEffects`——344/345 都有该方法（only-in-344 = 0）
  → 包裹在钉后仍成立
- [ ] **PIN-A19** `Commander_Server.lua`（3 / 60）—— 869→845，num 0 / fn 0（**纯结构差，钉了无数值收益**）
- [ ] **PIN-A20** `MarineBuy_Client.lua`（2 / 2）—— 一行
- [ ] **PIN-A21** `FlinchMixin.lua`（2 / 6）—— 211 = 211 行，纯改体
- [ ] **PIN-A22** `Onos_Client.lua`（2 / 11）—— 表现层

**B 档 —— 钉了会剥掉 345 能力（6 条，分层建议不钉）**

- [ ] **PIN-B01** `bots/BotTeamController.lua`（9 / 282）—— 193→419 行、**12 个新法**。`FileHooks.lua` L160-167 已写不钩理由
- [ ] **PIN-B02** `Commander.lua`（9 / 94）—— 518→572，**4 个新导出**（队伍冷却）。§8.2 的 `teamcooldowns` 就靠它
- [ ] **PIN-B03** `Utility.lua`（4 / 428）—— 3048→3228，新增 `bit_band`/`BitMask64_*`；**`math.round` 在 L2142，§3b 的雾依赖它** → 钉前必查
- [ ] **PIN-B04** `PathingUtility.lua`（7 / 66）—— 366→430，新增 vent link 覆盖三法
- [ ] **PIN-B05** `ScriptActor_Server.lua`（4 / 30）—— 195→225，新增 `GetCanSkipIdlePhysics`
- [ ] **PIN-B06** `Client.lua`（2 / 76）—— 1877→1925，**A1 崩溃点 L798-837 就在这里** → 底账已写「永远不钉」

**C 档 —— 纯面板 / 表现 / 菜单（18 条，无 gameplay 数值面）**

- [ ] **PIN-C01** `GUIGameEndStats`（345 / 7158）—— 3129→5371，num 195 / fn 8，345 的 EAL/TSS 结算面板。**跨仓耦合**：Booting 侧 `CNLocalize/GUIGameEndStats.lua` 是 Q-14 待发件
- [ ] **PIN-C02** `Hud/GUIPlayerStatus`（37 / 101）
- [ ] **PIN-C03** `GUIInsight_PlayerFrames`（15 / 250）
- [ ] **PIN-C04** `GUIDeathStats`（11 / 75）
- [ ] **PIN-C05** `GUISelectionPanel`（8 / 16）
- [ ] **PIN-C06** `MarineCommanderTutorial`（6 / 6）
- [ ] **PIN-C07** `GUI/GUIRenderedStatusManager`（6 / 307）
- [ ] **PIN-C08** `GUIDamageIndicators`（4 / 5）—— 344 用 `table.icount`、345 用 `#`
- [ ] **PIN-C09** `graphs/LineGraph`（4 / 65）
- [ ] **PIN-C10** `menu2/QuickPlay/GUIMenuQuickPlayPopup`（4 / 22）
- [ ] **PIN-C11** `Loading`（4 / 35）—— 它是 345 独占 `GUI/FontFallback.lua` 的三个加载方之一（L6）；钉了**不会断链**（`GUI/FontGlobals.lua` L13 + `GUIItemExtras.lua` L14 仍加载）
- [ ] **PIN-C12** `OnShadowOptionMixin`（4 / 5）
- [ ] **PIN-C13** `GUIAuraDisplay`（3 / 11）
- [ ] **PIN-C14** `GUIChat`（3 / 113）—— 它是 345 独占 `GUIChatBox.lua` 的**唯一**加载方（L11）→ 钉了 `GUIChatBox` 变死件
- [ ] **PIN-C15** `AdvancedOptions`（2 / 164）—— **已定档为只 post（A6）** → 勾它与既有定档冲突，要改就得一并重谈 A6
- [ ] **PIN-C16** `GUIMapAnnotations`（2 / 156）
- [ ] **PIN-C17** `GUILeftRailgunDisplay`（2 / 4）
- [ ] **PIN-C18** `GUIRightRailgunDisplay`（2 / 4）

**分组勾选组号（对话里说组号即可，与逐条编号等价）**

| 组号 | 个数 | 覆盖条目 | 性质 |
|---|---|---|---|
| **G1 战斗数值** | 6 | A04 `ScoringMixin`、A05 `ResourceTower_Server`、A07 `CorrodeMixin`、A13 `DropPack`、A14 `Spores`、A18 `BulletsMixin` | 六条逐行实测**全部不含数值差**（「直接改 gameplay 数值」那套性质标签系 `hits` 计数误判）→ 按整组补钉，**六条已全部钉进 `344Reforge\` ✅**（见 `7.1`） |
| **G2 结构/零收益** | 4 | A02 `Entity`、A06 `WebableMixin`、A15 `PowerConsumerMixin`、A19 `Commander_Server` | A06/A15 零消费者、A19 纯结构差 → 钉了无行为差；**A02 经 `7.3` 四道门实测后定档不钉** → **G2 整组结案，无一钉** |
| **G3 统计与守卫** | 10 | A08、A09、A10、A11、A12、A16、A17、A20、A21、A22 | 多为表现/统计；A16 是 345 删掉的 `GetClient()` 守卫 |
| **G4 有加载链耦合** | 2 | A01 `PlayerRanking`、A03 `thunderdome/ThunderdomeRules` | 勾了要先实测 `PlayerRanking_Server` → `ProgressionUnlocks_Server` 两级链 |
| **G5 B 档** | 6 | B01–B06 | 钉 = 剥 345 能力 → **建议全不钉**（B06 `Client.lua` 永不钉） |
| **G6 C 档** | 18 | C01–C18 | 无 gameplay 数值面 → **建议全不钉** |

A 档 22 条 = G1+G2+G3+G4，四组**互斥不重叠**。已过完整门禁的只有 **A02**（在 G2）；
**C15 `AdvancedOptions`** 与已定档的 A6（只 post）冲突，**C01** 有跨仓耦合 → 这两条不建议单独钉。

**逐条实测方法论（适用于未处置的 37 条）**

1. **`hits` 高 ≠ balance 数值**。A04 的 18 命中全是字段访问与时间参数 → 定性必须看 diff 正文，不能看计数。
2. **静态符号查不出语义错配**。344 的 `SetCommanderExitTime` 带 `assert(#sets >= 1)`，而 345 的调用方对
   每个队员都调它 —— 单看「函数存在」会判成安全，实读两侧才能看出必须靠 bishop 的 post 兜底。
3. **查钉前必须先查该目标上有几层 post**。`ScoringMixin` 实际是 vanilla + `bishop/fixes/` post +
   `CNBalance/Mixin/` post + `CNCommunityRank/` post **四层**，最终生效的是最后注册的那层。
4. **函数集合比对必须同时抓全局函数**（`function GetX(`）、`local function` 与 `X = function`。只抓
   `function X:Y` 会把 `Entity.lua` 这种以全局函数为主的文件误判成「5/5 无差」。
5. **判「多传参」必须按括号深度数顶层逗号**，不能数整行逗号 —— 按行计数会把 `GetEntitiesWithMixinForTeamWithinRange`
   假报成 76 条（实为 0）。同时解析 replace 目标集要用 `Get-Content -Raw`（`[System.IO.File]::ReadAllText` 对
   `Get-ChildItem` 的 FullName 可能抛「不支持给定路径的格式」，一旦静默失败，目标集 = 0 → 全部误标 LIVE）。

### 7.3 A02 `Entity.lua` 逐函数实测（四道可钉性门）

语料：`%TEMP%\cnb344\lua\Entity.lua`（344，**750 行 / 45 块**）↔ 345 `ns2\lua\Entity.lua`（**998 行 / 59 块**）。
按函数切块后 **23 个共有块改体**、14 块只在 345、only-in-344 = 1（`compareDistance`，345 改名 `CompareSortDistance`）。
改体的共有块全是 `GetEntities*` 查询 + `RadiusDamage` + `GetRandomClearSpawnPoint` + `Shared.GetEntitiesWithTagInRange`。

| 门 | 判据 | 实测 |
|---|---|---|
| 1 符号缺失 | 345-only 全局函数在活世界是否有调用方 | **15 个 live = 0**（`CompareSortDistance` / `CountEntitiesForTeam` / `CountEntitiesWithFilter` / `CountEntitiesWithMixinForTeam` / `CountTeamEntitiesInList` / `GetFirstEntityForTeam` / `GetFirstEntityWithFilter` / `GetFirstEntityWithinRange` / `GetListEntitiesWithinXZRange` / `GetSpawnClearance` / `GetTeamFilter` / `HasVisibleState` / `IsNotCommander` / `IsOnTeam` / `RadiusDamageMultiPoint`）。唯一调 `RadiusDamageMultiPoint` 的 `mine.lua` mode=replace → 死码；`CountEntitiesForTeam` dead=10、`GetFirstEntityWithinRange` dead=4、`GetTeamFilter` dead=4，全同 |
| 2 出参变更 | 345 给 `GetEntitiesWithFilter(entityList, filterFunction, results)`、`GetEntitiesForTeam(className, teamNumber, results)`、`GetEntitiesWithMixinForTeamWithinRange(mixinType, teamNumber, origin, range, results)` 加了出参 → 钉后多传一参被静默忽略 | 全语料（345 `ns2\lua` + `core\lua` + 两仓，replace 目标集 **263** 条）按括号深度数顶层逗号：`GetEntitiesForTeam` 多传仅 **3 处**，全在已 replace 的正文里（`AlienTeam.lua:262`、`MarineTeam.lua:475`、`NS2Gamerules.lua:1212`）→ **存活 0**；`GetEntitiesWithFilter` 仅 `Entity.lua` 自调；`GetEntitiesWithMixinForTeamWithinRange` **0**；`Shared.GetEntitiesWithTagInRange` 两侧签名本就同为 5 参 |
| 3 签名一致 | 伤害主入口 | `RadiusDamage(entities, centerOrigin, radius, fullDamage, doer, ignoreLOS, fallOffFunc, useXZDistance)` 344 L504 / 345 L676 **逐字相同** |
| 4 nil 分支 | 344 `GetRandomClearSpawnPoint` 全堵时 `return nil` + `Print`；345 用 `GetSpawnClearance` 打分、**必返回** `bestSpawnPoint` → 钉后新增 nil 可能 | 三个活世界调用点全带守卫：`ConsoleCommands_Server.lua:195-196`（`spawn = spawnpoint and spawnpoint:GetOrigin()`）、`Gamerules.lua:174-175`（`if (spawnPoint ~= nil) then`）、`Team.lua:550-551`（`if spawnPoint ~= nil then`）；且 **344 原文同样带这些守卫** → 不崩 |

**结论：四门全过，但 A02 不是「钉了无行为差」**，真实差异两处：

1. **出生点选择算法不同**。344（L644）走 `player:SpaceClearForEntity(spawnOrigin)` + `spawnOrigin.y = spawnOrigin.y + .5`，
   全堵则 `Print` + `return nil`；345（L893）改为 `local players = GetEntities("Player")` + `GetSpawnClearance` 距离打分，
   `clearance >= 0` 即返回、否则返回 `bestSpawnPoint`（**永不 nil**）。钉 344 = 随机出生更挑空地，极端局面会走 nil 分支（已有守卫）。
2. **20 个 `GetEntities*` 查询的实现换法**（344 走 `CLambda [=[...]=]` 遍历，345 走集合 + 出参复用）——
   语义等价，性能与 GC 行为不同。

**定档：不钉**。理由：四门虽过，但第 5 道门（344 的 `GetRandomClearSpawnPoint` 要调
`player:SpaceClearForEntity()`，该引擎绑定在 345 二进制里是否还在）**未实测** —— 底账 §4-C 的引擎绑定普查
只覆盖已钉的 344Reforge 正文，不含本件；叠加它有两处真实行为差而收益只是堵住一个 live 调用为 0 的符号面
→ 风险/收益不划算。`Entity.lua` 继续跑 345 正文 + `CNBalance\FileHooks.lua:12` 的一条 post；
`344Reforge\FileHooks.lua:164` 那句「Entity.lua being unpinned」注释**仍然成立，不用改**。

---

## 分面文档

本文只留**平衡面**（Balance 常量 / `kTechId` / entityname / blipId）。两项非平衡面各自成文：

| 面 | 位置 | 权威仍是 |
|---|---|---|
| Options 19 个开关键 | [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md) 的「Options 与高级页」一节（A–F 六组 19 条重排表） | `qol-endscreen-scoreboard.md` §8（生效性）/ §10（分类与顺序） |
| bot 层 40 改 / 20 钉 / 21 loose / 37 叠加 / 1 泄漏 | [`bot.md`](bot.md) | 底账 §9.4 |

分面理由：Options 是**开关面**、bot 是**运行时行为面**，两者都不碰 `kTechId` 与 Balance 常量，放在本表会稀释「新增键 = 0 收纳」这个唯一结论。
