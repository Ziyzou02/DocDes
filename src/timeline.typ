#import "theme.typ": ink, muted, rule, klein-blue, preset-color
#import "figure.typ": with-caption

#let default-color = ":klein-blue"

/// 起止位置均计入区间。单格事件的起点与终点相同。
#let interval(first, last, label, color: default-color) = {
  assert(type(first) == int and type(last) == int and first <= last,
    message: "interval 的起点和终点须为非递减的整数")
  (first: first, last: last, label: label, fill: preset-color(color))
}

// 固定区间保留原坐标，只有时长元组依赖上一段的终点。
#let resolve-span(item, cursor) = {
  if type(item) != array {
    assert(type(item) == dictionary and ("first", "last", "fill", "label").all(k => k in item),
      message: "track 的区间须为时长元组或 interval 的返回值")
    return item
  }
  assert(item.len() in (2, 3), message: "时长元组须为 (格数, 标签) 或 (格数, 标签, 颜色)")
  let length = item.first()
  assert(type(length) == int and length > 0, message: "区间格数须为正整数")
  interval(cursor, cursor + length - 1, item.at(1), color: item.at(2, default: default-color))
}

/// 按声明顺序定位，按起点排序后检查相邻区间。next 始终取最晚终点的下一格。
#let track(label, start: 1, note: [], ..items) = {
  assert(items.named() == (:), message: "track 的区间须按位置传入")
  assert(type(start) == int, message: "track 的 start 须为整数")

  let cursor = start
  let spans = ()
  for item in items.pos() {
    let span = resolve-span(item, cursor)
    spans.push(span)
    cursor = span.last + 1
  }
  spans = spans.sorted(key: s => s.first)
  for i in range(1, spans.len()) {
    assert(spans.at(i - 1).last < spans.at(i).first,
      message: "同一轨道的区间不能重叠")
  }

  let next = if spans.len() > 0 { spans.last().last + 1 }
  if note == auto { note = if next == none { [] } else { [#next] } }
  (label: label, spans: spans, next: next, note: note)
}

// 参考线与刻度高亮共用同一组格号。
#let guide-positions(guide, first, last) = {
  if guide == none { return () }
  let positions = if type(guide) == array { guide } else { (guide,) }
  for n in positions {
    assert(type(n) == int and first <= n and n <= last,
      message: "guide 的格号须为时间轴范围内的整数，收到 " + repr(n))
  }
  positions.dedup()
}

// 方格、刻度和区间文字使用同一格距，避免末端出现累计偏移。
#let track-body(row, first, count, pitch, height, empty) = {
  let colors = (empty,) * count
  let annotations = ()
  for span in row.spans {
    let offset = span.first - first
    let length = span.last - span.first + 1
    for i in range(offset, offset + length) { colors.at(i) = span.fill }
    if span.label != [] {
      let label = text(9pt, fill: ink, span.label)
      let available = length * pitch
      let ratio = calc.min(100%, available / calc.max(1pt, measure(label).width) * 100%)
      annotations.push(place(top + left, dx: offset * pitch, dy: height + 1.3mm,
        box(width: available, align(center, scale(x: ratio, y: ratio, reflow: true, label))),
      ))
    }
  }
  let gap = calc.min(0.55mm, pitch * 0.14)
  block(width: count * pitch, height: height + 5.5mm, {
    for item in annotations { item }
    for (i, fill) in colors.enumerate() {
      place(top + left, dx: pitch * i + gap / 2,
        rect(width: pitch - gap, height: height, fill: fill, stroke: none))
    }
  })
}

/// 正整数 N 简写为范围 (1, N)。guide 在一个或多个指定格的左边界绘制参考线。
#let timeline(
  bounds, unit: [], notes: [], ticks: auto, guide: none,
  height: 7mm, empty: rgb("#dce5eb"), caption: none, ..tracks,
) = {
  show: with-caption.with(caption)
  if type(bounds) == int { bounds = (1, bounds) }
  assert(type(bounds) == array and bounds.len() == 2 and bounds.all(n => type(n) == int)
    and bounds.first() <= bounds.last(), message: "时间轴范围须为正整数或整数闭区间 (起点, 终点)")
  let (first, last) = bounds
  let count = last - first + 1
  let rows = tracks.pos()
  assert(tracks.named() == (:) and rows.len() > 0, message: "时间轴至少需要一条轨道")
  assert(ticks in (auto, none) or (type(ticks) == int and ticks > 0),
    message: "ticks 须为 auto、none 或正整数")
  let guides = guide-positions(guide, first, last)
  assert(height > 0pt, message: "时间轴方格高度须为正值")
  for row in rows {
    assert(row.spans.all(s => first <= s.first and s.last <= last),
      message: "轨道区间超出时间轴范围")
  }

  let empty-fill = preset-color(empty)
  block(width: 100%, breakable: false, layout(area => {
    set par(justify: false, leading: 0pt)
    set text(size: 10.5pt, fill: ink, number-width: "tabular")

    // 两侧按最宽文字预留空间，剩余宽度由各格平分。
    let heading(body) = text(9pt, fill: muted, body)
    let name(body) = text(weight: 600, body)
    let note(body) = text(weight: 600, fill: klein-blue, body)
    let widest(items) = calc.max(..items.map(it => measure(it).width))
    let left-w = widest((heading(unit), ..rows.map(r => name(r.label)))) + 3mm
    let right-w = if notes == [] and rows.all(r => r.note == []) { 0pt }
      else { widest((heading(notes), ..rows.map(r => note(r.note)))) + 3mm }
    let width = area.width - left-w - right-w
    assert(width > 0pt, message: "时间轴的轨道名与备注超出版心宽度")
    let pitch = width / count
    let stride = if ticks == auto {
      let mark-w = widest((heading(str(first)), heading(str(last)))) + 0.8mm
      calc.max(1, calc.ceil(mark-w / pitch))
    } else { ticks }
    let rule-y = 5.5mm
    let step = height + 8.5mm
    let top-y = 9mm
    let total = top-y + rows.len() * step - 2mm
    let at(x, y, body) = place(top + left, dx: x, dy: y, body)
    let right-at(y, body) = place(top + right, dy: y, body)
    let middle(y, body) = y + (height - measure(body).height) / 2
    block(width: 100%, height: total, {
      at(0pt, 0pt, heading(unit))
      right-at(0pt, heading(notes))
      at(0pt, rule-y, line(length: 100%, stroke: 0.6pt + rule))
      if stride != none {
        for i in range(0, count, step: stride) {
          let n = first + i
          let strong = n in guides
          let tick = text(9pt, weight: if strong { 700 } else { 400 },
            fill: if strong { klein-blue } else { muted }, str(n))
          at(left-w + (i + 0.5) * pitch - measure(tick).width / 2, 0pt, tick)
        }
      }
      for (i, row) in rows.enumerate() {
        let y = top-y + i * step
        let label = name(row.label)
        let remark = note(row.note)
        at(0pt, middle(y, label), label)
        at(left-w, y, track-body(row, first, count, pitch, height, empty-fill))
        right-at(middle(y, remark), remark)
      }
      for n in guides {
        at(left-w + (n - first) * pitch, rule-y,
          line(start: (0pt, 0pt), end: (0pt, total - rule-y),
            stroke: (paint: klein-blue, thickness: 0.8pt, dash: (2pt, 1.5pt))))
      }
    })
  }))
}
