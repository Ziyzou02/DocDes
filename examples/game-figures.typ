#import "../src/theme.typ": ink, accent, mist, muted, rule

#let gold = rgb("#ffc367")
#let amber = rgb("#95530a")
#let coral = rgb("#b33c26")
#let jade = rgb("#83e2c5")
#let night = rgb("#102d39")
#let foam = rgb("#e5f4ee")
#let sand = rgb("#fff1d6")

// Geometry scales from a width of 1000 units. Labels inherit the document fonts.
#let drawing(height, draw, fill: mist) = layout(size => {
  let u = size.width / 1000
  let at(x, y, body) = place(top + left, dx: x * u, dy: y * u, body)
  let panel(x, y, w, h, body: [], bg: none, color: ink, font: 10pt, edge: none, radius: 0) = {
    at(x, y, block(
      width: w * u, height: h * u, fill: bg, radius: radius * u,
      stroke: edge, inset: 0pt,
      align(center + horizon, text(font, weight: 500, fill: color, body)),
    ))
  }
  let path(points, color: muted, weight: 3, arrow: true, dashed: false) = {
    let pt(p) = (p.at(0) * u, p.at(1) * u)
    let stroke = (paint: color, thickness: weight * u, cap: "round")
    if dashed { stroke.insert("dash", "dashed") }
    for pair in points.windows(2) {
      at(0, 0, line(start: pt(pair.first()), end: pt(pair.last()), stroke: stroke))
    }
    if arrow {
      let (x, y) = points.last()
      let (px, py) = points.at(-2)
      let norm = calc.sqrt((x - px) * (x - px) + (y - py) * (y - py))
      let (dx, dy) = ((x - px) / norm, (y - py) / norm)
      at(0, 0, polygon(
        pt((x, y)), pt((x - 16 * dx + 8 * dy, y - 16 * dy - 8 * dx)),
        pt((x - 16 * dx - 8 * dy, y - 16 * dy + 8 * dx)), fill: color,
      ))
    }
  }
  set par(justify: false, leading: 0.45em)
  block(width: 100%, height: height * u, fill: fill, breakable: false,
    draw(panel, path, at, u))
})

#let loop-chart() = drawing(342, (panel, path, at, u) => {
  for (i, label) in ([Watch patrol], [Distract], [Cross bridge], [Grab core]).enumerate() {
    let x = 38 + i * 252
    panel(x, 55, 168, 78, body: label, bg: if i == 3 { jade } else { white }, radius: 7)
    if i < 3 { path(((x + 168, 94), (x + 246, 94)), color: jade, weight: 4) }
  }
  path(((626, 133), (626, 240), (460, 240)), color: gold)
  panel(637, 163, 311, 45, body: [Spotted, take cover], color: gold, font: 9pt)
  panel(290, 204, 166, 72, body: [Evade], bg: gold, radius: 7)
  path(((290, 240), (122, 240), (122, 139)), color: gold)
  panel(131, 264, 166, 44, body: [Reassess], color: gold, font: 9pt)
}, fill: night)

// Coordinates refer to tile centers, starting at the upper left.
#let bridge-map() = drawing(494, (panel, path, at, u) => {
  let point(x, y) = (20 + 60 * x, 12 + 60 * y)
  for x in range(1, 16) {
    panel(60 * x - 10, 0, 60, 42, body: str(x), color: muted, font: 8pt)
    for y in range(1, 8) {
      if x == 1 { panel(0, 60 * y - 18, 50, 60, body: str(y), color: muted, font: 8pt) }
      let canal = 6 <= x and x <= 10
      let water = canal and y != 4
      let tile = if water { rgb("#235263") } else if canal { rgb("#f6dfb6") } else { rgb("#d7e7df") }
      panel(x * 60 - 10, y * 60 - 18, 60, 60, bg: tile, edge: 0.35pt + white)
      if water and calc.rem(x + y, 3) == 0 {
        let (cx, cy) = point(x, y)
        path(((cx - 13, cy), (cx + 13, cy)), color: rgb("#549499"), arrow: false)
      }
    }
  }
  for (x, y) in ((4, 4), (2, 2), (12, 2), (13, 5), (3, 6)) {
    let (cx, cy) = point(x, y)
    panel(cx - 26, cy - 26, 52, 52, bg: ink)
    for d in (-1, 1) {
      path(((cx - 18, cy - d * 18), (cx + 18, cy + d * 18)), color: muted, arrow: false)
    }
  }
  path(((140, 252), (200, 252), (200, 192), (320, 192), (320, 252), (826, 252)), color: accent, weight: 7)
  path(((200, 252), (320, 432)), color: coral, dashed: true, weight: 4)
  path(((500, 267), (335, 267), (335, 405)), color: amber, weight: 5, dashed: true)
  for (x, y, name, color) in (
    (2, 4, "S", accent), (3, 4, "A", accent), (5, 7, "B", coral),
    (8, 4, "H", amber), (11, 4, "K", accent), (14, 4, "E", accent),
  ) {
    let (cx, cy) = point(x, y)
    panel(cx - 23, cy - 23, 46, 46, body: name, bg: color, color: white, radius: 23, edge: 0.8pt + white)
  }
})

// Both tracks share a clock. One cell represents one sample.
#let samples() = drawing(301, (panel, path, at, u) => {
  for i in range(12) {
    let x = 188 + 64 * i
    panel(x, 25, 55, 41, body: str(i + 1), color: muted, font: 8.5pt)
    let seen = i != 3
    let count = if i < 3 { i + 1 } else { i - 3 }
    panel(x, 76, 55, 57, body: if seen { [Y] } else { [N] },
      bg: if seen { white } else { ink }, color: if seen { accent } else { white }, font: 9pt)
    panel(x, 144, 55, 57, body: str(count),
      bg: if count == 8 { coral } else if seen { accent } else { white },
      color: if seen { white } else { muted })
  }
  for (i, label) in ([Sample], [Visible], [Streak]).enumerate() {
    panel(20, (17, 76, 144).at(i), 150, 57, body: label, font: 9pt)
  }
  panel(183, 223, 251, 50, body: [Reset on cover], color: muted, font: 9pt)
  panel(444, 223, 502, 50, body: [Chase after 8 visible samples], color: coral, bg: white, font: 9pt)
})

#let states() = drawing(432, (panel, path, at, u) => {
  let node(x, y, body, color) = panel(x, y, 176, 71, body: body, bg: color, radius: 7)
  let edge(points, x, y, label, w: 190, color: jade) = {
    path(points, color: color, weight: 3)
    panel(x, y, w, 42, body: label, color: color, font: 9pt)
  }
  node(66, 55, [Patrol], white)
  node(758, 55, [Inspect], sand)
  node(66, 307, [Search], foam)
  node(758, 307, [Chase], gold)
  edge(((242, 90), (752, 90)), 374, 40, [Rockfall], w: 250)
  path(((844, 55), (844, 21), (155, 21), (155, 49)), color: jade)
  panel(258, 1, 161, 41, body: [Checked], bg: night, color: jade, font: 9pt)
  edge(((154, 307), (154, 132)), 164, 196, [Timeout], w: 166)
  edge(((758, 342), (248, 342)), 350, 351, [Unseen for 1.5 s], w: 300)
  edge(((846, 126), (846, 300)), 650, 189, [Target seen], color: gold)
  edge(((242, 307), (758, 126)), 285, 154, [Rockfall], w: 165)
  panel(330, 247, 390, 52, body: [Chase on target lock], color: gold, font: 9pt)
}, fill: night)

#let timing() = drawing(303, (panel, path, at, u) => {
  let x(t) = 155 + t * 90
  for t in range(10) {
    panel(x(t) - 28, 12, 56, 51, body: str(t), font: 9pt, color: muted)
    path(((x(t), 68), (x(t), 267)), color: rule, weight: 1.6, arrow: false)
  }
  panel(15, 84, 130, 68, body: [Heron])
  panel(15, 176, 130, 68, body: [Player])
  let span(a, b, row, color, label) = panel(x(a), 84 + row * 92, (b - a) * 90, 68,
    body: label, bg: color, color: if color == gold { ink } else { white }, font: 9pt)
  span(0, 3, 0, amber, [Go to B])
  span(3, 7, 0, gold, [Inspect])
  span(7, 9, 0, muted, [Return])
  span(0, 2, 1, ink, [Wait])
  span(2, 6, 1, accent, [Cross bridge])
  span(6, 7, 1, ink, [Take])
  span(7, 8.2, 1, accent, [Exit])
  path(((x(8.2), 245), (x(8.2), 266)), color: coral, arrow: false)
  panel(x(8.2) - 50, 261, 100, 41, body: [8.2 s], color: coral, font: 8.5pt)
})
