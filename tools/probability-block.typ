#import "../lib.typ": ink, muted
#import "../manual.typ": strength-probability

// Each column spans the full probability distribution for one level.
#let probability-block() = {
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
