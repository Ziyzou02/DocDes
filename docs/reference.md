# DocDes 组件参考

[项目首页](../README.md) · [手册源码](../manual.typ) · [样例源码索引](#样例源代码定位) · [手册用语规范](../AGENTS.md)

本文中的命令以项目根目录为工作目录，Typst 代码中的导入路径以根目录下的源文件为基准。手册页码从正文首页起算。

## 新建策划书

[temp.typ](../temp.typ) 包含封面、目录和五个可独立调整的章节。最小项目包含 `temp.typ`、`lib.typ`、`src/` 和 `assets/docdes.svg`，使用仓库字体时还需保留 `fonts/`。各文件与目录的相对位置保持不变。

[编译命令](../README.md#编译文档) 中的 `compile` 替换为 `watch` 后，Typst 在源文件发生变化时自动重新编译。Git 忽略根目录下的 `temp.pdf`、`manual.pdf` 和 `build/` 目录。

### 文档信息

`docdes.with` 统一设置文档标题、作者和日期。`cover()` 读取标题与作者，页眉显示日期。省略封面不影响 PDF 文档属性。

| 参数 | 取值与默认行为 |
| --- | --- |
| `title` | 字符串或 Typst 内容，同时用于封面主标题与 PDF 标题。默认值 `none` 省略标题。 |
| `author` | 单位或个人名称使用字符串。多位作者使用字符串数组，如 `("系统策划组", "战斗策划组")`。封面按输入顺序以顿号分隔，默认值 `()` 隐藏署名。 |
| `lang` | 默认为 `"zh"`。设置为 `"en"` 时，封面署名、目录标题、图表和公式的引用前缀及行为树节点类型使用英文。 |
| `date` | 默认值 `auto` 使用编译日期。`datetime(year: 2026, month: 3, day: 7)` 固定页眉日期与 PDF 文档日期。`none` 隐藏页眉日期并省略 PDF 日期。 |

### 字体配置

默认配置沿用原版字体。系统已安装所需字体时，`typst compile temp.typ` 和 `typst compile manual.typ` 可直接编译。`--font-path fonts` 指定字体目录，`--input fonts=portable` 启用仓库字体配置。两项配合使用。显式传入 `docdes.with` 的字体参数优先于配置中的默认值。

| 用途 | 参数 | 默认字体 | 仓库字体 |
| --- | --- | --- | --- |
| 中文正文 | `font-zh` | LXGW WenKai Lite | LXGW WenKai Lite |
| 英文与数字 | `font-en` | Times New Roman | Liberation Serif |
| 日期 | `font-date` | Segoe Script | Kalam |
| 页码 | `font-page` | Segoe Script | Kalam |
| 章号 | `font-chapter` | Impact | Anton |
| 代码 | `font-code` | DejaVu Sans Mono | DejaVu Sans Mono |

[字体来源及许可](../fonts/README.md) 列出各字体的版本、下载来源及许可文本。仓库字体配置可通过 `--ignore-system-fonts` 验证。

### 统一导入

[lib.typ](../lib.typ) 集中导出文档模板、图表组件与常用主题色。`#import "lib.typ": *` 导入全部公开名称，`#import "lib.typ": timeline, track, interval, event` 仅导入时间轴相关函数。文件路径相对于发起导入的文件解析。

## 调整版式

| 设置 | 用法 |
| --- | --- |
| 纸张和页边距 | 纸张默认为 A4。`margin: 24mm` 统一设置四侧页边距。`left`、`right`、`top`、`bottom` 分别指定各侧边距。上下边距决定页眉和页脚的可用空间。 |
| 页面底色 | 全篇使用冰川灰 `#F1F5F7`，可在 `src/theme.typ` 中调整 `glacier-gray`。 |
| 页眉 | 封面、目录和正文共用粉、青、蓝、紫渐变，字标和横线均为中间深、两侧浅。横线从两端的浅粉色经青色、蓝色，按高斯曲线对称过渡到中央的深紫色。 |
| 封面强调色 | 上方题签为 17 pt，下方英文副标题为 30 pt，均使用橙黄色 `#D98200`（`cover-accent`），与主标题左对齐。封面页脚短线使用深钴蓝 `#1338CE`（`cover-frame`）。 |
| 日期 | 页眉右上角按年、月、日显示日期，字体由 `font-date` 指定。 |
| 字体 | `font-zh` 和 `font-en` 独立设置。英文使用 Typst 的 `latin-in-cjk` 字符覆盖规则，中文标点随中文字体。 |
| 封面 | `cover()` 默认沿用文档标题。位置参数仅覆盖封面主标题。`kicker`、`subtitle` 和 `artwork` 分别设置题签、副标题和插图。 |
| 目录 | `#contents()` 独立成页，默认收录章标题和缩进的小节。红色章号为 26 pt，虚线连接到比标题大 2 pt 的页码。页码字体与页脚共用 `font-page`。`contents-gap` 指定相邻小节的垂直间距，默认为 `4mm`。手册的默认字体配置采用 `2.2mm`，仓库字体配置采用 `2mm`。整行可点击，长目录自动续页。`#contents(depth: 1)` 仅显示章标题。 |
| 正文一级标题 | 红色章号为 32 pt，深蓝色章名为 25 pt。目录与正文的章号字体均由 `font-chapter` 指定。 |
| 正文二级标题 | 不编号，标题使用 18 pt 深蓝色文字。左侧为 1.6 mm × 6.4 mm 的琥珀橙竖线（`#D98200`），与文字间隔 3.2 mm。目录保留缩进样式。 |
| 页脚与脚注 | 封面和目录隐藏页码，不计入总页数。正文从 01 开始，右下角显示正文当前页和总页数，目录条目使用相同的正文页码。正文用 `#footnote[说明]`，注释自动排在当页左下短线下方。无脚注时保留短线。 |

## 图表与公式编号

DocDes 分别对图、表和公式按出现顺序编号。标签紧跟组件调用，正文通过 `@标签名` 引用。插入或移动图表后，编号和引用同步更新。图注、表注及正文引用中的“图”“表”“式”使用克莱因蓝，数字保留原色。

`table-des` 的 `caption` 默认为 `auto`。以下自动编号规则由 `#show: docdes.with()` 启用，适用于手写数据和 CSV 输入。独立使用组件时，`caption: none` 可避免表格占用 Typst 的原生表号。

| 写法 | 排版结果 |
| --- | --- |
| `#table-des(headers, rows)` | 仅排版表格，不占用表号 |
| `#table-des(headers, rows)<tab:xy_table>` | 表格下方显示表号，正文通过 `@tab:xy_table` 引用 |
| `#table-des(headers, rows, caption: [尺寸])` | 显示表号与表注 |
| `#table-des(headers, rows, caption: [])` | 仅显示表号 |
| `#table-des(headers, rows, caption: none)` | 仅输出表体，适用于外层已提供编号的组合排版 |

`flowchart`、`game-loop`、`behavior-tree`、`map2d`、`segmented-scale`、`timeline`、`plot-des`、`heatmap-des` 和 `density-des` 的 `caption` 默认为 `none`。指定 `caption: [说明]` 时显示图号和图注，指定 `caption: []` 时仅显示图号。图表类型由组件决定，`fig:` 和 `tab:` 为标签命名约定。

```typst
#import "lib.typ": docdes, diagram, table-des
#show: docdes.with()

#diagram(caption: [带圆角的矩形])[
  #rect(width: 40mm, height: 18mm, radius: 2mm)
] <fig:rectangle>

#table-des(
  ([宽度], [高度]), (([40 mm], [18 mm]),),
  caption: [矩形尺寸],
) <tab:dimensions>

$ A = w h $ <eq:area>

@fig:rectangle 的尺寸见 @tab:dimensions，面积按 @eq:area 计算。
```

`diagram` 为自定义内容或组合图表提供统一编号，默认按图编号，`kind: table` 按表编号。原有的 `#diagram[说明][内容]` 写法仍然有效。组合图表由外层 `diagram` 提供说明时，内部组件省略图注和标签。`formula` 的公式标签位于首个参数内，例如 `#formula([$ A = w h $ <eq:area>])`。

参数名右上角的 <sup>&#42;</sup> 表示当前调用形式的必填项。DocDes 的字符串预设统一以 `:` 开头，如 `":star"`、`":reward"` 和 `":blue"`。节点 ID、字段名和图像路径保留原文。Typst 原生值 `auto`、`none`、`true` 和 `false` 无需引号或前缀。

## 样例源代码定位

[manual.typ](../manual.typ) 中的图表与所示源代码来自同一区段。以分段刻度为例，编辑器的“转到定义”功能可从 `#scale-demo-code` 定位至 `#let scale-demo-code`。该定义下方的 `// region scale-demo` 和 `// endregion scale-demo` 标出样例范围。区段内容变更后，图表与所示代码同步更新。

| 正文页 | 样例或功能 | 源代码定位标识 |
| --- | --- | --- |
| 2 | 图 01 循环流程 | `#let hunt-loop-code` |
| 4 | 图 03 条件分支 | `#let nergigante-ai-code` |
| 6 | 图 04 行为树 | `#let combat-tree-code` |
| 7 | 图 05 子树 | `#let follow-up-code` |
| 9 | 图 07 底色叠加 | `#let map-layers-code` |
| 10 | 单元格图像叠加 | `#let tile-stack-code` |
| 11 | 表 01 设施表 | `#let facility-table-code` |
| 12 | 自动配色与数值对齐 | `#let vek-hp-code` |
| 12 | 表格转置与自定义配色 | `#let compare-hp-code` |
| 13 | 表 02 导入 CSV | `#let csv-table-code` |
| 14 | 表 03 分段刻度 | `#let scale-demo-code` |
| 15 | 图 09 离散时间轴与区间标注 | `#let frame-meter-code` |
| 16 | 离散时间轴参数与调用语法 | `== 离散时间轴参数` |
| 17 | 图 10 连续时间轴、取消窗口与事件标记 | `#let shoulder-bash-code` |
| 18 | 式（1）公式调用与公式参数 | `#let physical-formula-code` |
| 19 | 式（2）与式（3）初始条件与递推关系 | `<eq:attack-growth>`、`<eq:strength-growth>` |
| 19 | 式（3）的递推函数实现 | `#let strength-path-code` |
| 19 | 分段函数与区间表 | `#let strength-bands` |
| 20 | 图 11 成长数据与绘图调用 | `#let growth-plot-code` |
| 21 | 图 12 数据点标记与内置形状 | `#let marker-plot-code` |
| 22 | 图 13 二元函数采样 | `#let damage-map-code` |
| 23 | 内置色带预览与调用语法 | `#let heatmap-swatches` |
| 24 | 温度图参数与默认值 | `#let heatmap-parameters` |
| 25 | 图 14 等级与力量分布 | `#let strength-density-code` |
| 26 | 概率递推、CSV 导入与单步概率分配 | `#let strength-probability-code`、`=== 单步概率分配` |
| 27 | CSV 接口 · 采样值的计算与文件结构 | `<eq:limit-gain>`、`#let tifa-divisors`、`<eq:limit-efficiency>` |
| 28 | 图 15 坐标与颜色映射、导入与绘制 | `#let limit-map-code` |

`example-code` 的 `size` 和 `leading` 仅控制展示代码的字号和行距。表格的列名与 `column-format` 中的字段名须保持一致。表 01 和虫族表的数据分别位于 `#let facility-data` 与 `#let vek-data`，表 02 的数据位于 [vek-advanced.csv](../data/vek-advanced.csv)。

## 流程图设计

[流程图组件](../src/flowchart.typ) 支持环形布局和自定义节点坐标。手册正文第 1–4 页展示循环、状态转换和条件分支。图形与所示源代码均取自 [manual.typ](../manual.typ) 中的 `hunt-loop` 和 `nergigante-ai` 代码区段。

- `game-loop` 将至少三个节点从正上方开始顺时针排列，自动闭合。画布透明，节点统一为圆角矩形。可用 `orbit`、`box-size`、`radius`、`font-size` 调整横纵半径、框的宽高、圆角和字号。
- `node` 的首个参数是唯一 ID。`kind` 默认使用透明底的 `":action"`，`":reward"` 和 `":goal"` 使用不同底色。`fill` 和 `stroke` 分别设置填充色与边框色。
- `branch` 用带条件标签的虚线表示分支。`edge` 指定节点间的连线。同方向的相邻连线替换默认弧线，其余连线为直线。`arrow` 支持 `":end"`、`":start"`、`":both"` 和 `":none"`，`dashed` 和 `color` 分别控制虚线和颜色。
- `flowchart` 通过 `pos` 指定节点中心坐标，`edge` 定义节点之间的连接。直线不自动避让其他节点。

## 行为树设计

[行为树组件](../src/behavior-tree.typ) 从左向右展开，按声明顺序从上到下排列同级节点。手册正文第 5 页介绍分支优先级，第 6 页对照五种节点的图示与调用语法，第 7 页说明子树引用与路径高亮。

调用代码位于 [manual.typ](../manual.typ) 的 `combat-tree` 和 `follow-up` 区段。

- `selector` 表示选择节点，当前子节点失败时继续检查下一子节点。`sequence` 表示顺序节点，仅在当前子节点成功后执行下一子节点。两者均支持嵌套。
- `condition` 表示条件，`action` 表示动作，`subtree` 在主树中标记单独绘制的分支。子树的根节点类型由分支内部的决策逻辑决定。
- `focus` 从根节点起逐层指定子节点序号，序号从 1 开始。图 05 中的 `(1, 3)` 高亮“追加横扫”。`highlight` 控制高亮颜色。组件按指定路径绘图，不执行决策逻辑。
- `node-width`、`level-gap`、`row-gap` 和 `font-size` 控制节点宽度、层间距、行距和字号。超过 `width` 时整图等比缩小。整棵树保持在同一页，较大的树可按子树拆图。

## 表格设计

### 二维网格

[地图组件](../src/map-2d.typ) 使用 Typst 原生表格。`map2d(映射字典, 地图行)` 接收字符映射和等长字符串数组，每个字符对应一个单元格。手册正文第 8–9 页展示网格布局和底色叠加，源代码位于 [manual.typ](../manual.typ) 的 `terrain-map` 和 `map-layers` 区段。

- `.` 默认表示透明单元格，支持通过映射字典重新定义。其他字符须在字典中定义。单元格支持纯色和 Typst 渐变，纯色可用 `blue`、`":blue"` 或 `rgb("#FDF6E3")` 表示。
- 透明 PNG 和 SVG 可直接用 `image(...)`。叠加预设底色写作 `image(...) + ":red"`，保留引号。通用写法为 `(image(...), 底色)`，例如 `(image("assets/map/forest.svg"), red)`。底色只在透明区域和图像留白处可见。
- `cell-size` 默认为 `18mm`，地图过宽时自动缩小。图像默认按 `fit: ":contain"` 完整显示，也可用 `":cover"` 裁切铺满。
- 左上角为 A1，`axes: false` 隐藏坐标。图例默认关闭，`legend: true` 显示实际用到的字符，传入名称字典可自定顺序和标签。

#### 独立图层与图像叠加

`overlay` 指定与底图尺寸相同的独立图层。两层共用字符映射，叠加层的 `.` 始终表示空位。单元格内的图像通过 `+` 组合，左侧图像位于下层。二元组 `(forest + mech, rgb("#c2dbbd"))` 为组合图像指定底色。

手册正文第 10 页展示两种叠加方式，源代码位于 [manual.typ](../manual.typ) 的 `unit-map` 和 `tile-stack` 区段。

### 表格排版

[通用表格组件](../src/table-des.typ) 的常规调用方式为 `table-des(表头, 数据行)`。手册正文第 11 页以表 01 的前两列说明表头、数据行、单行数组、列宽、内边距、列底色和列格式的写法。第 12 页介绍自动配色、数值对齐和表格转置。`sample-rows` 按名称选择样例数据，展示顺序与名称列表一致。

- 首行默认为表头，每条记录占一行。`transpose: true` 将表头移至最左列，每条记录占一列。记录顺序保持不变。
- 表头默认为红字灰底，可用 `title-color` 和 `title-fill` 调整。其余文字沿用正文颜色。外框为 1.1 pt 纯黑线，内部网格为 0.35 pt 纯黑线。
- `column-fill` 默认为 `none`，保留页面底色。`column-fill: auto` 按原始列顺序循环使用 8 种浅色，也可传入一个颜色统一填充。表头底色独立设置。
- 逐列设置的底色与原始字段一一对应。表 01 的名称列自动配色，`耐久/HP` 列填淡米黄，其余列保留页面底色。第 12 页的转置表以绿色表示 HP、橙色表示伤害，普通型与 Alpha 通过同色系的深浅区分。
- 文字和图像列左对齐。整列非空值均为整数或小数时，数字自动加粗、居中。缺失值 `none` 显示为破折号，不调用格式函数。
- `column-format` 按列名指定格式函数或分段刻度。函数接收该单元格的原始值，在转置前生成显示内容。例如 `column-format: ("耐久/HP": n => [#n HP])` 为数字添加单位。只显示数字时省略此参数。
- `inset` 设置单元格内边距，默认横向 3 mm、纵向 1.55 mm。`widths` 默认等宽。自定义时按最终版面提供列宽，转置后列数为记录数加一。长表跨页时自动重复首行。

### 导入 CSV

`table-des(csv(...))` 将文件首行识别为表头。CSV 文件采用 UTF-8 编码，列名非空且唯一。手册正文第 13 页使用[高级版单位数据](../data/vek-advanced.csv)演示导入、筛选和排序。完整调用位于 [manual.typ](../manual.typ) 的 `csv-table` 区段。

- `filter` 先筛选完整记录，`sort-by` 按指定列升序排列，`limit` 限制展示行数。省略这些参数时保留原始行序和全部记录。
- `fields` 指定展示列及其顺序。表 02 使用“展示”列筛选记录，仅输出名称、HP、伤害和攻击方式或效果四列。
- 空字段转为 `none`，常规整数和小数转为数值。`001`、`即死`、`2 / 1` 保留为文本。混合列排序时先列数字，再列文本，空值排在最后。

### 分段刻度

[分段刻度组件](../src/segmented-scale.typ) 支持独立排版和表格列格式。独立调用为 `#segmented-scale(n, ..spec)`，表格调用为 `column-format: (HP: spec,)`，两者共用同一份配置字典。正文第 14 页的表 03 展示四角星、正四面体、自定义圆环和图像刻度。完整代码位于 [manual.typ](../manual.typ) 的 `scale-demo` 区段。

| 参数 | 行为 |
| --- | --- |
| `value`<sup>&#42;</sup> | 0 至 `steps` 的整数。表格内由当前单元格提供。 |
| `steps`<sup>&#42;</sup> | 总格数，取正整数。表 02 的 `(steps: 7,)` 使用默认矩形。 |
| `shape` | 默认为 `":rect"`。另支持 `":circle"`、`":star"`、`":tetrahedron"`、`image(...)` 或返回单格图形的函数。 |
| `empty-shape` | 指定未填充位置的图形，取值与 `shape` 相同。默认沿用已填充位置的预设或绘制函数。若 `shape` 为图像，未填充位置默认留空。 |
| `size`、`gap` | 默认分别为 `2.2mm` 和 `0.8mm`。矩形按列宽平分空间，高度为 `size`。其他图形的边长上限为 `size`，窄列中等比缩小。 |
| `color`、`empty-color` | 已填充和未填充刻度的颜色，默认分别为 `":amber"` 和 `":rule"`。两者均接受预设色名、颜色值或返回色名或颜色值的函数。图像保留自身颜色和透明度。 |
| `format` | 接收原值并生成右侧标签，如 `n => [#n HP]`。省略时显示原值。 |

表 03 的“图片刻度”列使用 `shape: image("assets/scale/heart.svg")` 与 `empty-shape: image("assets/scale/heart-empty.png")`。两项均可使用 PNG 或 SVG，文件路径相对于调用 `image` 的文档解析。组件按比例将图像缩放至单格范围内。

配色函数逐格接收字典 `s`，包含原值 `s.value`、总格数 `s.steps`、序号 `s.index`（从 1 开始）、填充状态 `s.active`（`s.index <= s.value`）和实际尺寸 `s.size`。绘制函数还可读取解析后的颜色 `s.fill`。图形的宽高应限制在 `s.size` 以内。

## 时间轴设计

[时间轴组件](../src/timeline.typ) 的两种模式共用 `timeline`、`track`、`interval` 和 `event`。`mode` 决定端点计数和绘制方式。符合两种模式约束的轨道可直接复用。

| 规则 | `mode: ":discrete"`（默认） | `mode: ":continuous"` |
| --- | --- | --- |
| 坐标与单位 | 整数格号，默认单位为 `[]` | 整数或小数时刻，默认单位为 `[ms]` |
| 范围简写 | 正整数 `N` 表示第 1 至 N 格 | 正数 `T` 表示从 0 至 T |
| 时长元组 | 默认从第 1 格开始，后续时长从上一项的下一格开始 | 默认从 0 开始，后续时长从上一项的终点开始 |
| 固定区间 | 包含首尾两格，同轨区间不能重叠 | 时长为终点与起点之差，重叠区间自动分层 |
| 事件 | 占一格，默认填充整格，标签位于格下方 | 不占时长，默认以实心菱形标记，标签重叠时分行排列 |
| 自动备注 | `.next` 表示末格之后的首个格号 | `.end` 表示轨道的最晚时刻 |

### 轨道与参数

| 调用或参数 | 作用 |
| --- | --- |
| `timeline(范围, ..轨道)` | 范围<sup>&#42;</sup> 接受单值或 `(起点, 终点)`。轨道列表<sup>&#42;</sup> 至少包含一条轨道，按传入顺序从上到下排列 |
| `track([名称], ..项目, start: auto, note: [])` | 名称<sup>&#42;</sup> 位于左侧。首项为时长元组时，`start` 指定起点。默认起点由模式决定，与横轴范围无关 |
| `(时长, [标签], 颜色)` | 时长<sup>&#42;</sup> 为正值，离散模式仅接受正整数。标签<sup>&#42;</sup> 位于方格下方或连续区间内。颜色默认为 `":klein-blue"` |
| `interval(起点, 终点, [标签], color: ":klein-blue")` | 起点<sup>&#42;</sup> 和终点<sup>&#42;</sup> 为绝对坐标，起点不得晚于终点。端点相同时按事件绘制标签<sup>&#42;</sup> |
| `event(位置, [标签], color: ":chapter-red")` | 位置<sup>&#42;</sup> 指定单格或瞬时时刻，标签<sup>&#42;</sup> 为 `[]` 时仅显示标记 |
| `event` 的 `marker` | 与 `plot-des` 共用形状。指定形状后，标记居中对齐方格或事件时刻。`":empty"` 隐藏标记并保留标签 |
| `event` 的 `marker-stroke` | 接受颜色、正长度或两者的组合，如 `orange + 11pt`。颜色优先于 `color`，省略时沿用事件颜色。长度指定标记整体尺寸 |
| `note` | 默认为 `[]`。接受自定义内容或 `auto`。空轨道的自动备注留空 |
| `unit`、`notes` | 分别设置左侧单位与右侧备注列标题。`unit` 仅作标注，`notes` 默认为 `[]` |
| `ticks` | 默认 `auto` 按宽度调整。正数指定步长，离散模式仅接受整数。`none` 隐藏刻度数字 |
| `guide` | 接受单个位置或位置数组，重复位置仅绘制一次。参考线对齐方格左边界或指定时刻。`none`（默认）和 `()` 均关闭参考线 |
| `height`、`empty` | 高度默认为 `7mm`。`empty` 设置空格底色或连续轨道的基线颜色，默认分别为 `rgb("#dce5eb")` 和 `":rule"` |
| `caption` | 默认为 `none`。指定图注后按图编号，`[]` 仅显示图号 |

轨道按声明顺序定位各项，再按起点排序。所有区间和事件均须位于时间轴范围内。空标签 `[]` 隐藏文字，颜色支持预设色名或 Typst 颜色值。

事件的 `marker` 与 `marker-stroke` 均默认为 `auto`。仅设置 `marker-stroke` 时，两种模式均采用 `":diamond-fill"`。标记默认尺寸为轨道高度的 2/3，上限为 `3.1mm`，离散模式另受格距的 2/3 限制。显式尺寸不改变格数或时长。图 10 中，橙色实心三角形表示霸体生效，红色实心菱形表示命中。

### 离散时间轴

正文第 15 页图 09 的完整调用位于 [manual.typ](../manual.typ) 的 `frame-meter` 区段。第 16 页按用途列出调用语法、默认值与取值范围。样例采用《街头霸王 6》春丽站立中拳（5MP）的帧数据，来源为 [SF6 Frame Data](https://sf6-frame.app/character/chunli) 与 [dood](https://dood.gg/en/street-fighter-6/chunli/frames/)，分格参考 [Frame Meter](https://twitter.com/StreetFighter/status/1570850003559632903)。两条对手轨道复用第 5 帧的接触事件。`guide: (attack.next, hit.next, guard.next)` 分别标记春丽、受击对手和防御对手的首个可行动帧。

### 连续时间轴

正文第 17 页图 10 的完整调用位于 [manual.typ](../manual.typ) 的 `shoulder-bash` 区段。图 10 以《荣耀战魂》看守者的肩撞起手为零点。速放时，肩撞在 700 ms 命中。满蓄时，蓄力持续 1000 ms，冲撞持续 300 ms，合计 1300 ms。[Ubisoft 补丁 1.26](https://www.ubisoft.com/en-us/game/for-honor/news-updates/5Duu7qaxxPO4dhbIQ7Y3jO/patch-126) 记录了满蓄和冲撞时长。[For Honor Info Hub 的看守者招式表](https://forhonorinfohub.com/character?=1) 列出两种释放方式的速度、满蓄霸体起始时刻和目标控制时长（Pin Duration）。样例按命中时刻加控制时长计算控制区间的终点，假设目标未撞墙且未受其他攻击干扰。

图 10 的紫色区间表示取消窗口的估计范围。依据 [For Honor Info Hub 的佯攻规则](https://forhonorinfohub.com/generalinfo)，样例以预定命中时刻减去 300 ms 估算最迟取消时刻，速放与满蓄分别为 400 ms 和 1000 ms。[Ubisoft 补丁 1.26](https://www.ubisoft.com/en-us/game/for-honor/news-updates/5Duu7qaxxPO4dhbIQ7Y3jO/patch-126) 说明，肩撞前移前可取消，松开破防键后的取消时间最多为 100 ms。提前松键可能缩短窗口。图中的命中和受控区间仅适用于未取消的肩撞。

## 公式与可视化

[公式与绘图组件](../src/formula.typ) 支持数学排版与函数绘图。正文第 18 页用一条公式表示《最终幻想 VII》原版的单体物理伤害，包含攻击力、等级、招式威力、目标防御力和随机整数。样例限定为单次命中，无暴击、额外修正或溢出。公式来源为 [Battle Mechanics FAQ](https://gamefaqs.gamespot.com/ps/197341-final-fantasy-vii/faqs/22395) 和 [Final Fantasy Inside 的 X1 公式](https://wiki.ffrtt.ru/index.php/FF7/DamageFormula)。

`formula` 接收块级数学公式，按出现顺序编号。`size` 指定公式字号，默认 16 pt，式（1）设置为 `size: 13pt`。公式超出版心时自动缩小以避开编号。`terms` 为符号与说明组成的二元组数组，`columns` 指定说明列数，默认 3 列。

### 曲线数据

`plot-des(samples, data)` 的横坐标 `samples` 为数值数组。纯散点图允许单个采样点、乱序或重复的横坐标。含连线的图至少需要两个严格递增的横坐标。纵坐标 `data` 支持三种输入。

| 输入 | 处理方式 |
| --- | --- |
| 数值数组 | 数组与横坐标一一对应，长度须相同 |
| 函数 | 按顺序对每个横坐标求值，例如 `#plot-des(range(1, 100), x => x * x)` |
| 字典 | 每个键为图例文字，值为数组或函数。各曲线按键的插入顺序绘制 |

单条曲线默认不显示图例。含一个键值对的字典可为单条曲线指定图例。连线与标记共用同一组观测值。样例以带红色圆点的蓝色实线表示观测值，以琥珀橙虚线表示参考值。

```typst
#import "lib.typ": plot-des

#plot-des(
  (1, 2, 3, 4, 5),
  ("观测值": (1, 5, 8, 17, 24), "参考值": x => x * x),
  x: (label: [序号], minor: 0),
  y: (label: [数值],),
  color: (":klein-blue", ":amber"),
  style: (":-", ":dash"),
  marker: (":circle-fill", ":empty"),
  marker-stroke: red + 6pt,
  legend: ":top-left",
  size: (100%, 60mm),
)
```

### 配色、线型与散点

`color` 和 `style` 默认均为 `auto`，分别按曲线顺序循环分配。`color`、`style`、`marker` 和 `marker-stroke` 均可传入单值或数组。单值应用于全部数据组，数组按字典顺序逐组对应。`color` 接收 Typst 颜色和颜色预设，如 `rgb("#008577")`、`":black"`。图例沿用数据组的配色、线型与标记。下表按自动分配顺序列出等价的 `style` 写法。

| 线型 | 符号 | 名称 |
| --- | --- | --- |
| 实线 | `":-"` | `":solid"` |
| 虚线 | `":--"` | `":dash"` |
| 点划线 | `":-."` | `":dashdot"` |
| 点线 | `":.."` | `":dots"` |

### 数据点标记

`style: ":empty"` 关闭连线。`marker` 独立指定采样点形状。在 `plot-des` 中，默认值 `auto` 和字符串 `":auto"` 均等同于 `":empty"`，即隐藏标记。五种内置形状均默认为空心，后缀 `-fill` 表示实心。正文第 21 页并列展示十种标记及图 12 的完整调用。

| 形状 | 空心 | 实心 |
| --- | --- | --- |
| 圆形 | `":circle"` | `":circle-fill"` |
| 三角形 | `":tri"` | `":tri-fill"` |
| 五角星 | `":star"` | `":star-fill"` |
| 方形 | `":square"` | `":square-fill"` |
| 菱形 | `":diamond"` | `":diamond-fill"` |

`marker-stroke` 接收 Typst 的颜色与长度组合，如 `red + 6pt`。长度指定标记整体尺寸，空心图形的轮廓粗细随尺寸等比缩放。仅传入颜色时采用默认尺寸 `4.8pt`，仅传入长度时沿用数据组颜色。多组数据可分别设置，例如 `marker-stroke: (red + 6pt, blue + 9pt)`。

| 显示效果 | 调用参数 |
| --- | --- |
| 实线与实心圆 | `style: ":-", marker: ":circle-fill", marker-stroke: red + 6pt` |
| 虚线与实心三角形 | `style: ":--", marker: ":tri-fill", marker-stroke: 8pt` |
| 空心五角星散点 | `style: ":empty", marker: ":star", marker-stroke: blue + 10pt` |
| 空心方形散点 | `style: ":empty", marker: ":square", marker-stroke: 7pt` |
| 仅实线 | `style: ":-", marker: ":empty"` |

`":dots"` 表示沿路径等距排列的点线。标记始终位于原始采样点。

### 坐标轴与图例

`x`、`y` 分别接收横轴与纵轴的配置字典。坐标框四边封闭，主、次刻度线仅从底边和左边向外延伸，数字与刻度线对齐。

| 字段 | 默认值 | 含义 |
| --- | --- | --- |
| `label` | `[]` | 轴标题 |
| `position` | `":center"` | 标题居中。`":end"` 将标题置于横轴右端或纵轴上端 |
| `ticks` | `auto` | `none` 同时隐藏主、次刻度线，保留数字和网格。`auto` 自动计算刻度，正数指定间隔，递增数组指定主刻度位置 |
| `major-ticks` | `true` | 控制主刻度线。`false` 或 `none` 隐藏 |
| `minor-ticks` | 曲线图 `true`，温度图 `false` | 控制次刻度线。`false` 或 `none` 隐藏 |
| `minor` | `4` | 每个完整主刻度区间的次刻度数量。`0` 关闭次刻度，数组直接指定位置 |

曲线图的横轴保留首尾采样点，纵轴向外延伸至完整刻度。含标记时，采用自动刻度的坐标轴会向外留白，避免标记与边框重合。显式指定的主刻度数组须覆盖数据范围。主刻度长 1.6 mm，次刻度长 0.8 mm。

- `grid: true` 默认显示双向主刻度网格。`false` 关闭网格，`":horizontal"` 仅显示横线，`":vertical"` 仅显示竖线。
- `legend` 默认取 `":outside"`，图例位于框外上方。`":outside-bottom"` 表示框外下方，`none` 隐藏图例。图内位置包括 `":top-left"`、`":top-right"`、`":bottom-left"` 和 `":bottom-right"`。图内图例排成一列，图外图例排成一行，空间不足时整组等比缩小。
- `size: (宽度, 高度)` 指定坐标框尺寸，轴标题、刻度数字和图外图例另占空间。宽度接受长度或可用宽度的百分比，高度接受长度。`auto` 对应 `(100%, 70mm)`。

正文第 19 页“递推公式”对应 [manual.typ](../manual.typ) 的 `strength-path` 区段。力量成长函数与分段表共用 `strength-bands` 的八段参数。第 20 页“曲线绘制”对应 `growth-plot` 区段。`plot-des` 按 `growth` 字典的条目顺序为四条曲线分别指定颜色与线型。图 11 中，种子 17、42、99 和 123 依次对应蓝色实线、红色虚线、青绿色点划线和紫色点线。

样例中 Tifa 的初始力量为 11。`strength-path` 采用乘法同余伪随机数生成器，按式（3）逐级模拟至 99 级。种子仅用于复现手册样例。

### 频率分布直方图

`plot-des(samples, data, mode: ":hist")` 统计一组观测值的相对频率。`data` 为函数时，组件对每个采样点求值。传入等长数值数组时，组件直接统计数组元素。样本可重复或乱序。横轴表示观测值，柱高为组内样本数除以样本总数。

`bins` 指定等宽分组数，接受正整数。默认值 `auto` 取样本数平方根的向上取整值，所有观测值相同时取一组。各组左闭右开，最后一组包含最大值。坐标轴刻度与组距相互独立，直方图默认隐藏次刻度线。

### 温度图

`heatmap-des(xs, ys, f)` 在横轴与纵轴的闭区间内等距采样，按 `f(x, y)` 的值为各采样点着色。首尾刻度位于两端色块的中心。

正文第 22 页的图 13 根据图 11 的力量数据和两种武器的攻击力加成估算采样范围。攻击力区间为 24 至 194，等级区间为 1 至 99。完整调用位于 [manual.typ](../manual.typ) 的 `damage-map` 区段。

| 参数 | 默认值 | 作用 |
| --- | --- | --- |
| `xs`<sup>&#42;</sup>、`ys`<sup>&#42;</sup> | — | 横、纵轴的采样区间，均以 `(下限, 上限)` 表示 |
| `f`<sup>&#42;</sup> | — | 二元函数 `f(x, y)` 返回有限数值 |
| `title` | `[]` | 整图标题在顶部居中，居中范围包含坐标轴和色标 |
| `samples` | `auto` | 两端均为整数的轴逐整数采样，含浮点端点的轴取 128 点。整数指定两轴相同的采样数，`(nx, ny)` 分别指定横纵采样数。每轴可取 `auto` 或不小于 2 的整数 |
| `color` | `":docdes"` | 指定内置色带、至少两种颜色组成的数组或 Typst 渐变。颜色按数值从低到高排列 |
| `norm` | `":linear"` | 线性映射。`":sqrt"` 对线性归一化结果开平方，增强低值区分度。`":log"` 按对数映射，采样值和色标端点均须为正数。`":rev"` 反转色带方向 |
| `colorbar` | `auto` | 自动显示色标。字典指定标题、范围和刻度，`none` 隐藏色标并释放右侧空间 |
| `size` | `auto` | 坐标框默认尺寸为 `(100%, 94mm)`，宽度和高度与 `plot-des` 的设置方式相同 |

采样点等距分布，包含区间两端。图 13 的 `samples: auto` 等价于 `samples: (171, 99)`。调整采样数会重新计算函数值，步长非整数时采样函数须支持浮点输入。坐标轴刻度与采样密度相互独立。温度图默认仅显示主刻度线，`x: (minor-ticks: true)` 和 `y: (minor-ticks: true)` 分别启用底边和左边的次刻度线。

#### 内置色带

正文第 23 页“内置色带”按下表顺序展示全部 11 种色带。模板默认色带 `":docdes"` 由六个控制色插值生成 256 个色阶。`color` 同时作用于绘图区和色标。除模板默认色带和灰度色带外，预设选自 [Typst 内置色带](https://typst.app/docs/reference/visualize/color/)，选色参考 [Makie 色带目录](https://docs.makie.org/stable/explanations/colors)。

| 调用语法 | 低值至高值的颜色变化 | 用途 |
| --- | --- | --- |
| `color: ":docdes"` | 深蓝 → 紫 → 红 → 橙 → 浅黄 | 模板默认配色 |
| `color: ":viridis"` | 深紫 → 蓝绿 → 黄 | 展示连续变化的数值 |
| `color: ":inferno"` | 近黑 → 紫 → 橙 → 浅黄 | 以暖色突出高值 |
| `color: ":magma"` | 近黑 → 紫 → 粉 → 浅黄 | 以亮度区分低值区与高值区 |
| `color: ":plasma"` | 深蓝 → 紫 → 橙 → 黄 | 以冷暖变化表示数值递增 |
| `color: ":cividis"` | 深蓝 → 灰 → 黄 | 以亮度区分数值高低 |
| `color: ":mako"` | 近黑 → 蓝 → 青绿 → 浅绿 | 在深色低值区突出高值 |
| `color: ":turbo"` | 深紫 → 蓝 → 绿 → 黄 → 红 | 区分多个数值区间 |
| `color: ":coolwarm"` | 蓝 → 浅灰 → 红 | 以浅色标示基准值，区分两侧偏差 |
| `color: ":icefire"` | 浅青 → 蓝 → 近黑 → 红 → 浅橙 | 以深色标示基准值，突出两端偏差 |
| `color: ":gray"` | 黑 → 白 | 灰度印刷 |

发散色带的中间色对应归一化后的 0.5。在线性映射下，`colorbar: (range: (-100, 100),)` 将零值置于色带中心。

#### 色标设置

`norm: ":rev"` 等价于 `norm: (":linear", ":rev")`。平方根映射和对数映射分别使用 `norm: (":sqrt", ":rev")` 和 `norm: (":log", ":rev")`。绘图区与色标同步反转颜色，刻度数值及位置保持不变。`colorbar: none` 隐藏色标时，绘图区仍使用反向色带。

| `colorbar` 字段 | 默认值 | 作用 |
| --- | --- | --- |
| `label` | `[]` | 标题在色条正上方居中显示 |
| `range` | `auto` | `(下限, 上限)` 固定颜色映射范围，超出范围的值使用相应端点的颜色。自动范围优先采用刻度数组的首尾值，其余情况采用采样值的最小值和最大值 |
| `ticks` | `auto` | 自动选择刻度。正数指定原始数值的刻度间隔，递增数组指定具体位置，`none` 隐藏刻度线和数字 |

绘图区颜色与色标刻度位置共用 `norm`，刻度数字保留原始数值。对数色标可采用 `colorbar: (range: (1, 1000), ticks: (1, 10, 100, 1000))`，四个刻度等距分布。

### 密度图

`density-des(xs, ys, weight)` 按列显示离散概率分布。横纵坐标为递增的数值数组，`weight(x, y)` 返回非负权重。每格的概率等于该格权重除以所在列的总权重。每列至少有一个正权重。若纵轴仅选取部分取值，组件会在所选范围内重新归一化。

正文第 25 页的图 14 沿用图 11 的初始力量和式（3）的升级规则。假设各级随机整数独立且均匀分布于 1 至 8，`compute-strength` 从 1 级开始递推，合并每次升级后力量相同的结果。图中展示 89 至 99 级的全部可能力量值。每列总概率为 100%，显示值经四舍五入后可能略有偏差。

第 26 页展示概率递推、CSV 导入与查询的源代码，并以首次递推说明单步概率分配。手册和独立样例均通过 Typst 的 `csv` 读取 [strength.csv](../data/strength.csv)。首列 `level` 从 1 递增至 99，其余 86 列对应力量值 11 至 96。每行记录一个等级的概率分布，概率之和为 1。绘图时，每个等级对应一列。`strength-probability(2, 12)` 返回 `0.375`，即样例中 2 级时力量为 12 的概率为 37.5%。

常规编译仅需 Typst。升级规则变化后，[导出脚本](../tools/export_strength.py) 通过 `typst eval` 调用手册中的递推函数，使用 Python 3 标准库写入 CSV。`--check` 仅校验已有文件。

```sh
python tools/export_strength.py
python tools/export_strength.py --check
```

`x` 和 `y` 指定轴标题，`cell` 指定方格边长。图 14 的完整调用位于 [manual.typ](../manual.typ) 的 `strength-density` 区段，概率计算与查询函数位于 `strength-probability` 区段。

[独立样例](../examples/strength-density.typ) 支持导出 40 至 70 级的概率分布带（`band`）、含逐格百分数的全等级图（默认）或每页 11 个等级的 A4 分页图（`a4`）。

```sh
typst compile --root . --input format=band --ppi 160 examples/strength-density.typ build/strength-band.png
typst compile --root . examples/strength-density.typ build/strength-density.pdf
typst compile --root . --input format=a4 examples/strength-density.typ build/strength-density-a4.pdf
```

### CSV 接口

`csv(..., row-type: dictionary)` 以首行的列名为键读取记录。采样函数按横、纵坐标查找矩阵中的数值，`heatmap-des` 根据返回值为方格着色。

正文第 27 页说明 [limit-gain.csv](../data/limit-gain.csv) 的采样值计算与文件结构，第 28 页展示图 15 和完整的导入与绘图代码。样例以首列 `n` 的值建立行索引。`efficiency(d, n)` 按受击次数 `n`（1 至 8 次）和单次伤害百分数 `d`（1 至 12）查找槽值，再换算为百分数。横坐标 `10` 表示单次伤害占最大 HP 的 10%。图 15 采用 `":mako"` 色带，`norm: ":rev"` 使较高的积累效率对应较深的颜色。

## 文件结构

```text
DocDes/
├── README.md              编译命令与手册导航
├── docs/reference.md      组件参数与样例源码索引
├── AGENTS.md              手册用语、标题及样例规范
├── lib.typ                公开组件统一入口
├── temp.typ               新建策划书入口
├── manual.typ             《策划案设计手册》入口、图注和样例
├── manual.en.typ          英文手册入口、图注和样例
├── temp.en.typ            英文策划书入口
├── README.en.md           英文编译说明与手册导航
├── fonts/                 仓库字体、来源和许可文本
├── data/
│   ├── vek-advanced.csv   表格数据
│   ├── vek-advanced.en.csv 英文表格数据
│   ├── strength.csv       力量分布
│   └── limit-gain.csv     积累效率温度图的槽值矩阵
├── src/
│   ├── docdes.typ         页眉页脚、排版规则、封面和目录
│   ├── manual-source.typ  中英文手册共用的样例代码提取与排版
│   ├── figure.typ         图表题注与自动编号
│   ├── flowchart.typ      圆角节点、箭头、条件分支和 Game Loop
│   ├── behavior-tree.typ  行为树自动排版与路径高亮
│   ├── map-2d.typ         字符映射、方格地图、坐标和图例
│   ├── table-des.typ      通用表格、列底色、转置与数值格式
│   ├── segmented-scale.typ 分段刻度、逐格配色与图形绘制
│   ├── timeline.typ       离散与连续时间轴、轨道、区间和事件
│   ├── marker.typ         曲线、图例与时间轴共用的标记形状和样式
│   ├── formula.typ        公式编号、变量说明与函数绘图
│   └── theme.typ          字体配置、色板与通用文字样式
├── assets/
│   ├── docdes.svg         圆体渐变字标
│   ├── map/               二维网格样例的透明 SVG 图标
│   └── scale/             分段刻度的 SVG 与 PNG 图标
├── tests/
│   ├── captions.typ       图表编号、题注与交叉引用测试
│   ├── document.typ       文档属性、封面署名、固定日期和正文页码测试
│   └── timeline.typ       两种时间模式、轨道对齐、区间分层与事件标注测试
└── examples/
    ├── game-figures.typ   游戏策划插图样例
    └── strength-density.typ 力量分布独立导出样例
```

手册入口 [manual.typ](../manual.typ) 包含样例源代码。编译手册需要 `lib.typ`、`src/`、`assets/` 及 `data/` 下的 CSV 文件。仓库字体配置另需 `fonts/`。[game-figures.typ](../examples/game-figures.typ) 包含独立的游戏策划插图样例。

## Typst 官方文档

- [制作可复用模板](https://typst.app/docs/tutorial/making-a-template/)
- [页面、页边距和页眉页脚](https://typst.app/docs/reference/layout/page/)
- [字体与字符覆盖范围](https://typst.app/docs/reference/text/text/#parameters-font)
- [目录及条目样式](https://typst.app/docs/reference/model/outline/)
- [脚注与分隔线](https://typst.app/docs/reference/model/footnote/)
