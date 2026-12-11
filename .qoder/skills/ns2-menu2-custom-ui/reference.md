# 参考：控件内部结构与事件

原版源码位置（只读，勿改）：

- `ns2\lua\menu2\widgets\GUIMenuButton.lua`
- `ns2\lua\menu2\widgets\GUIMenuSliderEntryWidget.lua`
- `ns2\lua\menu2\widgets\GUIMenuSliderBarWidget.lua` → 实体在 `ns2\lua\GUI\widgets\GUISliderBarWidget.lua`
- `ns2\lua\menu2\widgets\GUIMenuTextInputWidget.lua`（`GUIMenuNumberInputWidget` 实为 43 行转发文件）
- `ns2\lua\GUI\GUIText.lua`、`ns2\lua\GUI\GUIObject.lua`
- `ns2\lua\menu2\GUIMenuCoolBox.lua`、`ns2\lua\menu2\MenuStyles.lua`
- `ns2\lua\menu2\MenuDataUtils.lua`（`OP_*` 定义）
- `ns2\lua\menu2\NavBar\Screens\Options\Mods\ModsMenuData.lua`（`CreateBasicModsMenuContents`）

## GUIText 字号换算

```
SetFont({ family, size }) → SetFontFamily + SetFontSize → UpdateFontSize:
    fontScaleFactor = staticFontSize / fontActualSize * fallbackScaling
    self.text:SetScale(fontScaleFactor / staticAbsoluteScale)
UpdateSizeFromText:
    GUIObject 尺寸 = self.text:GetSize() * self.text:GetScale()
```

`fontActualSize` 就是注册字族时给的基准号：

```lua
RegisterFontFamily("MyFamily", { { font = PrecacheAsset("fontsOverride/X.fnt"), size = 33 } })
guiText:SetFont({ family = "MyFamily", size = 96 })   -- 实际放大 96/33
```

字族只有单个成员时不会 fallback，因此**可以只锁 fontName**；多成员才有必要锁 scale。

相关事件：`OnInternalFontChanged(newFontFile, oldFontFile)`、`OnInternalFontScaleChanged(newScale, oldScale)`、`OnSizeChanged(size, prevSize)`、`OnTextSizeChanged(size)`。

## GUIMenuButton 结构

| 字段 | 类型 | layer |
|---|---|---|
| `outerBox` | `GUIMenuCoolBox` | -2 |
| `outerBoxGloss` | 高光 | — |
| `innerBox` | `GUIMenuCoolShadowBox` | -1 |
| `innerBoxGloss` | 高光 | — |
| `text` | `GUIText` | 1 |
| `glowyText` | `GUIMenuGlowyText` | — |

写死常量：`kInnerPadding = Vector(62,45)`、`kPadding = Vector(26,14)`。

`OnTextSizeChanged(self, size)`：

```
innerBox = size + kInnerPadding * 2
outerBox = innerBox + kPadding * 2
self:SetSize(outerBox:GetSize())
```

要自定义紧凑尺寸就自己 hook，不要在原生之后追加（原生会覆盖）。

## GUIMenuCoolBox 九宫格

```
texture   ui/newMenu/nine_box_2.dds
col0/1/2  17 / 14 / 17
row0/1/2   6 / 36 / 6
topLeftOffset     = Vector(-8, -8, 0)
bottomRightOffset = Vector( 8,  8, 0)
```

绘制范围 = `SetSize` 每边外扩 8px，贴合时传 `目标尺寸 - 16`。

## 对齐简写

```
AlignLeft   = SetAnchor(0, 0.5) + SetHotSpot(0, 0.5)
AlignCenter = SetAnchor(0.5, 0.5) + SetHotSpot(0.5, 0.5)
```

配合 `SetPosition(x, 0)` 时按 hotspot 落点，父尺寸变化后自动重新居中。

## OP_Number（GUIMenuSliderEntryWidget）内部

`UpdateLayout` 是 local 函数，硬编码顺序：

```
currentX = MenuStyle.kWidgetPadding
if resetButton then  resetButton:SetPosition(currentX, 0)
                     currentX += resetButton:GetSize().x + kWidgetPadding
leftSideHolder:SetPosition(currentX, 0)
  label:SetPosition(0, 0)；宽度 = min(kMaxLabelLength, labelTextSize.x)
  entry:SetPosition(labelWidth + kLabelSpacing, 0)
  currentX += labelWidth + kLabelSpacing + estimatedEntryWidth + kLabelSpacing
leftSideHolder:SetSize(currentX, 现有高度)
slider:SetPosition(currentX, 0)；slider:SetSize(GetSize().x - currentX, GetSize().y)
```

`UpdateLayout` 的调用时机（**全部要覆盖**，否则 slider 会被拉回去）：

| 事件 | 挂在哪 | 原生回调 |
|---|---|---|
| `OnSizeChanged` | 控件自身 | `OnSizeChanged` |
| `OnTextSizeChanged` | `self.label` | `OnLabelChanged` |
| `OnInternalFontChanged` | `self.entry.displayText` | `UpdateEstimatedWidth` |
| `OnInternalFontScaleChanged` | `self.entry.displayText` | `UpdateEstimatedWidth` |

初始化末尾还有 `AddTimedCallback(SetSliderValue, 0)`，以及 `self:SetSize(MenuStyle.kDefaultWidgetSize)`。

相关常量：`kMaxLabelLength = 475`、`kResetButtonSize = 64`、`MenuStyle.kDefaultWidgetSize = Vector(1024, 84, 0)`、`MenuStyle.kWidgetPadding`、`MenuStyle.kLabelSpacing = 16`。

## 滑条实体 GUISliderBarWidget

```
self.slider:SetSize(major * sliderMajor + minor * minorSize)
self.slider:AlignCenter()
minusButton: hotSpot/anchor = (0.5,0.5) * minor        → 左端中点
plusButton : hotSpot/anchor = major + (0.5,0.5)*minor  → 右端中点
```

箭头与拖柄尺寸固定，不会随控件高度拉伸；所以缩小滑条高度只影响其在行内的占位，不改变内部视觉大小。

## 字体字符可用性查询

`.fnt` 是 BMFont 文本格式，字形表在 `char id=...` 行：

```powershell
Select-String -LiteralPath '<mod>\output\fontsOverride\YourFont.fnt' -Pattern 'char id=(98[0-9][0-9]) ' | Select-Object -ExpandProperty Line
```

字段含义：`width`/`height` 为字形像素尺寸，`xadvance` 为步进，`xoffset`/`yoffset` 为基线偏移。查到 `width=0` 或整行不存在即表示该字符不可用。

`PrecacheAsset("fontsOverride/X.fnt")` 指向的是 mod 自己的字体覆盖文件，改字库时同步改 `.fnt` 与对应 `.dds` 页。

## 实战参考数据（BoomBox 播放器页，仅供比例参考）

| 项 | 值 |
|---|---|
| 曲目行字号 / 行高 | 58 / 文字高 + 2×5 |
| 分类按钮字号 / 按钮缩放 | 84 / 0.7 |
| 图标按钮字号 / 缩放 / 占位 | 160 / 0.32 / 64 + 间距 12 |
| 滑条区宽 / 高 / 高缩放 | 392 / 64 / 0.8 |
| 图标左侧预留 | 56 |
| 功能分组留白 | 2 × (64 + 12) |
| 可见行数 | 8 |

这些数字是反复微调的结果，新建页面应从更小的值起步再按截图调整，不要直接照搬。
