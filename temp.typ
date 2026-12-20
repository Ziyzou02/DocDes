// 封面读取标题和作者，页眉显示日期。三项设置同时写入 PDF 文档属性。
#import "lib.typ": *

#show: docdes.with(
  title: "项目策划书",
  author: "策划组",
  date: auto,
)

#cover(subtitle: [Game Design Document])
#contents()

= 项目概述

== 设计目标

// 目标用户、核心体验与验收条件。

= 核心玩法

// 玩家操作、玩法循环与胜负条件。

= 系统设计

// 系统规则、状态转换与异常处理。

= 数值设计

// 属性定义、计算公式与取值范围。

= 界面与交互

// 信息层级、操作路径与状态反馈。
