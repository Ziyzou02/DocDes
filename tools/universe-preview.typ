// Render the manual's live figures and frame data at README width.
#import "../lib.typ": ink, muted, amber, rule, glacier-gray, timeline, map2d
#import "../manual.en.typ": (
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

// Each column spans the full probability distribution for one level.
#let probability-block = {
  let levels = range(89, 100)
  let strengths = range(86, 97)
  let colors = (
    "25184f", "392984", "3048ad", "2867bb", "1686aa", "19a89d",
    "91d5be", "f9d675", "f6a052", "dc583c", "a82649",
  ).map(rgb)
  let height = 58mm
  let column(level) = {
    let weights = strengths.map(s => strength-probability(level, s))
    assert(calc.abs(weights.sum() - 1) < 1e-12)
    stack(dir: btt, ..weights.enumerate().map(((i, p)) => {
      rect(width: 100%, height: height * p, fill: colors.at(i), stroke: none, inset: 0pt,
        if p >= 0.10 {
          align(center + horizon, text(7pt, fill: if i in (5, 6, 7, 8) { ink } else { white },
            str(int(calc.round(100 * p))) + "%"))
        })
    }))
  }
  set text(size: 9pt, fill: muted, number-width: "tabular")
  let title(body) = text(10pt, weight: "bold", fill: ink, body)
  let ticks = range(0, 101, step: 20)
  grid(
    columns: (15mm, ..(1fr,) * levels.len()), column-gutter: 0.5mm, row-gutter: 1.6mm,
    align: center + horizon,
    pad(bottom: 2mm, title[Strength]),
    ..strengths.enumerate().map(((i, s)) => pad(bottom: 2mm, stack(dir: ttb, spacing: 0.7mm,
      [#s], rect(width: 100%, height: 2mm, fill: colors.at(i), stroke: none)))),
    block(width: 100%, height: height, {
      for t in ticks {
        place(right + top, dx: -1mm, dy: (100 - t) / 100 * height - 1.1mm, [#t%])
      }
      place(left + horizon, dx: 1.7mm, rotate(-90deg, reflow: true, title[Probability]))
    }),
    ..levels.map(column),
    [], ..levels.map(l => [#l]),
    [], grid.cell(colspan: levels.len(), title[Level]),
  )
}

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
  heading[Growth curves], heading[Density block],
  growth-plot, probability-block,
)

#pagebreak()

#grid(
  columns: (1fr, 1fr), column-gutter: 8mm, row-gutter: 3mm,
  heading[Terrain], heading[Unit overlay],
  map2d(terrain, bay,
    legend: (".": [Plain], "~": [Water], "F": [Forest], "M": [Mountain]),
  ),
  map2d(terrain + ("A": mech, "V": enemy), bay,
    overlay: units, legend: ("A": [Mech], "V": [Vek], "C": [Building]),
  ),
)
