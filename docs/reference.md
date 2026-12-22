# DocDes component reference

[Project overview](../README.md) · [English manual](../manual.typ) · [Chinese reference](https://github.com/Ziyzou02/DocDes/blob/codex/zh/docs/reference.md)

The `master` branch contains the English edition. The `codex/zh` branch contains the Chinese edition. Both use the same file names and component API. The source links below point to the English examples in this branch.

## Document setup

[The starter document](../temp.typ) imports [the component library](../lib.typ) with `#import "lib.typ": *`. A standalone project also needs `src/` and `assets/docdes.svg` in their original locations. The portable font profile requires the [bundled fonts](../fonts/README.md).

The [build commands](../README.md#building-the-documents) run from the repository root. Replacing `compile` with `watch` enables automatic recompilation when a source file changes.

### Document settings

`#show: docdes.with(...)` sets the page layout and PDF metadata. Both `cover()` and `contents()` are optional. Page numbering starts at 01 on the first body page.

| Parameter | Behavior |
| --- | --- |
| `title` | Supplies the cover and PDF title. The default `none` omits the title. |
| `author` | Accepts a name or an array of names. The default `()` omits the byline. |
| `date` | `auto` uses the compilation date. A `datetime` fixes the date. `none` hides it. |
| `lang` | The English starter sets `"en"` for the byline, contents, captions, references and behavior tree labels. The shared library defaults to `"zh"`. |
| `margin` | A length sets all four A4 page margins. The default is `(x: 22mm, top: 32mm, bottom: 25mm)`. |
| `contents-gap` | Sets the vertical gap between section entries. The default is `4mm`. |

The cover reads the title and author from the document settings. The optional `kicker`, `subtitle`, `artwork` and `intro` fields add cover content. The default contents depth of two includes chapters and sections.

### Fonts

Explicit font settings override the active profile. The command options `--font-path fonts --input fonts=portable` select the repository fonts. Adding `--ignore-system-fonts` verifies that the document compiles without system fonts.

| Parameter | Default | Portable |
| --- | --- | --- |
| `font-en` | Times New Roman | Liberation Serif |
| `font-zh` | LXGW WenKai Lite | LXGW WenKai Lite |
| `font-date`, `font-page` | Segoe Script | Kalam |
| `font-chapter` | Impact | Anton |
| `font-code` | DejaVu Sans Mono | DejaVu Sans Mono |

### Captions and references

A component's `caption` creates a numbered figure or table. The label follows the closing parenthesis, as in [the CSV table](../manual.typ#L625). A reference such as `@tab:csv-table` uses the target's number and localized prefix. The `diagram` wrapper adds a caption to custom content.

For `table-des`, `caption: auto` numbers a labeled table even when it has no caption text. Unlabeled tables remain unnumbered in this mode. An empty caption `[]` requests a number, while `none` suppresses the wrapper. Native display equations and `formula` share an equation counter.

## Example index

The manual renders each example and extracts its listing from the same source region. The following links point to the definitions and calls.

### Flowcharts and behavior trees

| Source | Behavior |
| --- | --- |
| [Game loop](../manual.typ#L67) | `game-loop` closes the path in declaration order. A `branch` adds a conditional shortcut. |
| [State transitions](../manual.typ#L155) | `flowchart` places nodes at explicit coordinates. Edges refer to node IDs independently of the displayed labels. |
| [Branches and merges](../manual.typ#L203) | Multiple paths can share a destination and reconnect to the main loop. |
| [Behavior tree](../manual.typ#L239) | A selector chooses among alternatives. A sequence combines conditions and actions in order. |
| [Subtree](../manual.typ#L315) | `subtree` labels a separately drawn branch. The one-based child indices in `focus` highlight a path. |

### Tables and grids

| Source | Behavior |
| --- | --- |
| [Terrain](../manual.typ#L351) | `map2d` maps characters in equal-length strings to colors and images. |
| [Tile layers](../manual.typ#L385) · [Overlays](../manual.typ#L428) | Images stack from left to right. The overlay matches the terrain dimensions and leaves dots transparent. |
| [Table layout](../manual.typ#L508) · [Transposition](../manual.typ#L600) | `table-des` binds widths, fills and formatting to fields. Transposition places the original headers in the first column. |
| [CSV import](../manual.typ#L625) | The first row supplies field names. Filtering, sorting and limiting operate on records. `fields` selects the displayed columns of [the sample CSV](../data/vek-advanced.csv). |
| [Segmented scales](../manual.typ#L663) | `segmented-scale` renders values with repeated shapes or images. A field's `column-format` can apply the same scale to table cells. |

### Timelines

Both modes use `track`, `interval` and `event`. The `guide` parameter accepts a single time or multiple positions.

- [Discrete time](../manual.typ#L716) uses numbered frames. A bound of 30 covers frames 1 through 30. The value `track.next` on a constructed track denotes the next available frame.
- [Continuous time](../manual.typ#L786) uses elapsed time from zero by default. Intervals can overlap and event markers can vary in shape, size and color.

### Formulas and visualization

| Source | Behavior |
| --- | --- |
| [Equations](../manual.typ#L833) | `formula` sets the equation size and optionally displays a list of terms. Native display math also supports numbering and labels. |
| [Recurrence](../manual.typ#L895) · [Line plots](../manual.typ#L944) | `plot-des` maps samples to series. Axis settings, grid visibility, line styles, legend placement and plot dimensions are independent. |
| [Data markers](../manual.typ#L993) | `style: ":empty"` hides the connecting line. A marker name ending in `-fill` selects a solid shape. |
| [Heatmaps](../manual.typ#L1052) · [Color maps](../manual.typ#L1078) | `heatmap-des` samples a function over two axes. `norm` controls the mapping to color, `samples` sets resolution and `colorbar` sets the scale and ticks. |
| [Probability distributions](../manual.typ#L1194) · [Density plots](../manual.typ#L1232) | `density-des` normalizes each column independently. The example reads the probabilities from [strength.csv](../data/strength.csv). |
| [CSV matrices](../manual.typ#L1338) | Row and column coordinates select values from [limit-gain.csv](../data/limit-gain.csv) for the heatmap. |

### Data export

[The export script](../tools/export_strength.py) runs the recurrence through `typst eval`. The first command checks the existing CSV. The second regenerates it.

```sh
python tools/export_strength.py --check
python tools/export_strength.py
```

[The standalone chart](../examples/strength-density.typ) supports the full distribution, an A4 version with 11 levels per page and a band covering levels 40–70. [The illustration module](../examples/game-figures.typ) contains separate drawings for level layouts, perception, state transitions and timing.

```sh
typst compile --root . --font-path fonts --input fonts=portable examples/strength-density.typ build/strength-density.pdf
typst compile --root . --font-path fonts --input fonts=portable --input format=a4 examples/strength-density.typ build/strength-density-a4.pdf
typst compile --root . --font-path fonts --input fonts=portable --input format=band --ppi 160 examples/strength-density.typ build/strength-band.png
```

## Distribution

[The Universe candidate](../universe/README.md) uses a starter document with built-in fonts. The [build script](../tools/prepare_universe.py) validates the template and README examples before copying the manual and preview images. These assets are excluded from the package archive.
