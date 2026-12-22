// The default view covers all levels. Use format=a4 for pages or format=band for a heatmap.
#import "../lib.typ": density-des, heatmap-des, glacier-gray, ink, muted
#import "../src/formula.typ": density-colors
#import "../src/theme.typ": fonts
#import "../manual.typ": levels, strength-distributions, strength-probability

#set text(font: (fonts.en, fonts.zh), lang: "en", fill: ink)
#set page(fill: glacier-gray, margin: 15mm, width: auto, height: auto)
#set document(title: "Tifa · Strength by level")

// Include the full support of each distribution before normalizing the columns.
#let strength-values(levels) = {
  let scores = levels.map(L => strength-distributions.at(L - 1).keys()).flatten().map(int)
  range(calc.min(..scores), calc.max(..scores) + 1)
}

#let strength-band = {
  let band-levels = range(40, 71)
  let scores = strength-values(band-levels)
  let bounds(values) = (values.first(), values.last())
  let cell = 3.7mm
  heatmap-des(
    bounds(band-levels), bounds(scores), (L, S) => 100 * strength-probability(L, S),
    x: (label: [Level $L$], ticks: 5),
    y: (label: [Strength $S$], ticks: 5),
    size: (band-levels.len() * cell, scores.len() * cell),
    color: density-colors,
    colorbar: (label: [Probability (%)], range: (0, 40), ticks: 5),
  )
}

#let chart(levels, paged: false) = {
  let scores = strength-values(levels)
  let cell = if paged { calc.min(14mm, 217mm / scores.len()) } else { 12mm }

  text(weight: 700, size: if paged { 17pt } else { 36pt })[
    Tifa’s Strength #h(4mm) Levels #levels.first()–#levels.last()
  ]
  v(2mm)
  text(fill: muted, size: if paged { 10pt } else { 20pt })[
    Each column totals 100%. Levels use independent uniform draws from 1 to 8. `<0.1%` marks a nonzero probability below 0.1%.
  ]
  v(5mm)
  density-des(levels, scores, strength-probability, x: [Level $L$], y: [Strength $S$], cell: cell)
}

#let format = sys.inputs.at("format", default: "full")
#if format == "band" {
  set page(width: 178mm, height: auto, margin: 6mm)
  strength-band
} else if format == "a4" {
  set page(paper: "a4", margin: 15mm)
  let levels-per-page = 11
  for start in range(0, levels.len(), step: levels-per-page) {
    pagebreak(weak: true)
    let end = calc.min(start + levels-per-page, levels.len())
    chart(levels.slice(start, end), paged: true)
  }
} else {
  chart(levels)
}
