# DocDes 字体来源与许可

本目录包含 5 个字体族的 14 个原始 TTF 文件。字体文件与各自的版权声明、许可文本一同分发。所有路径均相对于本目录。

| 字体族 | 字形 | 版本与来源 | 许可文本 |
| --- | --- | --- | --- |
| LXGW WenKai Lite | Light、Regular、Medium | [霞鹜文楷轻便版 v1.521](https://github.com/lxgw/LxgwWenKai-Lite/releases/tag/v1.521) | [SIL OFL 1.1](lxgw-wenkai-lite/OFL.txt) |
| Liberation Serif | Regular、Italic、Bold、Bold Italic | [Debian fonts-liberation2 2.1.5-1](https://deb.debian.org/debian/pool/main/f/fonts-liberation2/fonts-liberation2_2.1.5-1_all.deb) | [SIL OFL 1.1 与版权声明](liberation-serif/copyright) |
| Kalam | Regular、Bold | [Google Fonts · ba5b6e5](https://github.com/google/fonts/tree/ba5b6e57f9ba58c967fbe54dafb5eaa12fcc77c9/ofl/kalam) | [SIL OFL 1.1](kalam/OFL.txt) |
| Anton | Regular | [Google Fonts · ba5b6e5](https://github.com/google/fonts/tree/ba5b6e57f9ba58c967fbe54dafb5eaa12fcc77c9/ofl/anton) | [SIL OFL 1.1](anton/OFL.txt) |
| DejaVu Sans Mono | Regular、Oblique、Bold、Bold Oblique | [DejaVu Fonts 2.37](https://github.com/dejavu-fonts/dejavu-fonts/releases/tag/version_2_37) | [许可文本](dejavu-sans-mono/LICENSE)与[作者名单](dejavu-sans-mono/AUTHORS) |

## 编译与分发

以下命令在项目根目录执行。第一条列出仓库字体和 Typst 内置字体，第二条在禁用系统字体的条件下编译策划书。

```sh
typst fonts --font-path fonts --ignore-system-fonts
typst compile --font-path fonts --input fonts=portable --ignore-system-fonts temp.typ
```

仓库不包含 Times New Roman、Segoe Script 和 Impact 字体文件。默认配置使用本机安装的相应字体。Windows 随附字体的再分发条件见 [Microsoft 字体再分发说明](https://learn.microsoft.com/en-us/typography/fonts/font-faq#redistribution-and-extended-rights)。
