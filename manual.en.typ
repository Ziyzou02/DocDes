#import "lib.typ": docdes, cover, contents, diagram, eyebrow, klein-blue, chapter-red, rule, table-des
#import "src/manual-source.typ": example-listings

#show: docdes.with(
  lang: "en",
  title: "Game Design Manual",
  author: "DocDes",
  date: auto,
  contents-gap: 2mm,
)

#set text(size: 11.5pt)
#set par(justify: false, leading: 0.59em, spacing: 0.87em)
#show heading.where(level: 3): set block(sticky: true, above: 5mm, below: 3mm)
#show figure.where(kind: table): set block(breakable: false)

#let file-text(path) = read(path).replace("\r\n", "\n")
#let file-lines(path) = file-text(path).split("\n")
// Keep the code for each figure next to its listing.
#let example-code = example-listings(read("manual.en.typ"), size: 8.8pt, leading: 0.38em)

#let required-mark = super(
  typographic: false, size: 0.85em, baseline: -0.23em,
  text(fill: chapter-red, weight: 700, [\*]),
)
#let required(name) = box(name + h(0.15em) + required-mark)

#let syntax-guide(columns, first-heading: [Preview], ..groups) = {
  set text(size: 9.8pt)
  show raw: set text(size: 8.55pt)
  set par(justify: false, leading: 0.32em)
  let cells = (eyebrow(first-heading), eyebrow[Syntax], eyebrow[Description])
  for (height, entries) in groups.pos() {
    cells.push(grid.hline(stroke: 0.6pt + rule))
    for (preview, code, note) in entries {
      let sample = grid(columns: (0pt, 1fr), align: center + horizon, box(height: height), preview)
      cells += (sample, raw(code, lang: "typc"), pad(y: 0.7mm, note))
    }
  }
  grid(
    columns: columns, rows: (7mm, auto), column-gutter: 4mm,
    align: (center + horizon, left + horizon, left + horizon),
    ..cells,
  )
}

#cover(
  kicker: [DocDes #h(3mm) / #h(3mm) Docs Design],
  subtitle: [Diagrams & Data],
)

#context if query(heading.where(outlined: true)).len() > 0 {
  contents()
}

= Flowcharts

== Game loops

#eyebrow[MONSTER HUNTER RISE / HUNTS AND UPGRADES]

`game-loop` joins nodes in a closed path. @fig:hunt-loop shows a six-step loop with a dashed shortcut for a hunt that yields too few materials.

#v(3mm)
#let hunt-loop-code = example-code("hunt-loop", size: auto)
#let hunt-loop = [
  // region hunt-loop
  #import "lib.typ": game-loop, node, branch

  #game-loop(
    node("quest", [Take quest]),
    node("prep",  [Gear up]),
    node("hunt",  [Hunt]),
    node("loot",  [Gather loot], kind: ":reward"),
    node("forge", [Upgrade], kind: ":reward"),
    node("goal",  [Pick target], kind: ":goal"),
    branch("loot", "quest", [Need more loot]),
  )
  // endregion hunt-loop
]
#diagram(caption: [Hunts supply materials for weapon upgrades.#footnote[The loop follows Masahiro Sakurai’s video explanation of this design.]])[#hunt-loop] <fig:hunt-loop>
#v(6mm)
#grid(
  columns: (1fr, 1fr), column-gutter: 10mm,
  [#eyebrow[01 / ENOUGH MATERIALS] #parbreak()
   The hunter upgrades a weapon or crafts equipment at the Smithy, then chooses the next target.],
  [#eyebrow[02 / MATERIALS MISSING] #parbreak()
   The hunter accepts another quest to gather the remaining materials.],
)

== Circular layout and branches

`game-loop` places the first node at the top, arranges the remaining nodes clockwise in declaration order, then connects the last node to the first.

#show raw: set text(size: 9.5pt)
#show raw.where(block: true): it => block(
  width: 100%, stroke: (left: 1.5pt + klein-blue), inset: (left: 4mm, y: 2mm),
  above: 3.5mm, below: 3.5mm, it,
)

#hunt-loop-code

`branch` adds a conditional path. In @fig:hunt-loop, the dashed arrow leads from “Gather loot” back to “Take quest” when materials run short.

== Nodes and edges

A superscript #required-mark marks required arguments. `node` takes a #required[unique ID] and a #required[label]. Both `edge` and `branch` take a #required[source ID] and a #required[target ID]. A branch also requires a #required[condition].

#{
  import "lib.typ": flowchart, node, edge, branch
  import "src/flowchart.typ": connect
  let node-sample(id, label, kind) = flowchart(
    box-size: (25mm, 8mm), radius: 2mm, font-size: 10pt,
    node(id, label, kind: kind, pos: (0mm, 0mm)),
  )
  let line-sample(e) = block(width: 29mm, height: 8mm, {
    connect(e, t => (29mm * t, 4mm), t => (29mm, 0mm), (0mm, 0mm))
  })
  let nodes = (
    ("a", "Action", ":action", [Default node]),
    ("b", "Reward", ":reward", [Cream fill, gold border]),
    ("c", "Goal", ":goal", [Pale blue fill, blue border]),
  ).map(((id, label, kind, note)) => (
    node-sample(id, label, kind),
    "node(" + repr(id) + ", [" + label + "], kind: " + repr(kind) + ")", note,
  ))
  let arrows = (
    (":end", [Arrow at target (default)]),
    (":start", [Arrow at source]),
    (":both", [Arrows at both ends]),
    (":none", [No arrows]),
  ).map(((arrow, note)) => (
    line-sample(edge("a", "b", arrow: arrow)),
    "edge(\"a\", \"b\", arrow: " + repr(arrow) + ")", note,
  ))
  let dashed-lines = (
    (line-sample(edge("a", "b", dashed: true)),
     "edge(\"a\", \"b\", dashed: true)", [Dashed (solid by default)]),
    (line-sample(branch("a", "b", [Met])),
     "branch(\"a\", \"b\", [Met])", [Condition at midpoint]),
  )
  syntax-guide((31mm, 1fr, 45mm), (11mm, nodes), (9mm, arrows), (9mm, dashed-lines))
}

`fill` and `stroke` set the node fill and border. An edge’s `label` appears at its midpoint, as in `label: [Done]`. The `color` setting applies to the line, arrowheads and label.

== State transitions

Nodes represent states. Directed edges show which transitions are possible and the conditions that trigger them.

#eyebrow[MONSTER HUNTER: WORLD / NERGIGANTE]

@fig:spike-states links changes in Nergigante’s spikes to its combat actions.#footnote[On regular Nergigante, spikes grow independently on each body part. Source: #link("https://monsterhunterwiki.org/wiki/Nergigante_(MHWorld)")[Monster Hunter Wiki].]

// region nergigante
#import "lib.typ": flowchart, node, edge, branch, chapter-red, klein-blue

#flowchart(
  box-size: (33mm, 14mm), font-size: 11.5pt,
  node("ready", [Combat], pos: (0mm, 0mm)),
  node("white", [White spikes], pos: (0mm, 104mm), kind: ":goal"),
  node("black", [Black spikes], pos: (63mm, 104mm), fill: rgb("#d0dae3")),

  node("break", [Spikes break], pos: (-63mm, 104mm)),
  node("down",  [Knockdown], pos: (-63mm, 52mm), kind: ":reward"),
  node("rise",  [Get up], pos: (-63mm, 0mm), kind: ":reward"),
  node("roar",  [Take off], pos: (63mm, 52mm), stroke: chapter-red),
  node("dive",  [Dive bomb], pos: (63mm, 0mm), stroke: chapter-red, fill: rgb("#ffded6")),

  edge("ready", "white", label: [Regrow]),
  edge("white", "break", label: [Damage dealt]),
  edge("break", "ready", label: [No trip]),
  branch("break", "down", [Trip], color: klein-blue),
  edge("down", "rise", label: [Stun ends]),
  edge("rise", "ready", label: [Resume]),

  edge("white", "black", label: [Harden]),
  branch("black", "roar", [Several harden], color: chapter-red),
  edge("roar", "dive", label: [Dive], color: chapter-red),
  edge("dive", "ready", label: [Spikes shed], color: chapter-red),
  caption: [Solid lines show transitions. Dashed lines indicate conditional reactions that affect the entire body.],
) <fig:spike-states>
// endregion nergigante

#v(5mm)
#grid(
  columns: (1fr), column-gutter: 10mm,
  row-gutter: 2em,
  [#eyebrow[01 / RECOVERY] #parbreak()
   After a knockdown, Nergigante gets up before resuming combat. The model skips this step if another stagger overrides the knockdown.],
  [#eyebrow[02 / RETURN PATH] #parbreak()
   Once several spikes harden, Nergigante roars and takes off. The dive sheds the black spikes and restores the normal combat state.],
)

=== Branches and merge points

#eyebrow[MONSTER HUNTER: WORLD / NERGIGANTE IN MELEE]

@fig:attack-branch selects an attack by rage state and range. All paths merge at “Recover” before returning to “Combat”.

#let nergigante-ai-code = example-code("nergigante-ai", size: 8.5pt, leading: 0.35em)
#diagram(caption: [Melee attacks in the normal state (blue) and the enraged state (red).])[
  // region nergigante-ai
  #import "lib.typ": flowchart, node, edge, branch, chapter-red, muted

  #flowchart(
    box-size: (34mm, 14mm), font-size: 11.5pt,
    node("ready", [Combat], pos: (0mm, 0mm)),
    node("calm",  [Slam], pos: (-62mm, 30mm), kind: ":goal"),
    node("turn",  [Turn], pos: (-62mm, 76mm)),
    node("rage",  [Slam], pos: (62mm, 30mm), stroke: chapter-red, fill: rgb("#ffded6")),
    node("sweep", [Sweep], pos: (62mm, 76mm), stroke: chapter-red),
    node("end",   [Recover], pos: (0mm, 106mm)),

    edge("ready", "calm", label: [Normal]),
    edge("calm", "turn", label: [After slam]),
    edge("turn", "end", label: [Face hunter]),
    edge("ready", "rage", label: [Enraged], color: chapter-red),
    edge("rage", "sweep", label: [In range], color: chapter-red),
    branch("rage", "end", [Out of range], color: chapter-red),
    edge("sweep", "end", label: [Sweep ends], color: chapter-red),
    edge("end", "ready", label: [Check rage], color: muted),
  )
  // endregion nergigante-ai
] <fig:attack-branch>

#nergigante-ai-code

#pagebreak(weak: true)
= Behavior trees

== Selectors and sequences

#eyebrow[MONSTER HUNTER: WORLD / NERGIGANTE]

A selector tries branches in priority order. A sequence runs the steps of one branch in order.#footnote[Node semantics follow the BehaviorTree.CPP definitions of #link("https://www.behaviortree.dev/docs/nodes-library/FallbackNode/")[Fallback] and #link("https://www.behaviortree.dev/docs/nodes-library/SequenceNode/")[Sequence].]

#let combat-tree-code = example-code("combat-tree")
// region combat-tree
#import "lib.typ": *

#let steps = (
  condition[In range],
  action[Slam],
  subtree[Follow-up],
  action[Recover],
)

#let branches = (
  sequence([Recovery],
    condition[Down],
    action[Wait],
    action[Get up],
  ),
  sequence([Dive],
    condition[Hard spikes],
    action[Take off],
    action[Dive bomb],
  ),
  sequence([Melee], ..steps),
  action[Approach],
)

#let root = selector([Combat], ..branches)
#let combat-tree = behavior-tree(root)
// endregion combat-tree

#diagram(caption: [A simplified combat model. Priority decreases from top to bottom. @fig:follow-up expands the purple “Follow-up” node.])[#combat-tree] <fig:combat-tree>

#v(4mm)
#grid(
  columns: (1fr), row-gutter: 1em,
  [#eyebrow[SELECTOR / PRIORITY] #parbreak()
   “Combat” checks recovery first. It selects “Approach” only if the first three branches all fail.],
  [#eyebrow[SEQUENCE / CONDITIONS] #parbreak()
   “Melee” checks range first. If the target is too far away, the branch fails and skips the remaining actions.],
)

== Node types and syntax

Each node takes a #required[label] first. Selectors and sequences also require a #required[child list] with at least one node. Siblings appear from top to bottom in declaration order.

#{
  let sample(n) = behavior-tree(
    (..n, children: ()), node-width: 36mm, font-size: 10pt,
  )
  let composites = (
    (sample(root), "selector([Combat], ..branches)",
     [Succeeds on the first success. Fails if all children fail.]),
    (sample(branches.at(2)), "sequence([Melee], ..steps)",
     [Fails on the first failure. Succeeds if all children succeed.]),
  )
  let leaves = (
    (sample(steps.at(0)), "condition[In range]",
     [Succeeds when the condition holds.]),
    (sample(steps.at(1)), "action[Slam]", [A single action.]),
    (sample(steps.at(2)), "subtree[Follow-up]",
     [Refers to a separately drawn branch of any type.]),
  )
  syntax-guide((38mm, 1fr, 50mm), (14mm, composites), (14mm, leaves))
}

=== Child lists

`..` expands an array into child nodes. `steps` holds four melee steps and `branches` holds four combat branches. `#combat-tree` places @fig:combat-tree in the document.

#combat-tree-code

== Subtrees and path highlighting

`subtree` marks a branch drawn elsewhere. The purple node in @fig:combat-tree shares its label with the root selector in @fig:follow-up. The two trees are drawn separately. Matching labels do not load a subtree automatically.

#let follow-up-code = example-code("follow-up", size: auto)
#diagram(caption: [The red path leads to “Sweep” in the “Pursue” branch of the follow-up tree.])[
  // region follow-up
  #import "lib.typ": *

  #behavior-tree(
    selector([Follow-up],
      sequence([Pursue],
        condition[Enraged],
        condition[Still close],
        action[Sweep],
      ),
      sequence([Reorient], condition[Calm], action[Turn]),
      action[Disengage],
    ),
    focus: (1, 3),
  )
  // endregion follow-up
] <fig:follow-up>

#v(4mm)
=== Path indices and return values

@fig:combat-tree omits `focus` and uses the default style throughout. In @fig:follow-up, `focus: (1, 3)` selects the first branch, “Pursue”, then its third child, “Sweep”. Indices start at 1 at each level.

Highlighting identifies a node without running the tree. In this model, a successful follow-up lets the “Melee” sequence in @fig:combat-tree proceed to “Recover”. A failed follow-up skips that action and causes the sequence to fail.

#follow-up-code

#pagebreak(weak: true)
= Tables and grids

== Two-dimensional grids

#eyebrow[INTO THE BREACH / TERRAIN]

`map2d` turns equal-length strings into grid rows. In the illustrative 8 × 8 layout in @fig:terrain-map, a civilian building stands next to water at E4.

// region terrain-map
#import "lib.typ": map2d

#let terrain = (
  ".": (image("assets/map/plain.svg"), rgb("#e6edda")),
  "~": (image("assets/map/water.svg"), rgb("#a8d8e7")),
  "F": (image("assets/map/forest.svg"), rgb("#c2dbbd")),
  "M": (image("assets/map/mountain.svg"), rgb("#d6dfe0")),
  "C": (image("assets/map/city.svg"), rgb("#f7e2af")),
)
#let bay = (
  "MM..F.~~",
  ".M.F..~~",
  "..C..~~.",
  "F...C~..",
  "FF......",
  "..~~.C.M",
  ".~~.C..M",
  "~~...FF.",
)

#map2d(
  terrain, bay,
  legend: (".": [Plain], "~": [Water], "F": [Forest], "M": [Mountain], "C": [Building]),
  caption: [Letters mark columns and numbers mark rows. The upper-left cell is A1.],
) <fig:terrain-map>
// endregion terrain-map

== Tile keys and layers

The first argument of `map2d` maps characters to images or colors. The second defines the layout. Changing a tile’s appearance leaves its position intact.

#let map-layers-code = example-code("map-layers", size: auto)
#diagram(caption: [The first row shows transparent, red, blue and cream fills. The second adds the same mountain icon to each.])[
  // region map-layers
  #import "lib.typ": map2d

  #let mountain = image("assets/map/mountain.svg")
  #map2d(
    (
      "R": ":red", "B": ":blue", "Y": rgb("#FDF6E3"),
      "M": mountain,
      "r": mountain + ":red",
      "b": mountain + ":blue",
      "y": (mountain, rgb("#FDF6E3")),
    ),
    (".RBY", "Mrby"),
    axes: false, cell-size: 24mm,
  )
  // endregion map-layers
] <fig:map-layers>

#map-layers-code

=== Fills and transparency

In the first column of @fig:map-layers, `.` leaves the cell transparent and `M` draws only the image. In the other columns, the background shows through the transparent areas of the image.

A solid fill accepts a color such as `red` or a preset such as `":red"`. With `+`, the quoted preset follows the image. A pair such as `(image("tile.svg"), red)` accepts a custom color.

== Independent overlays

#eyebrow[INTO THE BREACH / UNIT PLACEMENT]

`overlay` has the same dimensions as the base grid. A dot leaves a cell empty on that layer. @fig:unit-map adds units to @fig:terrain-map. Moving the mech from C4 to D4 reveals the plain at C4.

#let tile-stack-code = example-code("tile-stack", size: 8.5pt, leading: 0.35em)
// region tile-stack
#import "lib.typ": map2d
#let mech = image("assets/map/mech.svg")
#let enemy = image("assets/map/enemy.svg")
#let tiles = map2d((
  "A": image("assets/map/mountain.svg") + mech,
  "V": image("assets/map/forest.svg") + enemy,
), ("AV",), axes: false)
// endregion tile-stack

// region unit-map
#let units = (
  "........",
  "..V.....",
  "....V...",
  "..A...V.",
  "....A...",
  "......A.",
  "...V....",
  "........",
)
#map2d(
  terrain + ("A": mech, "V": enemy), bay,
  overlay: units, cell-size: 16mm,
  legend: ("A": [Mech], "V": [Vek], "C": [Building]),
  caption: [Mechs occupy C4, E5 and G6. Vek approach from the north, east and south.],
) <fig:unit-map>
// endregion unit-map

=== Stacking images in one cell

The image before `+` sits below the one after it. `#tiles` renders the two cells on the right.

#grid(columns: (1fr, 40mm), align: horizon, column-gutter: 3mm, tile-stack-code, tiles)

== Table layout

`table-des(headers, rows)` follows the header order. Each row must have one field per column. @tab:facility-table centers the HP values in bold, including text.

#block(sticky: true, eyebrow[INTO THE BREACH / FACILITIES])

#let sample-rows(rows, names) = names.map(name => {
  let row = rows.find(candidate => candidate.first() == name)
  assert(row != none, message: "Missing sample row " + repr(name))
  row
})

#let missing-value = align(center)[#"-"]
// region facility-data
#let facility-data = (
  ([Civilian building], [1 (2)], [Building lost], [Lose 1 Grid Power per building], [One or two per tile]),
  ([Power Pylon], 2, [Pylon hit], [Lose Grid Power], [Final island, unoccupied]),

  ([Coal Plant], 1, [Survives], [+1 Grid Power], [Two entries in the power pool]),
  ([Emergency Battery], 1, [Survives], [+1 Grid Power], missing-value),
  ([Generator], 1, [Survives], [+1 Grid Power], missing-value),
  ([Old Earth Bar], 1, [Survives], [+1 Reputation], missing-value),
  ([Clinic], 1, [Survives], [+1 Reputation], missing-value),
  ([Defense Lab], 1, [Survives], [+1 Reactor Core], [After the first island]),
  ([Robotics Lab], 1, [Survives], [+1 Reactor Core], [After the first island]),

  ([Solar Farm], 1, [Survives], [+1 Grid Power each], [Two on R.S.T.]),
  ([Wind Farm], 1, [Survives], [+1 Grid Power each], [Two on R.S.T.]),
  ([Power Plant], 1, [Survives], [+1 Grid Power each], [Two on Detritus]),
  ([Robot Factory], 1, [Reinforcement phase], [Alternates hostile robot spawns], [+1 Reputation per survivor]),
  ([Corporate Tower], 1, [Survives], [+1 Reputation], [Island leader battle]),

  ([Artillery Support], 2, [Select a tile], [Shell the tile and the next one in line], [2 damage per tile]),
  ([Terraformer], 2, [Choose direction], [Kill units and turn ground to sand], [Clears smoke and fire in a 3 × 2 area]),
  ([Earth Mover], 2, [Activate], [Fill nearby chasms], [Ground becomes passable]),
  ([A.C.I.D. Launcher], 2, [Select a tile], [Dissolve units and mountains in a cross], [Clear the mountains]),
  ([Disposal Unit], 2, [Choose barrage], [Shield or deal 1 damage to all units], [Two uses each, both sides]),
  ([Decoy Building], 2, [Detonate], [Destroy itself and adjacent units], [Spare adjacent Grid buildings]),

  ([Shield Generator], 1, [Start or entry], [Shield buildings and units on both sides], [Shields fall on destruction]),
  ([Hacking Facility], 1, [Destroyed], [Artillery robots change sides], [Surviving robots only]),
  ([A.C.I.D. Storm Generator], 3, [While intact], [Acid rain applies A.C.I.D. to units], [Rain stops on destruction]),
  ([Old Earth Dam], 2, [Destroyed], [Flood downstream tiles], [Two tiles wide]),

  ([Satellite Rocket], 2, [Launch turn], [Destroy adjacent targets at liftoff], [Two separate launches]),
  ([Prototype Bomb], 1, [Destroyed], [Blast adjacent tiles], [+1 Reputation per survivor]),
  ([Renfield Bomb], 4, [Timer expires], [Detonate to destroy the hive], [Replacement adds two turns]),
)
// endregion facility-data

#let facilities = sample-rows(facility-data, (
  [Civilian building], [Clinic], [Artillery Support], [A.C.I.D. Storm Generator], [Renfield Bomb],
))

#let facility-table-code = example-code("facility-table")
// region facility-table
#import "lib.typ": table-des
#table-des(
  ([Name], [HP], [Trigger], [Effect], [Notes]),
  facilities,
  widths: (32mm, 15mm, 30mm, 45mm, 1fr),
  inset: (x: 1.6mm, y: 1.75mm),
  column-fill: (auto, rgb("#fdf6e3"), none, none, none),
  column-format: ("HP": value => align(center, text(weight: 700, [#value]))),
  caption: [Starting HP is per tile for civilian buildings and per unit elsewhere. Each surviving clinic earns its own reward.],
) <tab:facility-table>
// endregion facility-table

#facility-table-code

=== Basic syntax

`caption: [Details]` adds a caption. `#table-des(headers, rows)<tab:xy_table>` assigns a number for `@tab:xy_table`. A table without a caption or a label uses no number.

The examples use the first two columns of @tab:facility-table. Brackets enclose content. Comma-separated items in parentheses form an array.

#syntax-guide(
  (20mm, 82mm, 1fr), first-heading: [Role],
  (7.5mm, (
    (required[Header], "([Name], [HP])", [One item per column.]),
    (required[Rows], "(([Clinic], 1), ([Artillery Support], 2))", [One array per row.]),
    ([One row], "(([Clinic], 1),)", [A trailing comma keeps the array.]),
  )),
  (7.5mm, (
    ([Widths], "widths: (31mm, 1fr)", [Fixed first column, flexible second.]),
    ([Padding], "inset: (x: 1.6mm, y: 2.6mm)", [Horizontal and vertical padding.]),
    ([Fill], "column-fill: (auto, none)", [Automatic first fill, no second fill.]),
    ([Format], "column-format: (\"HP\": n => [#n HP])", [Adds a unit to the named column.]),
  )),
)

#eyebrow[INTO THE BREACH / VEK]

=== Automatic fills and numeric alignment

`column-fill: auto` assigns colors in column order. Numeric columns use bold, centered values. Blank cells do not affect detection. Text aligns left by default.

AE marks species from Advanced Edition. Alpha denotes the stronger variant. Damage is per tile.

#let ae(name) = [#name#super[#text(fill: klein-blue)[AE]]]

// region vek-data
#let vek-data = (
  ([Leaper], 1, 3, 3, 5, [Webs an adjacent target, then bites.]),
  ([Hornet], 2, 4, 1, 2, [Stings one tile ahead. Alpha hits two in line.]),
  ([Scarab], 2, 4, 1, 3, [Shells one tile at range 2–5.]),
  ([Spider], 2, 4, 0, 0, [Lays an egg that webs adjacent units and hatches a Spiderling.]),
  ([Digger], 2, 4, 1, 2, [Raises walls in vacant tiles and strikes adjacent tiles.]),
  (ae[Mosquito], 2, 4, 1, 3, [Creates smoke on an adjacent tile and lashes it.]),
  (ae[Starfish], 2, 4, 1, 2, [Strikes all four diagonals.]),
  ([Firefly], 3, 5, 1, 3, [Shoots the first target in a straight line.]),
  ([Scorpion], 3, 5, 1, 3, [Webs and stings an adjacent unit.]),
  ([Crab], 3, 5, 1, 3, [Shells the target and the next tile in line.]),
  ([Centipede], 3, 5, 1, 2, [Sprays acid at the target and both sides.]),
  ([Burrower], 3, 5, 1, 2, [Sweeps three tiles in front.]),
  ([Blobber], 3, 4, 1, 2, [Launches a blob that explodes on adjacent tiles.]),
  (ae[Gastropod], 3, 4, 1, 3, [Pulls a unit adjacent or moves next to a fixed target.]),
  (ae[Bouncer], 3, 4, 1, 3, [Pushes the target and recoils one tile.]),
  (ae[Moth], 3, 5, 1, 3, [Shells at range 2–5, pushing the target and recoiling one tile.]),
  (ae[Plasmodia], 3, 5, 1, 3, [Spawns a spore that shoots, pushes and self-destructs.]),
  (ae[Tumblebug], 3, 5, 1, 3, [Strikes a rock it places or an existing target.]),
  ([Beetle], 4, 5, 1, 3, [Charges in a line and pushes one tile.]),
)
// endregion vek-data

#let veks = sample-rows(vek-data, (
  [Leaper], [Hornet], [Spider], ae[Gastropod], ae[Moth],
))

#let vek-hp-code = example-code("vek-hp")
// region vek-hp
#let stat-fields = ([Species], [HP], [Alpha HP], [Damage], [Alpha dmg.])
#table-des(
  (..stat-fields, [Attack]), veks,
  widths: (24mm, 11mm, 21mm, 19mm, 23mm, 1fr),
  inset: (x: 1.25mm, y: 1.9mm),
  column-fill: auto,
)
// endregion vek-hp

#vek-hp-code

=== Transposing a table and choosing colors

`transpose: true` turns columns into rows and moves field names to the left. HP uses green and damage uses orange. Alpha rows retain the original colors. `lighten(55%)` tints the standard rows.

#let compare-hp-code = example-code("compare-hp")
// region compare-hp
#let hp-fill = rgb("#a6ddcc")
#let damage-fill = rgb("#ffb9a3")
#table-des(
  stat-fields, veks.map(row => row.slice(0, stat-fields.len())),
  transpose: true,
  title-fill: rgb("#243e53"), title-color: white,
  column-fill: (
    rgb("#dce6ef"), hp-fill.lighten(55%), hp-fill,
    damage-fill.lighten(55%), damage-fill,
  ),
)
// endregion compare-hp

#compare-hp-code

`title-fill` and `title-color` set the header background and text. `column-fill` follows the original field order, so each entry colors one row after transposition.

== Importing CSV data

`table-des` accepts the array returned by `csv(...)`. The first row names the fields. Each subsequent row is one record. The component filters and sorts records, then displays the columns in the order given by `fields`.

#block(sticky: true, eyebrow[INTO THE BREACH / SPECIAL UNITS])

#let csv-table-code = example-code("csv-table")
// region csv-table
#import "lib.typ": table-des

#table-des(
  csv("data/vek-advanced.en.csv"),
  fields: ("Name", "HP", "Damage", "Attack or effect"),
  filter: row => row.Show == 1,
  sort-by: "HP",
  limit: 5,
  widths: (31mm, 33mm, 21mm, 1fr),
  inset: (x: 1.6mm, y: 2mm),
  column-fill: (auto, rgb("#fdf6e3"), none, none),
  column-format: (
    HP: (steps: 7,),
    Damage: value => align(center, [#value]),
  ),
  caption: [Each orange segment represents 1 HP. The Crab Leader deals 2 damage at impact and 1 per tile along the path.
    The Plasmodia Leader deals damage through its spore. The two values do not stack.],
) <tab:csv-table>
// endregion csv-table

=== File format and field types

A UTF-8 CSV file requires unique, nonempty headers. Empty fields count as missing values. Integers and decimals become numbers. Entries such as “Kill” and “2 / 1” remain text.

#raw(file-lines("data/vek-advanced.en.csv").slice(0, 4).join("\n"), block: true)

=== Filtering records and selecting fields

Of 17 records, `filter` selects rows with `Show` equal to 1. `sort-by` orders them by increasing HP, `limit` caps the row count and `fields` selects four columns.

#csv-table-code

== Segmented scales

`column-format` applies a scale by column name. In @tab:csv-table, `HP: (steps: 7,)` accepts integers from 0 to 7 and fills that many segments from the left. Omitting the format displays the number alone.

#let scale-demo-code = example-code("scale-demo", leading: 0.4em)
// region scale-demo
#import "lib.typ": table-des

#let base = (steps: 7, size: 4.2mm, gap: 0.6mm, empty-color: ":rule")
#let by-value(s) = {
  if s.value <= 2 { ":chapter-red" }
  else if s.value <= 4 { ":amber" } else { ":accent" }
}
#let ramp = gradient.linear(rgb("#006ac8"), rgb("#912abe"))
#let by-index(s) = ramp.sample((s.index - 1) / calc.max(1, s.steps - 1) * 100%)
#let ring(s) = circle(radius: s.size * 0.43, stroke: 1pt + s.fill)

#table-des(
  ([Star], [Tetrahedron], [Ring], [Image]),
  (1, 3, 5, 7).map(n => (n, n, n, n)),
  inset: (x: 1.5mm, y: 2mm),
  column-format: (
    Star: (..base, shape: ":star", color: by-value),
    Tetrahedron: (..base, shape: ":tetrahedron", color: by-index),
    Ring: (..base, shape: ring, color: rgb("#7358ae"),
      format: n => [#n/#(base.steps)]),
    Image: (..base, shape: image("assets/scale/heart.svg"),
      empty-shape: image("assets/scale/heart-empty.png")),
  ),
  caption: [Stars change color by value and tetrahedra by index. Empty hearts use a PNG and filled hearts an SVG.],
) <tab:scale-demo>
// endregion scale-demo

=== Shape and spacing

`shape` accepts `":rect"`, `":circle"`, `":star"`, `":tetrahedron"`, a drawing function or `image(...)`. Images keep their colors. Inactive image slots stay blank unless `empty-shape` supplies an image. `size` sets the rectangle height or maximum side length (2.2 mm by default). `gap` defaults to 0.8 mm.

=== Colors and labels

`color` and `empty-color` accept colors or functions. Each segment receives `s` with the original `value`, total `steps`, one-based `index`, `active` flag and actual `size`. A drawing function also receives `s.fill`. `format` changes only the label on the right.

#scale-demo-code

`#import "lib.typ": segmented-scale` imports the standalone scale. The call
`#segmented-scale(5, ..base, shape: ":star", color: by-value)` reuses the settings in @tab:scale-demo.

#pagebreak(weak: true)
= Timelines

== Discrete time

`timeline` defaults to equal cells at integer positions. Each interval can specify a duration or fixed endpoints.

#eyebrow[STREET FIGHTER 6 / CHUN-LI / STANDING MEDIUM PUNCH (5MP)]#footnote[Frame data from #link("https://sf6-frame.app/character/chunli")[SF6 Frame Data] (12 Aug 2026) and #link("https://dood.gg/en/street-fighter-6/chunli/frames/")[dood]. Cells and colors follow the training mode #link("https://twitter.com/StreetFighter/status/1570850003559632903")[Frame Meter].]

The move has 4 startup frames before contact, 4 active frames and 10 recovery frames. It assumes contact on frame 5 and no cancel. Hitstop does not advance the frame count.

#let frame-meter-code = example-code("frame-meter", size: 9pt, leading: 0.52em)
// region frame-meter
#import "lib.typ": timeline, track, interval, event

#let attack = track([Chun-Li 5MP], note: auto,
  (4, [Startup], rgb("#159c69")),
  (4, [Active], ":chapter-red"),
  (10, [Recovery], rgb("#3270cf")),
)
#let contact = event(5, [])
#let hit = track([On hit], contact, (19, [Hitstun], rgb("#f2b62a")), note: auto)
#let guard = track([On block], contact, (14, [Blockstun], ":amber"), note: auto)

#timeline(30, mode: ":discrete", attack, hit, guard,
  unit: [Frame], notes: [Ready], ticks: 1, height: 5mm, empty: rgb("#dce5eb"),
  guide: (attack.next, hit.next, guard.next),
  caption: [Red marks contact on the opponent tracks. Guides mark the first actionable frames.],
) <fig:frame-meter>
// endregion frame-meter

Chun-Li can act on frame 19. She acts six frames before her opponent on a normal hit (+6) and one frame earlier on block (+1).

=== Syntax

#frame-meter-code

== Discrete timeline parameters

Both modes use `track` with duration tuples, fixed intervals (`interval`) and events (`event`). Discrete intervals on one track can touch or leave gaps. They cannot overlap.

#syntax-guide(
  (21mm, 67mm, 1fr), first-heading: [Role],
  (10mm, (
    ([Mode], "mode: \":discrete\"", [One cell per integer position (default).]),
    (required[Range], "timeline((1, 30), attack)", [`30` denotes the inclusive range `(1, 30)`. The start may be zero or negative.]),
    (required[Tracks], "timeline(30, attack, hit, guard)", [One or more tracks, drawn in order from top to bottom.]),
    ([Headers], "unit: [Frame], notes: [Ready]", [Left and right column headings. Both default to `[]`.]),
  )),
  (12mm, (
    (required[Name], "track([Chun-Li 5MP], (4, [Startup]))", [The name appears on the left. Intervals and events follow it.]),
    ([Start], "start: 1", [The first duration starts at cell 1 by default.]),
    ([Duration], "(4, [Active], \":chapter-red\")",
      [A positive #required[count], a #required[label] and an optional color (default `":klein-blue"`).]),
    ([Interval], "interval(5, 8, [Active])",
      [An inclusive #required[start] and #required[end], then a #required[label]. The next duration begins at cell 9.]),
    ([Event], "event(5, [])", [A #required[cell] and a #required[label]. The default is a red cell. `marker` sets its symbol.]),
    ([Color], "color: \":chapter-red\"", [`interval` and `event` accept preset names and Typst colors.]),
  )),
  (12mm, (
    ([Next cell], "attack.next", [First cell after the last interval. Empty tracks return `none`.]),
    ([Note], "note: auto", [Shows `.next`. The default `[]` leaves a blank. Content sets a custom note.]),
    ([Guide], "guide: attack.next", [A dashed line at the left edge highlights the visible tick. Default `none`.]),
    ([Guides], "guide: (19, 20, 25)", [All cells must fall within the range. Duplicate values draw one line.]),
  )),
  (12mm, (
    ([Ticks], "ticks: 1", [A positive integer sets the step. `auto` fits the width. `none` hides numbers.]),
    ([Height], "height: 7mm", [Cell height on each track. Default `7mm`.]),
    ([Empty], "empty: rgb(\"#dce5eb\")", [Fill for unused cells. The default is pale blue-gray.]),
    ([Caption], "caption: [Details]", [A caption adds a number. `[]` shows only the number. `none` omits both.]),
  )),
)

== Continuous time

Continuous mode scales intervals by duration. Overlaps stack vertically. Filled diamonds mark events by default.

#eyebrow[FOR HONOR / WARDEN / SHOULDER BASH]#footnote[#link("https://www.ubisoft.com/en-us/game/for-honor/news-updates/5Duu7qaxxPO4dhbIQ7Y3jO/patch-126")[Ubisoft patch 1.26] allows up to 100 ms to cancel after releasing Guard Break. See the For Honor Info Hub #link("https://forhonorinfohub.com/character?=1")[move list] and #link("https://forhonorinfohub.com/generalinfo")[feint rules].]

The clock starts with the bash. The model assumes no cancel, wall collision or other hit.

#let shoulder-bash-code = example-code("shoulder-bash", size: 8.6pt, leading: 0.32em)
// region shoulder-bash
#import "lib.typ": timeline, track, interval, event
#let (quick, charge, full) = (700, 1000, 1300)
#let cancel(t) = interval(0, t - 300, [Cancel], color: rgb("#8051bc"))
#timeline(2400, mode: ":continuous", height: 5mm,
  guide: (quick - 300, quick, charge, full),
  track([Quick / Warden], (quick, [Bash]), event(quick, [Hit])),
  track([Quick / Cancel], cancel(quick)),
  track([Quick / Target], start: quick, (800, [Pinned 800 ms], ":accent")),
  track([Full / Warden],
    (charge, [Charge]), (full - charge, [Bash], ":amber"),
    event(charge, [Armor], marker: ":tri-fill", marker-stroke: orange + 11pt),
    event(full, [Hit]),
  ),
  track([Full / Cancel], cancel(full)),
  track([Full / Target], start: full, (1100, [Pinned 1100 ms], ":accent")),
  caption: [Estimated cancel windows end 300 ms before impact, at 400 and 1000 ms.],
) <fig:shoulder-bash>
// endregion shoulder-bash

#shoulder-bash-code

#syntax-guide(
  (20mm, 72mm, 1fr), first-heading: [Role],
  (5.1mm, (
    ([Mode], "mode: \":continuous\"", [Elapsed time in `ms` by default.]),
    (required[Range], "(0, 2400)", [`2400` starts at zero. Decimals are valid.]),
    (required[Track], "track([Target], start: 0, (800, []))", [The #required[name] precedes the start (default 0).]),
    ([Interval], "interval(0, t - 300, [Cancel])", [#required[Start], #required[end] and a centered #required[label].]),
    ([Event], "event(full, [Hit])", [An instant with a #required[time] and a #required[label].]),
  )),
  (5.1mm, (
    ([Shape], "marker: \":tri-fill\"", [Uses `plot-des` markers (see @fig:marker-plot).]),
    ([Stroke], "marker-stroke: orange + 11pt", [Color and size are independent.]),
    ([Note], "note: auto", [Shows the latest time, `.end`.]),
  )),
)

#pagebreak(weak: true)
= Formulas and visualization

== Equations and variables

#eyebrow[FINAL FANTASY VII / SINGLE-TARGET PHYSICAL DAMAGE]#footnote[One hit without critical damage, extra modifiers or overflow. Sources: #link("https://gamefaqs.gamespot.com/ps/197341-final-fantasy-vii/faqs/22395")[Battle Mechanics FAQ] and #link("https://wiki.ffrtt.ru/index.php/FF7/DamageFormula")[Final Fantasy Inside].]

#v(4mm)
#let physical-formula-code = example-code("physical-formula", leading: 0.42em)
// region physical-formula
#import "lib.typ": formula

#formula([$
  H = min{9999, max(1, floor(
    floor(
      (A + floor((A + L) / 2^5) floor((A L) / 2^5))
      dot P / 2^4 dot (1 - D / 2^9)
    ) dot (1 - (2^8 - 1 - R) / 2^12)
  ))}
$ <eq:physical-damage>],
  size: 13pt,
  terms: (
    ($A$, [Attack]), ($L$, [Level]), ($P$, [Power]),
    ($D$, [Target defense]), ($R$, [Random integer (0–255)]), ($H$, [Final damage]),
  ),
)
// endregion physical-formula

=== Formula call

#physical-formula-code

=== Formula parameters

#syntax-guide(
  (26mm, 59mm, 1fr), first-heading: [Field],
  (12mm, (
    (required[Equation], "$ ... $", [Equations are numbered in document order.]),
    ([Size], "size: 13pt", [Defaults to `16pt`. Wide equations shrink to fit. The key keeps its original text size.]),
  )),
  (12mm, (
    ([Terms], "terms: (($A$, [Attack]),)", [Each entry pairs a #required[symbol] with a #required[definition] in input order. The default `()` hides the key.]),
    ([Columns], "columns: 3", [Three columns by default, up to the number of entries.]),
  )),
)

== Recurrence relations

=== Initial values and recurrence

#eyebrow[FINAL FANTASY VII / TIFA’S STAT GROWTH]#footnote[The model includes only natural stat growth and the weapon bonus.]

At level $L$, Attack $A_L$ equals Strength $S_L$ plus the weapon bonus $W_L$.

$
  A_L = S_L + W_L, quad S_1 = 11
$ <eq:attack-growth>

The model uses the target level $L$ to determine the baseline $G(L)$ and draws $U_L in \{1, dots, 8\}$ at random.

$
  S_L = S_(L-1) + min(3, max(0, floor(
    (G(L) - S_(L-1) + U_L - 1) / 3
  ))), quad 2 <= L <= 99.
$ <eq:strength-growth>

The difference $G(L) - S_(L-1)$ provides negative feedback that limits random variation.

=== Implementing the recurrence

#let strength-path-code = example-code("strength-path", size: 10pt)
// region strength-path
// Each band stores its level bounds, base and percentage slope.
#let strength-bands = (
  (2, 11, 10, 110), (12, 21, 8, 130), (22, 31, 5, 145), (32, 41, 17, 110),
  (42, 51, 17, 100), (52, 61, 30, 75), (62, 81, 50, 44), (82, 99, 61, 31),
)

// Paths and distributions use the same baseline and growth rules.
#let strength-targets = strength-bands.map(((lo, hi, base, rate)) =>
  range(lo, hi + 1).map(L => base + calc.quo(rate * L, 100))
).flatten()
#let strength-step(S, G, U) = {
  let gain = calc.floor((G - S + U - 1) / 3)
  S + calc.clamp(gain, 0, 3)
}

#let strength-path(seed) = {
  let m = 2147483617
  let path = (11,)
  for G in strength-targets {
    seed = calc.rem(48271 * seed, m)
    let U = 1 + calc.quo(8 * (seed - 1), m - 1)
    path.push(strength-step(path.last(), G, U))
  }
  path
}
// endregion strength-path

#strength-path-code

=== Piecewise functions and intervals

#table-des(
  (align(center)[Levels], align(center)[$G(L)$]),
  strength-bands.map(((lo, hi, base, rate)) => {
    let expr = if rate == 100 { $#base + L$ } else { $#base + floor(#(rate / 100) L)$ }
    ("[" + str(lo) + ", " + str(hi) + "]", align(center, text(9pt, expr)))
  }),
  transpose: true,
  widths: (17mm, 1fr, 1fr, 1fr, 1fr, 16mm, 1fr, 1fr, 1fr),
  inset: (x: 0.6mm, y: 2mm),
  column-fill: (rgb("#e0ebfc"), none),
)

== Line plots

`plot-des` draws one line per series and uses dictionary keys as legend labels. The default `grid: true` shows horizontal and vertical grid lines.

#let growth-plot-code = example-code("growth-plot", size: 8.5pt, leading: 0.36em)
// region growth-plot
#import "lib.typ": plot-des
#let levels = range(1, 100)
#let growth = (
  "Seed 17": strength-path(17),
  "Seed 42": strength-path(42),
  "Seed 99": strength-path(99),
  "Seed 123": strength-path(123),
)

#let growth-plot = plot-des(levels, growth,
  x: (label: [Level], ticks: 10), y: (label: [Strength], ticks: 10),
  color: (":blue", ":red", rgb("#008577"), rgb("#992a96")),
  style: (":solid", ":dash", ":dashdot", ":dots"),
  legend: ":top-left", size: (90%, 66mm),
)
// endregion growth-plot

#diagram(caption: [Simulated Strength paths for Tifa. Each starts at $S_1 = 11$ and follows @eq:strength-growth.])[#growth-plot] <fig:growth-plot>

=== Syntax

#growth-plot-code

#syntax-guide(
  (20mm, 74mm, 1fr), first-heading: [Field],
  (5.3mm, (
    (required[Samples], "range(1, 100)", [`samples` gives the x coordinates.]),
    (required[Data], "growth", [`data` accepts an array, function or dictionary.]),
  )),
  (5.3mm, (
    ([Axes], "x: (label: [Level], ticks: 10)", [Axis label and major tick step. Also applies to `y`.]),
    ([Major ticks], "x: (major-ticks: none)", [Hides marks but keeps labels and grid lines.]),
    ([Color], "color: \":klein-blue\"", [One color for all lines or an array in series order.]),
    ([Line style], "style: (\":-\", \":--\", \":-.\", \":..\")", [Solid, dashed, dash-dot and dotted.]),
    ([Minor ticks], "x: (minor-ticks: true, minor: 4)", [Four minor ticks between major ticks.]),
    ([Grid], "grid: \":horizontal\"", [`":vertical"` draws columns. `false` hides the grid.]),
    ([Legend], "legend: \":top-left\"", [Upper left inside the plot. `none` hides it.]),
    ([Size], "size: (90%, 66mm)", [Width and height of the plotting area.]),
  )),
)

== Data markers

`marker` sets the symbol at each sample. Shapes are hollow unless the name ends in `-fill`. The default `auto`, `":auto"` and `":empty"` hide markers. `style: ":empty"` hides only the connecting line.

#let marker-plot-code = example-code("marker-plot", leading: 0.42em)
#diagram(caption: [Circles, triangles and stars pair with solid, dashed and dotted lines. Squares mark individual points.])[
  #align(center, block(width: 153mm)[
    // region marker-plot
    #import "lib.typ": plot-des
    #plot-des(
      (1, 2, 3, 4, 5, 6),
      (
        "Circle": (3, 5, 4, 6, 5, 8),       "Triangle": (10, 9, 13, 11, 10, 14),
        "Star": (16, 18, 17, 20, 19, 18), "Square": (22, 21, 25, 24, 27, 25),
      ),
      style: (":-", ":dash", ":..", ":empty"),
      marker: (":circle-fill", ":tri-fill", ":star", ":square"),
      marker-stroke: (red + 6pt, rgb("#8a2d00") + 9pt, 12pt, 8pt),
      size: (95%, 68mm),
    )
    // endregion marker-plot
  ])
] <fig:marker-plot>

#{
  import "src/marker.typ": plot-marker
  set text(size: 10.5pt)

  let marker-key(name) = grid(
    columns: (12pt, auto), column-gutter: 2mm, align: center + horizon,
    plot-marker(name, 10pt, klein-blue).first(), raw(repr(name), lang: "typc"),
  )
  let rows = (
    ([Circle], ":circle", "red + 6pt"),
    ([Triangle], ":tri", "rgb(\"#8a2d00\") + 9pt"),
    ([Star], ":star", "12pt"),
    ([Square], ":square", "8pt"),
    ([Diamond], ":diamond", "10pt"),
  )
  grid(
    columns: (24mm, 39mm, 46mm, 1fr), rows: 7mm, align: left + horizon,
    eyebrow[Shape], eyebrow[Outline], eyebrow[Filled], eyebrow[Color and size],
    grid.hline(stroke: 0.6pt + rule),
    ..rows.map(((label, name, spec)) => (
      label, marker-key(name), marker-key(name + "-fill"), raw(spec, lang: "typc"),
    )).flatten(),
  )
}

=== Color and size

`marker-stroke` accepts a color, a length or both. Markers inherit the line color and default to `4.8pt` overall. Array entries follow series order. The plot and legend share the same symbols.

#marker-plot-code

== Heatmaps

=== Sampling a function of two variables

`heatmap-des` maps function values to color. This example isolates the base damage term in @eq:physical-damage.

$
  B(A,L) = A + floor((A + L) / 2^5) floor((A L) / 2^5)
$ <eq:base-damage>

#let damage-map-code = example-code("damage-map", size: 8.5pt, leading: 0.36em)
// region damage-map
#import "lib.typ": heatmap-des
#let strengths = growth.values().flatten()
#let attacks = (calc.min(..strengths) + 13, calc.max(..strengths) + 99)
#let base-damage(A, L) = A + calc.quo(A + L, 32) * calc.quo(A * L, 32)

#let damage-map = heatmap-des(
  attacks, (1, 99), base-damage,
  title: [Base damage $B$],
  x: (label: [Attack $A$], ticks: 20),
  y: (label: [Level $L$], ticks: 10),
  samples: auto, color: ":docdes", norm: ":log",
  colorbar: (ticks: (20, 50, 100, 200, 500, 1000, 2000, 6000),),
)
// endregion damage-map

Leather Glove and Premium Heart add 13 and 99 Attack respectively. The Strength paths in @fig:growth-plot give an estimated range of $A_L in [#(attacks.first()), #(attacks.last())]$ over levels 1–99.

#diagram(caption: [Base damage by Attack and level, with a logarithmic color scale.])[#damage-map] <fig:damage-map>

=== Syntax

`growth` holds the Strength data from @fig:growth-plot. The expression `#damage-map` places the heatmap in the document.

#damage-map-code

== Built-in color maps

`color` sets the palette for both the heatmap and its color bar. The default is `":docdes"`. Each strip runs from low to high values.

#let heatmap-swatches = {
  import "src/formula.typ": heat-colors, heat-palette, heat-image

  let swatches = heat-colors.keys().map(name => {
    let spec = ":" + name
    let palette = heat-palette(spec)
    (
      raw("color: " + repr(spec), lang: "typc"),
      heat-image(palette, palette.len(), 1, 100%, 9.5mm),
    )
  })

  grid(
    columns: (auto, 1fr), column-gutter: 8mm, rows: (8mm, 16mm),
    align: left + horizon,
    eyebrow[Syntax],
    grid(
      columns: (1fr, 1fr, 1fr), align: (left, center, right),
      eyebrow[Low  0], eyebrow[0.5], eyebrow[High  1],
    ),
    grid.hline(stroke: 0.6pt + rule),
    ..swatches.flatten(),
    grid.hline(stroke: 0.6pt + rule),
  )
}

#heatmap-swatches

=== Diverging color maps

`":coolwarm"` marks the midpoint in light gray and `":icefire"` in near-black. The two sides represent deviations in opposite directions.
With linear scaling, `colorbar: (range: (-100, 100),)` places zero at the center.

=== Heatmap parameters

`heatmap-des(xs, ys, f)` samples both axes at equal intervals, including the endpoints. Each color represents the value of `f(x, y)`.

#let heatmap-parameters = {
  import "src/formula.typ": heat-scale, heat-palette, heat-row, heat-image
  set text(size: 10.5pt)
  set par(justify: false, leading: 0.55em)

  let field(name, default, description) = (pad(left: 3mm, name), default, description)
  let group(name, ..rows) = grid(
    columns: (30mm, 24mm, 1fr), column-gutter: 3mm, row-gutter: (1.8mm, 2.5mm, 4mm),
    align: left + top,
    eyebrow(name), eyebrow[Default], eyebrow[Description],
    grid.cell(colspan: 3, line(length: 100%, stroke: 0.6pt + rule)),
    ..rows.pos().flatten(),
  )

  let norm-comparison = {
    let norms = (":linear", ":sqrt", ":log", ":rev")
    let values = range(1, 101)
    let norm-strip(norm) = {
      let bar = heat-scale((values,), norm, ticks: none)
      let palette = heat-palette(":docdes", reverse: bar.reverse)
      let pixels = heat-row(values, bar.normalize, palette)
      stack(dir: ttb, spacing: 1.6mm,
        align(center, raw("norm: " + repr(norm), lang: "typc")),
        heat-image(pixels, values.len(), 1, 100%, 6mm),
      )
    }
    grid(
      columns: (1fr,) * norms.len(), column-gutter: 5mm,
      ..norms.map(norm-strip),
    )
  }

  stack(dir: ttb, spacing: 7mm,
    group([Sampling],
      (required[`xs`] + [, ] + required[`ys`], [—],
        [Axis bounds as `(low, high)` in increasing order.]),
      (required[`f`], [—], [A function `f(x, y)` that returns a finite number.]),
      ([`samples`], [`auto`],
        [Integer bounds give one sample per integer, otherwise 128. A count applies to both axes. `(nx, ny)` sets each separately. Minimum 2 per axis.]),
      ([`title`], [`[]`], [Centered over the plot, axes and color bar together.]),
      ([`size`], [`auto`], [Plot area only. Defaults to `(100%, 94mm)`.]),
    ),
    group([Axes],
      ([`x`, `y`], [`(:)`], [Tick spacing is independent of sampling density.]),
      field([`label`], [`[]`], [Axis title.]),
      field([`position`], [`":center"`], [`":end"` moves the title to the right or top end.]),
      field([`ticks`], [`auto`],
        [A positive step or increasing positions that start and end at the bounds. `none` hides marks but keeps numbers.]),
      field([`major-ticks`\ `minor-ticks`], [`true`\ `false`],
        [`true` shows marks. `false` or `none` hides them.]),
      field([`minor`], [`4`], [Minor ticks per full major interval or an array of positions.]),
    ),
    group([Color bar],
      ([`colorbar`], [`auto`], [Appears on the right by default. `none` hides it.]),
      field([`label`], [`[]`], [Centered above the bar.]),
      field([`range`], [`auto`],
        [Values outside `(low, high)` take the nearest end color. Defaults to the first and last explicit ticks or the sample extremes.]),
      field([`ticks`], [`auto`], [A positive step or an array of positions. `none` hides marks and numbers.]),
    ),
    group([Mapping],
      ([`color`], [`":docdes"`], [A preset, an array of at least two colors or a Typst gradient.]),
      ([`norm`], [`":linear"`],
        [`":sqrt"` emphasizes low values. `":log"` needs positive samples and limits. `":rev"` reverses colors while keeping ticks fixed. `(":log", ":rev")` combines both.]),
    ),
    norm-comparison,
  )
}

#heatmap-parameters

== Density plots

`density-des` displays one discrete distribution per column. The example uses the starting Strength in @fig:growth-plot and the rule in @eq:strength-growth. Each $U_L$ is independent and uniform on $\{1, dots, 8\}$.

#let strength-probability-code = example-code("strength-probability", leading: 0.4em)
// region strength-probability
#let compute-strength() = {
  let distributions = (("11": 1.0),)
  for G in strength-targets {
    let next = (:)
    for (s, p) in distributions.last() {
      let S = int(s)
      for u in range(1, 9) {
        let key = str(strength-step(S, G, u))
        next.insert(key, next.at(key, default: 0) + p / 8)
      }
    }
    distributions.push(next)
  }
  distributions
}

#let strength-distributions = if "export-strength" in sys.inputs {
  compute-strength()
} else {
  let rows = csv("data/strength.csv", row-type: dictionary)
  assert.eq(rows.len(), strength-targets.len() + 1)
  rows.enumerate().map(((i, row)) => {
    assert.eq(int(row.remove("level")), i + 1)
    let values = row.pairs().map(((s, p)) => (s, float(p)))
    assert(values.all(((s, p)) => 0 <= p and p <= 1))
    assert(calc.abs(values.map(((s, p)) => p).sum() - 1) < 1e-12)
    values.filter(((s, p)) => p > 0).to-dict()
  })
}

#let strength-probability(L, S) = {
  let distribution = strength-distributions.at(L - 1)
  distribution.at(str(S), default: 0)
}
// endregion strength-probability

#let strength-density-code = example-code("strength-density", leading: 0.42em)
// region strength-density
#import "lib.typ": density-des
#density-des(
  range(89, 100), range(86, 97), strength-probability,
  x: [Level $L$], y: [Strength $S$], cell: 12mm,
  caption: [Tifa’s Strength distribution at levels 89–99. Each column represents a level
    and each row a Strength value. Darker cells indicate higher probability.],
) <fig:strength-density>
// endregion strength-density

=== Syntax

Each cell’s probability is its weight divided by the total weight in its column. Percentages show at most one decimal place. `<0.1%` indicates a positive probability below 0.1%. A zero weight displays as `0%`.

#strength-density-code

=== Probability recurrence

The first column of `data/strength.csv` gives the level. The other 86 columns give the probabilities for Strength values 11 through 96.

Strength starts at 11. Each step splits a value’s probability $p$ equally across eight paths of weight $p\/8$. Paths reaching the same Strength contribute to a single total.

=== Calculation, import and lookup

`compute-strength` reuses `strength-targets` and `strength-step` from @eq:strength-growth. The export script generates the CSV. The manual reads it at compile time.

#strength-probability-code

`strength-probability(L, S)` returns the probability of Strength $S$ at level $L$, or zero for an unlisted value.

=== One step of the distribution

Substituting $S_1 = 11$ and $G(2) = 12$ in @eq:strength-growth gives $S_2 = 11 + floor(U_2 / 3)$.

#import "src/formula.typ": density-percent
#{
  let rolls = range(1, 9)
  let scores = rolls.map(u => strength-step(11, strength-targets.first(), u))
  let groups = scores.dedup()
  let shades = (rgb("#d6efed"), rgb("#c3e4f5"), rgb("#cedcf8"))
  let shade(s) = shades.at(groups.position(value => value == s))

  let probability-cell(s) = {
    let count = scores.filter(value => value == s).len()
    let percent = density-percent(strength-probability(2, s))
    grid.cell(colspan: count, fill: shade(s), [#count/#rolls.len() = #percent])
  }
  grid(
    columns: (30mm, ..(1fr,) * rolls.len()), rows: (8mm, 9mm, 10mm),
    gutter: 0.5mm, align: center + horizon,
    eyebrow[Roll $U_2$], ..rolls.map(u => [#u]),
    eyebrow[Strength $S_2$], ..scores.map(s => grid.cell(fill: shade(s), [#s])),
    eyebrow[Probability], ..groups.map(probability-cell),
  )
}

Three rolls, $U_2 in \{3, 4, 5\}$, yield Strength 12. Thus `strength-probability(2, 12)` returns `0.375`.

== CSV matrices

`csv` reads a matrix whose first row and column give the axis coordinates. A lookup function returns the value for each pair of coordinates. `heatmap-des` maps that value to a color.

#eyebrow[FINAL FANTASY VII / TIFA’S LIMIT GAUGE]

=== Computing the samples

The horizontal coordinate $d_i = D_i \/ H_max$ is damage per hit as a fraction of maximum HP. The vertical coordinate $n_i$ counts hits. The model starts with an empty gauge and assumes equal damage on all $n_i$ hits.

#formula([$
  Delta G = min {
    G_max - G, floor(2^(8 + s) / K(c, ell) floor(300 d_i))
  }
$ <eq:limit-gain>],
  terms: (
    ($Delta G$, [Gain per hit]), ($G$, [Gauge before hit]), ($G_max$, [Full gauge (255)]),
    ($c$, [Character ID]), ($ell$, [Limit level]), ($s$, [Status exponent]),
  ),
)

The divisor $K(c, ell)$ depends on the character and Limit level. The table lists Tifa’s values.

#let tifa-divisors = (120, 334, 509, 566)
#table-des(
  (align(center)[Limit level $ell$], align(center)[$K("Tifa", ell)$]),
  tifa-divisors.enumerate().map(((i, k)) => (i + 1, k)),
  transpose: true, widths: (40mm, 1fr, 1fr, 1fr, 1fr),
  column-fill: (rgb("#e0ebfc"), none),
)

Sadness, normal status and Fury correspond to $s = -1$, $0$ and $1$. The example uses normal status and Limit level 1, so $s = 0$ and $K = 120$. The fill ratio $eta$ is the accumulated gauge value divided by its capacity.

$
  eta(d_i, n_i) = min {1, n_i / G_max floor(2^8 / 120 floor(300 d_i))}.
$ <eq:limit-efficiency>

=== CSV structure

In `data/limit-gain.csv`, `n` counts hits. The other headers give the damage percentage per hit. Each row accumulates gains from @eq:limit-gain up to a maximum of 255.

#raw(file-text("data/limit-gain.csv").trim(), block: true)

=== Mapping coordinates to color

The horizontal axis shows damage per hit as a percentage of maximum HP. A value of `10` means $d_i = 0.10$. The vertical axis counts hits. Each cell takes one gauge value from the CSV and displays the fill ratio from @eq:limit-efficiency.

#let limit-map-code = example-code("limit-map", leading: 0.42em)
// region limit-map
#import "lib.typ": heatmap-des
#let rows = csv("data/limit-gain.csv", row-type: dictionary)
#let gains = rows.map(row => (row.n, row)).to-dict()

#let efficiency(d, n) = {
  let gain = int(gains.at(str(n)).at(str(d)))
  100 * gain / 255
}

#let limit-map = heatmap-des(
  (1, 12), (1, 8), efficiency,
  x: (label: [$d_i$ (%)], ticks: 1),
  y: (label: [$n_i$], ticks: 1, position: ":center"),
  title: [Fill ratio $eta$ (%)],
  colorbar: (range: (0, 100), ticks: 20),
  color: ":mako", norm: ":rev", size: (80%, 70mm),
  caption: [Tifa’s Limit gauge fill ratio.],
)
// endregion limit-map

#limit-map <fig:limit-map>

=== Import and rendering

With `row-type: dictionary`, `csv` uses the first row as field names and returns one dictionary per record. `gains` indexes rows by hit count. `efficiency` converts coordinates to string keys and returns a percentage. `#limit-map` renders @fig:limit-map.

#limit-map-code
