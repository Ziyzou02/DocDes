// typst compile --root . tests/timeline.typ build/timeline-test.pdf
#import "../src/docdes.typ": docdes
#import "../src/timeline.typ": timeline, track, interval, guide-positions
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
#let contact = interval(5, 5, [], color: ":chapter-red")
#let hit = track([B], contact, (19, [受击硬直], rgb("#f2b62a")), note: auto)
#let guard = track([C], contact, (14, [防御硬直], ":amber"), note: auto)
#assert.eq((attack.next, hit.next, guard.next), (19, 25, 20))
#assert.eq(hit.note, [#25])
#assert.eq(hit.spans.last().first, 6)
#assert.eq(attack.spans.at(1).fill, contact.fill)
#timeline(30, attack, hit, guard, guide: (attack.next, hit.next, guard.next), ticks: 1)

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
#context {
  let figures = counter(figure.where(kind: image))
  assert.eq(figures.at(<fig:timeline>), (1,))
  assert.eq(figures.final(), (2,))
}
