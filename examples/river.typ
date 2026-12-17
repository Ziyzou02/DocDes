#import "../src/docdes.typ": docdes, cover, contents
#import "../src/theme.typ": ink, accent, mist, rule, caption, eyebrow
#import "graphics.typ": sound-strip, route

#show: docdes.with(
  title: "听见河岸 · 城市声音漫步策划案",
  author: "DocDes",
  margin: (x: 22mm, top: 32mm, bottom: 25mm),
  font-zh: "LXGW WenKai Lite",
  font-en: "Times New Roman",
  // date: datetime(year: 2026, month: 12, day: 17),
)

// 封面
#cover(
  [听见河岸],
  kicker: [城市声音漫步策划案 #h(3mm) / #h(3mm) VOL. 01],
  subtitle: [Riverside Sound Walk],
  artwork: image("../assets/river.svg", width: 100%, alt: "夕阳下，一叶红色划艇驶过拱桥旁的河面。"),
  intro: [
    #text(16pt, weight: 650, fill: ink)[把一段河岸，寄给没来过的人。]
    #v(2mm)
    沿河步行 1.2 公里，在桥洞、芦苇滩和旧渡口各停一次。每人收集一段声音，配上一句给陌生人的话，做成一张可以听的明信片。
  ],
)

// 目录自带前后分页，章节增删后自动更新。
#contents()

= 项目构想

#text(16pt, fill: ink, weight: 500)[闭上眼睛，你还能认出这条河吗？]

每天经过老桥的人，多半记得桥的颜色。可一辆自行车从桥上驶过时，桥洞里的回声会拖多久？我们邀请附近居民带一位第一次来河边的朋友，用耳朵重新走一遍熟悉的路。

#v(5mm)
#sound-strip()
#v(4mm)

== 一张声音明信片

每两人一组，一人听，一人记，到下一站时交换。两人分别挑出最想寄走的 15 秒，把录音地点和一句话写在纸卡背面。#footnote[可用手机自带的录音机。只想听的人可以用文字描述声音，纸卡同样收录。]

#block(width: 100%, fill: mist, inset: 6mm)[
  #eyebrow[渡口来信   /   17:24]
  #v(1.8mm)
  “船早就开走了，系船的铁环还在一下一下地敲着石头。”
]

活动结束后，编辑把纸卡扫描件和录音做成电子明信片，交给作者自行转寄。作者也可以只带走纸卡，把声音留在自己的手机里。

== 首场试走

先招募 *12 人*，由两名带队员一前一后陪走。回到集合点后，将六组的纸卡打乱，交换试听。收信人能否凭声音猜中地点，是下一次选点的依据。

#v(6mm)
#grid(
  columns: (1fr, 1fr, 1fr), column-gutter: 9mm,
  ..(("6", "组搭档"), ("90", "分钟全程"), ("12", "张声音明信片")).map(
    pair => block(width: 100%, stroke: (top: 0.6pt + rule), inset: (top: 4mm))[
      #text(23pt, fill: accent, weight: 550, pair.first())
      #h(1mm)#caption(pair.last())
    ],
  ),
)

#pagebreak(weak: true)
= 路线与现场流程

从老桥向东出发，沿同一侧河堤步行至旧渡口。去程分三站采集，返程不再布置任务，留给搭档聊聊各自听见了什么。

#v(3mm)
#route()
#v(1mm)
#caption[单程 600 米，原路返回。图中距离为示例，实际以踏勘结果为准。]

== 三次停留

#let stop(letter, name, duration, body) = block(
  width: 100%, breakable: false, stroke: (top: 0.6pt + rule),
  inset: (y: 4.5mm), above: 0pt, below: 0pt,
)[
  #grid(
    columns: (10mm, 32mm, 1fr), column-gutter: 2mm,
    text(13pt, weight: 600, fill: accent, letter),
    [*#name* #linebreak() #caption(duration)],
    body,
  )
]

#stop("A", "老桥下", "16:30 – 16:45")[
  集合、配对，试录一段脚步声。轮流在桥洞内外拍一次手，比较回声消失的速度。
]
#stop("B", "芦苇滩", "16:45 – 17:10")[
  步行至木栈道，背风站定。先听一分钟，再把手机转向芦苇，找出风吹过叶片的声音。
]
#stop("C", "旧渡口", "17:10 – 17:30")[
  沿岸走到候船亭，等一艘船经过。汽笛、浪花和铁环声里，选出最想留给收信人的一段。
]

== 返程与交换

17:30 集合返程，预留 15 分钟步行。回到桥下后，每人写好卡片，抽取另一组的来信，由录音者当场播放。18:00 清点人数，收回借用的设备。#footnote[各站时段包含前往该站的步行时间。遇到封路或恶劣天气则延期。]

#pagebreak(weak: true)
= 执行与预算

#eyebrow[PRODUCTION PLAN]
#v(1mm)
试走暂定在周六傍晚举行。制作人负责招募和物料，两名带队员负责沿途停留与清点人数，编辑在活动后整理获准分享的作品。

== 筹备日程

#table(
  columns: (30mm, 27mm, 1fr),
  table.header([时间], [负责人], [交付内容]),
  [提前 14 天], [带队员], [走完全程，标记三处停留点和最近的出口。],
  [提前 7 天], [制作人], [确认 12 名参与者，发出集合地图和设备清单。],
  [提前 1 天], [制作人], [确认天气与通行情况，通知是否如期出发。],
  [活动当天], [带队员], [按路线带队，记录到场人数与完成作品数。],
  [结束后 3 天], [编辑], [寄出电子明信片，向作者确认可公开的版本。],
)

== 单场预算

#table(
  columns: (1fr, 1fr, 32mm), align: (left, left, right),
  table.header([项目], [计价方式], [金额（元）]),
  [带队服务], [2 人 × 300 元], [600],
  [纸卡与信封], [15 套 × 8 元], [120],
  [防风麦克风租借], [6 套 × 30 元], [180],
  [机动费用], [按小计的 10% 预留], [90],
  table.hline(stroke: 0.9pt + accent),
  [*合计*], [#caption[人民币 · CNY]], [*990*],
)
#caption[估算按 12 人到场、另备 3 套纸卡计算。制作与编辑由项目组承担。]

== 下一场的判断依据

若至少 10 人完成明信片，且至少 8 位收信人能听出录音地点，则保留原路线。否则先回访参与者，找出最难辨认的一站，再安排复走。#footnote[本策划案为虚构示例。点位、报价与验收目标仅用于演示文档排版。]
