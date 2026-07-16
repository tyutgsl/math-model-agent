#include("jindibei-style.typ")
#set document(title: "[论文标题]", author: ())
#set heading(numbering: "1.1")
#set enum(numbering: "1.")
#show figure.caption: it => align(center)[#text(size: 12pt, weight: "bold")[#it]]

#let song = (body) => text(font: ("Songti SC", "STSong"), body)
#let hei = (body) => text(font: ("Heiti SC", "STHeiti", "Songti SC"), weight: "bold", body)
#let kai = (body) => text(font: ("Kaiti SC", "STKaiti", "Songti SC"), body)
#let tight-title(body, size: 22pt) = jindi-paper-title(body)
#let keywords-cn(body) = jindi-keywords(body)
#let running-header = [
  #align(center)[#text(size: 10.5pt)[数学建模竞赛论文]]
  #v(-0.45em)
  #line(length: 100%, stroke: 0.45pt)
]
#let toc-page(title: [目录]) = {
  align(center)[#text(font: ("Heiti SC", "STHeiti", "Songti SC"), size: 15pt, weight: "bold")[#title]]
  v(1em)
  outline(title: none)
  pagebreak()
}
#let references-cn() = [
#heading(level: 1, numbering: none, outlined: false)[参考文献]
#include("references.typ")
]
#let appendix-cn(file: "sections/A_code.typ") = {
  set heading(numbering: "A")
  set par(first-line-indent: 0pt, leading: 0.55em, spacing: 0pt)
  show raw: set text(size: 9pt)
  show raw.where(block: true): set block(above: 0.35em, below: 0pt)
  counter(heading).update(0)
  heading(level: 1)[核心代码]
  include(file)
}

#let three-line-table(caption, columns, header, body, inset: (x: 0.35em, y: 0.52em), cell-align: center) = {
  let col-count = header.len()
  let body-rows = calc.floor(body.len() / col-count)
  let bottom-y = body-rows + 1
  let styled-header = header.map(cell => strong(cell))

  block(width: 100%, breakable: false)[
    #align(center)[
      #box[
        #align(center)[#text(font: ("Heiti SC", "STHeiti", "Songti SC"), size: 12pt, weight: "bold")[#caption]]
        #v(0.6em)
        #table(
          columns: columns,
          align: cell-align,
          stroke: none,
          inset: inset,
          table.hline(y: 0, stroke: 0.8pt),
          table.hline(y: 1, stroke: 0.5pt),
          table.hline(y: bottom-y, stroke: 0.8pt),
          ..styled-header,
          ..body,
        )
      ]
    ]
  ]
}

#v(1.85cm)
#tight-title([[论文标题]], size: 22pt)

#v(2.25cm)
#jindi-abstract-title()
#v(0.6em)
[摘要内容：问题概述 + 每个子问题的方法和数值结果 + 结论]
#keywords-cn([[关键词1]；[关键词2]；[关键词3]])

#pagebreak()
#toc-page()

#include("sections/1_restatement.typ")
#include("sections/2_assumptions.typ")
#include("sections/3_symbols.typ")
#include("sections/4_problem1.typ")
#include("sections/5_problem2.typ")
#include("sections/6_problem3.typ")
#include("sections/7_sensitivity.typ")
#include("sections/8_evaluation.typ")

#references-cn()
#appendix-cn()
