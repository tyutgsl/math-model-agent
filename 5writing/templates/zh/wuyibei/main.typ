#include("jindibei-style.typ")
#set document(title: "[论文标题]", author: ())

#let song-font = jindi-kai-font
#let hei-font = ("Heiti SC", "STHeiti", "SimSun")
#let kai-font = ("KaiTi", "Kaiti SC", "STKaiti", "SimSun")
#let code-font = ("YaHei Consolas Hybrid", "Monaco", "FiraCode Nerd Font")

#set enum(numbering: "1.", spacing: 0.78em)
#show figure.caption: it => text(size: 10pt)[#it]

#let cn-numbering(..nums) = {
  let ns = nums.pos()
  if ns.len() == 1 {
    numbering("一、", ns.at(0))
  } else {
    numbering("1.1", ..ns)
  }
}
#set heading(numbering: cn-numbering)
  width: 100%,
  above: 1.55em,
  below: 1.25em,
)[
  #align(center)[#text(font: hei-font, size: 15.5pt, weight: "bold")[#it]]
]

#let bold = body => text(font: hei-font, weight: "bold", body)
#let center-title(body, size: 22pt) = align(center)[
  #text(font: jindi-kai-font, size: size, weight: "bold")[#body]
]
#let underline(width: 8cm) = box(width: width, baseline: -0.1em)[#line(
  length: 100%,
)]
#let filled-line(body, width: 8cm) = box(width: width, baseline: -0.1em)[
  #align(center)[#body]
  #line(length: 100%)
]
#let pledge-row(label, body, width: 10.6cm) = block(
  above: 0.78em,
  below: 0.34em,
)[
  #label#filled-line(body, width: width)
]
#let toc-entry(title, page, indent: 0pt, size: 12pt) = {
  grid(
    columns: (1fr, auto),
    column-gutter: 0.65em,
    align: (left, right),
    inset: 0pt,
    box(width: 100%)[#h(indent)#text(size: size)[#title]#h(0.45em)#box(
        width: 1fr,
      )[#line(length: 100%, stroke: (
        paint: black,
        thickness: 0.45pt,
        dash: "dotted",
      ))]],
    text(size: size)[#page],
  )
  v(0.62em)
}
#let appendix-title(body) = block(width: 100%, above: 0.95em, below: 0.75em)[
  #align(center)[#text(font: hei-font, size: 15pt, weight: "bold")[#body]]
]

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
#center-title([五一数学建模竞赛])
#v(0.72em)
#center-title([承 #h(0.95em) 诺 #h(0.95em) 书], size: 18pt)
#v(1.15em)

我们仔细阅读了五一数学建模竞赛的竞赛规则。我们完全明白，在竞赛开始后参赛队员不能以任何方式（包括电话、电子邮件、网上咨询等）与本队以外的任何人（包括指导教师）研究、讨论与赛题有关的问题。

我们知道，抄袭别人的成果是违反竞赛规则的, 如果引用别人的成果或其它公开的资料（包括网上查到的资料），必须按照规定的参考文献的表述方式在正文引用处和参考文献中明确列出。

我们郑重承诺，严格遵守竞赛规则，以保证竞赛的公正、公平性。如有违反竞赛规则的行为，我们愿意承担由此引起的一切后果。

我们授权五一数学建模竞赛组委会，可将我们的论文以任何形式进行公开展示（包括进行网上公示，在书籍、期刊和其他媒体进行正式或非正式发表等）。

#pledge-row([参赛题号（从A/B/C中选择一项填写）：], [], width: 8.1cm)
#pledge-row([参赛队号：], [], width: 12.2cm)
#pledge-row([参赛组别（研究生、本科、专科、高中）：], [], width: 7.4cm)
#pledge-row([所属学校（学校全称）：], [], width: 9.6cm)
#block(
  above: 0.7em,
  below: 0.2em,
)[参赛队员：队员1姓名：#filled-line([], width: 8.6cm)]
#block(
  above: 0.28em,
  below: 0.2em,
)[#h(4.3em)队员2姓名：#filled-line([], width: 8.6cm)]
#block(
  above: 0.28em,
  below: 0.2em,
)[#h(4.3em)队员3姓名：#filled-line([], width: 8.6cm)]
#block(
  above: 0.7em,
  below: 0.2em,
)[联系方式：Email：#underline(width: 4.1cm)#h(0.8em)联系电话：#underline(width: 4.1cm)]
#align(
  right,
)[日期：#underline(width: 1.1cm)年#underline(width: 1.1cm)月#underline(width: 1.1cm)日]
#v(0.65em)
#align(right)[#bold[（除本页外不允许出现学校及个人信息）]]

#pagebreak()
#center-title([五一数学建模竞赛])
#v(1em)
#align(center)[#image("image2.png", width: 2in)]
#v(1em)
#align(center)[#bold[题目：#filled-line([[论文标题]], width: 3.4cm)]]
#v(1em)
#jindi-keywords([关键词1；关键词2；关键词3；关键词4；关键词5])
#v(0.55em)
#jindi-abstract-title()

[MMA-PLACEHOLDER:ABSTRACT]

#pagebreak()
#align(center)[#text(
  font: ("Times New Roman", "SimSun", "Songti SC"),
  size: 16pt,
  weight: "bold",
)[Contents]]
#v(1.2em)
#toc-entry([一、 问题重述], [4])
#toc-entry([1.1 问题背景], [4], indent: 2em)
#toc-entry([1.2 问题内容], [4], indent: 2em)
#toc-entry([二、 问题分析], [4])
#toc-entry([2.1 问题一分析], [4], indent: 2em)
#toc-entry([2.2 问题二分析], [4], indent: 2em)
#toc-entry([2.3 问题三分析], [4], indent: 2em)
#toc-entry([三、 模型假设], [4])
#toc-entry([四、 符号说明], [4])
#toc-entry([五、 问题一模型的建立和求解], [5])
#toc-entry([5.1 数据预处理], [5], indent: 2em)
#toc-entry([5.2 模型建立], [5], indent: 2em)
#toc-entry([5.3 求解结果], [5], indent: 2em)
#toc-entry([六、 问题二模型的建立和求解], [5])
#toc-entry([6.1 特征选择], [5], indent: 2em)
#toc-entry([6.2 模型优化], [5], indent: 2em)
#toc-entry([七、 问题三模型的建立和求解], [6])
#toc-entry([7.1 优化模型], [6], indent: 2em)
#toc-entry([7.2 算法求解], [6], indent: 2em)
#toc-entry([7.3 结果], [6], indent: 2em)
#toc-entry([八、 模型评价与推广], [6])
#toc-entry([8.1 模型优点], [6], indent: 2em)
#toc-entry([8.2 模型缺点], [6], indent: 2em)
#toc-entry([8.3 推广], [6], indent: 2em)
#toc-entry([A Appendix 文件列表], [7])
#toc-entry([B Appendix 代码], [7])
#toc-entry([C Appendix 核心代码], [7])

#pagebreak()

#include("sections/1_restatement.typ")
#include("sections/2_analysis.typ")
#include("sections/3_assumptions.typ")
#include("sections/4_symbols.typ")
#include("sections/5_problem1.typ")
#include("sections/6_problem2.typ")
#include("sections/7_problem3.typ")
#include("sections/8_evaluation.typ")
#include("sections/A_code.typ")
