// typst compile --root . examples/strength-density.typ build/strength-density.pdf
#import "../src/formula.typ": density-des
#import "../src/theme.typ": glacier-gray, ink, muted
#import "../manual.typ": strength-probability, strength-distributions

#set text(font: ("Times New Roman", "LXGW WenKai Lite"), lang: "zh", fill: ink)
#set page(fill: glacier-gray, margin: 15mm, width: auto, height: auto)
#set document(title: "Tifa · 等级与力量分布")

#let levels = range(1, strength-distributions.len() + 1)
#let levels-per-page = 11

// 每页保留所选等级的全部可达力量值，避免截断后重新归一化。
#let chart(levels, paged: false) = {
  let scores = levels.map(level => strength-distributions.at(level - 1).keys().map(int)).flatten()
  let strengths = range(calc.min(..scores), calc.max(..scores) + 1)
  let cell = if paged { calc.min(14mm, 217mm / strengths.len()) } else { 12mm }

  text(weight: 700, size: if paged { 17pt } else { 36pt })[
    Tifa 的力量分布 #h(4mm) #levels.first()–#levels.last() 级
  ]
  v(2mm)
  text(fill: muted, size: if paged { 10pt } else { 20pt })[
    每列合计 100%。各级随机整数独立且等概率取自 1 至 8。`<0.1%` 表示低于 0.1% 的非零概率。
  ]
  v(5mm)
  density-des(levels, strengths, strength-probability, x: [等级 $L$], y: [力量 $S$], cell: cell)
}

#if sys.inputs.at("format", default: "full") == "a4" {
  set page(paper: "a4", margin: 15mm)
  for start in range(0, levels.len(), step: levels-per-page) {
    pagebreak(weak: true)
    let end = calc.min(start + levels-per-page, levels.len())
    chart(levels.slice(start, end), paged: true)
  }
} else {
  chart(levels)
}
