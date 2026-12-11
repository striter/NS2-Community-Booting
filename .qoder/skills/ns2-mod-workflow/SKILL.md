---
name: ns2-mod-workflow
description: NS2 mod 开发工作流——三库模型（git 发布库是唯一源；落盘库 publish_id 目录只读、绝不手改；2950556522 是共享测试库，每轮改动完成即逐文件自动同步，唯一例外是用户明说先不同步）、内置工具改源仓、CRLF 无 BOM、ModLoader FileHooks 与 .entry Priority、loose lua 重载、只读导航原版 lua 源码、git 备份不建常驻脚本。Use when 创建或修改任何 NS2 mod lua 文件、查原版 API 行为、同步或核对工坊库文件、本体更新后重查被钉文件，或用户提到 NS2 modding、FileHooks、原版源码、发布库、落盘库、测试库、entry 残留、整层删除、悬空 FileHooks、发布前对账、本体升级/升版/新版本/兼容、workshop sync。
---

# NS2 Mod 开发工作流

适用于所有 NS2 mod；本文件只写原则、判据与红线，不记历史改动与个案。

## 三库模型

| 库 | 含义 | CNBalance | Community Booting |
|---|---|---|---|
| 发布库 | git 仓库，**唯一源、唯一可信基准** | `D:\Collaborate\NS2-Community-Balance` | `D:\Collaborate\NS2-Community-Booting` |
| 落盘库 | 发布库 `mod.settings` 里 `publish_id` 对应的工坊目录 | `...\4920\3673681380` | `...\4920\2707698282` |
| 测试库 | 共享测试目录 `...\4920\2950556522` | 同一个 | 同一个 |

- 只改发布库；一致性判断一律以发布库为基准。
- 落盘库**不许手改**：Steam 后台校验会把内容还原成已上传版本。需要核对只做 `Get-FileHash` 双路径只读比对，有差异只输出清单与哈希，不代写。
- 测试库是多开共享目录，别的会话会整体重写它：**不拿它当一致性判据，也不许用它反向覆盖发布库**；但每轮改动落地后**自动逐文件同步**进去，不等用户点名、不等用户说「要测试了」。唯一例外：用户明确说这次不做（「先不同步」「别动 295」），则只做发布库并停下。
- **整包清空重建**只在用户明确要求时做：清空不可逆，先核对并说明将被清除的内容，不留归档副本（回滚只依赖 git）。
- 误写工坊目录要还原：在 `...\4920\SparkCache\<modid>\<版本号>\` 找同一相对路径、同一字节数的副本，MD5 与原值相等才整文件复制回。

## 底账在哪

本文件只写通用原则；**个案一律记在底账里**：`D:\Collaborate\NS2-Community-Booting\.qoder\docs\344Reforge-README.md`（在 Booting 仓，不在工坊包内）。**但 `.qoder\` 目前对 git 仍是未跟踪状态（`git status` 里是一条 `?? .qoder/`，`git ls-files -- .qoder` 为空，且 `.gitignore` 里没有它）**——所以下面那些回写现在只存在于本地磁盘，要真正随 git 走得用户先 `git add`。
钉版清单、有意偏离的锚点表、CBM 暴露面审、发布前检查表与 344↔345 回归总账全在那里（选项生效性与高级页分类已移入 QoL 栏，底账只留 §8 / §10 同号 stub）。
动 `344Reforge\`、任何 `FileHooks.lua` 的 replace 注册、或 `output\ui` 图集之前先读它；改完当轮回写它（底账与代码不同步就等于下一轮重新取证）。

**先定位再读，禁止整读**（现 668 行 / 82KB，整读既贵又没有必要；`.qoder\` 是点目录、内置 Grep/Glob 恒 0 命中 → 用 `Read` 传绝对路径读行段，或 `Select-String -Encoding UTF8` 定位）：

| 要做什么 | 读哪一节 | 怎么定位 |
|---|---|---|
| 某文件钉没钉、钉在哪个钩子块 | §3 已钉内容（按注册块分组的表） | 搜文件名 |
| 这个文件为什么故意偏离 344、偏了什么 | §4-A 锚点表（A1–A12）、§3b（跑 345 正文的两件）、§4-E（replace 还原必要性审计） | 搜文件名 / `A1[0-2]` |
| 某个选项/开关到底生不生效 | **不在底账**：`.qoder\docs\qol-endscreen-scoreboard.md`「Options 与高级页」（§8 判据与生效性 / §10 分类与顺序） | 搜 optionPath 或界面键名 |
| 这段代码是不是社区（CBM）内容 | §9 暴露面、§12.8 345 独占件清单 | 搜类名 |
| 候选改动该不该做、多大风险 | §6 功能提案（P-*）、§12.9 未收尾实测项 | 搜 `P-` 编号或实测 id |
| 改完要对账 / 要发布 | §5 验收、§11 发布前检查表、§11-D 三库对账 | 直接读该节（数字每轮会变） |
| 与 Bishop 的钩子碰撞面 | §9.4 | — |
| 344↔345 全量差面 | §12.2 六桶总账 | — |

回写粒度：只改「受影响的那一节 + 文件顶部的计数行」，不要整篇重写；把旧数字原样复述一遍等于给下一轮制造取证量。

## 标准流程

1. 在发布库用 SearchReplace/Write 改文件，然后 `Read` 复核改动行段（工具集里**没有** `GetProblems` 这类诊断工具，别去调；lua 无编译器，语法错只能等起服日志暴露）。
2. 需要跟落盘库/测试库对比时**只做只读校验**：`Get-FileHash` 双路径，或 `robocopy <源> <目标> /L /E /NJH /NJS /NDL`（`/L` 只列举不复制；它只比大小与时间戳，不能判定内容一致）。
3. **改完即同步测试库**（同一轮内完成，不攒到下一轮、不等用户催）：本轮改动的每个文件都逐文件同步进测试库，新增件就新建目标目录后复制，改名/删除件先在发布库里定稿再同步。路径映射为发布库 `output\` 下的相对路径 = 测试库根的相对路径（测试库常态是多仓合并态，同名直接覆盖）。固定四步：
   1. 只读比对两侧：先比 MD5 —— **相等即勾「同哈希」，不必再逐行 diff**；不相等才比字节数并逐行差异定位。
   2. 若测试库领先发布库（有仓库里没有的改动），先把该改动合回发布库再同步，禁止反向覆盖。
   3. `Copy-Item -LiteralPath <源> -Destination <目标> -Force` 单文件复制。
   4. 双侧 MD5 相等 + `CR 计数 == LF 计数` + 无 BOM，并在本轮回复里给出逐文件对账表（相对路径、MD5、字节数）。

   红线：禁止整目录镜像（`/MIR`、`/PURGE`）、禁止删除目标端多余内容、禁止写落盘库。
4. `git status` 里应当只有发布库的目标文件（同步工坊不产生 git 变更）；commit 与发布由用户在 IDE 操作。
   **本机 `git` 不在 PATH，别再据 `where git` 误判「git 不可用」**——只读查询用 GitHub Desktop 自带副本（版本号现场解，别写死）：
   ```powershell
   $g = (Get-ChildItem "$env:LOCALAPPDATA\GitHubDesktop" -Filter 'app-*' -Directory | Sort-Object Name | Select-Object -Last 1).FullName + '\resources\app\git\cmd\git.exe'
   & $g -C 'D:\Collaborate\NS2-Community-Booting' status --porcelain
   ```
   本仓 `git status` 的**常态**是 `output\` 下若干 `M`/`D`/`MD`（用户自己的在途改动，不是本轮的）+ 一条 `?? .qoder/`：`.qoder` 未被忽略（`.gitignore` 只吞 `*.ps1`）且整目录未跟踪，所以 skill / docs 的改动不会出现文件级条目。别把 output 那堆 `M`/`D` 当成本轮产物，也别因为它们多就说流程走错了。
5. 生效条件：lua 改动要重启服务器或换图，`.dds` 不热加载。

## 编辑准入

- 文件内容增删改一律优先内置工具，对工程外的绝对路径同样可用；PowerShell 只用于只读扫描与二进制复制，不作为改写文本的常规手段。
- **取证同样优先内置工具**：目标文件已知就直接 `Read` 相应行段——函数清单、某个标记词落在哪些行、两份正文逐段比对，都在 Read 加肉眼比对的能力范围内。落脚本只留给三件事：全树遍历或跨文件集合/哈希对账、内置 Grep/Glob 恒 0 命中的工程外路径（见下条）、二进制资源处理。把少数已知文件的索引用脚本 dump 成 txt 再读回，等于绕开源码去读二手摘要，脚本里的定长截断还会让你对着半行下结论。
- 一次性取证默认**当轮出结果、当轮清场**：结论直接打印到终端，只有输出确实超过终端可读量才落 `%TEMP%` 文件；不用 `.ps1` + `.out` 两段式，不留跨轮积压（收尾时 `%TEMP%` 下本轮脚本与输出应为 0）。
- **检索按三档走，别一上来就写脚本**：① 工程内**非点目录**（`output\`、`ns2\lua` 之外的工程正文）用内置 `Grep`，正文可直接写中文 regex；② 已知文件、`.qoder\` 点目录、工程外路径用 `Read` 传绝对路径读行段（`Read` 对这几类都能读）；③ 只有「全树遍历、跨文件集合或哈希对账、批量匹配且需要阳性控制串」才写只读脚本。
- 内置 `Grep`/`Glob` 对工程外绝对路径**与 `.qoder\` 这类点目录**恒返回 0 命中 —— 拿它确认「某错字已归零」会得到假的阴性结论。这类场合用只读 `Select-String -Encoding UTF8`（可直接带中文 pattern）并**兼带一个预期 > 0 的存在性控制串**才能定调；只有当内联中文 pattern 被外层编码吃掉、导致静默 0 命中时，才退到 `[IO.File]::ReadAllLines` + `.Contains()` 或 `[string][char]0x4E0D + …` 码点拼装（脚本本体保持纯 ASCII）。
- 跨仓库编辑优先在对应仓库自己的项目窗口内进行；Attach 或换 sln 后必须重开会话才生效。伞形 sln 只放需要编辑的仓库。
- **严禁**在一个 mod 工程内给另一个 mod 建 junction 或实体副本：junction 会被 git 当普通目录递归追踪（两仓混线、`git clean -fdx` 有穿透误删风险），实体副本会让后续改动落在过期版本上。
- 不维护常驻辅助脚本：工作区与 `.qoder\tools` 都不放 ps1、中间产物、预览图。必须写脚本时放 `%TEMP%`、用完立刻删；skill 目录内的 `scripts\` 属工具库，可保留。

## NS2 机制要点

- 需要 vanilla 事实（API 签名、字段名、状态判定）时**读原版源码**，别凭记忆背：位置、映射规则与检索式见 [vanilla-source.md](vanilla-source.md)（`ns2\lua` 游戏逻辑、`core\lua` 引擎层，钩子/枚举/Mixin 机制在后者）。
- 文件钩子：`ModLoader.SetupFileHook(原文件, mod文件, pre/post/replace/halt)`；`replace`/`halt` 每文件单槽，`pre`/`post` 可累加；重载顺序 `halt → pre →（replace 正文或原版）→ post`，所以某层的 replace 与另一层的 post 可叠加共存。目标已加载则注册失败。注册集中在 mod 的 FileHooks.lua。
- 钩子优先 `post`，够不着原文件内 `local function`/闭包时才用 `replace`；`replace` 正文必须是原版逐字节复制后只改必要行，并在回复里说明"为什么 post 不行"。
- 跨 mod 顺序由 `lua/entry/<name>.entry` 的 Priority 决定（降序，越大越先加载）；低 Priority 的 post 捕获的是高 Priority 已重写的版本，可安全叠加。
- **退役一层要连 `lua/entry/<name>.entry` 一起退，而且三个库都退**：entry 的 `FileHooks`（或 `Shared`/`Client`/`Server`/`Predict`）指向已不存在的文件时，`core/lua/ModLoader.lua` 里的 `Load` 打一条 `Error: Unable to load 'X'` 后直接 return → **该层整层静默不注册**（其余钩子一条都不挂），而不是逐钩子报错。测试库比发布库多一条旧 entry 就能造出「只在测试库重现、只在发布库才正常」的反向差异 → 发布前除字节对账外还要扫一遍**悬空引用**（entry 目标 + 各 `FileHooks.lua` 里的 `"lua/*.lua"` 字面量），解析前先剔整行注释，否则注释里的旧钩子行会给假阳性。
- 给已注册实体类加网络变量：post 改 Mixin 全局 networkVars 表（前提 AddMixinNetworkVars 早于 LinkClassToMap）。
- 双端都跑的函数（`GetTechButtons`、`GetCanBeUsed` 等）禁用 Server-only API：带 `assert(Server)` 的接口在客户端每帧调用会刷屏报错；按钮按 vanilla 惯例静态返回 techId，状态交给 `GetTechAllowed`/UI 层。
- `GUIManager:CreateGUIScript(name)` 有两条分支：`_G[name]` 里已有该 GUIObject 类 → 走 `CreateGUIObject`（内部 `params = params or {}`，可传 nil）；类还没加载 → 走遗留分支**零参数**调 `Initialize`，而 `GUIObject:Initialize` 无条件索引 `params` 直接报错，且即便放行，GUIObject 没有 `GetShouldUpdate`，被插进 `GUIManager.scripts` 后每帧再报错。所以 mod 新增 GUIObject 派生脚本在建之前先 `Script.Load("lua/<name>.lua")`，别去给 vanilla 的 `Initialize` 补参数兜底。
- 把文件定档成旧版正文时，未定档的新版原版文件可能反向依赖旧版没有的方法或全局变量（nil 调用、`assert(type(...))` 失败）。排查这类错要同时看被 pin 文件与它的调用方。
- 运行时配置 `NS2.0Config.json` 优先于代码默认值；`debug.appendtoenum` 定义在 `core\lua\DebugUtility.lua`。
- 要动二进制资源（如 `.animation_graph` 的动画事件 tag）前先读 [animation-graph.md](animation-graph.md)。

## 本体升版

- 本体出新版本时，按 [version-upgrade.md](version-upgrade.md) 走：更新**前**先把 `<game>\builds\build_<旧版>.zip` 抢留到仓外（整包基线会被下次更新替掉），然后双基线 diff 只保留 diff > 0 的文件。
- 新版行为一律用两个维度交叉判定：该文件的钩子类型（replace 目标的新内容根本不存在；post 里重定义同名函数会断掉原版调用链）× 官方是否真改过该文件。只读原版目录得出的结论不可信。
- 被钉成旧版正文的文件逐个过四问：新版加了哪些符号、新版有没有新实体类型喂数据进来、枚举追加成员冲击到的范围判据/表键/定长索引数组、新增硬 assert 会中断整个 chunk。
- 每一版都要重新回答“这一层还钉不钉”：钉版成本随版本距离增长，距离到一定点后正确做法可能是跟新版 + 逐项回退少数行为。
- **344 语料只有一份权威：`%TEMP%\cnb344\lua\`**（由 `<game>\builds\build_344.zip` 解包，与 zip 逐字节一致）。TEMP 下其它副本（`ns2_344`、`b344`、`b344x`、`bot344`、`ns2b344`、`zip344bots`、`rebase344`、`cnb344_check`）已全部删除，只剩这一份——「344 原文是什么」一律以 `cnb344\lua` 为准，别再建副本；TEMP 被清理时从上面那个 zip 重解到同一路径。

## 编码约定

- lua：CRLF 换行、UTF-8 无 BOM；发布库源文件自己要保持干净（部署不自动归一，两侧哈希直接相等才说明源已干净）。
- 内置编辑工具的换行实测行为：目标文件是 CRLF 时写**真换行**会归一成 CRLF；把 `\r\n` 当字面转义写进替换文本会被当正文原样落盘，还会把相邻两行挤成同一个物理行；`Write` 恒写纯 LF。所以换行不靠猜，改完逐文件数 CR/LF。
- **两类 md 口径不同，别混**：`.qoder\skills\**\*.md`（skill 本体）要**纯 LF** → `CR 计数 == 0`；`.qoder\docs\*.md`（底账与它同目录的配套文档）与 lua 同口径，要 **CRLF** → `CR 计数 == LF 计数`。Booting 仓 `.gitattributes` 已按目录钉死（`.qoder/docs/** text eol=crlf`、`.qoder/skills/** text eol=lf`），因为仓内 `core.autocrlf=true`，不钉的话重新 checkout 会把 skill 的 LF 全转成 CRLF。
- `Write` 新建的 md 恒是纯 LF，因此新建 docs 之后**立刻归一**（先确认原文件 `CR == 0`；验收口径 = 归一后剥掉 CR 的 MD5 与归一前逐字节相同，即正文零改动）：
  ```powershell
  $p='<文件>'; $t=[IO.File]::ReadAllText($p,[Text.Encoding]::UTF8); [IO.File]::WriteAllBytes($p,[Text.Encoding]::UTF8.GetBytes($t.Replace("`n","`r`n")))
  ```
- **收尾自检不手写脚本**：工具库 `scripts\audit.ps1`（只读、纯 ASCII）一次给出 字节/CR/LF/BOM/U+FFFD/MD5 与判定（`-Path <文件或目录…> [-Recurse] [-Filter *.md] -Expect LF|CRLF|None`，违例退出码 1）；扫整个 skills 树用 `-Path <.qoder\skills> -Recurse -Filter *.md -Expect LF`（自动跳过本身可能是 CRLF 的 `scripts\*.ps1`）；发布库↔295 对账用 `-Pair <相对 output 的路径…> -Repo <仓根> -TestLib <295 根>`，只哈希不复制。
- 临时 ps1：内容纯 ASCII（含中文且无 BOM 会让 PS 5.1 解析失败），放 `%TEMP%`，用完即删。

## PowerShell 避坑

- **直接交给终端工具的整行命令里 `$` 是安全的**：`$var`、`ForEach-Object { $_.Name }`、`2>$null` 实测都正常执行，不要为了规避而把该一次跑完的分析拆成无变量长串，更不要因此落 `.ps1`。会吞变量的只有一种——**再套一层双引号的跨进程调用** `powershell -Command "...$f..."`：父 shell 先把 `$f` 展开成空串，症状是 CommandNotFoundException、「字符串缺少终止符」、`$_` 凭空消失。这种场合给 `-Command` 用单引号包裹，或写 `.ps1` 走 `-File`。
- `-LiteralPath` 会让 `-Include` 静默失效，按名过滤只用 `-Filter`。
- `Select-String` 后面不要写 `Select-Object -First N 属性`（属性被当位置参数，静默返回空）；要属性用 `-ExpandProperty Line`。
- PS 5.1 无 `[IO.Path]::GetRelativePath`；函数返回单元素数组会被管道坍缩（需要集合时用 `New-Object System.Collections.ArrayList` + `.Add`，或就地包一层 `@(...)`）；`-File` 模式参数不按逗号拆分；函数内禁用 `Write-Output`。
- **拼接带行号或计数时左边必须先写字符串**：`($i + 1) + ": " + $s` 会报 `InvalidCastFromStringToInteger`（`+` 按左操作数类型试转右边），写成 `"   " + ($i + 1) + ": " + $s`。
- **数组字面量不允许尾逗号**：`@("a", "b",)` 直接解析失败（`,` 后面缺少表达式）。

## git 约定

- 不用 .bak / 手工快照，回滚一律 git；改动只落盘，不自动 commit。
- 部署目标可能是与当前工作区不同的仓库，提交时认准目标仓库；git 操作建议用户在 IDE 的 Git 面板完成。
- git 用 GitHub Desktop 自带的绝对路径 `C:\Users\letsb\AppData\Local\GitHubDesktop\app-<版本>\resources\app\git\cmd\git.exe`；PATH 里没有，复用旧 shell 也不会刷新。
- 常用只读查询单行执行：`git status --short`、`git diff --stat`、`git ls-files --others --exclude-standard`、`git check-ignore -v <文件>`。判断 .gitignore 是否生效用 git 引擎，别解析 `.git\index` 二进制。

## Lua 代码规范

- 被修改的文件不留任何中文注释（Locale 译文等字符串值除外），也不为新增代码写解释性注释，靠命名与结构表达意图；语义无法从名字推出时最多留一行。
- 覆写保存基类方法用 base 前缀紧凑写法，包装体内不留空行：
  ```lua
  local baseUpdate = GUIMarineHUD.Update
  function GUIMarineHUD:Update(deltaTime)
      baseUpdate(self, deltaTime)
      ...
  end
  ```
- 优先复用同源 API 与共享函数，跨端共用逻辑抽顶层共享函数，禁止复制粘贴。
- 收紧块内空行；视觉坐标等参数集中做文件顶部常量便于微调。
- 可调数值参数（伤害、减速比例、时间窗口等）统一放 Balance.lua，同类相邻，业务文件内不留可调魔数。
- **日志通道的数值不要直接进格式串。** 引擎 `core\lua\DebugUtility.lua` 的 `Log()` 先把每个实参 `ToString` 成
  **带千分位逗号**的字符串，再交给 `HPrint` → `string.format` ⇒ `%f` / `%d` 收到的是字符串，**数值 ≥ 1000 时必抛**
  `bad argument #N to 'StringFormat' (number expected, got string)`；小于 1000 的数不带逗号、能被解析，**所以平时不炸**。
  数值一律先 `string.format` 预格式化、再用 `%s` 传；纯 `string.format` 直传 number 是安全的（别一起改）。
  同理，要打调用点必须写 `debug.getinfo(level, "nSl")` —— 只写 `"nl"` 取不到 `short_src`，调用点会打成 `?:行号`。

## 连服报 "game files do not match the server's"

- 日志里的 `Hash failed <文件> expected X was Y` 与 `failed consistency check loaded from mod <名>[<id>]` 直接给出是哪个 mod 的哪个文件；NS2 遇第一个不匹配就断连，别以为只有一处。
- 判断某工坊目录是否等于 Steam 当前的**已发布**版本：读 `...\steamapps\workshop\appworkshop_4920.acf` 取该 id 的 `size`，与目录递归字节总和 `(Get-ChildItem -Recurse -File | Measure-Object Length -Sum).Sum` **精确到字节**比较。
- `SparkCache\<id>\<version>` 是历史下载快照，**不等于**当前发布版本：回滚前先用 acf 的 size 验一遍。
- 客户端目录被灌入未发布改动（含多一个/少一个文件）→ 服务端还是旧版，必然 mismatch。要么还原成已发布内容（按文件回滚或 Steam 验证完整性），要么正式发布并让服务器更新到同版本。

## 日志排查

- `log.txt` 被 ns2.exe 占用时用 `[IO.File]::Open($p,'Open','Read','ReadWrite')` 打开后读，不要直接 `Get-Content`。**不要先 `Seek(-4MB,'Begin')`**：文件不足 4MB 时它报“试图将文件指针移到文件开头之前”，靠 `ErrorActionPreference=Continue` 只能退化成整读；一局日志常在几百 KB 量级，直接整读更稳。
- **普查日志用 `-match "(?i)…"` 而不是 `.Contains()`**：`.Contains()` 大小写敏感，拿 `bishop/` 去过滤会漏掉所有 `Bishop:` 前缀的运行时行，给出假的低命中；反过来拿 `Bishop:` 又会漏加载行。
- 先按 `Script Error #\d+: (.+)` 归一化去重计数，再逐条看**每种错误首次出现**的完整 `Call stack` 与变量块 —— 变量块里的 `xxx = nil` 往往直接给出根因。
- 每帧刷屏的错误通常是上游一次性中断的二级症状：按时间戳往前找最近的一次性错误；实体字段大面积为 nil 时优先怀疑 `OnInitLocalClient`/`OnCreate` 一类初始化函数被中断，而不是该字段的读写点。
- 栈里出现 `#N: <mod文件>:<行> → oldScriptLoad → ModLoader.lua:179` 是 post 钩子文件自身在报错，要判断该行执行时全局符号是否真的已定义（`Script.Load` 对已记录的文件直接跳过，不会重跑）。
- 工坊 mod 目录里与 `ns2\lua` 同相对路径的文件会按 VFS 覆盖原版，不需要 FileHook；查"原版函数/变量为何不存在"先看 mod 目录有无同名文件（包括被定档成旧版的那些）。
- `The message X was already hooked` / `X wasn't registered` 属消息级告警：前者是重复 Hook 同一条网络消息，后者是监听方比注册方先到；先确认对应功能是否真失效再动。
- 日志里只有一条 `Error: Unable to load 'lua/<层>/FileHooks.lua'`（栈为 `Load@lua/ModLoader.lua:157 → ModLoader.lua:257 → lua/Main.lua:22`）= 该 mod 层**一条钩子都没注册**，而不是只少那一个文件；先去三个库比对 entry 与正文的存在性。
- **判「本局到底有没有跑到要验的代码」先于读频道行**：零行 `Server : ` 前缀 = 本局没起本地服务器（bot / 指挥 / 买枪类通道必然全 0）；拿日志首尾时间戳去比被改文件的 `LastWriteTime`，改动晚于会话结束 = 本局是改动前状态。`log-CrashHandler.txt` 只有 connected/exited/shutting down 只能证明正常退出，不能证明代码没问题。

## 清空/重建工坊目录的核对（不可逆）

- 先比相对路径集合（两边 `-Recurse -File` 取相对名做 `Compare-Object`），确认目标端没有"源端缺失"的文件，并量化将被清除的文件数。
- 再看 `LastWriteTime` 与内容：`output` 是构建产物，可能落后于 `source`；发现"工坊新、源旧"先把成品回补进发布库让两侧自洽，再清。
- `.modinfo`、`game_setup.xml` 等工坊元数据与 IDE 配置先移出暂存，迁入后再还原。

NS2 通用路径：工坊内容根 `...\steamapps\workshop\content\4920\<modid>`；游戏日志 `C:\Users\letsb\AppData\Roaming\Natural Selection 2\log.txt`（查报错先看这里）。
