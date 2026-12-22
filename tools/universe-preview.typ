// Render the manual's live figures and frame data at README width.
#import "../lib.typ": ink, amber, rule, glacier-gray, timeline, density-des, map2d
#import "../manual.typ": (
  hunt-loop, combat-tree, attack, hit, guard, growth-plot, strength-probability,
  terrain, bay, mech, enemy, units,
)

#set page(width: 218mm, height: auto, margin: 7mm, fill: glacier-gray)
#set text(font: "Liberation Serif", lang: "en", fill: ink, size: 11.5pt)
#set par(leading: 0.59em)

#let heading(title) = grid(
  columns: (1.2mm, 1fr), column-gutter: 2.5mm, align: horizon,
  rect(width: 1.2mm, height: 5.2mm, fill: amber),
  text(size: 15pt, weight: "bold", title),
)

#let divider = grid.cell(colspan: 2, line(length: 100%, stroke: 0.55pt + rule))

#grid(
  columns: (1fr, 1fr), column-gutter: 8mm, row-gutter: 5mm,
  align: horizon,
  heading[Game loop], heading[Behavior tree],
  hunt-loop, combat-tree,
  divider,
  grid.cell(colspan: 2, heading[Frame timeline]),
  grid.cell(colspan: 2, timeline(
    30, attack, hit, guard, unit: [Frame], notes: [Ready], ticks: 1,
    height: 5mm, guide: (attack.next, hit.next, guard.next),
  )),
  divider,
  heading[Growth curves], heading[Density plot],
  growth-plot,
  density-des(
    range(89, 100), range(86, 97), strength-probability,
    x: [Level $L$], y: [Strength $S$], cell: 6.4mm,
  ),
)

#pagebreak()

#grid(
  columns: (1fr, 1fr), column-gutter: 7mm,
  map2d(terrain, bay, axes: false),
  map2d(terrain + ("A": mech, "V": enemy), bay, overlay: units, axes: false),
)
