#include("jindibei-style.typ")
#set document(title: "论文的题目（三号黑体）", author: ())

#let song-font = jindi-kai-font
#let hei-font = ("Heiti SC", "STHeiti", "Songti SC")
#let mono-font = ("Ubuntu Mono", "Courier New")
#let red-note(body) = body
#let blue-note(body) = body
#let hei(body, size: 12pt) = text(
  font: hei-font,
  weight: "bold",
  size: size,
)[#body]
#let dots = [......]
#let cn-heading-number(..nums) = {
  let ns = nums.pos()
  if ns.len() == 1 {
    numbering("一、", ns.at(0))
  } else {
    numbering("1.1", ..ns)
  }
}

#let three-line-table(caption, columns, header, body, inset: (x: 0.35em, y: 0.52em), cell-align: center) = {
  let col-count = header.len()
  let body-rows = calc.floor(body.len() / col-count)
  let bottom-y = body-rows + 1
  let styled-header = header.map(cell => strong(cell))

  block(width: 100%, breakable: false)[
    #align(center)[
      #box[
        #align(center)[#text(font: hei-font, size: 12pt, weight: "bold")[#caption]]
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

#set enum(numbering: "1.", spacing: 0.18em)
#show figure.caption: it => align(center)[#text(size: 12pt, weight: "bold")[#it]]

#align(center)[
  #v(27mm)
  #hei([2026 第十届“数维杯”大学生], size: 25pt)\
  #hei([数学建模挑战赛论文], size: 25pt)
]

#v(14mm)
#grid(
  columns: (70pt, 1fr),
  align: (center, horizon),
  column-gutter: 18pt,
  [#hei([题 #h(1.2em) 目], size: 14pt)],
  [
    #jindi-paper-title([论文题目])
    #line(length: 100%, stroke: 1.1pt)
  ],
)

#v(14mm)
#jindi-abstract-title()

#v(9mm)
// [[MMA-PLACEHOLDER:ABSTRACT]]

#v(1.4em)
#jindi-keywords([关键词1；关键词2；关键词3])

#pagebreak()

#align(center)[#v(22mm)#text(size: 18pt, font: hei-font, weight: "bold")[目录]]
#v(1.5em)
#outline(title: none, depth: 3)

#pagebreak()
#set heading(numbering: cn-heading-number)
#set enum(numbering: "1.", spacing: 0.72em)

#include("sections/Introduction.typ")
#include("sections/2_analysis.typ")
#include("sections/3_assumptions.typ")
#include("sections/4_symbols.typ")
#include("sections/5_problem1.typ")
#include("sections/6_problem2.typ")
#include("sections/7_problem3.typ")
#include("sections/8_evaluation.typ")
#include("sections/Appendices1.typ")
#include("sections/A_code.typ")
