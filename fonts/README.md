# DocDes font sources and licenses

This directory contains 14 TTF files from five font families. Each family includes its own copyright and license notices.

| Family | Styles | Source | License |
| --- | --- | --- | --- |
| LXGW WenKai Lite | Light, Regular, Medium | [LXGW WenKai Lite v1.521](https://github.com/lxgw/LxgwWenKai-Lite/releases/tag/v1.521) | [SIL OFL 1.1](lxgw-wenkai-lite/OFL.txt) |
| Liberation Serif | Regular, Italic, Bold, Bold Italic | [Debian fonts-liberation2 2.1.5-1](https://deb.debian.org/debian/pool/main/f/fonts-liberation2/fonts-liberation2_2.1.5-1_all.deb) | [SIL OFL 1.1 and copyright notice](liberation-serif/copyright) |
| Kalam | Regular, Bold | [Google Fonts · ba5b6e5](https://github.com/google/fonts/tree/ba5b6e57f9ba58c967fbe54dafb5eaa12fcc77c9/ofl/kalam) | [SIL OFL 1.1](kalam/OFL.txt) |
| Anton | Regular | [Google Fonts · ba5b6e5](https://github.com/google/fonts/tree/ba5b6e57f9ba58c967fbe54dafb5eaa12fcc77c9/ofl/anton) | [SIL OFL 1.1](anton/OFL.txt) |
| DejaVu Sans Mono | Regular, Oblique, Bold, Bold Oblique | [DejaVu Fonts 2.37](https://github.com/dejavu-fonts/dejavu-fonts/releases/tag/version_2_37) | [License](dejavu-sans-mono/LICENSE) and [authors](dejavu-sans-mono/AUTHORS) |

## Compilation and distribution

The first command lists bundled and built-in fonts. The second compiles the starter document from the project root with system fonts disabled.

```sh
typst fonts --font-path fonts --ignore-system-fonts
typst compile --font-path fonts --input fonts=portable --ignore-system-fonts temp.typ
```

The default profile uses local installations of Times New Roman, Segoe Script and Impact. These fonts are absent from the repository. [Microsoft’s font FAQ](https://learn.microsoft.com/en-us/typography/fonts/font-faq#redistribution-and-extended-rights) describes redistribution terms for fonts supplied with Windows.
