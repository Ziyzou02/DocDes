# DocDes · Docs Design

DocDes 是一套支持中英混排的 Typst A4 策划文档模板。[示意图手册](manual.typ) 是项目主入口，用来逐步整理不同类型的图形组件、参数和调用示例。

## 编译手册

本项目使用 Typst 0.15.1 测试。请在项目根目录运行以下命令。

```sh
typst fonts
typst compile manual.typ
```

编译后打开根目录下的 `manual.pdf`。写作时可用 `typst watch manual.typ` 持续编译。PDF 和 `build/` 下的临时预览默认不跟踪。

中文使用霞鹜文楷轻便版（`LXGW WenKai Lite`），正文英文和数字使用 `Times New Roman`，页眉日期和页脚页码使用手写体 `Segoe Script`。项目不附带字体文件。若本机字体名称不同，请按 `typst fonts` 的输出分别调整 `font-zh`、`font-en`、`font-date` 和 `font-page`。也可用 `typst compile --font-path ./fonts manual.typ` 加载自己放在 `fonts/` 中的字体。

## 添加示意图

在 `manual.typ` 末尾按图形类型添加一级标题，用二级标题区分用法。手册没有章节时只显示封面，加入第一章后自动生成独立目录。下面的示例演示如何用已有的 `diagram` 包装图形并加上图注。

```typst
= 基础图形

== 矩形

#diagram[01][带圆角的矩形][
  #rect(width: 40mm, height: 18mm, radius: 2mm)
]
```

`diagram` 的三个参数依次是图号、说明和图形内容。图号由调用方指定。

## 绘制玩法循环

手册正文第 1 页以《怪物猎人：崛起》为例，第 2 页展示可复制的调用代码。正文示例直接写在 [manual.typ](manual.typ) 的 `// region hunt-loop` 和 `// endregion hunt-loop` 之间。修改这段代码即可同步更新图和代码展示。模板和[绘图组件](src/flowchart.typ)通过 `#import` 引用。

在项目根目录的 Typst 文件中可以这样写。

```typst
#import "src/flowchart.typ": game-loop, node, branch

#game-loop(
  node("quest", [承接任务]),
  node("hunt", [狩猎怪物]),
  node("loot", [获取素材], kind: "reward"),
  node("forge", [强化武器], kind: "goal"),
  branch("loot", "quest", [素材不足]),
)
```

- `game-loop` 将至少三个节点从正上方开始顺时针排列，自动闭合。画布透明，节点统一为圆角矩形。可用 `orbit`、`box-size`、`radius`、`font-size` 调整横纵半径、框的宽高、圆角和字号。
- `node` 的首个参数是唯一 ID。默认的 `action` 用透明底，`reward` 和 `goal` 用不同底色。可单独传入 `fill` 和 `stroke` 颜色。
- `branch` 用带文字的虚线表示条件。需要自定义连线时，导入 `edge`，例如 `edge("hunt", "loot", label: [结算])`。同方向的相邻连线会替换默认弧线，其余连线为直线。`arrow` 支持 `"end"`、`"start"`、`"both"` 和 `"none"`，可另设 `dashed: true` 与 `color`。
- 需要自行布局时，导入 `flowchart`，给每个节点指定中心位置，如 `pos: (40mm, 20mm)`，用 `edge` 逐条连接。直线不会自动绕开其他节点，复杂分支请检查交叉与标签间距。

## 绘制行为树

[行为树组件](src/behavior-tree.typ)从左向右展开，按书写顺序从上到下排列同级节点。手册正文第 5、6 页以灭尽龙为例，分别绘制战斗决策和拍击后的追击子树。

```typst
#import "src/behavior-tree.typ": behavior-tree, selector, sequence, condition, action

#behavior-tree(
  selector([战斗决策],
    sequence([近身攻击], condition[目标在近处], action[前爪拍击]),
    action[接近猎人],
  ),
  focus: (1, 2),
)
```

- `selector` 表示依次尝试，分支失败时换下一项。`sequence` 表示依次执行，当前步骤成功才进入下一步。两者都可以嵌套。
- `condition` 表示条件，`action` 表示动作。用 `subtree[拍击后续]` 标出另图展开的子树，使用前需导入 `subtree`。
- `focus` 从根节点开始逐层指定子项序号，从 1 起算。示例中的 `(1, 2)` 高亮「前爪拍击」，`(2,)` 高亮「接近猎人」。省略即可关闭高亮，颜色由 `highlight` 控制。组件只绘图，路径由作者指定。
- `node-width`、`level-gap`、`row-gap` 和 `font-size` 控制节点宽度、层间距、行距和字号。超过 `width` 时整图等比缩小。整棵树保持在同一页，较大的树可按子树拆图。

## 绘制 2D 地图

[地图组件](src/map-2d.typ)使用 Typst 原生表格。`map2d(映射字典, 地图行)` 先定义字符的外观，再指定排列方式。每个字符串是一行，每个字符是一格，各行须等长。组件没有固定的地形或游戏规则。

```typst
#import "src/map-2d.typ": map2d

#map2d(
  (
    "M": image("assets/map/mountain.svg"),
    "F": image("assets/map/forest.svg") + ":red",
    "C": (image("assets/map/city.svg"), rgb("#FDF6E3")),
    "~": ":blue",
  ),
  (
    "MM..F.~~",
    ".M.F..~~",
    "..C..~~.",
    "F...C~..",
    "FF......",
    "..~~.C.M",
    ".~~.C..M",
    "~~...FF.",
  ),
  legend: ("M": [山地], "F": [森林], "C": [建筑], "~": [水域]),
)
```

- `.` 默认透明，可自行覆盖。其他字符需要在字典中定义。纯色支持 `blue`、`":blue"` 和 `rgb("#FDF6E3")`，也可以传入 Typst 渐变。
- 透明 PNG 和 SVG 可直接用 `image(...)`。叠加预设底色写作 `image(...) + ":red"`，保留引号。通用写法为 `(image(...), 底色)`，例如 `(image("assets/map/forest.svg"), red)`。底色只在透明区域和图片留白处可见。
- `cell-size` 默认 18mm，地图过宽时自动缩小。图片默认按 `fit: "contain"` 完整显示，也可用 `"cover"` 裁切铺满。
- 左上角为 A1，`axes: false` 隐藏坐标。图例默认关闭，`legend: true` 显示实际用到的字符，传入名称字典可自定顺序和标签。

### 叠加地形与单位

固定的组合可以直接写成 `image("assets/map/forest.svg") + image("assets/map/mech.svg")`。图片按从左到右的顺序由底向上绘制，透明区域露出下层。多张图片也可以配底色，例如 `(forest + mech, rgb("#c2dbbd"))`。

单位需要移动时，保持地形行不变，把同尺寸的单位行传给 `overlay`。两层共用字符映射。单位层里的 `.` 始终表示空位，即使底图的 `.` 已定义为平原。

```typst
#import "src/map-2d.typ": map2d

#let terrain = (
  ".": (image("assets/map/plain.svg"), rgb("#e6edda")),
  "F": (image("assets/map/forest.svg"), rgb("#c2dbbd")),
)
#let units = ("A": image("assets/map/mech.svg"), "V": image("assets/map/enemy.svg"))

#map2d(terrain + units, ("F...", "...F"),
  overlay: (".A..", "..V."),
  legend: ("A": [机甲], "V": [敌虫]),
)
```

手册正文第 9 页复用第 7 页的 8 × 8 地形，示例源码在 `manual.typ` 的 `unit-map` 和 `tile-stack` 区段。

## 绘制表格

[通用表格组件](src/table-des.typ)用 `table-des(表头, 数据行)` 排版。手册正文第 10 页用一张表汇总《陷阵之志》的 27 种设施，包含高级版内容。`耐久/HP` 列按格记录电网建筑的初始耐久，按单位记录其他设施的初始 HP。风力发电厂的耐久根据与太阳能发电厂共用的生成规则推定。

第 11 页展示设施表的调用代码，完整数据见 [manual.typ](manual.typ) 中的 `facilities` 数组。同页还对照 12 种敌虫的普通型与 Alpha 型生命值，并演示表格转置。

```typst
#import "src/table-des.typ": table-des

#table-des(
  ([名称], [耐久/HP], [触发条件], [功能], [特殊说明]),
  (
    ([火炮支援], 2, [选择炮击目标], [炮击落点及其后方一格], [每格造成 2 点伤害]),
    ([古地球水坝], 2, [水坝被毁], [洪水淹没下游地块], [河道宽两格]),
  ),
  widths: (32mm, 20mm, 31mm, 44mm, 1fr),
  inset: (x: 1.8mm, y: 3mm),
  column-fill: (auto, rgb("#fdf6e3"), none, none, none),
)
```

- 默认首行是字段名，首列是实例 ID，每行从左到右列出一个实例的属性。`transpose: true` 将字段名移到左侧，实例 ID 移到顶部。数据仍按原顺序填写。
- 字段名默认红字灰底，可用 `title-color` 和 `title-fill` 调整。其余文字沿用正文颜色。外框为 1.1 pt 纯黑线，内部网格为 0.35 pt 纯黑线。
- `column-fill: none` 是默认值，保留页面底色。`column-fill: auto` 按原始列顺序循环使用 8 种浅色，也可传入一个颜色统一填充。字段名的底色独立设置。
- 自定义列底色时，从首列开始，每个字段写一项。上例中名称列自动配色，`耐久/HP` 列填淡米黄，其余列保留页面底色。转置后，底色跟随字段。
- 文字和图片列左对齐。整列非空值均为整数或小数时，数字自动加粗、居中。缺失值 `none` 显示为破折号，不调用格式函数。
- `column-format` 用唯一的列名指定格式函数。函数接收该单元格的原始值，在转置前生成显示内容。例如 `column-format: ("耐久/HP": n => [#n HP])` 为数字添加单位。只显示数字时省略此参数。
- 分段刻度可写成 `column-format: (生命值: (steps: 3, color: red),)`，接受 0 到 3 的整数。刻度配置中的 `color` 默认琥珀橙，也可加 `format: n => [#n HP]` 自定义数字标签。
- `inset` 设置单元格内边距，默认横向 3 mm、纵向 1.55 mm。`widths` 默认等宽。自定义时按最终版面提供列宽，转置后列数为实例数加一。长表跨页时自动重复首行。

## 新建策划书

在项目根目录新建 `plan.typ`，复制以下内容，运行 `typst compile plan.typ`。

```typst
#import "src/docdes.typ": docdes, cover, contents

#show: docdes.with(
  title: "项目策划书",
  author: "策划组",
)

#cover([项目策划书], subtitle: [Project Plan])
#contents()

= 项目概述

== 项目目标

在这里写下目标和验收条件。
```

## 调整版式

| 设置 | 用法 |
| --- | --- |
| 纸张和页边距 | 默认 A4。可把 `margin` 改为 `24mm`，或分别设置 `left`、`right`、`top`、`bottom`。缩小上下边距时请检查页眉和页脚空间。 |
| 页面底色 | 全篇使用冰川灰 `#F1F5F7`，可在 `src/theme.typ` 中调整 `glacier-gray`。 |
| 页眉 | 封面、目录和正文共用粉、青、蓝、紫渐变，字标和横线均为中间深、两侧浅。横线从两端的浅粉色经青色、蓝色，按高斯曲线对称过渡到中央的深紫色。 |
| 封面强调色 | 上方题签为 17 pt，下方英文副标题为 30 pt，均使用橙黄色 `#D98200`（`cover-accent`），与主标题左对齐。封面页脚短线使用深钴蓝 `#1338CE`（`cover-frame`）。 |
| 日期 | 右上角默认显示编译日期。定稿时可在 `docdes.with` 中传入 `date: datetime(year: 2026, month: 12, day: 17)`。 |
| 字体 | `font-zh` 和 `font-en` 独立设置。英文使用 Typst 的 `latin-in-cjk` 字符覆盖规则，中文标点随中文字体。 |
| 封面 | `docdes.with` 中的 `title` 写入 PDF 元数据，`cover` 的首个参数显示在封面。需要插图时，用 `artwork` 参数传入自己的图片。 |
| 目录 | `#contents()` 独立成页，默认收录章标题和缩进的小节。章号使用 26 pt 的红色 Impact，虚线连接到比标题大 2 pt 的页码，页码字体与页脚共用 `font-page`。整行可点击，长目录自动续页。用 `#contents(depth: 1)` 仅显示章标题。 |
| 正文一级标题 | 章号使用 32 pt 的红色 Impact，章名使用 25 pt 的深蓝色正文标题字体。目录与正文共用 `src/docdes.typ` 中 `chapter-row` 的章号字体和颜色，正文单独设置 `number-size`。 |
| 正文二级标题 | 不编号，标题使用 18 pt 深蓝色文字。左侧为 1.6 mm × 6.4 mm 的琥珀橙竖线（`#D98200`），与文字间隔 3.2 mm。目录保留缩进样式。 |
| 页脚与脚注 | 封面和目录隐藏页码，不计入总页数。正文从 01 开始，右下角显示正文当前页和总页数，目录条目使用相同的正文页码。正文用 `#footnote[说明]`，注释自动排在当页左下短线下方。无脚注时保留短线。 |

## 文件结构

```text
DocDes/
├── manual.typ             示意图手册入口、图注和示例
├── src/
│   ├── docdes.typ         页眉页脚、排版规则、封面和目录
│   ├── flowchart.typ      圆角节点、箭头、条件分支和 Game Loop
│   ├── behavior-tree.typ  行为树自动排版与路径高亮
│   ├── map-2d.typ         字符映射、方格地图、坐标和图例
│   ├── table-des.typ      通用表格、列底色、转置与数值格式
│   └── theme.typ          色板与通用文字样式
├── assets/
│   ├── docdes.svg         圆体渐变字标
│   └── map/               2D 地图示例的透明 SVG 图标
└── examples/
    └── game-figures.typ   游戏策划插图示例
```

编译手册需要 `src/`、`assets/docdes.svg` 和 `assets/map/`。手册中的示例直接写在 [manual.typ](manual.typ) 里。额外的游戏策划插图可参考 [game-figures.typ](examples/game-figures.typ)。

## Typst 官方文档

- [制作可复用模板](https://typst.app/docs/tutorial/making-a-template/)
- [页面、页边距和页眉页脚](https://typst.app/docs/reference/layout/page/)
- [字体与字符覆盖范围](https://typst.app/docs/reference/text/text/#parameters-font)
- [目录及条目样式](https://typst.app/docs/reference/model/outline/)
- [脚注与分隔线](https://typst.app/docs/reference/model/footnote/)
