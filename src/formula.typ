#import "theme.typ": ink, muted, rule, klein-blue, amber, preset-color

// 两侧预留相同的编号空间。过宽时仅缩小公式，变量说明保持原字号。
#let numbered-formula(body, size) = layout(area => {
  set math.equation(numbering: none)
  let natural = measure(text(size, body)).width
  let margin = measure(text(size, [(00)])).width + 1.5mm
  let factor = calc.min(1, area.width / (natural + 2 * margin))
  set math.equation(numbering: "(1)")
  text(size * factor, fill: ink, body)
})

/// 公式正文使用 Typst 数学模式。每个符号与说明组成一对，按传入顺序排列。
#let formula(body, terms: (), columns: 3, size: 16pt) = block(
  width: 100%, breakable: false, above: 4mm, below: 4mm,
  stroke: (top: 0.6pt + rule, bottom: 0.6pt + rule),
  inset: (y: 4mm),
  {
    numbered-formula(body, size)
    if terms.len() > 0 {
      v(3mm)
      set par(justify: false, leading: 0.45em)
      grid(
        columns: (1fr,) * calc.min(columns, terms.len()), gutter: 3mm,
        ..terms.map(((symbol, description)) => grid(
          columns: (auto, 1fr), column-gutter: 2mm, align: horizon,
          text(12pt, fill: klein-blue, symbol), text(10pt, fill: muted, description),
        )),
      )
    }
  },
)

// 刻度首尾决定显示范围。显式检查范围，避免采样点越过坐标轴。
#let check-axis(values, name) = {
  assert(values.len() >= 2, message: name + "至少需要两个数值")
  for i in range(1, values.len()) {
    assert(values.at(i) > values.at(i - 1), message: name + "须严格递增")
  }
}

// 阶梯线先水平延伸至下一个采样点的横坐标，再切换到新值。
#let plot-path(points, mode, color) = {
  let segments = (curve.move(points.first()),)
  for i in range(1, points.len()) {
    let point = points.at(i)
    if mode == ":step" {
      segments.push(curve.line((point.first(), points.at(i - 1).last())))
    }
    segments.push(curve.line(point))
  }
  curve(..segments, stroke: 1.45pt + color)
}

/// 多组数据共享横坐标，图例沿用各条曲线的颜色。
#let series-plot(
  samples, series, x-ticks: auto, y-ticks: auto, x-label: [], y-label: [],
  mode: ":line", height: 70mm,
) = {
  assert(mode in (":line", ":step"), message: "mode 须为 \":line\" 或 \":step\"")
  assert(height > 0pt, message: "绘图区高度须为正值")
  check-axis(samples, "采样点")
  assert(series.len() > 0, message: "至少需要一组数据")
  let lines = series.map(s => {
    assert(s.values.len() == samples.len(), message: "每组数据的长度须与采样点数量一致")
    let marks = s.at("marks", default: ())
    assert(marks.all(x => x in samples), message: "标记位置须为已有采样点")
    (
      values: s.values, marks: marks, label: s.at("label", default: none),
      color: preset-color(s.color), accent: preset-color(s.at("highlight", default: amber)),
    )
  })
  let values = lines.map(s => s.values).flatten()
  if x-ticks == auto { x-ticks = (samples.first(), samples.last()) }
  if y-ticks == auto {
    let low = calc.min(..values)
    let high = calc.max(..values)
    y-ticks = if low == high { (low - 1, high + 1) } else { (low, high) }
  }
  check-axis(x-ticks, "横轴刻度")
  check-axis(y-ticks, "纵轴刻度")
  assert(samples.first() >= x-ticks.first() and samples.last() <= x-ticks.last(),
    message: "横轴刻度范围须覆盖全部采样点")
  assert(values.all(y => y-ticks.first() <= y and y <= y-ticks.last()),
    message: "纵轴刻度范围须覆盖全部函数值")

  set text(10pt, fill: muted, number-width: "tabular")
  set par(justify: false)
  block(width: 100%, breakable: false, layout(area => {
    let top-pad = 8mm
    let left-pad = calc.max(..y-ticks.map(t => measure([#t]).width)) + 4mm
    let width = area.width - left-pad - measure([#(x-ticks.last())]).width / 2 - 1mm
    assert(width > 0pt, message: "绘图区宽度不足")
    let bottom = top-pad + height

    let ratio(v, ticks) = (v - ticks.first()) / (ticks.last() - ticks.first())
    let px(x) = left-pad + width * ratio(x, x-ticks)
    let py(y) = top-pad + height * (1 - ratio(y, y-ticks))
    let at(x, y, body) = place(top + left, dx: x, dy: y, body)
    let segment(a, b, pen) = at(0pt, 0pt, line(start: a, end: b, stroke: pen))
    let legend = lines.filter(s => s.label != none)
    block(width: 100%, height: bottom + 14mm, breakable: false, {
      at(0pt, 0pt, text(fill: ink, weight: 600, y-label))
      if legend.len() > 0 {
        place(top + right, grid(
          columns: (auto,) * legend.len(), column-gutter: 6mm,
          ..legend.map(s => grid(
            columns: (8mm, auto), align: horizon, column-gutter: 1.5mm,
            line(length: 8mm, stroke: 1.6pt + s.color), text(fill: ink, s.label),
          )),
        ))
      }
      at(left-pad + (width - measure(x-label).width) / 2, bottom + 9mm, x-label)
      for y in y-ticks {
        let label = [#y]
        let bounds = measure(label)
        at(left-pad - 3mm - bounds.width, py(y) - bounds.height / 2, label)
        segment((left-pad, py(y)), (left-pad + width, py(y)), 0.55pt + rule)
      }
      for x in x-ticks {
        let label = [#x]
        at(px(x) - measure(label).width / 2, bottom + 2.5mm, label)
        segment((px(x), bottom), (px(x), bottom + 1mm), 0.6pt + muted)
      }
      segment((left-pad, bottom), (left-pad + width, bottom), 0.7pt + muted)
      segment((left-pad, bottom), (left-pad, top-pad), 0.7pt + muted)

      for s in lines {
        let points = samples.zip(s.values).map(((x, y)) => (px(x), py(y)))
        at(0pt, 0pt, plot-path(points, mode, s.color))
        for x in s.marks {
          let index = samples.position(v => v == x)
          let y = s.values.at(index)
          let (cx, cy) = points.at(index)
          segment((cx, cy), (cx, bottom), (paint: s.accent, thickness: 0.7pt, dash: "dashed"))
          at(cx - 1.4mm, cy - 1.4mm, circle(radius: 1.4mm, fill: s.accent, stroke: none))
          let label = text(11pt, weight: 700, fill: ink)[(#x, #y)]
          let bounds = measure(label)
          let dx = calc.max(left-pad, calc.min(cx - bounds.width / 2, area.width - bounds.width))
          at(dx, cy - 3mm - bounds.height, label)
        }
      }
    })
  }))
}

/// 按给定横坐标依次计算函数值。阶梯线在后一采样点处跳变。
#let function-plot(
  f, samples, x-ticks: auto, y-ticks: auto, x-label: [], y-label: [],
  mode: ":line", marks: (), color: klein-blue, highlight: amber, height: 70mm,
) = series-plot(
  samples, ((values: samples.map(f), color: color, marks: marks, highlight: highlight),),
  x-ticks: x-ticks, y-ticks: y-ticks, x-label: x-label, y-label: y-label,
  mode: mode, height: height,
)
