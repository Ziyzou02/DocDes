// typst compile --root . tests/document.typ build/document-test.pdf
#import "../src/docdes.typ": docdes, cover, contents

#let title = [系统设计说明]
#let authors = ("系统策划组", "战斗策划组")
#let date = datetime(year: 2026, month: 3, day: 7)
#show: docdes.with(title: title, author: authors, date: date)

#cover(subtitle: [System Design])
#contents()

= 设计目标
== 验收条件

#context {
  assert.eq(document.title, title)
  assert.eq(document.author, authors)
  assert.eq(document.date, date)
  assert.eq(query(<docdes-cover>).len(), 1)
  assert.eq(here().page(), 3)
  assert.eq(counter(page).get(), (1,))
}
