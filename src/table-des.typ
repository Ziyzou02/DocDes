#import "theme.typ": chapter-red, rule, amber

// 自动配色按原始字段顺序循环，浅底色保证正文颜色仍然清晰。
#let column-palette = (
  rgb("#e0ebfc"), rgb("#e1f3ea"), rgb("#fff0cf"), rgb("#fce2e3"),
  rgb("#ede5fa"), rgb("#d9f1f3"), rgb("#fbe6d6"), rgb("#eaf0d6"),
)

#let column-fills(fill, count) = {
  let fills = if type(fill) == array { fill } else { (fill,) * count }
  assert(fills.len() == count, message: "column-fill 须为每个原始字段提供一个底色")
  fills.enumerate().map(((i, paint)) => {
    if paint == auto { return column-palette.at(calc.rem(i, column-palette.len())) }
    assert(paint == none or type(paint) in (color, gradient),
      message: "第 " + str(i + 1) + " 列底色须为颜色、渐变、auto 或 none")
    paint
  })
}

// 格式规则按列名绑定，重新排列或转置时仍指向同一字段。
#let resolve-formats(headers, rules) = {
  let formats = (none,) * headers.len()
  for (name, spec) in rules {
    let matches = range(headers.len()).filter(i => headers.at(i) in (name, [#name]))
    assert(matches.len() == 1, message: "column-format 须匹配唯一的列名 " + name)
    if type(spec) == dictionary {
      let steps = spec.at("steps", default: none)
      assert(type(steps) == int and steps > 0, message: name + " 的 steps 须为正整数")
    } else {
      assert(type(spec) == function, message: name + " 须提供格式函数或分段刻度")
    }
    formats.at(matches.first()) = spec
  }
  formats
}

// 刻度使用原始整数，右侧的标签可以带单位。
#let segmented-scale(value, spec, label) = {
  let n = spec.steps
  assert(type(value) == int and 0 <= value and value <= n,
    message: "分段刻度只接受 0 到 " + str(n) + " 之间的整数，收到 " + repr(value))
  let fill = spec.at("color", default: amber)
  grid(
    columns: (1fr, auto), column-gutter: 3mm, align: horizon + right,
    grid(
      columns: (1fr,) * n, column-gutter: 0.8mm,
      ..range(n).map(i => rect(
        width: 100%, height: 2.2mm, stroke: none,
        fill: if i < value { fill } else { rule },
      )),
    ),
    label,
  )
}

#let display-cell(value, spec, numeric) = {
  if value == none { return [—] }
  let segmented = type(spec) == dictionary
  let format = if segmented { spec.at("format", default: none) } else { spec }
  let body = if format == none { value } else { format(value) }
  let label = if numeric {
    text(weight: 700, number-width: "tabular", [#body])
  } else { [#body] }
  if segmented { segmented-scale(value, spec, label) } else { label }
}

// 在原始数据上判断列类型，忽略缺失值和格式函数添加的单位。
#let numeric-columns(rows, count) = range(count).map(column => {
  rows.all(row => {
    let value = row.at(column)
    value == none or type(value) in (int, float)
  })
})

// 表头也参与转置，使字段名从首行移到首列。
#let transpose-rows(matrix) = range(matrix.first().len()).map(column => {
  matrix.map(row => row.at(column))
})

/// 每行按表头顺序提供数据。列样式跟随原始字段，widths 对应最终版面的列。
#let table-des(
  headers, rows,
  widths: auto, inset: (x: 3mm, y: 1.55mm), transpose: false,
  column-format: (:),
  column-fill: none, title-fill: luma(224), title-color: chapter-red,
) = context {
  assert(type(transpose) == bool, message: "transpose 须为 true 或 false")
  let count = headers.len()
  assert(count > 0, message: "表头至少需要一列")
  let columns = if transpose { rows.len() + 1 } else { count }
  assert(widths == auto or widths.len() == columns, message: "列宽数量须与排版后的列数一致")
  for (i, row) in rows.enumerate() {
    assert(row.len() == count, message: "第 " + str(i + 1) + " 行的列数与表头不一致")
  }

  let fills = column-fills(column-fill, count)
  let formats = resolve-formats(headers, column-format)
  let numeric = numeric-columns(rows, count)
  let titles = headers.map(title => text(fill: title-color, weight: 700, title))
  let cells = rows.map(row => row.enumerate().map(((column, value)) => {
    display-cell(value, formats.at(column), numeric.at(column))
  }))

  // 从版面坐标找回原始字段，确保转置后底色和对齐方式仍与数据一致。
  let matrix = (titles,) + cells
  let lines = if transpose { transpose-rows(matrix) } else { matrix }
  let field(x, y) = if transpose { y } else { x }
  let is-title(x, y) = if transpose { x == 0 } else { y == 0 }
  let cell-align(x, y) = {
    if transpose and x == 0 { return horizon + left }
    if (transpose and y == 0) or numeric.at(field(x, y)) { return horizon + center }
    horizon + left
  }

  // 转置后的第一行是实例 ID，沿用正文色，避免套用模板的普通表头色。
  let foreground = text.fill
  show table.cell.where(y: 0): set text(fill: foreground)
  let frame = 1.1pt + black
  table(
    columns: if widths == auto { (1fr,) * columns } else { widths },
    align: cell-align,
    inset: inset,
    stroke: 0.35pt + black,
    fill: (x, y) => if is-title(x, y) { title-fill } else { fills.at(field(x, y)) },
    table.vline(x: 0, stroke: frame),
    table.vline(x: columns, stroke: frame),
    table.header(repeat: true, table.hline(stroke: frame), ..lines.first()),
    ..lines.slice(1).flatten(),
    table.hline(stroke: frame),
  )
}
