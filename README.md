# DocDes · Docs Design

DocDes 是一套面向游戏策划的 Typst A4 文档模板，支持中英混排、自动目录、图表编号与交叉引用。

**[下载使用手册（PDF）](https://github.com/Ziyzou02/DocDes/releases/latest/download/manual.pdf)** · [English](README.en.md) · [策划书模板](temp.typ) · [手册源码](manual.typ) · [组件参考](docs/reference.md) · [字体与许可](fonts/README.md)

## 编译文档

项目已通过 Typst 0.15.1 验证。以下命令在项目根目录执行，使用仓库附带的字体，无需另行安装。

```sh
typst compile --font-path fonts --input fonts=portable temp.typ
typst compile --font-path fonts --input fonts=portable manual.typ
```

`temp.pdf` 为策划书，`manual.pdf` 为《策划案设计手册》。[temp.typ](temp.typ) 通过 `#import "lib.typ": *` 导入组件，`docdes.with` 统一设置标题、作者和日期。

## 手册导航

| 正文页 | 章节 | 主要组件 |
| --- | --- | --- |
| 01–04 | [流程图设计](docs/reference.md#流程图设计) | `game-loop`、`flowchart` |
| 05–07 | [行为树设计](docs/reference.md#行为树设计) | `behavior-tree` |
| 08–14 | [表格设计](docs/reference.md#表格设计) | `map2d`、`table-des`、`segmented-scale` |
| 15–17 | [时间轴设计](docs/reference.md#时间轴设计) | `timeline` |
| 18–28 | [公式与可视化](docs/reference.md#公式与可视化) | `formula`、`plot-des`、`heatmap-des`、`density-des` |

[样例源码索引](docs/reference.md#样例源代码定位) 按正文页码列出各图表在 `manual.typ` 中的定位标识。

## 许可与分发

DocDes 组件库、文档及其他原创文件采用 [MIT 许可证](LICENSE)，其中 [`universe/template/`](universe/template/) 目录单独采用 [MIT-0 许可证](universe/LICENSE-MIT-0)。使用或分发该目录中的模板及其修改版本无需保留署名或许可文本。

[第三方字体](fonts/README.md)沿用各自的许可。上述授权不涵盖第三方游戏素材与数据。

[Typst Universe 候选包](universe/README.md)使用 Typst 内置字体。英文手册和预览图仅用于文档页面，下载包不含这两项及手册样例数据。

构建环境为 Python 3.11 及以上版本和 Typst 0.15.1。在项目根目录运行 `python tools/prepare_universe.py` 可验证模板初始化、编译模板和 README 示例，并在 `build/universe/` 下生成候选包与预览 PDF。附加 `--refresh-docs` 参数可同时更新 `universe/docs/` 中的英文手册和预览图。
