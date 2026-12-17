#import "../src/theme.typ": *

// 示意波形由固定函数生成，不依赖音频文件。
#let sound-strip() = block(
  width: 100%, inset: (x: 7mm, y: 6mm), fill: ink, breakable: false,
)[
  #set text(fill: white, size: 9pt, tracking: 0.06em)
  #grid(columns: (1fr, auto), [FIELD RECORDING   /   03], [00:15])
  #v(4mm)
  #layout(size => {
    let count = 128
    let step = size.width / count
    grid(
      columns: (1fr,) * count, align: center + horizon,
      ..range(count).map(i => {
        let x = i / count
        let pulse(t, w) = calc.exp(-calc.pow((x - t) / w, 2))
        let amp = pulse(0.17, 0.052) + 0.55 * pulse(0.34, 0.09) + pulse(0.62, 0.08) + 0.68 * pulse(0.85, 0.05)
        let phase = i * 4.7rad + 1rad * calc.cos(i * 0.83rad)
        let height = 1mm + 18mm * amp * (0.23 + 0.77 * calc.abs(calc.sin(phase)))
        rect(width: step * 0.52, height: height, radius: step, fill: if i in range(74, 84) { rgb("#ffac80") } else { rgb("#78e1d0") })
      }),
    )
  })
]

#let route() = block(width: 100%, fill: mist, breakable: false)[
  #image("../assets/route.svg", width: 100%, alt: "沿河向东，由老桥经芦苇滩到达旧渡口。")
  #grid(
    columns: (1fr, 1fr, 1fr), align: center,
    ..("A   老桥下", "B   芦苇滩", "C   旧渡口").map(
      station => pad(y: 3.5mm, text(10pt, weight: 600, fill: ink, station)),
    ),
  )
]
