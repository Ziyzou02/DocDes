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

手册第 3 页以《怪物猎人：崛起》为例，第 4 页展示可复制的调用代码。正文示例直接写在 [manual.typ](manual.typ) 的 `// region hunt-loop` 和 `// endregion hunt-loop` 之间。修改这段代码即可同步更新图和代码展示。模板和[绘图组件](src/flowchart.typ)通过 `#import` 引用。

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

[行为树组件](src/behavior-tree.typ)从左向右展开，按书写顺序从上到下排列同级节点。手册第 7、8 页以灭尽龙为例，分别绘制战斗决策和拍击后的追击子树。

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
| 封面 | `docdes.with` 中的 `title` 写入 PDF 元数据，`cover` 的首个参数显示在封面。插图可通过 `artwork: image("assets/river.svg", width: 100%)` 传入。 |
| 目录 | `#contents()` 独立成页，默认收录章标题和缩进的小节。章号使用 26 pt 的红色 Impact，虚线连接到比标题大 2 pt 的页码，页码字体与页脚共用 `font-page`。整行可点击，长目录自动续页。用 `#contents(depth: 1)` 仅显示章标题。 |
| 正文一级标题 | 章号使用 32 pt 的红色 Impact，章名使用 25 pt 的深蓝色正文标题字体。目录与正文共用 `src/docdes.typ` 中 `chapter-row` 的章号字体和颜色，正文单独设置 `number-size`。 |
| 页脚与脚注 | 右下角为当前页和总页数。正文用 `#footnote[说明]`，注释自动排在当页左下短线下方。无脚注时保留短线。 |

## 文件结构

```text
DocDes/
├── manual.typ             示意图手册入口、图注和示例
├── src/
│   ├── docdes.typ         页眉页脚、排版规则、封面和目录
│   ├── flowchart.typ      圆角节点、箭头、条件分支和 Game Loop
│   ├── behavior-tree.typ  行为树自动排版与路径高亮
│   └── theme.typ          色板与通用文字样式
├── assets/
│   ├── docdes.svg         圆体渐变字标
│   └── …                  独立示例的插画素材
└── examples/              独立示例与绘图源码
```

手册只依赖 `src/` 和 `assets/docdes.svg`。在根目录运行 `typst compile --root . examples/river.typ build/river.pdf` 可单独编译《听见河岸》。

## Typst 官方文档

- [制作可复用模板](https://typst.app/docs/tutorial/making-a-template/)
- [页面、页边距和页眉页脚](https://typst.app/docs/reference/layout/page/)
- [字体与字符覆盖范围](https://typst.app/docs/reference/text/text/#parameters-font)
- [目录及条目样式](https://typst.app/docs/reference/model/outline/)
- [脚注与分隔线](https://typst.app/docs/reference/model/footnote/)
