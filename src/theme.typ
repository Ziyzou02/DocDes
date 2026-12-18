// 页面、目录和正文共用的色板。
#let glacier-gray = rgb("#f1f5f7")
// 封面页脚短线与主体强调色独立。
#let cover-frame = rgb("#1338ce")
#let amber = rgb("#d98200")
#let cover-accent = amber
#let ink = rgb("#132f46")
#let body-color = rgb("#2c4354")
#let muted = rgb("#556e80")
#let accent = rgb("#007f79")
#let klein-blue = rgb("#002fa7")
#let chapter-red = rgb("#d51c12")
#let rule = rgb("#c8d9dd")
#let mist = rgb("#edf6f5")
#let contents-gradient = gradient.linear(
  luma(218), luma(112), luma(218), relative: "self",
)

// 用归一化的高斯函数采样色带。两端取起始色，中点取末色。
// sigma 以版心宽度为单位，值越小，中间的颜色越集中。
#let header-gradient = {
  let sigma = 0.19
  // 两端浅粉，经青、蓝渐变至中央深紫。
  let palette = gradient.linear(
    (rgb("#ff9bc6"), 0%), (rgb("#28b8e1"), 30%),
    (rgb("#3667ec"), 60%), (rgb("#4816ae"), 100%),
  )
  let gaussian(d) = calc.exp(-0.5 * calc.pow(d / sigma, 2))
  let edge = gaussian(0.5)
  let stops = range(129).map(i => {
    let weight = (gaussian(i / 128 - 0.5) - edge) / (1 - edge)
    palette.sample(weight * 100%)
  })
  gradient.linear(..stops)
}

#let two-digits(n) = if n < 10 { "0" + str(n) } else { str(n) }

#let caption(body) = text(9pt, fill: muted, body)
#let supplement-label(body) = text(fill: black, body)
#let eyebrow(body) = text(9pt, weight: "semibold", tracking: 0.12em, fill: klein-blue, body)
