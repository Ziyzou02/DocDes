// 默认导出整幅图。--input format=a4 分页，--input format=band 导出分布带。
#import "../src/formula.typ": density-des
#import "../src/theme.typ": glacier-gray, ink, muted
#import "../manual.typ": levels, strength-values, strength-probability, strength-band

#set text(font: ("Times New Roman", "LXGW WenKai Lite"), lang: "zh", fill: ink)
#set page(fill: glacier-gray, margin: 15mm, width: auto, height: auto)
#set document(title: "Tifa · 等级与力量分布")

// 每页保留所选等级的全部可达力量值，避免截断后重新归一化。
#let chart(levels, paged: false) = {
  let scores = strength-values(levels)
  let cell = if paged { calc.min(14mm, 217mm / scores.len()) } else { 12mm }

  text(weight: 700, size: if paged { 17pt } else { 36pt })[
    Tifa 的力量分布 #h(4mm) #levels.first()–#levels.last() 级
  ]
  v(2mm)
  text(fill: muted, size: if paged { 10pt } else { 20pt })[
    每列合计 100%。各级随机整数独立且等概率取自 1 至 8。`<0.1%` 表示低于 0.1% 的非零概率。
  ]
  v(5mm)
  density-des(levels, scores, strength-probability, x: [等级 $L$], y: [力量 $S$], cell: cell)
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
