# DocDes · Docs Design

DocDes is an A4 Typst template for game design documents. It supports English and Chinese text, a linked table of contents, automatic numbering and cross-references.

**[Download the English manual (PDF)](https://github.com/Ziyzou02/DocDes/releases/latest/download/manual.en.pdf)** · [English template](temp.typ) · [Manual source](manual.typ) · [Component library](lib.typ) · [Component reference](docs/reference.md) · [Bundled fonts](fonts/) · [中文版](https://github.com/Ziyzou02/DocDes/tree/codex/zh)

![](universe/docs/map2d.png)

## Building the documents

The following commands run from the project root with Typst 0.15.1. The bundled fonts require no system installation.

```sh
typst compile --font-path fonts --input fonts=portable temp.typ
typst compile --font-path fonts --input fonts=portable manual.typ
```

The first command produces `temp.pdf`, a starter document with five sections. The second produces `manual.pdf`, the *Game Design Manual*.

The template imports the public components with `#import "lib.typ": *`. The `docdes.with` settings control the title, author and date. The option `lang: "en"` selects English labels for the cover, contents, figures, tables, equations and behavior trees.

## Manual guide

Page numbers start at 01 after the cover and contents. Each chapter links to its source.

| Pages | Chapter | Main components |
| --- | --- | --- |
| 01–04 | [Flowcharts](manual.typ#L56) | `game-loop`, `flowchart` |
| 05–07 | [Behavior trees](manual.typ#L230) | `behavior-tree` |
| 08–14 | [Tables and grids](manual.typ#L343) | `map2d`, `table-des`, `segmented-scale` |
| 15–17 | [Timelines](manual.typ#L705) | `timeline` |
| 18–28 | [Formulas and visualization](manual.typ#L825) | `formula`, `plot-des`, `heatmap-des`, `density-des` |

Each code listing comes from the same source that renders the example. In [manual.typ](manual.typ), `// region` and `// endregion` mark the boundaries of each example. The CSV table reads [vek-advanced.csv](data/vek-advanced.csv).

## License and distribution

The [MIT License](LICENSE) covers the component library, documentation and other original DocDes files except for [`universe/template/`](universe/template/). The files in that directory use [MIT-0](universe/LICENSE-MIT-0). Distribution of those files or their modifications requires neither attribution nor a copy of the license.

[Third-party fonts](fonts/README.md) retain their own licenses. Neither grant covers third-party game assets or data.

The [Typst Universe candidate](universe/README.md) uses built-in fonts. The downloadable package excludes the English manual, the README preview images and the manual's sample data.

The build uses Python 3.11 or later and Typst 0.15.1. From the project root, `python tools/prepare_universe.py` initializes a project, compiles the template and README examples, and writes the package and PDF preview to `build/universe/`. The optional `--refresh-docs` flag also regenerates the English manual and preview images in `universe/docs/`.
