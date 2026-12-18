#import "theme.typ": ink, muted, rule, klein-blue, preset-color, equation-number

// 两侧预留相同的编号空间。过宽时仅缩小公式，变量说明保持原字号。
#let numbered-formula(body, size) = layout(area => {
  set math.equation(numbering: none)
  let natural = measure(text(size, body)).width
  let margin = measure(text(size, [(00)])).width + 1.5mm
  let factor = calc.min(1, area.width / (natural + 2 * margin))
  set math.equation(numbering: equation-number)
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
#let check-axis(values, name, ordered: true) = {
  assert(type(values) == array and values.all(v => type(v) in (int, float)), message: name + "须为数值数组")
  assert(values.len() > 0, message: name + "不能为空")
  if not ordered { return }
  assert(values.len() >= 2, message: name + "至少需要两个数值")
  for i in range(1, values.len()) {
    assert(values.at(i) > values.at(i - 1), message: name + "须严格递增")
  }
}

// 整数指定相邻主刻度间的次刻度数。显式坐标中与主刻度重合的项自动略过。
#let minor-positions(ticks, minor) = {
  if type(minor) == array {
    assert(minor.all(v => ticks.first() <= v and v <= ticks.last()),
      message: "次刻度须在坐标轴范围内")
    return minor.dedup().filter(v => v not in ticks)
  }
  assert(type(minor) == int and minor >= 0, message: "次刻度须为非负整数或坐标数组")
  let positions = ()
  for i in range(1, ticks.len()) {
    let start = ticks.at(i - 1)
    let step = (ticks.at(i) - start) / (minor + 1)
    for j in range(1, minor + 1) { positions.push(start + j * step) }
  }
  positions
}

// 按数据跨度选择接近六个区间的 1、2、5 倍十进制步长。
#let tick-step(span) = {
  let target = span / 6
  let unit = calc.pow(10, calc.floor(calc.log(target)))
  (1, 2, 5, 10).find(n => n * unit >= target) * unit
}

// 十进制间隔按整数倍定位，避免出现 0.30000000000000004 或重复的端点。
#let tick-range(low, high, step) = {
  let unit = decimal(str(step))
  let first = calc.floor(decimal(str(low)) / unit)
  let last = calc.ceil(decimal(str(high)) / unit)
  range(first, last + 1).map(i => {
    let value = i * unit
    if value == calc.floor(value) { int(value) } else { float(value) }
  })
}

// 横轴保留采样端点，纵轴向外取整。截短的首尾区间仍沿用完整区间的次刻度间距。
#let plot-axis(values, horizontal: false, has-markers: false, label: [], position: ":center", ticks: auto, minor: 4) = {
  assert(position in (":center", ":end"), message: "坐标轴标题位置须为 \":center\" 或 \":end\"")
  let low = calc.min(..values)
  let high = calc.max(..values)
  let divisions = ticks
  if type(ticks) == array {
    check-axis(ticks, "主刻度")
    assert(ticks.first() <= low and high <= ticks.last(), message: "主刻度范围须覆盖全部数据")
  } else {
    assert(ticks == auto or (type(ticks) in (int, float) and ticks > 0),
      message: "ticks 须为 auto、正数间隔或递增的刻度数组")
    // 自动刻度下给标记留出边距，避免标记与边框重合。
    let padding = if has-markers and ticks == auto { (high - low) * 0.04 } else { 0 }
    if low == high {
      let pad = if ticks == auto { 1 } else { ticks }
      low -= pad
      high += pad
    }
    let step = if ticks == auto { tick-step(high - low) } else { ticks }
    divisions = tick-range(low - padding, high + padding, step)
    ticks = if horizontal and padding == 0 {
      (low, ..divisions.filter(t => low < t and t < high), high)
    } else { divisions }
  }
  let small = if type(minor) == array {
    minor-positions(ticks, minor)
  } else {
    minor-positions(divisions, minor).filter(t => ticks.first() < t and t < ticks.last())
  }
  (label: label, position: position, ticks: ticks, minor: small)
}

#let plot-colors = (klein-blue, rgb("#e0521d"), rgb("#008577"), rgb("#992a96"))
#let plot-styles = (":solid", ":dash", ":dashdot", ":dots")

// 单值统一应用，数组逐项对应，auto 按字典的插入顺序循环分配。
#let series-options(option, count, defaults, name) = {
  if option == auto { return range(count).map(i => defaults.at(calc.rem(i, defaults.len()))) }
  if type(option) != array { return (option,) * count }
  assert(option.len() == count, message: name + " 的元素数量须与数据组数一致")
  option
}

// marker-stroke 的长度指定标记整体尺寸，颜色和尺寸可分别省略。
#let marker-appearance(spec, series-color) = {
  let pen = if spec in (auto, ":auto") { stroke(series-color) }
    else if type(spec) == stroke { spec }
    else { stroke(preset-color(spec)) }
  let size = if pen.thickness == auto { 4.8pt } else { pen.thickness }
  let paint = if pen.paint == auto { series-color } else { pen.paint }
  assert(size > 0pt, message: "marker-stroke 的标记尺寸须为正长度")
  (paint, size)
}

// 内外路径反向闭合，保留透明中心，避免 PDF 渲染器分别取整四条细描边。
#let hollow-square(size, rim, paint) = {
  let inner = size - rim
  curve(
    curve.move((0pt, 0pt)), curve.line((size, 0pt)),
    curve.line((size, size)), curve.line((0pt, size)), curve.close(),
    curve.move((rim, rim)), curve.line((rim, inner)),
    curve.line((inner, inner)), curve.line((inner, rim)), curve.close(),
    fill: paint, stroke: none,
  )
}

// 正五角星的内外顶点交替排列，首个外顶点朝上。
#let star-vertices(radius) = {
  let ratio = (3 - calc.sqrt(5)) / 2
  range(10).map(i => {
    let angle = i * 36deg
    let r = if calc.even(i) { radius } else { radius * ratio }
    (radius + r * calc.sin(angle), radius - r * calc.cos(angle))
  })
}

#let plot-marker(shape, spec, series-color) = {
  if shape in (auto, ":auto", ":empty", none) { return (none, 0pt) }
  assert(type(shape) == str, message: "marker 须为标记名称或 auto")
  let kind = shape.trim("-fill", at: end, repeat: false)
  let solid = kind != shape
  let (paint, size) = marker-appearance(spec, series-color)

  // 描边中心向内收半个线宽，使空心与实心标记共用相同的外部尺寸。
  let rim = if solid { 0pt } else { 0.11 * size }
  let side = size - rim
  let fill = if solid { paint }
  let outline = if not solid { (paint: paint, thickness: rim, join: "round") }
  let symbol = if kind == ":circle" {
    circle(radius: side / 2, fill: fill, stroke: outline)
  } else if kind == ":tri" {
    let height = calc.sqrt(3) / 2 * side
    polygon((side / 2, 0pt), (side, height), (0pt, height), fill: fill, stroke: outline)
  } else if kind == ":star" {
    polygon(..star-vertices(side / 2), fill: fill, stroke: outline)
  } else if kind == ":square" {
    if solid { square(size: size, fill: paint, stroke: none) }
    else { hollow-square(size, rim, paint) }
  } else { panic("未知的数据点标记 " + repr(shape)) }
  (box(width: size, height: size, place(center + horizon, symbol)), size)
}

// 线型独立于采样点的连接方式。曲线和图例共用同一画笔。
#let plot-stroke(paint, style) = {
  let pen = (paint: paint, thickness: 1.45pt)
  if style == ":empty" { none }
  else if style in (":-", ":solid") { pen }
  else if style in (":--", ":dash") { (..pen, dash: (6pt, 3pt)) }
  else if style in (":-.", ":dashdot") { (..pen, cap: "round", dash: (5pt, 3.5pt, 0pt, 3.5pt)) }
  else if style in (":..", ":dots") { (..pen, cap: "round", dash: (0pt, 3.6pt)) }
  else { panic("未知的曲线线型 " + repr(style)) }
}

#let plot-lines(samples, data, color, style, marker, marker-stroke) = {
  let named = type(data) == dictionary
  let sources = if named { data.values() } else { (data,) }
  let labels = if named { data.keys() } else { (none,) }
  let count = sources.len()
  assert(count > 0, message: "至少需要一组数据")
  let colors = series-options(color, count, plot-colors, "color")
  let styles = series-options(style, count, plot-styles, "style")
  let markers = series-options(marker, count, (":empty",), "marker")
  let strokes = series-options(marker-stroke, count, (auto,), "marker-stroke")
  // 纯散点图按原始下标配对，允许单点、重复或无序的横坐标。
  check-axis(samples, "采样点", ordered: styles.any(s => s != ":empty"))
  sources.enumerate().map(((i, source)) => {
    let paint = preset-color(colors.at(i))
    let pen = plot-stroke(paint, styles.at(i))
    let (symbol, size) = plot-marker(markers.at(i), strokes.at(i), paint)
    let values = if type(source) == function { samples.map(source) } else { source }
    assert(type(values) == array and values.all(v => type(v) in (int, float)),
      message: "每组数据须提供数值数组或返回数值的函数")
    assert(values.len() == samples.len(), message: "每组数据的长度须与采样点数量一致")
    (values: values, label: labels.at(i), pen: pen, marker: symbol, size: size)
  })
}

// 图例与绘图区共用线型和标记，标记位于线段中央。
#let legend-sample(s) = {
  let width = calc.max(2 * text.size, s.size.to-absolute())
  box(width: width, height: s.size, {
    if s.pen != none { place(center + horizon, line(length: width, stroke: s.pen)) }
    if s.marker != none { place(center + horizon, s.marker) }
  })
}

// 线样和间距随字号变化，仅在空间不足时整体缩小图例。
#let plot-legend(entries, width, height, outside: false) = {
  let visible = entries.filter(s => s.pen != none or s.marker != none)
  if visible.len() == 0 { return none }
  let items = visible.map(s => grid(
    columns: (auto, auto), align: horizon, column-gutter: 0.6em,
    legend-sample(s),
    text(fill: ink, s.label),
  ))
  let body = if outside {
    grid(columns: (auto,) * items.len(), column-gutter: 1.5em, align: horizon, ..items)
  } else {
    let paper = if type(page.fill) == color { page.fill } else { white }
    box(fill: paper.transparentize(10%), inset: 0.3em, radius: 0.3em,
      stack(dir: ttb, spacing: 0.5em, ..items))
  }
  let natural = measure(body)
  if natural.width <= width and natural.height <= height { return body }
  let fit = calc.min(width / natural.width, height / natural.height) * 100%
  scale(x: fit, y: fit, reflow: true, box(width: natural.width, body))
}

// 阶梯线先水平延伸至下一个采样点的横坐标，再切换到新值。
#let plot-path(points, mode, pen) = {
  let segments = (curve.move(points.first()),)
  for i in range(1, points.len()) {
    let point = points.at(i)
    if mode == ":step" {
      segments.push(curve.line((point.first(), points.at(i - 1).last())))
    }
    segments.push(curve.line(point))
  }
  curve(..segments, stroke: pen)
}

#let plot-at(x, y, body) = place(top + left, dx: x, dy: y, body)

// 按当前字号测量轴标题和图例，确定坐标框、标题位置及整图高度。
#let plot-frame(area, size, x-axis, y-axis, lines, position) = {
  let (frame-width, height) = size
  let x-title = text(fill: ink, weight: 600, x-axis.label)
  let y-title = text(fill: ink, weight: 600, y-axis.label)
  let x-size = measure(x-title)
  let y-size = measure(y-title)
  let side = if y-axis.position == ":center" and y-size.width > 0pt {
    y-size.width + 3mm
  } else { 0pt }
  let left-space = side + calc.max(..y-axis.ticks.map(t => measure([#t]).width)) + 4mm
  let right-space = measure([#(x-axis.ticks.last())]).width / 2 + 1mm
  let available = area.width - left-space - right-space
  assert(available > 0pt, message: "绘图区宽度不足")
  let width = measure(block(width: frame-width), width: available).width
  assert(width > 0pt and width <= available, message: "坐标框宽度须为正值且不能超过可用宽度")
  let offset = (available - width) / 2
  let left-pad = offset + left-space
  let right-edge = left-pad + width

  let outside = position in (":outside", ":outside-bottom")
  let inset = calc.min(0.9 * text.size, width / 10, height / 10)
  let legend = if position != none {
    let margin = if outside { 0pt } else { 2 * inset }
    plot-legend(lines, width - margin, height - margin, outside: outside)
  }
  let bounds = measure(legend)
  let top-pad = if y-axis.position == ":end" { 8mm } else { 3mm }
  let legend-y = 0pt
  if position == ":outside" {
    // 纵轴标题在上端且与图例相交时，图例另占一行。
    if y-axis.position == ":end" and y-size.width > 0pt and (
      bounds.width + calc.max(y-size.width / 2, y-size.width - left-space) + 3mm > width
    ) { legend-y = y-size.height + 2mm }
    top-pad = calc.max(top-pad, legend-y + bounds.height + 4mm)
  }
  let bottom = top-pad + height
  let total = bottom + 14mm
  let legend-x = right-edge - bounds.width
  if position == ":outside-bottom" {
    legend-y = total + 1mm
    total = legend-y + bounds.height + 1mm
  } else if position != none and not outside {
    legend-x = if position.ends-with("left") { left-pad + inset } else { legend-x - inset }
    legend-y = if position.starts-with(":top") { top-pad + inset } else { bottom - inset - bounds.height }
  }

  let titles = {
    let title-x = if x-axis.position == ":center" {
      left-pad + (width - x-size.width) / 2
    } else { right-edge - x-size.width }
    plot-at(title-x, bottom + 9mm, x-title)
    if y-axis.position == ":center" {
      plot-at(offset, top-pad + (height - y-size.height) / 2, y-title)
    } else {
      plot-at(calc.max(offset, left-pad - y-size.width / 2), 0pt, y-title)
    }
  }
  (
    left: left-pad, right: right-edge, top: top-pad, bottom: bottom,
    width: width, height: height, total: total, titles: titles,
    legend: if position != none { plot-at(legend-x, legend-y, legend) },
  )
}

// 网格、刻度和曲线共用同一坐标变换。图例最后绘制，避免曲线覆盖文字。
#let draw-plot(frame, x-axis, y-axis, samples, lines, grid, mode) = {
  let left-pad = frame.left
  let right-edge = frame.right
  let top-pad = frame.top
  let bottom = frame.bottom
  let width = frame.width
  let height = frame.height
  let ratio(v, ticks) = (v - ticks.first()) / (ticks.last() - ticks.first())
  let px(x) = left-pad + width * ratio(x, x-axis.ticks)
  let py(y) = top-pad + height * (1 - ratio(y, y-axis.ticks))
  let segment(a, b, pen) = plot-at(0pt, 0pt, line(start: a, end: b, stroke: pen))
  let major = 1.6mm
  let minor = major / 2
  let grid-pen = 0.4pt + rule.lighten(26%)
  // 对边共享刻度位置，刻度朝内，数字仅排在左侧和下方。
  let x-tick(x, length, pen) = {
    let pos = px(x)
    segment((pos, bottom), (pos, bottom - length), pen)
    segment((pos, top-pad), (pos, top-pad + length), pen)
  }
  let y-tick(y, length, pen) = {
    let pos = py(y)
    segment((left-pad, pos), (left-pad + length, pos), pen)
    segment((right-edge, pos), (right-edge - length, pos), pen)
  }
  block(width: 100%, height: frame.total, breakable: false, {
    frame.titles
    // 网格只覆盖内部主刻度，边界由封闭外框单独绘制。
    if grid in (true, ":horizontal") {
      for y in y-axis.ticks.slice(1, -1) {
        segment((left-pad, py(y)), (right-edge, py(y)), grid-pen)
      }
    }
    if grid in (true, ":vertical") {
      for x in x-axis.ticks.slice(1, -1) {
        segment((px(x), top-pad), (px(x), bottom), grid-pen)
      }
    }
    plot-at(left-pad, top-pad, rect(width: width, height: height, stroke: 0.7pt + muted))
    for y in y-axis.minor { y-tick(y, minor, 0.45pt + muted) }
    for x in x-axis.minor { x-tick(x, minor, 0.45pt + muted) }
    for y in y-axis.ticks {
      let label = [#y]
      let bounds = measure(label)
      plot-at(left-pad - 3.3mm - bounds.width, py(y) - bounds.height / 2, label)
      y-tick(y, major, 0.6pt + muted)
    }
    for x in x-axis.ticks {
      let label = [#x]
      plot-at(px(x) - measure(label).width / 2, bottom + 3.2mm, label)
      x-tick(x, major, 0.6pt + muted)
    }

    for s in lines {
      // 连线与标记共用同一组坐标。阶梯线的拐点不属于采样点。
      let points = samples.zip(s.values).map(((x, y)) => (px(x), py(y)))
      if s.pen != none { plot-at(0pt, 0pt, plot-path(points, mode, s.pen)) }
      if s.marker != none {
        let radius = s.size / 2
        for (x, y) in points {
          plot-at(x - radius, y - radius, s.marker)
        }
      }
    }
    frame.legend
  })
}

/// 数据为数值数组、函数或以图例文字为键的字典。
#let plot-des(
  samples, data, x: (:), y: (:), color: auto, style: auto,
  marker: auto, marker-stroke: auto,
  legend: ":outside", size: auto, grid: true, mode: ":line",
) = {
  assert(legend in (
    ":top-left", ":top-right", ":bottom-left", ":bottom-right",
    ":outside", ":outside-bottom", none,
  ), message: "未知的图例位置")
  if size == auto { size = (100%, 70mm) }
  assert(type(size) == array and size.len() == 2, message: "size 须为 (宽度, 高度)")
  let (frame-width, height) = size
  assert(type(frame-width) in (length, ratio, relative) and type(height) == length,
    message: "坐标框宽度须为长度或百分比，高度须为长度")
  assert(height > 0pt, message: "绘图区高度须为正值")
  assert(grid in (true, false, ":horizontal", ":vertical"),
    message: "grid 须为布尔值、\":horizontal\" 或 \":vertical\"")
  assert(mode in (":line", ":step"), message: "mode 须为 \":line\" 或 \":step\"")
  assert(type(x) == dictionary and type(y) == dictionary, message: "x 和 y 须为坐标轴配置字典")
  let lines = plot-lines(samples, data, color, style, marker, marker-stroke)
  let has-markers = lines.any(s => s.marker != none)
  let x-axis = plot-axis(samples, horizontal: true, has-markers: has-markers, ..x)
  let y-axis = plot-axis(lines.map(s => s.values).flatten(), has-markers: has-markers, ..y)
  let position = if type(data) == dictionary { legend }

  // 先确定统一字号，再在相同的文字环境下测量刻度、标题与图例。
  block(width: 100%, breakable: false, layout(area => {
    let span = measure(block(width: frame-width), width: area.width).width
    let scale = calc.min(span / 145mm, height / 66mm)
    let font-size = 10pt * calc.clamp(calc.sqrt(calc.max(scale, 0)), 0.75, 1.2)
    set text(font-size, fill: muted, number-width: "tabular")
    set par(justify: false)
    context {
      let frame = plot-frame(area, (frame-width, height), x-axis, y-axis, lines, position)
      draw-plot(frame, x-axis, y-axis, samples, lines, grid, mode)
    }
  }))
}
