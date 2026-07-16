"""Create a DOCX scaffold with an empty three-line table and equation markers."""

import argparse
from pathlib import Path

from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt


MARKERS = [f"[[EQUATION_{index}]]" for index in range(1, 5)]


def set_border(parent, edge, size):
    borders = parent.find(qn("w:tcBorders"))
    if borders is None:
        borders = OxmlElement("w:tcBorders")
        parent.append(borders)
    node = borders.find(qn(f"w:{edge}"))
    if node is None:
        node = OxmlElement(f"w:{edge}")
        borders.append(node)
    node.set(qn("w:val"), "single" if size else "nil")
    if size:
        node.set(qn("w:sz"), str(size))
        node.set(qn("w:color"), "000000")
        node.set(qn("w:space"), "0")


def clear_table_borders(table):
    tbl_pr = table._tbl.tblPr
    old = tbl_pr.find(qn("w:tblBorders"))
    if old is not None:
        tbl_pr.remove(old)
    borders = OxmlElement("w:tblBorders")
    for edge in ("top", "left", "bottom", "right", "insideH", "insideV"):
        node = OxmlElement(f"w:{edge}")
        node.set(qn("w:val"), "nil")
        borders.append(node)
    tbl_pr.append(borders)


def add_three_line_table(document):
    table = document.add_table(rows=5, cols=4)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    clear_table_borders(table)
    for row_index, row in enumerate(table.rows):
        row.height = Cm(0.9)
        for cell in row.cells:
            cell.width = Cm(3.65)
            paragraph = cell.paragraphs[0]
            paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
            tc_pr = cell._tc.get_or_add_tcPr()
            if row_index == 0:
                set_border(tc_pr, "top", 12)      # 1.5 pt
                set_border(tc_pr, "bottom", 6)    # 0.75 pt
            if row_index == 4:
                set_border(tc_pr, "bottom", 12)   # 1.5 pt
    caption = document.add_paragraph()
    caption.alignment = WD_ALIGN_PARAGRAPH.CENTER
    caption.paragraph_format.space_before = Pt(6)
    run = caption.add_run("表 1")
    run.bold = True
    run.font.size = Pt(12)


def add_equation_markers(document):
    for marker in MARKERS:
        paragraph = document.add_paragraph()
        paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
        paragraph.paragraph_format.space_before = Pt(24)
        paragraph.add_run(marker)


def add_inline_symbol_examples(document):
    body = document.add_paragraph()
    body.paragraph_format.space_before = Pt(18)
    body.add_run("正文行内示例：设 ")
    body.add_run("[[INLINE_X]]")
    body.add_run(" 为决策变量，初值为 ")
    body.add_run("[[INLINE_X0]]")
    body.add_run("，目标函数记为 ")
    body.add_run("[[INLINE_FX]]")
    body.add_run("。")

    table = document.add_table(rows=4, cols=2)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    clear_table_borders(table)
    values = [
        ("符号", "含义"),
        ("[[SYMBOL_X]]", "决策变量"),
        ("[[SYMBOL_X0]]", "变量初值"),
        ("[[SYMBOL_FX]]", "目标函数"),
    ]
    for row_index, row in enumerate(table.rows):
        for column_index, cell in enumerate(row.cells):
            cell.text = values[row_index][column_index]
            cell.width = Cm(4.2 if column_index == 0 else 10.4)
            cell.paragraphs[0].alignment = (
                WD_ALIGN_PARAGRAPH.CENTER if column_index == 0 else WD_ALIGN_PARAGRAPH.LEFT
            )
            tc_pr = cell._tc.get_or_add_tcPr()
            if row_index == 0:
                set_border(tc_pr, "top", 12)
                set_border(tc_pr, "bottom", 6)
            if row_index == 3:
                set_border(tc_pr, "bottom", 12)
    caption = document.add_paragraph()
    caption.alignment = WD_ALIGN_PARAGRAPH.CENTER
    caption.paragraph_format.space_before = Pt(6)
    run = caption.add_run("表 2  符号说明示例")
    run.bold = True
    run.font.size = Pt(12)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", required=True)
    args = parser.parse_args()
    output = Path(args.output).resolve()
    output.parent.mkdir(parents=True, exist_ok=True)

    document = Document()
    section = document.sections[0]
    section.page_width = Cm(21.001)
    section.page_height = Cm(29.7)
    section.top_margin = section.bottom_margin = Cm(2.54)
    section.left_margin = section.right_margin = Cm(3.175)
    add_three_line_table(document)
    add_inline_symbol_examples(document)
    add_equation_markers(document)
    document.save(output)
    print(output)


if __name__ == "__main__":
    main()
