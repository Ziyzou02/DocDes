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
// 直接展示正文里的示例源码，避免维护两份调用。
#let show-source(name) = {
  let sample = read("manual.typ").replace("\r\n", "\n").split("// region " + name + "\n").at(1)
  raw(sample.split("// endregion " + name).first().trim(), lang: "typ", block: true)
}
#show-source("hunt-loop")

试着删去最后一行 `branch(...)`，图中就只剩下大循环。调换两个 `node` 的位置，可以改变玩家行动的先后顺序。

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

#eyebrow[NERGIGANTE  /  近身选招]

图 02 中，起身只恢复行动能力。每次选招时，AI 都会检查怒态。怒气积累达标后采用发怒策略，怒态结束后再恢复普通策略。

#diagram[03][近身选招的策划示例。蓝色代表普通状态，红色代表发怒状态。虚线表示猎人已脱离追击范围。][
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
  columns: (1fr, 1fr), column-gutter: 9mm,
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
    sequence([普通调整], condition[未发怒], action[转向猎人]),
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
