# 验收复跑与变更规程（工具类）

> 配套底账 [`344Reforge-README.md`](344Reforge-README.md)。本文件是**工具 / 流程面**：验收复跑口径（§5，每条都能原地跑一遍）+ 变更规程（§7，新增钉版 / 该钉还是该 post / 禁止 / 发布前对账）。
> 与三份分面 [`345-balance-keys-reference.md`](345-balance-keys-reference.md) / [`qol-endscreen-scoreboard.md`](qol-endscreen-scoreboard.md) / [`bot.md`](bot.md) 的分工：那三份回答「东西在哪、生不生效」，本文件回答「怎么验、怎么改」。
>
> **编号沿用底账的 §5 / §7（没有重编）**：底账里只留同号 stub，三份 balance 文档与底账自身所有「见 §5 第 N 项」「按 §7 新增钉版四步」都直接指到本文件。
> 本节所有数字都是**当前现值**；历史轨迹不入本文件。

## 5. 验收方法（每条都可复跑）

1. **内容等价**：两侧 CRLF 归一成 LF 再比（**别直接比字节**，344 zip 里 178 个对照源中有 **26** 个是纯 LF）。
   现值 `bodies = 178`（177 replace 正文 + 1 post）→ **103 逐字节等 + 20 仅换行不同 + 44 换行+结尾换行不同 +
   11 真差异（A1-A6、A7-A10、A12）+ 0 无源**。`344Reforge/MapBlip.lua` / `MapBlipMixin.lua` 那 **2** 份是 345 正文，不参与 344 等价比对。
   G1 六件是从 344 语料逐字节复制过去的，md5 与语料全一致 → 全部归入「逐字节等」。
2. **编码**：全部 CRLF、无孤立 LF、无 BOM。本层现值 ——
   `344Reforge/FileHooks.lua` **35,109B / CR=LF=355 / 裸 LF 0 / 无 BOM / 非 ASCII 0 / md5 `4F9962DB19598725ABCB51DD3791D8EC`**
   （发布库 ↔ 295 同哈希）；`344Reforge/PlayerHallucinationMixin.lua` **4,819B / CR=LF=154 / md5 `A9E433F8DB4A9766567B02A752DB37EB`**；
   `344Reforge/MapBlipMixin.lua` **17,731B / 575CR**、`344Reforge/MapBlip.lua` **24,763B / 738CR**。
   全树普查：`344Reforge\` **181** 个 lua（**180** 正文 + `FileHooks.lua`）→ **BOM 0、CR≠LF 0、非 ASCII 0**。
   两仓 mod 侧（不在 `344Reforge\` 里）只有两件带合法非 ASCII：`bots/BotAim.lua`（L145 德文注释）、
   `bots/SkulkBrain_Data.lua`（`für` / `größer` 两处注释）。
3. **钩子完整性**：正则 `SetupFileHook\(\s*"([^"]+)"\s*,\s*"([^"]+)"\s*,\s*"([^"]+)"` 逐个确认目标文件存在、
   同目标无重复 replace。本层现值 **180 = 179 replace + 1 post**，`replace → 344Reforge = 179`（177 份 344 正文 + 2 份 345 雾正文）/
   别处 0 / missing 0 / 重复 replace 目标 0 / 孤儿 0。
   **磁盘与声明的闭合式**：`179 replace = 177 (344 正文) + 2 (345 雾正文)`，**+ 1 份 post 正文**
   （`344Reforge/AdvancedOptions.lua`）+ `FileHooks.lua` 自身 = **磁盘 181 个 lua / 180 份正文**（实测相等
   ⇒ 本层**不存在**「一份正文挂多个 vanilla 目标」的复用）。
   `bishop\FileHooks.lua` 用的是 `vanilla = "…", modded = {"…"}, mode = "…"` 声明式表
   （**37 条 = 36 post + 1 replace**，`modded` 数组展开 **50** 次调用，整文件 `SetupFileHook` 字面只有 **1** 处
   → **条目数 / 字面数 / 运行时注册数是三个数**），上面的三参正则抓不到 → 统计跨 mod 碰撞面必须两种形式都解（底账 §9.4）。
   该表要**按花括号深度切**，别按条目切块；另有一条 `vanilla` 行尾带行内注释（`-- Vanilla typo.`，
   文件名 `MarineCommanerBrain_TechPath.lua` 原版就少一个 d）→ 严格正则会在 **36 / 37** 漏掉它。
   **全树口径（与「含 bishop」那套不可互相加减）**：两仓 `output\lua` 全树字面 **516** = 三参 **514**
   （= 活 **513**：replace **262** + post **251**，`pre` **0**；+ 1 条整行注释）+ 非三参 **2**
   （bishop 运行时泛化 + `shine\startup.lua`）；`FileHooks.lua` 之外 **28** 处（`CNLocalize\Booting.lua` 26
   = 9 replace + 17 post、`CNArtRes\Booting.lua` 1、`shine\startup.lua` 1）；按字面 3 参去重 replace **260** / post **198**。
   逐件分解与差值归因见底账 §12.3。
4. **孤儿检查**：`344Reforge\` 下除 `FileHooks.lua` 外每个文件都必须有钩子（当前无孤儿）。
5. **社区内容残留**（对应硬约束）：区分大小写扫 `CBM` / `%%% ` / `Balance Mod` / `fork-only` / `NS2.0` /
   `Natural Selection 2.0` 六个模式（`-SimpleMatch -CaseSensitive`，别忘 `-CaseSensitive`，否则 `kDlcBmacPackId`、
   `dist` 会假报命中）：
   - `build_344.zip` 解包的 1310 个 lua、`344Reforge\`（181 lua）：**全 0**。A8 并的是 Bishop
     （bot mod，与本包同发布）的三项补丁，不是 CBM；`Bishop` 字样只出现在 `FileHooks.lua`、`bots/BotMotion.lua`、
     `bots/BotUtils.lua` 三个文件的注释里。
   - Balance 侧只有 `CNBalance/NS2Gamerules.lua` 的 4 处 `NS2.0`（`NS2.0Config.json` / `NS2.0RoundStatus.json`
     配置名 + 一条报错前缀），是 mod 自有标识。
   - Booting 侧 1 处假阳性（`shine\lib\player.lua` 的 `"Balance Mode: %s"`）+ 5 处 `NS2.0` gamemode 名常量
     （`CNBooting/Voting.lua:125`、`shine/gamemodehook.lua:18/23/28`、`shine/extensions/votesurrender/server.lua:180`）。
   - 官方 `ns2\lua`（345）自带 49 / 27 / 8 / 1，分布在 36 个文件 → 逐项归因见底账 §9.2。
6. **引用完整性**（最重要，防静默失效）：**双向扫**。正向扫「仍跑 345 正文的文件」对「已钉符号」的引用；
   新增或撤掉非 344 正文时反向再扫一遍（345 正文用的符号在 344 钉版世界里是否都存在）。
   **坑**：把「被 replace 的 vanilla 文件」当不加载还不够，必须连带扫**顶替它的 mod 正文**。
   正向用 `[regex]::Matches` 抽调用名对 live 定义集；误报必须逐条归因到注释词 / C++ 绑定 / Lua 内置三类，
   归不进去的才是真悬空。**网络变量那一层函数正则抓不到**（访问器由引擎生成），必须单独扫 `Get`/`Set` + Pascal 名
   与 `.field`（`hintText`、`webDuration`/`timeWebbed`、`powerBattery`/`lastBatteryCheckTime` 就是这样判出「零消费者」）。
   **每新增或撤掉一个钉版都要重跑 1 / 2 / 3 / 5 / 6。**
7. **git 陷阱**：本层大量文件是 `??`（未 add），并有 `AD`/`MD`（索引里有、工作区已删）。提交前必须 `git add -u`
   把删除纳入，否则已无钩子的旧文件会被一起发布。只写发布库，commit 由用户在 Rider 做。
8. **测试库 295 全树对账**（每轮改完同轮做，**禁整目录镜像、禁删目标端多余内容、禁写落盘库**）：
   现值两仓 `output` 并集 **1785** 件（BAL 909 + BOOT 876，跨仓同路径零冲突）↔ 295 **1875** →
   **same 1785 / differ 0 / 发布库侧缺 0 / 295-only 90**；`lua\` 面 295-only = **0** → 那 90 件全是非 lua 资源
   （`fontsOverride\` 80 件 + `ui\` 3 件 + shader 类 7 件），属「不入库、不追删」的既定残留（底账 §11 Q-12 / Q-16）。
   逐文件流程：先只读比对两侧（`git diff --no-index` 或 `Compare-Object`）确认 dst 侧差异**只含本轮改动**，
   再字节复制 + MD5 复核。

---

## 7. 变更规程

**新增钉版**
1. 直接从 `build_344.zip` 取 `lua/<相对路径>` 正文（别从 `%TEMP%` 缓存或旧快照抄）。
2. 存到 `output\lua\CNBalance\344Reforge\<相对路径>`，归一 CRLF、无 BOM。
3. 在 `344Reforge\FileHooks.lua` 对应分组追加一行 `replace`（基础锚定六行始终在最前）。
4. 跑 §5 的 1/2/3/5/6 项验收；不 commit。

**该钉还是该 post**
- post 能覆盖（函数可包装、表可追加）→ 一律 post，写进 ns2.0 层，不进本目录。
- post 够不着（原文件的 `local function` / 闭包 / 文件级 local）→ 才用 replace，并在 `FileHooks.lua` 行内注释写明「为什么 post 不行」。
- 属于「补 345-only 接口」→ 允许写进钉版，但必须登记底账 §4-A（并考虑收口方式）。

**禁止**
- 在钉版正文里做玩法（数值改动只能走底账 §4-A 登记，且必须列 344 / 345 / mod 三方对照）。
- 用 PowerShell 脚本改写文件内容（脚本只做只读校验与逐字节兜底，写一律走编辑工具）。
- 在 Booting 工程里给 Balance 建 junction 或实体副本。

**已知工具缺陷（都静默出错，逐条都要事后核）**
- `SearchReplace` 对 CRLF 文件会把它写的**真换行**归一到 CRLF，但 new_text 里写的**字面 `\r\n` 两字符转义会被原样写进正文**
  （同一行还会把相邻两行顶成一个物理行）→ 绝不在 new_text 里手写转义；`Write` 新建 / 重写文件恒写**纯 LF** →
  换行只能事后数 CR/LF 校。正文一旦混入裸 LF，只能字节级重建（剥 CR → 重插 CR → `WriteAllBytes`），
  并附「剥 CR 后 MD5 前后相等」证明正文零改动。
- `SearchReplace` 写中文会把全角左括号 `（` 写成**两个** U+FFFD，也会把正文里的字顶成形近字
  （「法」→「泋」 U+6CCB、「翻」→「翘」 U+7FD8，两组都是**邻近码位**，肉眼极易漏）→ 每轮回写完必须跑码点普查
  （U+FFFD 计数 = 0 + 形近字码位表），别只数 CR/LF。修 U+FFFD 时 **`\ufffd` 做不了锚点**（会被重写成别的码位而报 mismatch），
  只能字节级把 `EF BF BD EF BF BD` 换成 `EF BC 88`，且先断言全文件 U+FFFD 总数与目标串个数一致再写。
- PowerShell 变量名**大小写不敏感**：取证脚本的路径变量与结果集变量不得同名（固定 `$res` + `$ROOTP`）——
  `$G`/`$g`、`$OUT`/`$out` 撞名会一次刷出上百条假异常。自定义函数名也别用两三字母缩写：`MD` 会被内置别名
  `md`（mkdir）截胡，函数体一次都不执行。`-replace '/', '\'` 的反斜杠是非法替换串，改用 `.Replace('/', '\')`。
- **异常项落账前先看判据本身是否成立**：目标集解出 0、变量撞名、路径拼接失败时，全部项都会被误标成异常。

**发布前对账**（底账随 git 走；现值唯一出处是底账 §11-D）
1. 先跑两条只读命令，两仓各一遍：`git status --porcelain -uall`（状态桶与件数）+
   `git diff HEAD --numstat`（每件净行数 = 提交时会进历史的量）。**总数一律 `-uall` 口径**，
   不带 `-uall` 的折叠口径只能用来看目录。
2. 把**差集**追加进底账 §11-D-4（新增 / 消失 / 换桶的条目），D-1 / D-2 / D-3 三张正表重取现值。
   桶数相同**不等于构成相同**。
3. git 桶必须与 `output` ↔ 落盘库的逐文件 MD5 互验（`A`+`AM`+`??` = 发布库独有件数、` M` = differ 件数、
   ` D`+`MD` = 落盘库多余件数）→ 对不上就说明有一侧判据坏了，**别急着发**。
4. 删除态不 `git add -u` 就进不了历史；但 commit 与 push 始终由用户在 Rider 做（我不代做）。
