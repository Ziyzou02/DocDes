// Render the manual's live figures and frame data at README width.
#import "../lib.typ": ink, amber, rule, glacier-gray, timeline, heatmap-des
#import "../manual.en.typ": hunt-loop, combat-tree, attack, hit, guard, growth-plot, attacks, base-damage

#set page(width: 218mm, height: auto, margin: 7mm, fill: glacier-gray)
#set text(font: "Liberation Serif", lang: "en", fill: ink, size: 11.5pt)
#set par(leading: 0.59em)

#let heading(title) = grid(
  columns: (1.2mm, 1fr), column-gutter: 2.5mm, align: horizon,
  rect(width: 1.2mm, height: 5.2mm, fill: amber),
  text(size: 15pt, weight: "bold", title),
)

#grid(
  columns: (1fr, 1fr), column-gutter: 8mm, row-gutter: 5mm,
  align: horizon,
  heading[Game loop], heading[Behavior tree],
  hunt-loop, combat-tree,
  grid.cell(colspan: 2, line(length: 100%, stroke: 0.55pt + rule)),
  grid.cell(colspan: 2, heading[Frame timeline]),
  grid.cell(colspan: 2, timeline(
    30, attack, hit, guard, unit: [Frame], notes: [Ready], ticks: 1,
    height: 5mm, guide: (attack.next, hit.next, guard.next),
  )),
  grid.cell(colspan: 2, line(length: 100%, stroke: 0.55pt + rule)),
  heading[Growth curves], heading[Damage heatmap],
  growth-plot,
  // Fewer ticks keep the endpoint labels distinct at half the manual's width.
  heatmap-des(
    attacks, (1, 99), base-damage, size: (100%, 66mm),
    x: (label: [Attack], ticks: 50), y: (label: [Level], ticks: 20),
    color: ":docdes", norm: ":log",
    colorbar: (ticks: (20, 50, 100, 200, 500, 1000, 2000, 6000),),
  ),
)
