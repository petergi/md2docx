import sys
from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

if len(sys.argv) < 2:
    print("Usage: fix_tables.py <file.docx>")
    sys.exit(1)

filename = sys.argv[1]


def set_cell_border(cell):
    tc = cell._element
    tcPr = tc.get_or_add_tcPr()

    tcBorders = OxmlElement("w:tcBorders")

    def border(tag):
        el = OxmlElement(f"w:{tag}")
        el.set(qn("w:val"), "single")
        el.set(qn("w:sz"), "6")
        el.set(qn("w:color"), "CCCCCC")
        return el

    for edge in ["top", "left", "bottom", "right"]:
        tcBorders.append(border(edge))

    tcPr.append(tcBorders)


doc = Document(filename)

for table in doc.tables:
    for row in table.rows:
        for cell in row.cells:
            set_cell_border(cell)

doc.save(filename)
