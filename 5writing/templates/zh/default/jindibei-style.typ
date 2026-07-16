// Unified Chinese paper style: Jindibei Word sample.
#let jindi-kai-font = ("KaiTi", "SimKai", "Kaiti SC", "STKaiti")
#let jindi-hei-font = ("SimHei", "Heiti SC", "STHeiti")
#let jindi-song-font = ("SimSun", "Songti SC", "STSong")
#let jindi-yahei-font = ("Microsoft YaHei", "Microsoft YaHei UI", "PingFang SC", "SimHei")

#set page(
  paper: "a4",
  margin: (top: 2.54cm, bottom: 2.54cm, left: 3.175cm, right: 3.175cm),
  header-ascent: 1.501cm,
  footer-descent: 1.75cm,
  header: none,
  numbering: "1",
  footer: context align(center)[
    #text(font: ("Times New Roman", "Times"), size: 9pt)[#counter(page).display("1")]
  ],
)
#set text(font: jindi-kai-font, size: 12pt, lang: "zh")
#set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 0.5em, spacing: 0pt)

#show heading.where(level: 1): it => block(above: 12pt, below: 6pt, breakable: false)[
  #align(center)[#text(font: jindi-hei-font, size: 18pt, weight: "bold")[#it]]
]
#show heading.where(level: 2): it => block(above: 9pt, below: 4.5pt, breakable: false)[
  #text(font: ("SimHei", "Heiti SC", "Arial"), size: 14pt)[#it]
]
#show heading.where(level: 3): it => block(above: 7.5pt, below: 3pt, breakable: false)[
  #text(font: jindi-song-font, size: 12pt, weight: "bold", style: "italic")[#it]
]

#let jindi-paper-title(body) = block(above: 12pt, below: 3pt, width: 100%)[
  #set par(first-line-indent: 0pt, justify: false, leading: 0.5em, spacing: 0pt)
  #align(center)[#text(font: jindi-kai-font, size: 22pt, weight: "bold")[#body]]
]
#let jindi-abstract-title(body: [摘要]) = block(width: 100%)[
  #set par(first-line-indent: 0pt, justify: false, leading: 0.5em, spacing: 0pt)
  #align(center)[#text(font: jindi-yahei-font, size: 10.5pt, weight: "bold")[#body]]
]
#let jindi-keywords(body) = block[
  #set par(first-line-indent: 2em, justify: true, leading: 0.5em, spacing: 0pt)
  #text(font: jindi-hei-font, size: 12pt, weight: "bold")[关键词：#body]
]
#let jindi-reference-title(body: [参考文献]) = heading(level: 1, numbering: none, outlined: false)[#body]
