#import "src/docdes.typ": docdes, cover, contents, diagram
#import "src/theme.typ": eyebrow, klein-blue, chapter-red, rule
#import "src/table-des.typ": table-des

#show: docdes.with(
  title: "策划案设计手册",
  author: "DocDes",
  date: auto,
  margin: (x: 22mm, top: 32mm, bottom: 25mm),
  font-zh: "LXGW WenKai Lite",
  font-en: "Times New Roman",
  font-date: "Segoe Script",
  font-page: "Segoe Script",
  contents-gap: 2.2mm,
)

// 样例源代码和 CSV 预览统一使用换行符 LF。
#let file-text(path) = read(path).replace("\r\n", "\n")
#let file-lines(path) = file-text(path).split("\n")
#let source-lines = file-lines("manual.typ")

// 一次索引所有区段标记，避免每个代码块重复扫描整个手册。
#let source-markers = {
  let markers = (:)
  for (index, line) in source-lines.enumerate() {
    let key = line.trim()
    if key.starts-with("// region ") or key.starts-with("// endregion ") {
      if key not in markers { markers.insert(key, index) }
    }
  }
  markers
}

#let example-source(name) = {
  let start = source-markers.at("// region " + name, default: none)
  let end = source-markers.at("// endregion " + name, default: none)
  assert(start != none and end != none and start < end, message: "找不到完整的样例区段 " + name)
  let indent = source-lines.at(start).position("//")
  let lines = source-lines.slice(start + 1, end)
  lines.map(line => line.slice(calc.min(indent, line.len()))).join("\n").trim()
}

// 每个样例的代码变量与对应的 region 区段相邻，便于通过“转到定义”定位。
// 区段内的代码同时用于渲染图表和展示源代码。
#let example-code(name, size: 9pt, leading: 0.48em) = {
  let code = raw(example-source(name), lang: "typ", block: true)
  if size == auto { return code }
  show raw.where(block: true): set text(size: size)
  show raw.where(block: true): set par(leading: leading)
  code
}

// 星号只标注参数名，调用代码保留可复制的原始语法。
#let required-mark = super(
  typographic: false, size: 0.85em, baseline: -0.23em,
  text(fill: chapter-red, weight: 700, [\*]),
)
#let required(name) = box(name + h(0.15em) + required-mark)

// 每组指定行高及条目。分隔线与行数随条目自动调整。
#let syntax-guide(columns, first-heading: [图示], ..groups) = {
  set text(size: 10.5pt)
  set par(justify: false, leading: 0.45em)
  let heights = (7mm,)
  let cells = (eyebrow(first-heading), eyebrow[调用语法], eyebrow[说明])
  for (height, entries) in groups.pos() {
    cells.push(grid.hline(stroke: 0.6pt + rule))
    for (preview, code, note) in entries {
      heights.push(height)
      cells += (preview, raw(code, lang: "typc"), note)
    }
  }
  grid(
    columns: columns, rows: heights, column-gutter: 4mm,
    align: (center + horizon, left + horizon, left + horizon),
    ..cells,
  )
}

#cover(
  kicker: [DocDes #h(3mm) / #h(3mm) Docs Design],
  subtitle: [Diagram Manual],
)

// 有章节时再生成独立目录，避免空目录页。
#context if query(heading.where(outlined: true)).len() > 0 {
  contents()
}

= 流程图设计

== 循环流程

#eyebrow[样例  /  《怪物猎人：崛起》  /  狩猎与装备成长]

`game-loop` 将节点连接为闭合路径。@fig:hunt-loop 的主路径包含六个环节，虚线表示素材不足时的返回路径。

#v(3mm)
#let hunt-loop-code = example-code("hunt-loop", size: auto)
#diagram(caption: [狩猎与武器成长的循环关系。#footnote[本图的玩法循环参考樱井政博的视频讲解。]])[
  // region hunt-loop
  #import "src/flowchart.typ": game-loop, node, branch

  #game-loop(
    node("quest", [承接任务]),
    node("prep",  [配装补给]),
    node("hunt",  [狩猎怪物]),
    node("loot",  [获取素材], kind: ":reward"),
    node("forge", [强化武器], kind: ":reward"),
    node("goal",  [选定新目标], kind: ":goal"),
    branch("loot", "quest", [素材不足，再次狩猎]),
  )
  // endregion hunt-loop
] <fig:hunt-loop>

#v(6mm)
#grid(
  columns: (1fr, 1fr), column-gutter: 10mm,
  [#eyebrow[01  /  素材集齐] #parbreak()
   猎人在加工屋强化武器或制作新装备，随后选择下一次狩猎的目标。],
  [#eyebrow[02  /  素材不足] #parbreak()
   所需素材不足时，猎人重新承接狩猎任务，继续收集素材。],
)

#pagebreak(weak: true)
== 环形布局与分支

`game-loop` 按声明顺序排列节点。首个节点位于正上方，其余节点沿顺时针方向排列，末节点与首节点相连。

#show raw: set text(font: ("DejaVu Sans Mono", "LXGW WenKai Lite"), size: 9.5pt)
#show raw.where(block: true): it => block(
  width: 100%, stroke: (left: 1.5pt + klein-blue), inset: (left: 4mm, y: 2mm),
  above: 5mm, below: 5mm, it,
)

#hunt-loop-code

`branch` 定义主循环之外的条件分支。@fig:hunt-loop 中的虚线表示素材不足时，流程从“获取素材”返回“承接任务”。

== 节点与连线

参数名右上角的 #required-mark 表示必填项。`node` 接收#required[唯一 ID]和#required[显示文本]。`edge` 与 `branch` 依次引用#required[起点 ID]和#required[终点 ID]，`branch` 另接收#required[分支条件]。

// 速查图示沿用流程图的节点样式与连线绘制逻辑。
#{
  import "src/flowchart.typ": flowchart, node, edge, branch, connect
  let node-sample(id, label, kind) = flowchart(
    box-size: (25mm, 8mm), radius: 2mm, font-size: 10pt,
    node(id, label, kind: kind, pos: (0mm, 0mm)),
  )
  let line-sample(e) = block(width: 29mm, height: 8mm, {
    connect(e, t => (29mm * t, 4mm), t => (29mm, 0mm), (0mm, 0mm))
  })
  let nodes = (
    ("a", "行动", ":action", [默认节点类型]),
    ("b", "奖励", ":reward", [淡米黄色底，金色边框]),
    ("c", "目标", ":goal", [浅蓝底，蓝色边框]),
  ).map(((id, label, kind, note)) => (
    node-sample(id, label, kind),
    "node(" + repr(id) + ", [" + label + "], kind: " + repr(kind) + ")", note,
  ))
  let arrows = (
    (":end", [箭头指向终点（默认）]),
    (":start", [箭头指向起点]),
    (":both", [两端均带箭头]),
    (":none", [两端均无箭头]),
  ).map(((arrow, note)) => (
    line-sample(edge("a", "b", arrow: arrow)),
    "edge(\"a\", \"b\", arrow: " + repr(arrow) + ")", note,
  ))
  let dashed-lines = (
    (line-sample(edge("a", "b", dashed: true)),
     "edge(\"a\", \"b\", dashed: true)", [虚线（默认为实线）]),
    (line-sample(branch("a", "b", [达标])),
     "branch(\"a\", \"b\", [达标])", [虚线中点标注分支条件]),
  )
  syntax-guide((31mm, 1fr, 45mm), (11mm, nodes), (9mm, arrows), (9mm, dashed-lines))
}

`fill` 和 `stroke` 分别设置节点的填充色和边框色。`edge` 的 `label` 参数指定连线中点的标签，如 `label: [完成]`。`color` 同时设置连线、箭头和标签的颜色。

#pagebreak(weak: true)
== 状态转换图

#eyebrow[样例  /  《怪物猎人：世界》  /  灭尽龙]

=== 状态与转换条件

状态转换图以节点表示状态，以有向连线表示转换方向。@fig:spike-states 展示灭尽龙的棘刺变化及相应的战斗动作。#footnote[样例采用普通灭尽龙的棘刺机制，各部位的棘刺独立生长。资料来源为 #link("https://monsterhunterwiki.org/wiki/Nergigante_(MHWorld)")[Monster Hunter Wiki]。]

// region nergigante
#import "src/flowchart.typ": flowchart, node, edge, branch
#import "src/theme.typ": chapter-red, klein-blue

#flowchart(
  box-size: (33mm, 14mm), font-size: 11.5pt,
  node("ready", [战斗常态], pos: (0mm, 0mm)),
  node("white", [白刺], pos: (0mm, 104mm), kind: ":goal"),
  node("black", [黑刺], pos: (63mm, 104mm), fill: rgb("#d0dae3")),

  node("break", [白刺破碎], pos: (-63mm, 104mm)),
  node("down",  [倒地硬直], pos: (-63mm, 52mm), kind: ":reward"),
  node("rise",  [起身恢复], pos: (-63mm, 0mm), kind: ":reward"),
  node("roar",  [咆哮起飞], pos: (63mm, 52mm), stroke: chapter-red),
  node("dive",  [俯冲砸地], pos: (63mm, 0mm), stroke: chapter-red, fill: rgb("#ffded6")),

  edge("ready", "white", label: [棘刺再生]),
  edge("white", "break", label: [伤害达标]),
  edge("break", "ready", label: [未触发倒地]),
  branch("break", "down", [触发倒地], color: klein-blue),
  edge("down", "rise", label: [硬直结束]),
  edge("rise", "ready", label: [恢复行动]),

  edge("white", "black", label: [逐渐硬化]),
  branch("black", "roar", [多处硬化], color: chapter-red),
  edge("roar", "dive", label: [向猎人俯冲], color: chapter-red),
  edge("dive", "ready", label: [黑刺脱落], color: chapter-red),
  caption: [实线表示状态转换，虚线表示满足特定条件时触发的全身反应。],
) <fig:spike-states>
// endregion nergigante

#v(5mm)
#grid(
  columns: (1fr), column-gutter: 10mm,
  row-gutter: 2em,
  [#eyebrow[01  /  状态恢复] #parbreak()
   白刺破碎触发倒地时，灭尽龙在硬直结束并完成起身动作后恢复行动。样例假定其他硬直覆盖倒地反应时，流程跳过起身状态。],
  [#eyebrow[02  /  循环路径] #parbreak()
   多处棘刺硬化后，灭尽龙咆哮并起飞。俯冲结束时黑刺脱落，状态返回战斗常态。],
)

#pagebreak(weak: true)
=== 条件分支与路径汇合

#eyebrow[样例  /  《怪物猎人：世界》  /  灭尽龙 · 近身行动]

条件分支按判断结果选择路径。@fig:attack-branch 以是否发怒和目标距离为条件，示意近身动作的选择。各路径在“收招”节点汇合后返回“战斗常态”。

#let nergigante-ai-code = example-code("nergigante-ai", size: 8.5pt, leading: 0.35em)
#diagram(caption: [灭尽龙的近身动作选择。蓝色表示普通状态，红色表示发怒状态。])[
  // region nergigante-ai
  #import "src/flowchart.typ": flowchart, node, edge, branch
  #import "src/theme.typ": chapter-red, muted

  #flowchart(
    box-size: (34mm, 14mm), font-size: 11.5pt,
    node("ready", [战斗常态], pos: (0mm, 0mm)),
    node("calm",  [前爪拍击], pos: (-62mm, 30mm), kind: ":goal"),
    node("turn",  [调整朝向], pos: (-62mm, 76mm)),
    node("rage",  [前爪拍击], pos: (62mm, 30mm), stroke: chapter-red, fill: rgb("#ffded6")),
    node("sweep", [追加横扫], pos: (62mm, 76mm), stroke: chapter-red),
    node("end",   [收招], pos: (0mm, 106mm)),

    edge("ready", "calm", label: [普通]),
    edge("calm", "turn", label: [单次拍击后]),
    edge("turn", "end", label: [面向猎人]),
    edge("ready", "rage", label: [发怒], color: chapter-red),
    edge("rage", "sweep", label: [仍在攻击范围内], color: chapter-red),
    branch("rage", "end", [已脱离范围], color: chapter-red),
    edge("sweep", "end", label: [横扫结束], color: chapter-red),
    edge("end", "ready", label: [重新判断怒态], color: muted),
  )
  // endregion nergigante-ai
] <fig:attack-branch>

#nergigante-ai-code

#pagebreak(weak: true)
= 行为树设计

== 选择节点与顺序节点

#eyebrow[样例  /  《怪物猎人：世界》  /  灭尽龙]

选择节点按优先级尝试分支，顺序节点规定分支内各步骤的执行顺序。#footnote[节点语义参考 BehaviorTree.CPP 的 #link("https://behaviortree.dev/docs/nodes-library/FallbackNode/")[Fallback] 和 #link("https://www.behaviortree.dev/docs/nodes-library/SequenceNode/")[Sequence]。]

#let combat-tree-code = example-code("combat-tree")
// region combat-tree
#import "src/behavior-tree.typ": *

#let steps = (
  condition[目标在近处],
  action[前爪拍击],
  subtree[拍击后续],
  action[收招],
)

#let branches = (
  sequence([倒地恢复],
    condition[处于倒地状态],
    action[等待硬直结束],
    action[起身恢复],
  ),
  sequence([俯冲攻击],
    condition[多处黑刺硬化],
    action[咆哮起飞],
    action[俯冲砸地],
  ),
  sequence([近身攻击], ..steps),
  action[接近猎人],
)

#let root = selector([战斗决策], ..branches)
#let combat-tree = behavior-tree(root)
// endregion combat-tree

#diagram(caption: [灭尽龙的简化决策模型。四个分支按优先级从上到下排列。紫色节点“拍击后续”在 @fig:follow-up 中展开。])[#combat-tree] <fig:combat-tree>

#v(4mm)
#grid(
  columns: (1fr), row-gutter: 1em,
  [#eyebrow[选择节点  /  分支优先级] #parbreak()
   “战斗决策”优先处理倒地恢复。前三个分支均失败时，才执行“接近猎人”。],
  [#eyebrow[顺序节点  /  执行条件] #parbreak()
   “近身攻击”先检查目标距离。条件不成立时，该分支返回失败，跳过后续动作。],
)

#pagebreak(weak: true)
== 节点类型与调用语法

各类节点均以#required[标签]为首个参数。选择节点和顺序节点另接收#required[子节点列表]，至少包含一个子节点。同级节点按声明顺序从上到下排列。

// 速查图示仅显示主树中的节点本身，省略其子节点与连线。
#{
  let sample(n) = behavior-tree(
    (..n, children: ()), node-width: 36mm, font-size: 10pt,
  )
  let composites = (
    (sample(root), "selector([战斗决策], ..branches)",
     [任一子节点成功即返回成功，全部失败则返回失败。]),
    (sample(branches.at(2)), "sequence([近身攻击], ..steps)",
     [任一子节点失败即返回失败，全部成功则返回成功。]),
  )
  let leaves = (
    (sample(steps.at(0)), "condition[目标在近处]",
     [表示判断条件。条件成立时返回成功，否则返回失败。]),
    (sample(steps.at(1)), "action[前爪拍击]", [表示一项具体动作。]),
    (sample(steps.at(2)), "subtree[拍击后续]",
     [标记单独绘制的分支。子树可包含任意类型的节点。]),
  )
  syntax-guide((38mm, 1fr, 50mm), (14mm, composites), (14mm, leaves))
}

=== 子节点列表

`..` 将数组展开为子节点列表。`steps` 包含近身攻击的四个步骤，`branches` 包含战斗决策的四个分支。`#combat-tree` 在正文中插入 @fig:combat-tree。

#combat-tree-code

#pagebreak(weak: true)
== 子树引用与路径高亮

`subtree` 在主树中标记子树的引用位置。@fig:combat-tree 的紫色节点与 @fig:follow-up 的根节点同名，前者标出分支位置，后者以选择节点组织三条路径。两幅图分别绘制，组件不按名称自动加载子树。

#let follow-up-code = example-code("follow-up", size: auto)
#diagram(caption: [“拍击后续”的内部结构。红线标出“怒态追击”分支中的“追加横扫”动作。])[
  // region follow-up
  #import "src/behavior-tree.typ": *

  #behavior-tree(
    selector([拍击后续],
      sequence([怒态追击],
        condition[处于怒态],
        condition[目标仍在近处],
        action[追加横扫],
      ),
      sequence([常态调整], condition[未发怒], action[转向猎人]),
      action[放弃追击],
    ),
    focus: (1, 3),
  )
  // endregion follow-up
] <fig:follow-up>

#v(4mm)
=== 路径序号与返回位置

@fig:combat-tree 省略 `focus`，所有路径均以默认样式显示。@fig:follow-up 的 `focus: (1, 3)` 从根节点起依次选中第一个分支“怒态追击”和该分支的第三个子节点“追加横扫”。每层序号从 1 开始。

路径高亮仅标示节点位置，组件不执行决策逻辑。在样例中，@fig:follow-up 的子树返回成功时，@fig:combat-tree 中的“近身攻击”继续执行“收招”。子树返回失败时，该顺序节点跳过“收招”并返回失败。

#follow-up-code

#pagebreak()
= 表格设计

== 二维网格

#eyebrow[样例  /  《陷阵之志》  /  地形分布]

`map2d` 将等长字符串映射为二维网格。@fig:terrain-map 采用 8 × 8 的示意布局，E4 为临水的民用建筑。

// region terrain-map
#import "src/map-2d.typ": map2d

#let terrain = (
  ".": (image("assets/map/plain.svg"), rgb("#e6edda")),
  "~": (image("assets/map/water.svg"), rgb("#a8d8e7")),
  "F": (image("assets/map/forest.svg"), rgb("#c2dbbd")),
  "M": (image("assets/map/mountain.svg"), rgb("#d6dfe0")),
  "C": (image("assets/map/city.svg"), rgb("#f7e2af")),
)
#let bay = (
  "MM..F.~~",
  ".M.F..~~",
  "..C..~~.",
  "F...C~..",
  "FF......",
  "..~~.C.M",
  ".~~.C..M",
  "~~...FF.",
)

#map2d(
  terrain, bay,
  legend: (".": [平原], "~": [水域], "F": [森林], "M": [山地], "C": [民用建筑]),
  caption: [列标采用字母，行标采用数字。网格左上角的坐标为 A1。],
) <fig:terrain-map>
// endregion terrain-map

#pagebreak(weak: true)
== 字符映射与图层叠加

`map2d` 的第一个参数将字符映射为图像或颜色，第二个参数指定网格布局。替换图像或颜色时，单元格位置保持不变。

#let map-layers-code = example-code("map-layers", size: auto)
#diagram(caption: [上排依次为透明、红色、蓝色和淡米黄色。下排在对应底色上叠加同一山地图标。])[
  // region map-layers
  #import "src/map-2d.typ": map2d

  #let mountain = image("assets/map/mountain.svg")
  #map2d(
    (
      "R": ":red", "B": ":blue", "Y": rgb("#FDF6E3"),
      "M": mountain,
      "r": mountain + ":red",
      "b": mountain + ":blue",
      "y": (mountain, rgb("#FDF6E3")),
    ),
    (".RBY", "Mrby"),
    axes: false, cell-size: 24mm,
  )
  // endregion map-layers
] <fig:map-layers>

#map-layers-code

=== 底色与透明区域

@fig:map-layers 第一列的 `.` 表示透明单元格，`M` 仅显示图像。其余三列展示图像与底色的叠加效果。图像的透明区域透出底色。

纯色填充可使用颜色值 `red` 或预设名称 `":red"`。图像叠加预设底色时，`+` 右侧使用带引号的预设名称。二元组 `(图像, 底色)` 支持自定义颜色。

#pagebreak(weak: true)
== 独立图层

#eyebrow[样例  /  《陷阵之志》  /  单位分布]

`overlay` 指定与底图尺寸相同的叠加层，`.` 表示该层的空位。@fig:unit-map 在 @fig:terrain-map 的地形上叠加单位。若将机甲从 C4 移至 D4，C4 将重新显示平原。

#let tile-stack-code = example-code("tile-stack", size: 8.5pt, leading: 0.35em)
// region tile-stack
#import "src/map-2d.typ": map2d
#let mech = image("assets/map/mech.svg")
#let enemy = image("assets/map/enemy.svg")
#let tiles = map2d((
  "A": image("assets/map/mountain.svg") + mech,
  "V": image("assets/map/forest.svg") + enemy,
), ("AV",), axes: false)
// endregion tile-stack

// region unit-map
#let units = (
  "........",
  "..V.....",
  "....V...",
  "..A...V.",
  "....A...",
  "......A.",
  "...V....",
  "........",
)
#map2d(
  terrain + ("A": mech, "V": enemy), bay,
  overlay: units, cell-size: 16mm,
  legend: ("A": [玩家机甲], "V": [敌方虫群], "C": [民用建筑]),
  caption: [玩家机甲位于 C4、E5 和 G6。敌方虫群分布在北侧、东侧和南侧。],
) <fig:unit-map>
// endregion unit-map

=== 单元格内的图像叠加

`+` 左侧的图像位于下层，右侧的图像位于上层。`#tiles` 输出右侧的两个单元格。

#grid(columns: (1fr, 40mm), align: horizon, column-gutter: 3mm, tile-stack-code, tiles)

#pagebreak(weak: true)
== 表格排版

#eyebrow[样例  /  《陷阵之志》  /  设施]

// 设施表和虫族表共用按名称选取样例的规则。显示顺序与传入的名称一致。
#let sample-rows(rows, names) = names.map(name => {
  let row = rows.find(candidate => candidate.first() == name)
  assert(row != none, message: "找不到样例行 " + repr(name))
  row
})

#let missing-value = align(center)[#"-"]
// region facility-data
#let facility-data = (
  // 输电网
  ([平民建筑], [1 (2)], [建筑被毁], [每栋损失 1 点电力], [每格有一栋或两栋]),
  ([能量塔], 2, [能量塔受损], [输电网损失电力], [最终岛，无平民居住]),

  // 附加目标奖励
  ([煤厂], 1, [结算时完好], [电力 +1], [电力池有两个条目]),
  ([应急电池], 1, [结算时完好], [电力 +1], missing-value),
  ([发电机], 1, [结算时完好], [电力 +1], missing-value),
  ([古地球酒吧], 1, [结算时完好], [公司声望 +1], missing-value),
  ([诊所], 1, [结算时完好], [公司声望 +1], missing-value),
  ([防御实验室], 1, [结算时完好], [反应堆核心 +1], [首岛通关后可出现]),
  ([机器人实验室], 1, [结算时完好], [反应堆核心 +1], [首岛通关后可出现]),

  // 岛屿任务与总部防守
  ([太阳能发电厂], 1, [结算时完好], [每座奖励 1 点电力], [R.S.T. 岛，共两座]),
  ([风力发电厂], 1, [结算时完好], [每座奖励 1 点电力], [R.S.T. 岛，共两座]),
  ([发电厂], 1, [结算时完好], [每座奖励 1 点电力], [Detritus 岛，共两座]),
  ([机器人工厂], 1, [增援阶段], [交替派出敌方机器人], [每座完好时声望 +1]),
  ([公司大楼], 1, [结算时完好], [公司声望 +1], [岛屿首领战]),

  // 主动操作
  ([火炮支援], 2, [选择炮击目标], [炮击落点及其后方一格], [每格造成 2 点伤害]),
  ([地形改造器], 2, [选择改造方向], [消灭区域内的单位，将地面变为沙地], [范围为前方 3 × 2 格，清除烟雾和火焰]),
  ([推土机], 2, [启动推土机], [填平附近的深坑], [形成可通行地面]),
  ([酸液发射器], 2, [选择落点], [溶解落点和相邻四格的单位及山体], [任务目标为清除山岭]),
  ([迪崔特斯装置], 2, [选择弹幕类型], [全场单位获得护盾或受到 1 点伤害], [双方单位均受影响，两种弹幕各限两次]),
  ([诱饵建筑], 2, [主动引爆], [自毁并消灭四邻格单位], [不伤及相邻电网建筑]),

  // 战场环境与控制
  ([护盾生成器], 1, [开局或单位入场], [为建筑和双方单位提供护盾], [摧毁后解除这些护盾]),
  ([黑客设施], 1, [设施被毁], [火炮机器人转为友军], [机器人须仍存活]),
  ([酸液风暴生成器], 3, [设施存续期间], [维持酸雨，向场上单位施加酸液], [摧毁后酸雨停止]),
  ([古地球水坝], 2, [水坝被毁], [洪水淹没下游地块], [河道宽两格]),

  // 发射与引爆
  ([卫星火箭], 2, [到达发射回合], [升空时摧毁四邻格目标], [两枚火箭分批发射]),
  ([炸弹原型], 1, [原型被毁], [爆炸并波及相邻地块], [每保住一枚，声望 +1]),
  ([雷恩菲尔德炸弹], 4, [倒计时结束], [引爆炸弹，摧毁虫巢], [被毁后补投，倒计时延长 2 回合]),
)
// endregion facility-data

#let facilities = sample-rows(facility-data, (
  [平民建筑], [诊所], [火炮支援], [酸液风暴生成器], [雷恩菲尔德炸弹],
))

#let facility-table-code = example-code("facility-table")
// region facility-table
#import "src/table-des.typ": table-des
#table-des(
  ([名称], [耐久/HP], [触发条件], [功能], [特殊说明]),
  facilities,
  widths: (31mm, 18mm, 30mm, 45mm, 1fr),
  inset: (x: 1.6mm, y: 2.6mm),
  column-fill: (auto, rgb("#fdf6e3"), none, none, none),
  column-format: ("耐久/HP": value => align(center, text(weight: 700, [#value]))),
  caption: [平民建筑按格列出初始耐久，其他设施按单位列出初始 HP。诊所的奖励按单座计算。],
) <tab:facility-table>
// endregion facility-table

=== 表头与数据行

`table-des(表头, 数据行)` 按表头顺序排列各列。每行的字段数须与列数一致。@tab:facility-table 使用 `facilities` 中的五条记录，“耐久/HP”列的数值和文本均加粗并居中。

#facility-table-code

=== 基本语法

`caption: [说明]` 设置表注。`#table-des(表头, 数据行)<tab:xy_table>` 自动生成表号，正文通过 `@tab:xy_table` 引用。表注和标签均省略时，表格不占用表号。

以下语法以 @tab:facility-table 的前两列为例。方括号表示内容，圆括号内以逗号分隔的各项组成数组。

#syntax-guide(
  (20mm, 82mm, 1fr), first-heading: [用途],
  (7.5mm, (
    (required[表头], "([名称], [耐久/HP])", [每项对应一列。]),
    (required[数据行], "(([诊所], 1), ([火炮支援], 2))", [外层数组的每项对应一行。]),
    ([单行数据], "(([诊所], 1),)", [末尾的逗号表示单元素数组。]),
  )),
  (7.5mm, (
    ([列宽], "widths: (31mm, 1fr)", [首列定宽，第二列占据剩余宽度。]),
    ([内边距], "inset: (x: 1.6mm, y: 2.6mm)", [分别指定左右、上下留白。]),
    ([列底色], "column-fill: (auto, none)", [首列自动配色，第二列不填充。]),
    ([列格式], "column-format: (\"耐久/HP\": n => [#n HP])", [按列名匹配，为数值添加单位。]),
  )),
)

#pagebreak(weak: true)
#eyebrow[样例  /  《陷阵之志》  /  虫族]

=== 自动配色与数值对齐

`column-fill: auto` 按列顺序分配底色。列内非空值均为数值时，数值自动加粗并居中。文本列默认左对齐。

样例中，AE 表示高级版新增的种类，Alpha 表示精英型。伤害按单格基础值计算。

// 中文名用 Pawns.csv 和 Pawns_ae.csv，按单位的 SkillList 对照攻击脚本。
// ae_spawner_backend.lua 中的 Burnbug、Shaman、Dung 对应腹足虫、疟原虫、蜣螂。
#let ae(name) = [#name#super[#text(fill: klein-blue)[AE]]]

// region vek-data
#let vek-data = (
  ([跳虫],   1, 3, 3, 5, [网住四邻格中的一个目标，随后撕咬]),
  ([马蜂],   2, 4, 1, 2, [前刺 1 格，精英型刺穿前方 2 格]),
  ([圣甲虫], 2, 4, 1, 3, [炮击 2 至 5 格外的单个地块]),
  ([蜘蛛],   2, 4, 0, 0, [投卵网住四邻格，随后孵出小蜘蛛]),
  ([岩虫],   2, 4, 1, 2, [在周围空地筑墙，随后攻击四邻格]),
  (ae[蚊子], 2, 4, 1, 3, [先在相邻目标格制造烟雾，随后鞭打]),
  (ae[海星], 2, 4, 1, 2, [同时攻击自身斜向相邻的 4 格]),
  ([萤火虫], 3, 5, 1, 3, [直线射击，击中路径上的首个目标]),
  ([蝎子],   3, 5, 1, 3, [网住相邻目标，随后用尾刺攻击]),
  ([螯虫],   3, 5, 1, 3, [炮击落点及沿弹道向前的下一格]),
  ([蜈蚣],   3, 5, 1, 2, [直射酸液，波及命中格及左右两格]),
  ([掘地虫], 3, 5, 1, 2, [横扫正前方一排 3 格]),
  ([爆卵虫], 3, 4, 1, 2, [抛出的虫卵最后爆炸，波及四邻格]),
  (ae[腹足虫], 3, 4, 1, 3, [直线出钩，将单位拉到身前相邻格。钩住固定目标时，自身移至目标旁。]),
  (ae[弹跳虫], 3, 4, 1, 3, [击退相邻目标 1 格，自身后退 1 格]),
  (ae[飞蛾],   3, 5, 1, 3, [炮击 2 至 5 格外的目标，将目标推远 1 格，自身后退 1 格]),
  (ae[疟原虫], 3, 5, 1, 3, [投放孢子，孢子直射并击退目标，随后自毁]),
  (ae[蜣螂],   3, 5, 1, 3, [在相邻空地放置爆炸岩石再击打。若目标格已有单位，则直接攻击]),
  ([甲壳虫], 4, 5, 1, 3, [直线冲撞，将目标向前推 1 格]),
)
// endregion vek-data

#let veks = sample-rows(vek-data, (
  [跳虫], [马蜂], [蜘蛛], ae[腹足虫], ae[飞蛾],
))

#let vek-hp-code = example-code("vek-hp")
// region vek-hp
#let stat-fields = ([种类], [普通型 HP], [Alpha HP], [普通型伤害], [Alpha 伤害])
#table-des(
  (..stat-fields, [攻击方式]), veks,
  widths: (18mm, 21mm, 20mm, 22mm, 22mm, 1fr),
  inset: (x: 1.25mm, y: 1.9mm),
  column-fill: auto,
)
// endregion vek-hp

#vek-hp-code

=== 表格转置与自定义配色

`transpose: true` 将原表的列转换为行，字段名移至最左列。下表以绿色表示 HP，橙色表示伤害。Alpha 行使用原色，普通型行通过 `lighten(55%)` 提高亮度。

#let compare-hp-code = example-code("compare-hp")
// region compare-hp
#let hp-fill = rgb("#a6ddcc")
#let damage-fill = rgb("#ffb9a3")
#table-des(
  stat-fields, veks.map(row => row.slice(0, stat-fields.len())),
  transpose: true,
  title-fill: rgb("#243e53"), title-color: white,
  column-fill: (
    rgb("#dce6ef"), hp-fill.lighten(55%), hp-fill,
    damage-fill.lighten(55%), damage-fill,
  ),
)
// endregion compare-hp

#compare-hp-code

`title-fill` 和 `title-color` 分别设置表头的底色和文字颜色。`column-fill` 按转置前的字段顺序指定底色，转置后每项对应一行。

#pagebreak(weak: true)
== 导入 CSV

`table-des` 接收 `csv(...)` 返回的二维数组。首行为列名，其余每行对应一条记录。组件按指定字段筛选和排序，输出列的顺序由 `fields` 决定。

#eyebrow[样例  /  《陷阵之志》  /  特殊单位]

#let csv-table-code = example-code("csv-table")
// region csv-table
#import "src/table-des.typ": table-des

#table-des(
  csv("data/vek-advanced.csv"),
  fields: ("名称", "HP", "伤害", "攻击方式或效果"),
  filter: row => row.展示 == 1,
  sort-by: "HP",
  limit: 5,
  widths: (26mm, 33mm, 18mm, 1fr),
  inset: (x: 1.8mm, y: 2.4mm),
  column-fill: (auto, rgb("#fdf6e3"), none, none),
  column-format: (
    HP: (steps: 7,),
    伤害: value => align(center, [#value]),
  ),
  caption: [每段橙色刻度表示 1 HP。螯虫首领的“2 / 1”分别表示落点和沿途每格的伤害。
    疟原虫首领的伤害来自邪恶孢子，两行数值不叠加。],
) <tab:csv-table>
// endregion csv-table

=== 文件格式与字段类型

CSV 文件采用 UTF-8 编码，首行列名非空且唯一。组件将空字段识别为缺失值，将常规整数和小数转为数值。“即死”和“2 / 1”等混合内容保留为文本。

#raw(file-lines("data/vek-advanced.csv").slice(0, 4).join("\n"), block: true)

=== 记录筛选与列选择

样例文件包含 17 条记录。`filter` 选取“展示”字段值为 1 的记录，`sort-by` 按 HP 升序排列，`limit` 限制输出行数。`fields` 指定输出的四个字段。

#csv-table-code

#pagebreak(weak: true)
== 分段刻度

`column-format` 按列名设置分段刻度。@tab:csv-table 的 `HP: (steps: 7,)` 接收 0 至 7 的整数，数值决定从左侧起填充的格数。省略该列的格式时仅显示数字。

#let scale-demo-code = example-code("scale-demo", leading: 0.4em)
// region scale-demo
#import "src/table-des.typ": table-des

#let base = (steps: 7, size: 4.2mm, gap: 0.6mm, empty-color: ":rule")
#let by-value(s) = {
  if s.value <= 2 { ":chapter-red" }
  else if s.value <= 4 { ":amber" } else { ":accent" }
}
#let ramp = gradient.linear(rgb("#006ac8"), rgb("#912abe"))
#let by-index(s) = ramp.sample((s.index - 1) / calc.max(1, s.steps - 1) * 100%)
#let ring(s) = circle(radius: s.size * 0.43, stroke: 1pt + s.fill)

#table-des(
  ([四角星], [正四面体], [圆环], [图片刻度]),
  (1, 3, 5, 7).map(n => (n, n, n, n)),
  inset: (x: 1.5mm, y: 2mm),
  column-format: (
    四角星: (..base, shape: ":star", color: by-value),
    正四面体: (..base, shape: ":tetrahedron", color: by-index),
    圆环: (..base, shape: ring, color: rgb("#7358ae"),
      format: n => [#n/#(base.steps)]),
    图片刻度: (..base, shape: image("assets/scale/heart.svg"),
      empty-shape: image("assets/scale/heart-empty.png")),
  ),
  caption: [四角星按数值变色，正四面体按序号渐变。心形的空心和实心图标分别采用 PNG 和 SVG。],
) <tab:scale-demo>
// endregion scale-demo

=== 图形与间距

`shape` 接收 `":rect"`、`":circle"`、`":star"`、`":tetrahedron"`、绘制函数或 `image(...)`。图像保留原色。使用图像时，未填充位置默认留空，可由 `empty-shape` 指定图像。`size` 指定矩形高度或图形最大边长，默认 2.2 mm。`gap` 指定间距，默认 0.8 mm。

=== 颜色与标签

`color` 和 `empty-color` 分别设置已填充和未填充刻度的颜色，均接收颜色或函数。每格的参数 `s` 包含原值 `value`、总格数 `steps`、从 1 开始的序号 `index`、填充状态 `active` 和实际尺寸 `size`。绘制函数另通过 `s.fill` 取得颜色。`format` 接收原值，仅修改右侧标签。

#scale-demo-code

独立排版时，`#import "src/segmented-scale.typ": segmented-scale` 导入刻度组件。\
`#segmented-scale(5, ..base, shape: ":star", color: by-value)` 沿用 @tab:scale-demo 的配置。

#pagebreak(weak: true)
= 时间轴设计

== 离散时间轴

`timeline` 默认采用离散模式，将整数区间划分为等宽方格。各段可按时长或起止位置排列。

#eyebrow[样例  /  《街头霸王 6》  /  春丽 · 站立中拳（5MP）]#footnote[帧数据取自 #link("https://sf6-frame.app/character/chunli")[SF6 Frame Data]（2026-08-12）与 #link("https://dood.gg/en/street-fighter-6/chunli/frames/")[dood]。分格与配色参考 #link("https://twitter.com/StreetFighter/status/1570850003559632903")[训练模式 Frame Meter]。]

站立中拳的前摇、判定和收招分别持续 4、4 和 10 帧。样例假设第 5 帧接触对手，春丽未取消动作。接触时的停顿不计入帧序号。

#let frame-meter-code = example-code("frame-meter", size: 9pt, leading: 0.52em)
// region frame-meter
#import "src/timeline.typ": timeline, track, interval, event

#let attack = track([春丽 · 5MP], note: auto,
  (4, [前摇], rgb("#159c69")),
  (4, [判定], ":chapter-red"),
  (10, [收招], rgb("#3270cf")),
)
#let contact = event(5, [])
#let hit = track([对手 · 受击], contact, (19, [受击硬直], rgb("#f2b62a")), note: auto)
#let guard = track([对手 · 防御], contact, (14, [防御硬直], ":amber"), note: auto)

#timeline(30, mode: ":discrete", attack, hit, guard,
  unit: [帧], notes: [可行动帧], ticks: 1, height: 5mm, empty: rgb("#dce5eb"),
  guide: (attack.next, hit.next, guard.next),
  caption: [对手轨道中的红格标记接触帧，虚线标记各轨道的首个可行动帧。],
) <fig:frame-meter>
// endregion frame-meter

春丽在第 19 帧恢复行动。普通命中时比对手早 6 帧（+6 F），攻击被防御时早 1 帧（+1 F）。

=== 调用语法

#frame-meter-code

#pagebreak(weak: true)

== 离散时间轴参数

离散与连续模式均使用 `track` 定义轨道，支持时长元组、固定区间 `interval` 和事件 `event`。离散模式下，同一轨道的区间可相邻或留空，不能重叠。

#syntax-guide(
  (21mm, 67mm, 1fr), first-heading: [用途],
  (10mm, (
    ([时间模式], "mode: \":discrete\"", [默认模式。每格对应一个整数位置。]),
    (required[时间范围], "timeline((1, 30), attack)", [闭区间 `(1, 30)` 可简写为 `30`。起点可为零或负数。]),
    (required[轨道列表], "timeline(30, attack, hit, guard)", [至少一条轨道，按传入顺序从上到下排列。]),
    ([列标题], "unit: [帧], notes: [可行动帧]", [分别设置左侧单位与右侧备注列标题，默认均为 `[]`。]),
  )),
  (12mm, (
    (required[轨道名称], "track([春丽 · 5MP], (4, [前摇]))", [名称位于轨道左侧，其后各项定义区间或事件。]),
    ([起始位置], "start: 1", [首段按时长排列时，默认从第 1 格开始。]),
    ([时长元组], "(4, [判定], \":chapter-red\")",
      [依次为#required[格数]、#required[标签]和颜色。格数为正整数，默认颜色为 `":klein-blue"`。]),
    ([固定区间], "interval(5, 8, [判定])",
      [依次为#required[起点]、#required[终点]和#required[标签]。后续时长段从第 9 格开始。]),
    ([单格事件], "event(5, [])", [#required[格号]与#required[标签]指定事件。默认填充红格，`marker` 可指定格内标记。]),
    ([颜色], "color: \":chapter-red\"", [`interval` 和 `event` 均支持预设色名和 Typst 颜色值。]),
  )),
  (12mm, (
    ([下一格], "attack.next", [末段结束后的首个格号。空轨道的该字段为 `none`。]),
    ([轨道备注], "note: auto", [自动显示 `.next`。默认值 `[]` 留空，传入内容可自定义备注。]),
    ([单条参考线], "guide: attack.next", [在指定格的左边界绘制虚线，高亮对应的可见刻度。默认为 `none`。]),
    ([多条参考线], "guide: (19, 20, 25)", [数组中的格号须在时间轴范围内。重复格号只绘制一次。]),
  )),
  (12mm, (
    ([刻度间隔], "ticks: 1", [正整数指定标注步长。默认值 `auto` 按宽度调整，`none` 隐藏刻度数字。]),
    ([方格高度], "height: 7mm", [指定各轨道的方格高度，默认为 `7mm`。]),
    ([空格底色], "empty: rgb(\"#dce5eb\")", [未被区间覆盖的方格采用此颜色，默认为浅灰蓝色。]),
    ([图注], "caption: [说明]", [指定图注时自动编号。`[]` 仅显示图号，默认值 `none` 省略图号和图注。]),
  )),
)

#pagebreak(weak: true)
== 连续时间轴

连续模式按时长绘制区间。同一轨道的重叠区间自动分层。瞬时事件默认以实心菱形标记。

#eyebrow[样例  /  《荣耀战魂》  /  看守者 · 蓄力肩撞]#footnote[#link("https://www.ubisoft.com/en-us/game/for-honor/news-updates/5Duu7qaxxPO4dhbIQ7Y3jO/patch-126")[Ubisoft 补丁 1.26] 指出松开破防键后最多仍有 100 ms 可取消。另见 For Honor Info Hub 的#link("https://forhonorinfohub.com/character?=1")[招式表]与#link("https://forhonorinfohub.com/generalinfo")[佯攻规则]。]

样例以肩撞起手为零点，假设肩撞未取消、目标未撞墙且未受其他攻击干扰。

#let shoulder-bash-code = example-code("shoulder-bash", size: 8.6pt, leading: 0.32em)
// region shoulder-bash
#import "src/timeline.typ": timeline, track, interval, event
#let (quick, charge, full) = (700, 1000, 1300)
#let cancel(t) = interval(0, t - 300, [取消窗口], color: rgb("#8051bc"))
#timeline(2400, mode: ":continuous", height: 5mm,
  guide: (quick - 300, quick, charge, full),
  track([速放 · 看守者], (quick, [肩撞]), event(quick, [命中])),
  track([速放 · 取消], cancel(quick)),
  track([速放 · 目标], start: quick, (800, [受控 · 800 ms], ":accent")),
  track([满蓄 · 看守者],
    (charge, [蓄力]), (full - charge, [冲撞], ":amber"),
    event(charge, [霸体生效], marker: ":tri-fill", marker-stroke: orange + 11pt),
    event(full, [命中]),
  ),
  track([满蓄 · 取消], cancel(full)),
  track([满蓄 · 目标], start: full, (1100, [受控 · 1100 ms], ":accent")),
  caption: [按预定命中前 300 ms 推算，速放与满蓄的取消窗口最迟分别于 400 ms 和 1000 ms 结束。],
) <fig:shoulder-bash>
// endregion shoulder-bash

=== 调用语法

#shoulder-bash-code

#syntax-guide(
  (20mm, 72mm, 1fr), first-heading: [用途],
  (5.1mm, (
    ([时间模式], "mode: \":continuous\"", [按时间差定位，默认单位为 `ms`。]),
    (required[时间范围], "(0, 2400)", [起点为 0 时可简写为 `2400`，支持小数。]),
    (required[轨道], "track([目标], start: quick, ..items)", [#required[名称]后可设起点，默认为 0。]),
    ([固定区间], "interval(0, t - 300, [取消窗口])", [#required[终点]与#required[起点]之差为时长。#required[标签]居中。]),
    ([瞬时事件], "event(full, [命中])", [依次为#required[时刻]和#required[标签]。标记不占时长。]),
  )),
  (5.1mm, (
    ([标记形状], "marker: \":tri-fill\"", [与 `plot-des` 共用标记，见@fig:marker-plot 下方。]),
    ([颜色与尺寸], "marker-stroke: orange + 11pt", [颜色与整体尺寸可分别指定。]),
    ([轨道备注], "note: auto", [自动显示轨道的最晚时刻 `.end`。]),
  )),
)

#pagebreak(weak: true)
= 公式与可视化

== 公式与变量

#eyebrow[样例  /  《最终幻想 VII》  /  单体物理伤害]#footnote[单次命中，无暴击、额外修正或溢出。公式来源为 #link("https://gamefaqs.gamespot.com/ps/197341-final-fantasy-vii/faqs/22395")[Battle Mechanics FAQ] 与 #link("https://wiki.ffrtt.ru/index.php/FF7/DamageFormula")[Final Fantasy Inside]。]

#v(4mm)
#let physical-formula-code = example-code("physical-formula", leading: 0.42em)
// region physical-formula
#import "src/formula.typ": formula

#formula([$
  H = min{9999, max(1, floor(
    floor(
      (A + floor((A + L) / 2^5) floor((A L) / 2^5))
      dot P / 2^4 dot (1 - D / 2^9)
    ) dot (1 - (2^8 - 1 - R) / 2^12)
  ))}
$ <eq:physical-damage>],
  size: 13pt,
  terms: (
    ($A$, [攻击力]), ($L$, [等级]), ($P$, [招式威力]),
    ($D$, [目标物理防御力]), ($R$, [随机整数（0 至 255）]), ($H$, [最终伤害]),
  ),
)
// endregion physical-formula

=== 公式调用

#physical-formula-code

=== 公式参数

#syntax-guide(
  (26mm, 59mm, 1fr), first-heading: [参数],
  (12mm, (
    (required[公式正文], "$ ... $", [公式按出现顺序自动编号。]),
    ([公式字号], "size: 13pt", [默认值为 `16pt`。宽度不足时，组件自动缩小公式，变量说明的字号保持不变。]),
  )),
  (12mm, (
    ([变量说明], "terms: (($A$, [攻击力]),)", [每项由#required[符号]与#required[说明]组成，按传入顺序排列。默认值 `()` 隐藏说明。]),
    ([说明列数], "columns: 3", [默认排为 3 列。说明条目少于指定列数时，每项占一列。]),
  )),
)

#pagebreak(weak: true)

== 递推公式

=== 初始条件与递推关系

#eyebrow[样例  /  《最终幻想 VII》  /  Tifa 的属性成长]#footnote[样例仅计入自然成长与武器攻击力加成。]

角色在 $L$ 级时的攻击力 $A_L$ 等于力量 $S_L$ 与武器攻击力加成 $W_L$ 之和。

$
  A_L = S_L + W_L, quad S_1 = 11
$ <eq:attack-growth>

样例模型按目标等级 $L$ 确定力量基准值 $G(L)$，并随机抽取整数 $U_L in \{1, dots, 8\}$。

$
  S_L = S_(L-1) + min(3, max(0, floor(
    (G(L) - S_(L-1) + U_L - 1) / 3
  ))), quad 2 <= L <= 99.
$ <eq:strength-growth>

差值 $G(L) - S_(L-1)$ 形成负反馈，减小随机波动对力量成长的影响。

=== 递推函数实现

#let strength-path-code = example-code("strength-path", size: 10pt)
// region strength-path
// 每段依次记录等级下限、等级上限、基数与百分比斜率。
#let strength-bands = (
  (2, 11, 10, 110), (12, 21, 8, 130), (22, 31, 5, 145), (32, 41, 17, 110),
  (42, 51, 17, 100), (52, 61, 30, 75), (62, 81, 50, 44), (82, 99, 61, 31),
)

// 成长轨迹与逐级概率分布共用同一组基准值和升级规则。
#let strength-targets = strength-bands.map(((lo, hi, base, rate)) =>
  range(lo, hi + 1).map(L => base + calc.quo(rate * L, 100))
).flatten()
#let strength-step(S, G, U) = {
  let gain = calc.floor((G - S + U - 1) / 3)
  S + calc.clamp(gain, 0, 3)
}

#let strength-path(seed) = {
  let m = 2147483617
  let path = (11,)
  for G in strength-targets {
    seed = calc.rem(48271 * seed, m)
    let U = 1 + calc.quo(8 * (seed - 1), m - 1)
    path.push(strength-step(path.last(), G, U))
  }
  path
}
// endregion strength-path

#strength-path-code

=== 分段函数与区间表

#table-des(
  (align(center)[等级区间], align(center)[$G(L)$]),
  strength-bands.map(((lo, hi, base, rate)) => {
    let expr = if rate == 100 { $#base + L$ } else { $#base + floor(#(rate / 100) L)$ }
    ("[" + str(lo) + ", " + str(hi) + "]", align(center, text(9pt, expr)))
  }),
  transpose: true,
  widths: (17mm, 1fr, 1fr, 1fr, 1fr, 16mm, 1fr, 1fr, 1fr),
  inset: (x: 0.6mm, y: 2mm),
  column-fill: (rgb("#e0ebfc"), none),
)

#pagebreak(weak: true)

== 曲线绘制

`plot-des` 按组绘制曲线，字典键用作图例文字。默认值 `grid: true` 显示双向网格。

#let growth-plot-code = example-code("growth-plot", size: 8.5pt, leading: 0.36em)
// region growth-plot
#import "src/formula.typ": plot-des
#let levels = range(1, 100)
#let growth = (
  "种子 17": strength-path(17),
  "种子 42": strength-path(42),
  "种子 99": strength-path(99),
  "种子 123": strength-path(123),
)

#let growth-plot = plot-des(levels, growth,
  x: (label: [等级], ticks: 10), y: (label: [力量], ticks: 10),
  color: (":blue", ":red", rgb("#008577"), rgb("#992a96")),
  style: (":solid", ":dash", ":dashdot", ":dots"),
  legend: ":top-left", size: (90%, 66mm),
)
// endregion growth-plot

#diagram(caption: [Tifa 的模拟力量成长曲线。初始力量设为 $S_1 = 11$，各级力量按 @eq:strength-growth 计算。])[#growth-plot] <fig:growth-plot>

=== 调用语法

#growth-plot-code

#syntax-guide(
  (20mm, 74mm, 1fr), first-heading: [参数],
  (5.3mm, (
    (required[采样点], "range(1, 100)", [`samples` 指定横坐标序列。]),
    (required[绘图数据], "growth", [`data` 接收纵坐标数组、函数或字典。]),
  )),
  (5.3mm, (
    ([坐标轴], "x: (label: [等级], ticks: 10)", [轴标题与主刻度间隔。`y` 用法相同。]),
    ([主刻度线], "x: (major-ticks: none)", [隐藏主刻度线，保留数字和网格。]),
    ([曲线颜色], "color: \":klein-blue\"", [单值统一配色，数组按曲线顺序配色。]),
    ([线型], "style: (\":-\", \":--\", \":-.\", \":..\")", [依次表示实线、虚线、点划线和点线。]),
    ([次刻度线], "x: (minor-ticks: true, minor: 4)", [相邻主刻度间插入四个次刻度。]),
    ([网格], "grid: \":horizontal\"  // 横向", [`":vertical"` 纵向，`false` 关闭网格。]),
    ([图例位置], "legend: \":top-left\"", [图例位于图内左上角。`none` 隐藏图例。]),
    ([绘图尺寸], "size: (90%, 66mm)", [依次指定坐标框的宽度和高度。]),
  )),
)

#pagebreak(weak: true)

== 数据点标记

`plot-des` 的 `marker` 参数指定采样点形状。标记默认空心，后缀 `-fill` 表示实心。默认值 `auto`、`":auto"` 和 `":empty"` 均隐藏标记。`style: ":empty"` 仅关闭连线。

#let marker-plot-code = example-code("marker-plot", leading: 0.42em)
#diagram(caption: [圆形、三角形与五角星分别配合实线、虚线和点线，方形仅标示采样点。])[
  #align(center, block(width: 153mm)[
    // region marker-plot
    #import "src/formula.typ": plot-des
    #plot-des(
      (1, 2, 3, 4, 5, 6),
      (
        "圆形": (3, 5, 4, 6, 5, 8),       "三角形": (10, 9, 13, 11, 10, 14),
        "五角星": (16, 18, 17, 20, 19, 18), "方形": (22, 21, 25, 24, 27, 25),
      ),
      style: (":-", ":dash", ":..", ":empty"),
      marker: (":circle-fill", ":tri-fill", ":star", ":square"),
      marker-stroke: (red + 6pt, rgb("#8a2d00") + 9pt, 12pt, 8pt),
      size: (95%, 68mm),
    )
    // endregion marker-plot
  ])
] <fig:marker-plot>

#{
  import "src/marker.typ": plot-marker
  set text(size: 10.5pt)
  // 对照表与绘图区共用标记绘制函数，预览统一使用 10 pt。
  let marker-key(name) = grid(
    columns: (12pt, auto), column-gutter: 2mm, align: center + horizon,
    plot-marker(name, 10pt, klein-blue).first(), raw(repr(name), lang: "typc"),
  )
  let rows = (
    ([圆形], ":circle", "red + 6pt"),
    ([三角形], ":tri", "rgb(\"#8a2d00\") + 9pt"),
    ([五角星], ":star", "12pt"),
    ([方形], ":square", "8pt"),
    ([菱形], ":diamond", "10pt"),
  )
  grid(
    columns: (24mm, 39mm, 46mm, 1fr), rows: 7mm, align: left + horizon,
    eyebrow[形状], eyebrow[空心标记], eyebrow[实心标记], eyebrow[颜色与尺寸样例],
    grid.hline(stroke: 0.6pt + rule),
    ..rows.map(((label, name, spec)) => (
      label, marker-key(name), marker-key(name + "-fill"), raw(spec, lang: "typc"),
    )).flatten(),
  )
}

=== 颜色与尺寸

`marker-stroke` 接收颜色、长度或两者的组合。颜色默认沿用曲线颜色，标记的整体尺寸默认为 `4.8pt`。数组中的各项按数据组顺序对应，图例与绘图区使用相同的标记。

#marker-plot-code

#pagebreak(weak: true)

== 温度图

=== 二元函数采样

`heatmap-des` 用颜色表示二元函数的值。样例取 @eq:physical-damage 中的基础伤害项。

$
  B(A,L) = A + floor((A + L) / 2^5) floor((A L) / 2^5)
$ <eq:base-damage>

#let damage-map-code = example-code("damage-map", size: 8.5pt, leading: 0.36em)
// region damage-map
#import "src/formula.typ": heatmap-des
#let strengths = growth.values().flatten()
#let attacks = (calc.min(..strengths) + 13, calc.max(..strengths) + 99)
#let base-damage(A, L) = A + calc.quo(A + L, 32) * calc.quo(A * L, 32)

#let damage-map = heatmap-des(
  attacks, (1, 99), base-damage,
  title: [基础伤害 $B$],
  x: (label: [攻击力 $A$], ticks: 20),
  y: (label: [等级 $L$], ticks: 10),
  samples: auto, color: ":docdes", norm: ":log",
  colorbar: (ticks: (20, 50, 100, 200, 500, 1000, 2000, 6000),),
)
// endregion damage-map

样例采用皮革手套和高级之心的攻击力加成，分别为 13 点和 99 点。根据 @fig:growth-plot 的力量数据，1–99 级的攻击力范围约为 $A_L in [#(attacks.first()), #(attacks.last())]$。

#diagram(caption: [基础伤害随攻击力和等级的变化。颜色按对数尺度映射。])[#damage-map] <fig:damage-map>

=== 调用语法

`growth` 沿用 @fig:growth-plot 的力量数据。`#damage-map` 在正文中插入温度图。

#damage-map-code

#pagebreak(weak: true)

== 内置色带

`heatmap-des` 的 `color` 参数同时指定绘图区和色标的配色，默认值为 `":docdes"`。下列色带按默认方向从低值到高值排列。

#let heatmap-swatches = {
  import "src/formula.typ": heat-colors, heat-palette, heat-image

  // 预览与调用语法均取自预设字典，沿用温度图的颜色采样顺序。
  let swatches = heat-colors.keys().map(name => {
    let spec = ":" + name
    let palette = heat-palette(spec)
    (
      raw("color: " + repr(spec), lang: "typc"),
      heat-image(palette, palette.len(), 1, 100%, 9.5mm),
    )
  })

  grid(
    columns: (auto, 1fr), column-gutter: 8mm, rows: (8mm, 16mm),
    align: left + horizon,
    eyebrow[调用语法],
    grid(
      columns: (1fr, 1fr, 1fr), align: (left, center, right),
      eyebrow[低值  0], eyebrow[0.5], eyebrow[高值  1],
    ),
    grid.hline(stroke: 0.6pt + rule),
    ..swatches.flatten(),
    grid.hline(stroke: 0.6pt + rule),
  )
}

#heatmap-swatches

=== 发散色带

`":coolwarm"` 和 `":icefire"` 分别以浅灰色和近黑色标示中点，两侧表示相反方向的偏差。\
在线性映射下，`colorbar: (range: (-100, 100),)` 将零值置于色带中心。

#pagebreak(weak: true)

=== 温度图参数

`heatmap-des(xs, ys, f)` 分别在横轴区间 `xs` 和纵轴区间 `ys` 上等距采样。采样包含区间端点，颜色表示 `f(x, y)` 的值。

#let heatmap-parameters = {
  import "src/formula.typ": heat-scale, heat-palette, heat-row, heat-image
  set text(size: 11pt)
  set par(justify: false, leading: 0.55em)

  // 坐标轴和色标的字典字段统一缩进。
  let field(name, default, description) = (pad(left: 3mm, name), default, description)
  let group(name, ..rows) = grid(
    columns: (30mm, 24mm, 1fr), column-gutter: 3mm, row-gutter: (1.8mm, 2.5mm, 4mm),
    align: left + top,
    eyebrow(name), eyebrow[默认值], eyebrow[取值与作用],
    grid.cell(colspan: 3, line(length: 100%, stroke: 0.6pt + rule)),
    ..rows.pos().flatten(),
  )

  // 以相同的输入值和色带对比归一化方式及色带方向。
  let norm-comparison = {
    let norms = (":linear", ":sqrt", ":log", ":rev")
    let values = range(1, 101)
    let norm-strip(norm) = {
      let bar = heat-scale((values,), norm, ticks: none)
      let palette = heat-palette(":docdes", reverse: bar.reverse)
      let pixels = heat-row(values, bar.normalize, palette)
      stack(dir: ttb, spacing: 1.6mm,
        align(center, raw("norm: " + repr(norm), lang: "typc")),
        heat-image(pixels, values.len(), 1, 100%, 6mm),
      )
    }
    grid(
      columns: (1fr,) * norms.len(), column-gutter: 5mm,
      ..norms.map(norm-strip),
    )
  }

  stack(dir: ttb, spacing: 7mm,
    group([采样与布局],
      (required[`xs`] + [、] + required[`ys`], [—],
        [横、纵轴的采样区间，均以 `(下限, 上限)` 表示，端点递增。]),
      (required[`f`], [—], [二元函数 `f(x, y)` 返回有限数值。]),
      ([`samples`], [`auto`],
        [端点均为整数时逐整数采样，否则取 128 点。两轴可共用一个点数或分别指定 `(nx, ny)`，每轴至少 2 点。]),
      ([`title`], [`[]`], [标题在图上方居中，居中范围包含坐标轴和色标。]),
      ([`size`], [`auto`], [坐标框默认宽高为 `(100%, 94mm)`，不含轴标题和色标。]),
    ),
    group([坐标轴],
      ([`x`、`y`], [`(:)`], [分别配置横轴与纵轴，刻度间隔不影响采样密度。]),
      field([`label`], [`[]`], [轴标题。]),
      field([`position`], [`":center"`], [`":end"` 将标题移至横轴右端或纵轴上端。]),
      field([`ticks`], [`auto`],
        [正数指定主刻度间隔，递增数组的首尾值须与区间端点一致。`none` 隐藏刻度线，保留数字。]),
      field([`major-ticks`\ `minor-ticks`], [`true`\ `false`],
        [分别控制主、次刻度线。`true` 显示，`false` 或 `none` 隐藏。]),
      field([`minor`], [`4`], [每个完整主刻度区间的次刻度数，或次刻度位置数组。]),
    ),
    group([色标],
      ([`colorbar`], [`auto`], [默认显示在右侧，`none` 隐藏。]),
      field([`label`], [`[]`], [标题在色标上方居中。]),
      field([`range`], [`auto`],
        [超出 `(下限, 上限)` 的值使用端点颜色。默认取刻度数组首尾值，未指定数组时取采样极值。]),
      field([`ticks`], [`auto`], [正数指定间隔，数组指定位置。`none` 隐藏刻度线和数字。]),
    ),
    group([颜色映射],
      ([`color`], [`":docdes"`], [内置色带名称、至少含两种颜色的数组或 Typst 渐变。]),
      ([`norm`], [`":linear"`],
        [平方根映射突出低值差异。对数映射要求采样值与色标端点均为正数。`":rev"` 反转色带，刻度位置不变。与对数映射组合时取 `(":log", ":rev")`。]),
    ),
    norm-comparison,
  )
}

#heatmap-parameters

#pagebreak(weak: true)

== 密度图

`density-des` 按列显示离散概率分布。样例沿用 @fig:growth-plot 的初始力量和 @eq:strength-growth 的升级规则，假设各级的 $U_L$ 相互独立，且均匀分布于 $\{1, dots, 8\}$。

#let strength-probability-code = example-code("strength-probability", leading: 0.4em)
// region strength-probability
#let compute-strength() = {
  let distributions = (("11": 1.0),)
  for G in strength-targets {
    let next = (:)
    for (s, p) in distributions.last() {
      let S = int(s)
      for u in range(1, 9) {
        let key = str(strength-step(S, G, u))
        next.insert(key, next.at(key, default: 0) + p / 8)
      }
    }
    distributions.push(next)
  }
  distributions
}

#let strength-distributions = if "export-strength" in sys.inputs {
  compute-strength()
} else {
  let rows = csv("data/strength.csv", row-type: dictionary)
  assert.eq(rows.len(), strength-targets.len() + 1)
  rows.enumerate().map(((i, row)) => {
    assert.eq(int(row.remove("level")), i + 1)
    let values = row.pairs().map(((s, p)) => (s, float(p)))
    assert(values.all(((s, p)) => 0 <= p and p <= 1))
    assert(calc.abs(values.map(((s, p)) => p).sum() - 1) < 1e-12)
    values.filter(((s, p)) => p > 0).to-dict()
  })
}

#let strength-probability(L, S) = {
  let distribution = strength-distributions.at(L - 1)
  distribution.at(str(S), default: 0)
}
// endregion strength-probability

#let strength-density-code = example-code("strength-density", leading: 0.42em)
// region strength-density
#import "src/formula.typ": density-des
#density-des(
  range(89, 100), range(86, 97), strength-probability,
  x: [等级 $L$], y: [力量 $S$], cell: 12mm,
  caption: [Tifa 在 89 至 99 级的力量分布。
    每列对应一个等级，每行对应一个力量值。颜色越深，概率越高。],
) <fig:strength-density>
// endregion strength-density

=== 调用语法

`density-des` 将每格的权重除以所在列的总权重，得到该格的概率。百分数最多保留一位小数。`<0.1%` 表示概率大于 0 且小于 0.1%，`0%` 表示该格权重为 0。

#strength-density-code

#pagebreak(weak: true)

=== 概率递推

`data/strength.csv` 的首列为等级，其余 86 列记录力量值 11 至 96 的概率。

样例设定 1 级时的力量为 11。每步递推将当前力量值的概率 $p$ 均分至 8 条路径，每条路径的概率为 $p\/8$。到达同一力量值的路径概率相加。

=== 计算、导入与查询

`compute-strength` 复用 @eq:strength-growth 对应的 `strength-targets` 和 `strength-step`。导出脚本调用该函数生成 CSV，手册编译时直接读取文件。

#strength-probability-code

`strength-probability(L, S)` 查询 $L$ 级时力量为 $S$ 的概率。未记录的力量值返回 0。

=== 单步概率分配

首步递推将 $S_1 = 11$ 和 $G(2) = 12$ 代入 @eq:strength-growth，得到 $S_2 = 11 + floor(U_2 / 3)$。

#import "src/formula.typ": density-percent
#{
  let rolls = range(1, 9)
  let scores = rolls.map(u => strength-step(11, strength-targets.first(), u))
  let groups = scores.dedup()
  let shades = (rgb("#d6efed"), rgb("#c3e4f5"), rgb("#cedcf8"))
  let shade(s) = shades.at(groups.position(value => value == s))
  // 相同力量值的结果共用一个概率格，列宽对应随机整数的个数。
  let probability-cell(s) = {
    let count = scores.filter(value => value == s).len()
    let percent = density-percent(strength-probability(2, s))
    grid.cell(colspan: count, fill: shade(s), [#count/#rolls.len() = #percent])
  }
  grid(
    columns: (30mm, ..(1fr,) * rolls.len()), rows: (8mm, 9mm, 10mm),
    gutter: 0.5mm, align: center + horizon,
    eyebrow[随机整数 $U_2$], ..rolls.map(u => [#u]),
    eyebrow[力量 $S_2$], ..scores.map(s => grid.cell(fill: shade(s), [#s])),
    eyebrow[合计概率], ..groups.map(probability-cell),
  )
}

当 $U_2 in \{3, 4, 5\}$ 时，力量为 12。因此 `strength-probability(2, 12)` 返回 `0.375`。

#pagebreak(weak: true)

== CSV 接口

`csv` 读取数据矩阵。首行和首列分别记录横、纵坐标时，采样函数可按坐标查表。`heatmap-des` 根据采样函数的返回值为方格着色。

#eyebrow[样例  /  《最终幻想 VII》  /  Tifa 的极限槽]

=== 采样值的计算

横坐标为单次伤害 $D_i$ 占最大 HP 的比例 $d_i = D_i \/ H_max$，纵坐标为受击次数 $n_i$。样例假设初始槽值为 0，连续 $n_i$ 次受击的伤害相同。

#formula([$
  Delta G = min {
    G_max - G, floor(2^(8 + s) / K(c, ell) floor(300 d_i))
  }
$ <eq:limit-gain>],
  terms: (
    ($Delta G$, [单次受击的槽值增量]), ($G$, [受击前的槽值]), ($G_max$, [满槽值（255）]),
    ($c$, [角色编号]), ($ell$, [极限技等级]), ($s$, [状态修正指数]),
  ),
)

积累除数 $K(c, ell)$ 由角色和极限技等级共同决定。下表列出 Tifa 各极限技等级对应的 $K$ 值。

#let tifa-divisors = (120, 334, 509, 566)
#table-des(
  (align(center)[极限技等级 $ell$], align(center)[$K("Tifa", ell)$]),
  tifa-divisors.enumerate().map(((i, k)) => (i + 1, k)),
  transpose: true, widths: (40mm, 1fr, 1fr, 1fr, 1fr),
  column-fill: (rgb("#e0ebfc"), none),
)

悲伤、正常和愤怒状态下，$s$ 分别取 $-1$、$0$ 和 $1$。样例采用正常状态和 1 级极限技，即 $s = 0$、$K = 120$。积累效率 $eta$ 为累计槽值与满槽值之比。

$
  eta(d_i, n_i) = min {1, n_i / G_max floor(2^8 / 120 floor(300 d_i))}.
$ <eq:limit-efficiency>

=== CSV 文件结构

`data/limit-gain.csv` 的首列 `n` 记录受击次数，其余列名表示单次伤害的百分数。各行的槽值按 @eq:limit-gain 逐次累加，达到 255 后保持不变。

#raw(file-text("data/limit-gain.csv").trim(), block: true)

#pagebreak(weak: true)

=== 坐标与颜色映射

横轴以百分数表示单次伤害占最大 HP 的比例，横坐标 `10` 对应 $d_i = 0.10$。纵轴表示受击次数。每个方格对应 CSV 中的一个槽值，颜色按 @eq:limit-efficiency 表示积累效率。

#let limit-map-code = example-code("limit-map", leading: 0.42em)
// region limit-map
#import "src/formula.typ": heatmap-des
#let rows = csv("data/limit-gain.csv", row-type: dictionary)
#let gains = rows.map(row => (row.n, row)).to-dict()

#let efficiency(d, n) = {
  let gain = int(gains.at(str(n)).at(str(d)))
  100 * gain / 255
}

#let limit-map = heatmap-des(
  (1, 12), (1, 8), efficiency,
  x: (label: [$d_i$（%）], ticks: 1),
  y: (label: [$n_i$], ticks: 1, position: ":center"),
  title: [效率 $eta$（%）],
  colorbar: (range: (0, 100), ticks: 20),
  color: ":mako", norm: ":rev", size: (80%, 70mm),
  caption: [Tifa 的极限槽积累效率。],
)
// endregion limit-map

#limit-map <fig:limit-map>

=== 导入与绘制

`csv` 在 `row-type: dictionary` 模式下将首行解析为列名，其余各行解析为字典。`gains` 以受击次数为行索引。`efficiency` 将坐标转换为字符串后查表，再将槽值换算为百分数。`#limit-map` 输出 @fig:limit-map。

#limit-map-code
