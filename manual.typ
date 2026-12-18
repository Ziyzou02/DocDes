#import "src/docdes.typ": docdes, cover, contents
#import "src/theme.typ": caption, supplement-label, eyebrow, klein-blue

#show: docdes.with(
  title: "DocDes · 示意图手册",
  author: "DocDes",
  margin: (x: 22mm, top: 32mm, bottom: 25mm),
  font-zh: "LXGW WenKai Lite",
  font-en: "Times New Roman",
  font-date: "Segoe Script",
  font-page: "Segoe Script",
)

// 示意图共用的外框与图注。具体图形由 body 提供。
#let diagram(number, description, body) = block(
  width: 100%, breakable: false, above: 5mm, below: 4mm,
)[
  #body
  #v(2mm)
  #caption[#supplement-label[#text(weight: 600)[图 #number]] #h(2mm) #description]
]

// 提取正文中已执行的示例，去掉所在区块的公共缩进，保留代码内部的相对缩进。
#let source-lines = read("manual.typ").replace("\r\n", "\n").split("\n")
#let show-source(name) = {
  let start = source-lines.position(line => line.trim() == "// region " + name)
  let end = source-lines.position(line => line.trim() == "// endregion " + name)
  assert(start != none and end != none and start < end, message: "找不到完整的示例区段 " + name)
  let indent = source-lines.at(start).position("//")
  let lines = source-lines.slice(start + 1, end)
  let snippet = lines.map(line => line.slice(calc.min(indent, line.len()))).join("\n")
  raw(snippet.trim(), lang: "typ", block: true)
}

// 图表与代码同页时，只调整代码块的字号和行距。
#let compact-source(name, size: 9pt, leading: 0.48em) = {
  show raw.where(block: true): set text(size: size)
  show raw.where(block: true): set par(leading: leading)
  show-source(name)
}

#cover(
  [策划案设计手册],
  kicker: [DocDes #h(3mm) / #h(3mm) Docs Design],
  subtitle: [Diagram Manual],
)

// 有章节时再生成独立目录，避免空目录页。
#context if query(heading.where(outlined: true)).len() > 0 {
  contents()
}

= 流程图设计

== 《怪物猎人》的GameLoop

#v(3mm)
#diagram[01][狩猎与武器成长。#footnote[GameLoop 来自樱井政博的视频分享。]][
  // region hunt-loop
  #import "src/flowchart.typ": game-loop, node, branch, edge

  #game-loop(
    node("quest", [承接任务]),
    node("prep",  [配装补给]),
    node("hunt",  [狩猎怪物]),
    node("loot",  [获取素材], kind: "reward"),
    node("forge", [强化武器], kind: "reward"),
    node("goal",  [选定新目标], kind: "goal"),
    branch("loot", "quest", [素材不足，再次狩猎]),
  )
  // endregion hunt-loop
]

#v(6mm)
#grid(
  columns: (1fr, 1fr), column-gutter: 10mm,
  [#eyebrow[01  /  素材集齐] #parbreak()
   猎人回到加工屋强化装备或打造新装备，准备下一次更困难的狩猎。],
  [#eyebrow[02  /  素材不足] #parbreak()
   打败新猎物解锁新的装备，需要新的素材。],
)

#pagebreak(weak: true)
== 绘制 Game Loop

按顺时针顺序写下玩家的行动。`game-loop` 把第一个节点放在正上方，自动连接相邻节点，最后回到起点。

#show raw: set text(font: ("DejaVu Sans Mono", "LXGW WenKai Lite"), size: 9.5pt)
#show raw.where(block: true): it => block(
  width: 100%, stroke: (left: 1.5pt + klein-blue), inset: (left: 4mm, y: 2mm),
  above: 5mm, below: 5mm, it,
)

#show-source("hunt-loop")

如果删去最后一行 `branch(...)`，图中就只剩下大循环。调换两个 `node` 的位置，可以改变玩家行动的先后顺序。

== 节点与连线

每个圆角框写一个动作。连线通过节点 ID 找到起点和终点，修改框内的文字不影响连线。

#pagebreak(weak: true)
== 样例：状态机设计

#eyebrow[NERGIGANTE  /  灭尽龙]

=== 棘刺状态转换
《怪物猎人：世界》中，灭尽龙的棘刺按部位独立生长。#footnote[以普通灭尽龙为例。参考 #link("https://monsterhunterwiki.org/wiki/Nergigante_(MHWorld)")[Monster Hunter Wiki 的棘刺机制]]

#diagram[02][灭尽龙的棘刺与战斗动作。实线表示状态变化，虚线表示有条件触发的全身反应。][
  // region nergigante
  #import "src/flowchart.typ": flowchart, node, edge, branch
  #import "src/theme.typ": chapter-red, klein-blue

  #flowchart(
    box-size: (33mm, 14mm), font-size: 11.5pt,
    node("ready", [战斗常态], pos: (0mm, 0mm)),
    node("white", [白刺], pos: (0mm, 104mm), kind: "goal"),
    node("black", [黑刺], pos: (63mm, 104mm), fill: rgb("#d0dae3")),

    node("break", [白刺破碎], pos: (-63mm, 104mm)),
    node("down",  [倒地硬直], pos: (-63mm, 52mm), kind: "reward"),
    node("rise",  [起身恢复], pos: (-63mm, 0mm), kind: "reward"),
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
  )
  // endregion nergigante
]

#v(5mm)
#grid(
  columns: (1fr), column-gutter: 10mm,
  row-gutter: 2em,
  [#eyebrow[01  /  破刺与倒地] #parbreak()
   白刺破碎后，若触发倒地，灭尽龙要等硬直结束、完成起身动作，才能重新选招。若其他硬直覆盖了倒地反应，就跳过起身这一步。],
  [#eyebrow[02  /  硬化与俯冲] #parbreak()
   多处棘刺变黑后，会出现咆哮和起飞动作。俯冲砸地时黑刺脱落，循环重新开始。],
)

#pagebreak(weak: true)
=== AI 决策

#eyebrow[NERGIGANTE  /  近身行动]

图 02 中，起身只恢复行动能力。每次选招时，AI 都会检查怒态。怒气积累达标后采用发怒策略，怒态结束后再恢复普通策略。

#diagram[03][近身选招的策划案示例。蓝色代表普通状态，红色代表发怒状态。][
  // region nergigante-ai
  #import "src/flowchart.typ": flowchart, node, edge, branch
  #import "src/theme.typ": chapter-red, muted

  #flowchart(
    box-size: (34mm, 14mm), font-size: 11.5pt,
    node("ready", [战斗常态], pos: (0mm, 0mm)),
    node("calm",  [前爪拍击], pos: (-62mm, 30mm), kind: "goal"),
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
]

// 图 03 的完整调用与图形共用同一段源码。
#compact-source("nergigante-ai", size: 8.5pt, leading: 0.35em)

#pagebreak(weak: true)
= 行为树设计

== 灭尽龙如何选择下一步动作

灭尽龙的动作派生#footnote[本章沿用图 02、03 的策划示例。节点规则参考 BehaviorTree.CPP 的 #link("https://behaviortree.dev/docs/nodes-library/FallbackNode/")[Fallback] 和 #link("https://www.behaviortree.dev/docs/nodes-library/SequenceNode/")[Sequence]。]

#diagram[04][灭尽龙的战斗决策。红线标出一次近身拍击后的选择，紫色节点在图 05 中展开。][
  // region combat-tree
  #import "src/behavior-tree.typ": behavior-tree, selector, sequence, condition, action, subtree

  #behavior-tree(
    selector([战斗决策],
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
      sequence([近身攻击],
        condition[目标在近处],
        action[前爪拍击],
        subtree[拍击后续],
        action[收招],
      ),
      action[接近猎人],
    ),
    focus: (3, 3),
  )
  // endregion combat-tree
]

#v(4mm)
#grid(
  columns: (1fr), row-gutter: 1em,
  [#eyebrow[选择  /  从上往下尝试] #parbreak()
   一个分支失败，才尝试下一个。恢复和俯冲的条件都不满足，轮到近身攻击。若猎人也不在近处，就先靠近。],
  [#eyebrow[顺序  /  逐步执行] #parbreak()
   条件通过后才执行下一步。动作还在进行时，当前分支继续等待。任一步失败，整个顺序节点就返回失败。],
)

#pagebreak(weak: true)
== 拍击后如何决定是否追击

前爪落地后，先检查怒态。发怒时再看猎人的位置，猎人仍在近处就追加横扫，已经撤开就放弃追击。普通状态下，灭尽龙转向猎人。

#diagram[05][红线表示发怒且目标仍在近处。子树结束后，回到图 04 的「收招」。][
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
]

#v(4mm)
=== 用嵌套顺序排版

把子节点依次写进父节点，组件会自动排布并连线。`focus` 从 1 开始编号，`(1, 3)` 高亮第一条分支的第三个子节点。改成 `(3,)` 就能标出放弃追击的路径。

#show-source("follow-up")

#pagebreak()
= 表格设计

== 2D 地图

#eyebrow[INTO THE BREACH  /  陷阵之志]

参照《陷阵之志》,8 × 8 的方格表上标出地形和民用建筑。例如，E4 是一栋临水的民用建筑。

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

#diagram[06][地图样例。][
  #map2d(
    terrain, bay,
    legend: (".": [平原], "~": [水域], "F": [森林], "M": [山地], "C": [民用建筑]),
  )
]
// endregion terrain-map

#pagebreak(weak: true)
== 字符映射与图层叠加

先给每个字符指定外观，再用等长的字符串画出地图。换一套图片或颜色时，只需要改第一个参数，地图里的位置会保持不变。

#diagram[07][上排依次为透明、红色、蓝色和淡米黄，下排在相同底色上叠加同一张山地图标。][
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
]

#show-source("map-layers")

=== 读图方法

第一列的 `.` 默认留空，`M` 只放图片。后面三列的大小写字符分别代表底色和带底色的山地。底色只透过图片的透明区域显示。

纯色可以直接写 `red`，也可以写成 `":red"`。叠加时，`+` 右侧要用带引号的色名。自定义颜色用二元组 `(图片, 底色)`。

#pagebreak(weak: true)
== 分开绘制地形与单位

#eyebrow[INTO THE BREACH  /  险阵之志]

沿用图 06 的地形，用 `overlay: units` 叠加单位层。把第 4 行的 `A` 从 C4 移到 D4，原来的格子就会露出平原。单位层的 `.` 表示该格没有单位。

// region unit-map
#let mech = image("assets/map/mech.svg")
#let enemy = image("assets/map/enemy.svg")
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
#diagram[08][机甲驻守 C4、E5 和 G6。敌虫分布在北侧、东侧和南侧。][
  #map2d(
    terrain + ("A": mech, "V": enemy), bay,
    overlay: units, cell-size: 16mm,
    legend: ("A": [我方机甲], "V": [敌方虫群], "C": [民用建筑]),
  )
]
// endregion unit-map

=== 同一格叠放两张图片

`+` 左边的图片在下，右边的图片在上。下例将单位直接叠在地形上。

#grid(columns: (1fr, 40mm), align: horizon, column-gutter: 3mm, [
  #show-source("tile-stack")
], [
  // region tile-stack
  #map2d((
    "A": image("assets/map/mountain.svg") + mech,
    "V": image("assets/map/forest.svg") + enemy,
  ), ("AV",), axes: false)
  // endregion tile-stack
])

#pagebreak(weak: true)
== 内容表格

#eyebrow[INTO THE BREACH  /  陷阵之志  /  设施表]

// 设施按功能分组，示例代码只展示表格调用。
#let no-note = align(center)[#"-"]
#let facilities = (
  // 输电网
  ([平民建筑], [1 或 2], [建筑被毁], [每栋损失 1 点电力], [每格有一栋或两栋]),
  ([能量塔], 2, [能量塔受损], [输电网损失电力], [最终岛，无平民居住]),

  // 附加目标奖励
  ([煤厂], 1, [结算时完好], [电力 +1], [电力池有两个条目]),
  ([应急电池], 1, [结算时完好], [电力 +1], no-note),
  ([发电机], 1, [结算时完好], [电力 +1], no-note),
  ([古地球酒吧], 1, [结算时完好], [公司声望 +1], no-note),
  ([诊所], 1, [结算时完好], [公司声望 +1], no-note),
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
  ([迪崔特斯装置], 2, [选择弹幕类型], [全场单位获得护盾或受到 1 点伤害], [敌我双方均受影响，两种弹幕各限两次]),
  ([诱饵建筑], 2, [主动引爆], [自毁并消灭四邻格单位], [不伤及相邻电网建筑]),

  // 战场环境与控制
  ([护盾生成器], 1, [开局或单位入场], [为建筑和敌我双方的单位提供护盾], [摧毁后解除这些护盾]),
  ([黑客设施], 1, [设施被毁], [火炮机器人转为友军], [机器人须仍存活]),
  ([酸液风暴生成器], 3, [设施存续期间], [维持酸雨，向场上单位施加酸液], [摧毁后酸雨停止]),
  ([古地球水坝], 2, [水坝被毁], [洪水淹没下游地块], [河道宽两格]),

  // 发射与引爆
  ([卫星火箭], 2, [到达发射回合], [升空时摧毁四邻格目标], [两枚火箭分批发射]),
  ([炸弹原型], 1, [原型被毁], [爆炸并波及相邻地块], [每保住一枚，声望 +1]),
  ([雷恩菲尔德炸弹], 4, [倒计时结束], [引爆炸弹，摧毁虫巢], [被毁后补投，倒计时延长 2 回合]),
)

// region facility-table
#import "src/table-des.typ": table-des
#{
  set text(size: 9.5pt)
  table-des(
    ([名称], [耐久/HP], [触发条件], [功能], [特殊说明]),
    facilities,
    widths: (31mm, 18mm, 30mm, 45mm, 1fr),
    inset: (x: 1.6mm, y: 1.95mm),
    column-fill: (auto, rgb("#fdf6e3"), none, none, none),
    column-format: ("耐久/HP": value => align(center, text(weight: 700, [#value]))),
  )
}
// endregion facility-table

#caption[
  #supplement-label[#text(weight: 600)[表 01]] #h(2mm) 电网建筑按格列出初始耐久，其他设施按单位列出初始 HP。奖励按单座计算。四邻格指上、下、左、右四格。
]

#pagebreak(weak: true)

=== 用 table-des 绘制设施表

`table-des` 依次接收表头和数据行。数组 `facilities` 中每行代表一种设施，按表头顺序填写五个值。用 `widths` 固定前四列的宽度，让末列占满剩余空间。`column-fill` 按列指定底色，`column-format` 按列名设置格式，让耐久列中的数字和“1 或 2”都加粗居中。

#compact-source("facility-table")

=== 虫族生命值

下表按普通型的基础生命值升序排列。两列均不计灵虫的生命值加成。

// region vek-hp
#table-des(
  ([虫种], [英文名], [普通型 HP], [Alpha HP], [攻击方式]),
  (
    ([跳虫],   [Leaper],    1, 3, [结网后刺击]),
    ([马蜂],   [Hornet],    2, 4, [向前突刺]),
    ([圣甲虫], [Scarab],    2, 4, [抛射炮弹]),
    ([蜘蛛],   [Spider],    2, 4, [投掷蛛卵]),
    ([岩虫],   [Digger],    2, 4, [筑起石墙后攻击邻格]),
    ([萤火虫], [Firefly],   3, 5, [直线发射弹丸]),
    ([蝎子],   [Scorpion],  3, 5, [结网后刺击]),
    ([螯虫],   [Crab],      3, 5, [抛射攻击两格]),
    ([蜈蚣],   [Centipede], 3, 5, [喷射酸液]),
    ([掘地虫], [Burrower],  3, 5, [横扫三格]),
    ([爆卵虫], [Blobber],   3, 4, [投掷延时爆炸物]),
    ([甲壳虫], [Beetle],    4, 5, [直线冲撞并推开目标]),
  ),
  widths: (24mm, 31mm, 27mm, 27mm, 1fr),
  column-fill: auto,
)
// endregion vek-hp

=== 转置后比较同一属性

设置 `transpose: true` 后，虫种移到顶部，原来的列底色随字段一起转为行底色。

// region compare-hp
#table-des(
  ([虫种], [普通型 HP], [Alpha HP]),
  (([跳虫], 1, 3), ([萤火虫], 3, 5), ([爆卵虫], 3, 4)),
  transpose: true, column-fill: auto,
)
// endregion compare-hp

#compact-source("compare-hp")
