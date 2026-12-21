# DocDes

DocDes formats A4 game design documents with a cover, a linked table of contents,
numbered chapters, and cross-references. Body page numbers start at 01.

## Project setup

```sh
typst init @preview/docdes:1.0.0 design
typst compile design/main.typ
```

The starter project uses Typst's built-in fonts. In `main.typ`, `docdes.with`
sets the document title, author, and language. The header shows the compilation
date by default. The setting `date: none` hides it. Chinese headings and captions
require `lang: "zh"` and an available Chinese font such as
`font-zh: "LXGW WenKai Lite"`.

## Components

Individual components also work in existing documents. The following example
draws a repeating sequence of player actions.

```typ
#import "@preview/docdes:1.0.0": game-loop, node

#game-loop(
  node("plan", [Plan route], kind: ":goal"),
  node("travel", [Travel]),
  node("collect", [Collect ore], kind: ":reward"),
  node("return", [Return to base]),
)
```

| Component | Purpose |
| --- | --- |
| `flowchart`, `game-loop` | Directed graphs and cyclic sequences |
| `behavior-tree` | Decisions, conditions, and actions |
| `map2d` | Tile maps with layered terrain and units |
| `table-des`, `segmented-scale` | Data tables, CSV input, and discrete value scales |
| `timeline` | Discrete frames, continuous intervals, and events |
| `formula`, `plot-des` | Equations, line charts, and scatter plots |
| `heatmap-des`, `density-des` | Heatmaps and probability distributions |

## License

DocDes is distributed under the MIT License.
