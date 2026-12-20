// typst compile --root . tests/timeline.typ build/timeline-test.pdf
#import "../src/docdes.typ": docdes
#import "../src/timeline.typ": timeline, track, interval, event, layers, event-marker
#import "../src/formula.typ": plot-lines
#import "../src/marker.typ": marker-appearance, plot-marker
#import "../src/timeline.typ": guide-positions, regular-ticks, axis-marks
#show: docdes.with()

// 负起点、乱序、相邻区间、单格事件和跨轨复用。
#let pulse = interval(0, 0, [], color: ":chapter-red")
#let upper = track([A], interval(1, 3, [结束]), pulse, interval(-3, -1, [准备]))
#assert.eq(upper.spans.map(s => (s.first, s.last)), ((-3, -1), (0, 0), (1, 3)))
#assert.eq(upper.next, 4)
#assert.eq(upper.note, [])
#assert.eq(track([空], note: auto).note, [])
#assert.eq(track([空]).next, none)

// 连续时长、非默认起点、固定位置与后续时长共用同一坐标。
#let relative = track([A], start: -3, (3, [准备]), pulse, (3, [结束]))
#assert.eq(relative.spans, upper.spans)

// 固定区间先于已声明的时长段时，后续时长仍紧接该固定区间。
#let mixed = track([A], start: 6, (2, [结束]), pulse, (3, [准备]))
#assert.eq(mixed.spans.map(s => (s.first, s.last)), ((0, 0), (1, 3), (6, 7)))
#assert.eq(mixed.next, 8)

// 单条与多条参考线共用格号校验，重复位置仅保留一次。
#assert.eq(guide-positions(none, -3, 3), ())
#assert.eq(guide-positions((), -3, 3), ())
#assert.eq(guide-positions(0, -3, 3), (0,))
#assert.eq(guide-positions((3, -3, 0, 3), -3, 3), (3, -3, 0))

// 三条轨道分别生成末格之后的编号，备注与参考线直接复用。
#let attack = track([A], (4, [前摇]), (4, [判定], ":chapter-red"), (10, [收招]), note: auto)
#let contact = event(5, [])
#let hit = track([B], contact, (19, [受击硬直], rgb("#f2b62a")), note: auto)
#let guard = track([C], contact, (14, [防御硬直], ":amber"), note: auto)
#assert.eq((attack.next, hit.next, guard.next), (19, 25, 20))
#assert.eq(hit.note, [#25])
#assert.eq(hit.spans.last().first, 6)
#assert.eq(attack.spans.at(1).fill, contact.fill)
#timeline(30, mode: ":discrete", attack, hit, guard,
  guide: (attack.next, hit.next, guard.next), ticks: 1,
)

#timeline(
  (-3, 3), upper, track([B], pulse, note: [0]),
  unit: [帧], notes: [起点], ticks: 2, guide: 0, caption: [多轨对齐],
) <fig:timeline>

// 单点范围和关闭刻度的空轨道不占用图号。
#timeline((0, 0), track([C], pulse), guide: 0)
#timeline((1, 5), track([D]), ticks: none, guide: (), height: 4mm, empty: ":rule")

// 乱序、重复格号、负数与首尾边界。隐藏刻度时仍绘制参考线。
#timeline((-3, 3), upper, guide: (3, -3, 0, 3), ticks: none)

// 窄版面按可用宽度选择刻度间隔。
#block(width: 75mm)[
  #timeline((1, 100), track([E], interval(10, 90, [区间])), caption: [])
]

@fig:timeline
#pagebreak()

#assert.eq(guide-positions((0.5, 0.5, 0), -0.25, 1.25, continuous: true), (0.5, 0))

// 共用端点的持续段同层排列，相交段另起一层。事件不占时长。
#let sample = track([技能],
  interval(0.5, 1.25, [恢复]),
  interval(-0.25, 0.5, [准备]),
  interval(0.25, 0.75, [并发], color: ":amber"),
  event(0.5, [释放]), event(-0.25, [起点]), event(1.25, [终点]),
)
#let stacked = layers(sample)
#assert.eq(stacked.levels, 2)
#assert.eq(stacked.bars.map(b => b.level), (0, 1, 0))
#assert.eq(stacked.points.map(p => p.first), (-0.25, 0.5, 1.25))
#assert(stacked.points.all(p => p.first == p.last))
#assert.eq(stacked.bars.map(b => b.last - b.first), (0.75, 0.5, 0.75))
#assert.eq(layers(track([相邻], interval(0, 1, []), interval(1, 2, []))).levels, 1)
#timeline(
  (-0.25, 1.25), mode: ":continuous", sample, track([空轨道]), unit: [s], ticks: 0.25,
  guide: (0.5, 0.5, 0), caption: [连续区间与事件],
) <fig:continuous>

#timeline(1000, mode: ":continuous", track([区间], interval(0, 1000, [])), guide: 400, ticks: none)
#block(width: 80mm)[
  #timeline(2.5, mode: ":continuous", height: 5mm, unit: [s], guide: (),
    track([事件], event(1, [相邻事件甲]), event(1.1, [相邻事件乙])),
    caption: [],
  )
]

// 长时间范围与密集刻度不改变事件坐标，首尾事件标签限制在绘图区内。
#block(width: 65mm)[
  #timeline(60000, mode: ":continuous", ticks: 0.5,
    track([边界], event(0, [开始]), event(60000, [结束])),
  )
]

// 同一轨道分别按格号与时间定位。事件只在离散模式占一格。
#let shared = track([共用], (2, [准备]), event(3, [命中]), (2, [恢复]), note: auto)
#let endpoints(items) = items.map(s => (s.first, s.last))
#assert.eq(endpoints(shared.spans), ((1, 2), (3, 3), (4, 5)))
#assert.eq(endpoints(shared.segments), ((0, 2), (3, 3), (3, 5)))
#assert.eq((shared.next, shared.end), (6, 5))
#assert.eq((shared.note, layers(shared).note), ([#6], [#5]))
#assert.eq(track([空], note: auto).end, none)
#assert.eq(track([嵌套], interval(0, 5, []), event(1, [])).end, 5)
#let fractional = track([小数], start: -0.5, (0.25, []), (0.5, []))
#assert.eq(endpoints(fractional.segments), ((-0.5, -0.25), (-0.25, 0.25)))
#assert.eq(fractional.spans, none)
#let tenths = track([小数边界], (0.1, []), (0.2, []))
#assert.eq(tenths.end, 0.3)
#assert.eq(guide-positions(tenths.end, 0, 0.3, continuous: true), (0.3,))
#for mode in (":discrete", ":continuous") {
  timeline(6, shared, mode: mode, notes: [备注], guide: 3, empty: ":rule")
}

// 事件与曲线共用标记。形状、颜色和尺寸不改变事件坐标或时长。
#assert.eq(marker-appearance(auto, red), (red, 4.8pt))
#assert.eq(marker-appearance(blue, red, default-size: 9pt), (blue, 9pt))
#assert.eq(marker-appearance(7pt, red), (red, 7pt))
#assert.eq(marker-appearance(blue + 8pt, red), (blue, 8pt))
#assert.eq(event-marker(event(0, []), 6mm).last(), 3.1mm)
#assert.eq(event-marker(event(0, []), 6mm, pitch: 3mm).last(), 2mm)
#assert.eq(event-marker(event(0, [], marker-stroke: 8pt), 6mm, pitch: 3mm).last(), 8pt)
#assert.eq(event-marker(event(0, [], marker: ":empty"), 6mm), (none, 0pt))
#assert.eq(event-marker(event(0, [], marker-stroke: ":transparent"), 6mm), (none, 0pt))
#assert.eq(event-marker(interval(1, 1, []), 3mm).last(), 2mm)
#let diamonds = plot-lines((1, 2), (2, 3), red, ":-", ":diamond-fill", 9pt).first()
#assert.eq(event-marker(event(0, [], color: red, marker-stroke: 9pt), 6mm),
  (diamonds.marker, diamonds.size))
#let symbols = track([标记],
  event(1, [圆形], marker: ":circle", color: ":accent"),
  event(2, [三角形], marker: ":tri-fill", marker-stroke: orange + 11pt),
  event(3, [五角星], marker: ":star", marker-stroke: 13pt),
  event(4, [方形], marker: ":square-fill", marker-stroke: blue),
  event(5, [菱形], marker: ":diamond", marker-stroke: ":amber"),
  event(6, [仅文字], marker: ":empty"),
)
#assert.eq(symbols.next, 7)
#assert.eq(symbols.end, 6)
#assert.eq(layers(symbols).bars, ())
#assert.eq(event-marker(symbols.segments.at(1), 6mm), plot-marker(":tri-fill", orange + 11pt, red))
#for mode in (":discrete", ":continuous") {
  timeline(6, symbols, mode: mode)
}

@fig:continuous
#context {
  // 端点由坐标轴单独绘制。密集刻度抽取后仍为原间隔的整数倍。
  assert.eq(regular-ticks(0, 1, 0.25, 120mm), (0.25, 0.5, 0.75))
  let dense = regular-ticks(0, 60000, 0.5, 60mm)
  assert(dense.len() > 0 and dense.len() < 20)
  assert(dense.all(t => calc.rem(t, 0.5) == 0))
  let x(t) = t * 100mm
  assert.eq(axis-marks(0, 1, none, (0.5,), x), ())
  let marks = axis-marks(0, 1, 0.25, (0.5,), x)
  assert.eq(marks.filter(m => m.strong).map(m => m.x), (50mm,))

  // 两种模式共用图号，显式空图注同样计数。
  let figures = counter(figure.where(kind: image))
  assert.eq(figures.at(<fig:timeline>), (1,))
  assert.eq(figures.at(<fig:continuous>), (3,))
  assert.eq(figures.final(), (4,))
}
