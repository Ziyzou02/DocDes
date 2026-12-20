// typst compile --root . tests/captions.typ build/captions.pdf
#import "../src/docdes.typ": docdes, diagram
#import "../src/table-des.typ": table-des
#import "../src/flowchart.typ": flowchart, game-loop, node
#import "../src/behavior-tree.typ": behavior-tree, action
#import "../src/map-2d.typ": map2d
#import "../src/formula.typ": plot-des, density-des, heatmap-des
#import "../src/segmented-scale.typ": segmented-scale
#show: docdes.with()

#let headers = ([ID], [HP])
#let rows = (([A], 2), ([B], 3))

// 前向引用、无标签、仅标签、显式题注、空题注及旧式包装。
@tab:xy_table @tab:csv @fig:plot
#table-des(headers, rows)
#table-des(headers, rows)<tab:xy_table>
#table-des(headers, rows, caption: [数值]) <tab:values>
#table-des(headers, rows, caption: [])
#table-des(headers, rows, caption: none)
#table-des(csv("../data/vek-advanced.csv"), fields: ("名称", "HP"), limit: 1) <tab:csv>
#diagram(kind: table)[组合表格][#table-des(headers, rows)] <tab:group>
@tab:xy_table @tab:values @tab:csv @tab:group

#pagebreak()
#flowchart(node("a", [A], pos: (0mm, 0mm)), caption: [流程]) <fig:flow>
#game-loop(
  node("a", [A]), node("b", [B]), node("c", [C]),
  orbit: (30mm, 18mm), caption: [循环],
) <fig:loop>
#behavior-tree(action[行动], caption: [行为树]) <fig:tree>
#map2d(("A": red), ("A",), caption: [地图]) <fig:map>
#plot-des((1, 2), (2, 3), size: (80%, 22mm), caption: [曲线]) <fig:plot>
#heatmap-des((1, 2), (1, 2), (x, y) => x + y, size: (80%, 22mm), caption: [温度图]) <fig:heat>
#density-des((1, 2), (1, 2), (x, y) => x + y, caption: [密度图]) <fig:density>
#segmented-scale(2, steps: 4, caption: []) <fig:scale>
#diagram(caption: [组合图])[A] <fig:group>

#context {
  let check(kind, labels) = {
    let count = counter(figure.where(kind: kind))
    assert.eq(count.final(), (labels.len(),))
    for (i, key) in labels.enumerate() {
      if key == none { continue }
      let item = query(key).first()
      assert.eq(item.kind, kind)
      assert.eq(count.at(item.location()), (i + 1,))
    }
  }
  check(table, (<tab:xy_table>, <tab:values>, none, <tab:csv>, <tab:group>))
  check(image, (
    <fig:flow>, <fig:loop>, <fig:tree>, <fig:map>, <fig:plot>,
    <fig:heat>, <fig:density>, <fig:scale>, <fig:group>,
  ))
}
