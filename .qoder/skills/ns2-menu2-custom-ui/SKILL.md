---
name: ns2-menu2-custom-ui
description: 在 NS2 mods 菜单（lua/menu2 ModsMenuData contents 表）做自定义页——纯文字行、可滚列表、图标簇、绑 Client option 的滑条；覆盖 GUIMenuButton 拆壳、GUIText 字号 vs scale、GUIMenuCoolBox 九宫格外扩、GUIListLayout._Arrange 覆写、绕过 GUIMenuSliderEntryWidget 硬编码的绝对布局。Use when 新建 mods 菜单页、改字号或行高没反应、滑条的 reset 按钮/label/数值框要去掉、自定义控件重叠错位或与隐藏布局打架，或用户提到 ModsMenuData、OP_Number、GUIListLayout、GUIMenuScrollPane、glowyText、菜单字号。
---

# NS2 menu2 自定义页面

在 mods 菜单里做出原生控件拼不出来的页面（纯文字行、图标簇、自定义滑条）。所有 API 事实来自 `ns2\lua\menu2`、`ns2\lua\GUI` 原版源码，路径与部署规则见 ns2-mod-workflow。

## 页面骨架

页面就是一个 contents 数组，交给 `ModsMenuUtils.CreateBasicModsMenuContents`，它把 contents 原样塞进一个 **vertical GUIListLayout**（spacing 32、前后 padding 32、fixedMinorSize）。层级不影响 `optionPath` 绑定，所以可以随便往下嵌子 layout。

```lua
table.insert(contents, {
    name = "uniqueName",              -- 必须全局唯一
    class = GUIMenuText,              -- 或 GUIListLayout / GUIMenuScrollPane / OP_Number
    params = { text = "..." },        -- 交给控件 Initialize 的参数
    properties = { { "Label", s } },  -- 走 AddCompositeClassProperty 的属性
    postInit = { function(self) ... end },   -- 初始化之后的自定义
    children = { ... },               -- 仅 layout / pane 用
})
```

写文件后 `Read` 复核改动行段（工具集里**没有** `GetProblems` 这类诊断工具，别去调；lua 无编译器，语法错只在客户端加载时暴露），再按 ns2-mod-workflow 校验 CRLF/BOM 并同步测试库；lua 不热加载，改完要重启客户端才能看效果。

## 控件选型

| 需求 | 用 | 理由 |
|---|---|---|
| 一行说明文字 | `GUIMenuText` + postInit `SetFont` | 无交互，最省 |
| 可点的纯文字行 | `GUIMenuButton` 拆壳（见下） | 自带 FXState / OnPressed / 文字 |
| 横向按钮组或任意手工排布 | `GUIListLayout` + 覆写 `self._Arrange` | 原生 arrange 不够用时的唯一出口 |
| 长列表 | `GUIMenuScrollPane` → children 里一个 vertical `GUIListLayout` | pane 自身滚动，不撑破页面 |
| 数值选项 | `OP_Number` | 唯一能一揽子接上 Client option 的控件 |

## 拆 GUIMenuButton 成纯文字行

`GUIMenuButton` 固定带 `outerBox` / `outerBoxGloss` / `innerBox` / `innerBoxGloss` / `text` / `glowyText`。做纯文字行时：

```lua
btn.outerBox:SetVisible(false)
btn.innerBox:SetVisible(false)
btn.glowyText:SetVisible(false)      -- 必做，见"陷阱"
btn.text:AlignLeft()
btn.text:SetPosition(textPadding, 0)
```

行高自己控制：`btn:SetSize(rowWidth, btn.text:GetSize().y + verticalPadding * 2)`，并对 `btn.text` 的 `OnSizeChanged` 挂同一个尺寸计算，字号变化时行高自动跟随。`AlignLeft` 是 `anchor(0,0.5)+hotspot(0,0.5)`，文字会在设定高度里垂直居中，加大高度即得到上下留白。

按钮底图若必须保留，用 `CompactButton` 模式收窄：在 `text` 的 `OnSizeChanged` 里按 `inner = textSize + kInnerPadding*2`、`outer = inner + kPadding*2` 重算并 `SetSize`——因为原生 `kInnerPadding`/`kPadding` 是写死的。

## 陷阱清单

- **改字号没反应 = scale 被锁**。`GUIText:SetFont({size})` 的真实效果是 `self.text:SetScale(fontSize / fontActualSize)`；只要 hook 里把内部 text item 的 scale 钉死，字号就永远是旧值。除非要做多字族 fallback，否则**不要锁 scale**，只锁 `OnInternalFontChanged` 里的 fontName。
- **glowyText 与正文永远对不齐**。它是 `GUIStyledText` 渲染的带扩散边距纹理，尺寸大于正文。纯文字行的 hover 反馈一律改成 `text:SetColor`：hook `OnFXStateChanged`，设色前先 `ClearPropertyAnimations("Color")`；异步改色的地方用 `GetMouseOver()` 判断当下是否 hover。
- **九宫格底图会外扩**。`GUIMenuCoolBox` 用 `nine_box_2.dds`，`topLeftOffset(-8,-8)` / `bottomRightOffset(8,8)`，实际绘制比 `SetSize` 每边大 8px。要贴合某个区域就传 `size - 16`。
- **`_Arrange` 收到的是 GUIItem，不是 GUIObject**。改尺寸/位置前必须 `GetOwningGUIObject(item) or item`；`SetVisible(false)` 的子项会被原生 arrange 连占位一起跳过。
- **OP_Number 是绝对布局监狱**。`GUIMenuSliderEntryWidget:UpdateLayout` 从 `MenuStyle.kWidgetPadding` 起硬编码摆 resetButton → label → 数值框 → slider，无法从外部插入或删除。见下节拆法。
- **字体字符要先查**。可用字符来自 mod 自己的 `.fnt`（BMFont 文本格式，每行 `char id=<code> ... width= height= xadvance=`）。缺失字形不会报错，只会显示成空白或方框；`◀◀` 这类双字符常常不存在，只能重复单字符 `◀◀` 用两个 `◀` 拼。

## 拆 OP_Number 成纯滑条（保留 option 绑定）

不要自造滑条——`OP_Number` 帮你接好了 `optionPath` / `immediateUpdate` / 数值范围。做法是保留控件、拆掉外壳：

```lua
postInit = {
    function(self)
        if self.back then self.back:SetVisible(false) end          -- 整条底框
        if self.resetButton then self.resetButton:SetVisible(false) end
        if self.leftSideHolder then self.leftSideHolder:SetVisible(false) end  -- label + 数值框
        local function FillSlider()
            local slider = self.slider
            if not slider then return end
            local size = self:GetSize()
            slider:SetAnchor(0, 0)
            slider:SetHotSpot(0, 0)
            slider:SetPosition(iconWidth, 0)
            slider:SetSize(size.x - iconWidth, size.y)
        end
        self:HookEvent(self, "OnSizeChanged", FillSlider)
        self:HookEvent(self.label, "OnTextSizeChanged", FillSlider)
        self:HookEvent(self.entry.displayText, "OnInternalFontChanged", FillSlider)
        self:HookEvent(self.entry.displayText, "OnInternalFontScaleChanged", FillSlider)
        FillSlider()
        self:AddTimedCallback(FillSlider, 0)
    end
},
```

关键点：原生 `UpdateLayout` 会在 **四个** 时机重跑（自身 size、label 文本尺寸、数值框字体加载、字体缩放），字体是异步加载的，所以只在 `OnSizeChanged` 里拉一次必然被覆盖——表现就是滑条莫名跑到界面中间。四个事件全部后注册（后注册后执行）、再加一次定时回调兜底。滑块被拉回 `x=0` 后，两侧箭头仍在 slider 自身范围内，无需另调。

## 横向排布模板

```lua
self._Arrange = function(layout, items)
    local slot = iconWidth + iconSpacing
    local count = #items - 1          -- 最后一个当"非图标"处理
    for index = 1, count do
        local icon = GetOwningGUIObject(items[index]) or items[index]
        icon:SetAnchor(0, 0)
        icon:SetHotSpot(0, 0)
        icon:SetPosition((index - 1) * slot, 0)
        icon:SetSize(iconSize, iconSize)
    end
    local last = GetOwningGUIObject(items[#items]) or items[#items]
    last:SetAnchor(0, 0)
    last:SetHotSpot(0, 0)
    last:SetPosition(count * slot + groupGap, 0)   -- groupGap 做功能分组留白
    last:SetSize(lastWidth, rowHeight)
    layout:SetSize(count * slot + groupGap + lastWidth, rowHeight)
end
```

所有可调数值（字号、间距、留白、滑条宽）集中在文件顶部常量，靠改一个数字就能微调。

## 列表页要点

- pane 高度自己算：`rowHeight * visibleRows`，并用 `GetVerticalBar():SetValue` / `SetPaneSize` 同步滚动范围；不要让页面高度反压行数，否则字号一变大行数就变少，视觉上像是"字号没生效"。
- 重建列表时 `SetAutoArrange(false)` → `Destroy()` 旧项 → 建新项 → `ArrangeNow()` → `SetAutoArrange(true)`。
- 滚动到指定行：`Clamp(rowY - (viewHeight - rowHeight) * 0.5, 0, maxScroll)`。

## 验证

1. `Read` 复核改动行段（工具集里没有 `GetProblems`，别去调）。
2. CRLF 全量、无 BOM、字号类改动后 `Get-FileHash` 双侧一致（部署规则见 ns2-mod-workflow）。
3. 重启客户端看实机：纯文字行 hover 不重影、长文本不压边、滑条不偏离图标、字号改动后行高与列表高度同步变化。

## 参考

- [reference.md](reference.md)：字号换算公式、控件内部结构、事件清单、字体字符查询命令。
- ns2-mod-workflow：三库模型、CRLF/BOM、同步 295、lua 重启生效。
