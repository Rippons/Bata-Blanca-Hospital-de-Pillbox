"""Base del generador: estilos y funciones para párrafos, tablas, figuras y leyendas."""
from docxlib import *
from docx.enum.text import WD_LINE_SPACING
import os

REPO = "/home/claude/bata-blanca-hospital-de-pillbox"
IMG = REPO + "/docs/diagramas/img/"
CAP = REPO + "/docs/evidencias/capturas/"
URL = "https://github.com/Rippons/Bata-Blanca-Hospital-de-Pillbox"
ANCHO = 16.5  # cm de texto útil (carta con márgenes de 2,54 cm)

d = Document()
sec = d.sections[0]
sec.page_width, sec.page_height = Cm(21.59), Cm(27.94)
for m in ("left_margin", "right_margin", "top_margin", "bottom_margin"):
    setattr(sec, m, Cm(2.54))

st = d.styles
st["Normal"].font.name = FUENTE
st["Normal"].font.size = Pt(11)
st["Normal"]._element.rPr.rFonts.set(qn("w:eastAsia"), FUENTE)
pf = st["Normal"].paragraph_format
pf.space_after = Pt(6); pf.line_spacing = 1.15
for nombre, tam, antes in (("Heading 1", 16, 18), ("Heading 2", 13, 12), ("Heading 3", 11.5, 10), ("Title", 26, 0)):
    s = st[nombre]
    s.font.name = FUENTE; s.font.size = Pt(tam); s.font.bold = True
    s.font.color.rgb = RGBColor(0x1B, 0x3A, 0x5C)
    rpr = s._element.get_or_add_rPr(); rf = rpr.find(qn("w:rFonts"))
    if rf is None:
        rf = OxmlElement("w:rFonts"); rpr.append(rf)
    for a in ("w:ascii", "w:hAnsi", "w:eastAsia", "w:cs"):
        rf.set(qn(a), FUENTE)
    s.paragraph_format.space_before = Pt(antes); s.paragraph_format.space_after = Pt(6)
    s.paragraph_format.keep_with_next = True
st["Heading 1"].paragraph_format.page_break_before = True
cap = st["Caption"]
cap.font.name = FUENTE; cap.font.size = Pt(10); cap.font.italic = False; cap.font.bold = False
cap.font.color.rgb = RGBColor(0x22, 0x22, 0x22)
cap.paragraph_format.space_before = Pt(8); cap.paragraph_format.space_after = Pt(4); cap.paragraph_format.keep_with_next = True

# numeración de viñetas: usamos el estilo List Bullet de la plantilla
st["List Bullet"].font.name = FUENTE; st["List Number"].font.name = FUENTE

_cont = {"Tabla": 0, "Figura": 0}


def h1(t):
    return d.add_heading(t, 1)


def h2(t):
    return d.add_heading(t, 2)


def h3(t):
    return d.add_heading(t, 3)


def p(t, negrita=False, italica=False, tam=None, alin=None, despues=None):
    par = d.add_paragraph()
    _texto(par, t, negrita, italica, tam)
    if alin == "c":
        par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    if despues is not None:
        par.paragraph_format.space_after = Pt(despues)
    return par


def _texto(par, t, negrita=False, italica=False, tam=None):
    """Admite **negrita** y `código` dentro del texto."""
    import re
    partes = re.split(r"(\*\*[^*]+\*\*|`[^`]+`)", t)
    for s in partes:
        if not s:
            continue
        if s.startswith("**"):
            r = par.add_run(s[2:-2]); r.bold = True
        elif s.startswith("`"):
            r = par.add_run(s[1:-1]); r.font.name = "Liberation Mono"; r.font.size = Pt((tam or 11) - 1.5)
        else:
            r = par.add_run(s)
            r.bold = negrita or None
        r.italic = italica or None
        if tam and not s.startswith("`"):
            r.font.size = Pt(tam)
    return par


def vinetas(items, numerada=False):
    for it in items:
        par = d.add_paragraph(style="List Number" if numerada else "List Bullet")
        _texto(par, it)
        par.paragraph_format.space_after = Pt(2)


def leyenda(tipo, titulo):
    _cont[tipo] += 1
    c = d.add_paragraph(style="Caption")
    r = c.add_run(tipo + " "); r.bold = True
    n = campo(c, f"SEQ {tipo} \\* ARABIC", str(_cont[tipo])); n.bold = True
    r = c.add_run(". "); r.bold = True
    r = c.add_run(titulo); r.italic = True
    return _cont[tipo]


def nota(t):
    par = d.add_paragraph()
    r = par.add_run("Nota. "); r.italic = True; r.font.size = Pt(9)
    _texto(par, t, tam=9)
    par.paragraph_format.space_after = Pt(8)


def tabla(titulo, encabezados, filas, anchos=None, tam=8.5, nota_txt=None, color="DCE6F2"):
    leyenda("Tabla", titulo)
    t = d.add_table(rows=1, cols=len(encabezados))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    if anchos is None:
        anchos = [ANCHO / len(encabezados)] * len(encabezados)
    tot = sum(anchos); anchos = [a * ANCHO / tot for a in anchos]
    fila = t.rows[0]
    repetir_encabezado(fila)
    for i, e in enumerate(encabezados):
        c = fila.cells[i]; c.width = Cm(anchos[i]); sombrear(c, color)
        c.paragraphs[0].paragraph_format.space_after = Pt(0)
        _texto(c.paragraphs[0], e, negrita=True, tam=tam)
    for f in filas:
        cel = t.add_row().cells
        no_partir(t.rows[-1])
        for i, v in enumerate(f):
            cel[i].width = Cm(anchos[i])
            lineas = str(v).split("\n")
            cel[i].paragraphs[0].paragraph_format.space_after = Pt(0)
            cel[i].paragraphs[0].paragraph_format.line_spacing = 1.0
            _texto(cel[i].paragraphs[0], lineas[0], tam=tam)
            for l in lineas[1:]:
                pp = cel[i].add_paragraph(); pp.paragraph_format.space_after = Pt(0); pp.paragraph_format.line_spacing = 1.0
                _texto(pp, l, tam=tam)
    t.autofit = False
    grid = t._tbl.tblGrid
    for i, gc in enumerate(grid.findall(qn("w:gridCol"))):
        gc.set(qn("w:w"), str(int(anchos[i] * 567)))
    tblPr = t._tbl.tblPr
    tw = OxmlElement("w:tblW"); tw.set(qn("w:w"), str(int(ANCHO * 567))); tw.set(qn("w:type"), "dxa")
    for e in tblPr.findall(qn("w:tblW")):
        tblPr.remove(e)
    tblPr.append(tw)
    lay = OxmlElement("w:tblLayout"); lay.set(qn("w:type"), "fixed"); tblPr.append(lay)
    if nota_txt:
        nota(nota_txt)
    else:
        d.add_paragraph().paragraph_format.space_after = Pt(2)
    return t


def figura(titulo, ruta, ancho_cm=15.5, nota_txt="Elaboración propia.", alto_max_cm=None):
    leyenda("Figura", titulo)
    from PIL import Image
    w, h = Image.open(ruta).size
    ancho = ancho_cm
    if alto_max_cm and ancho * h / w > alto_max_cm:
        ancho = alto_max_cm * w / h
    par = d.add_paragraph(); par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    par.paragraph_format.keep_with_next = True
    par.add_run().add_picture(ruta, width=Cm(ancho))
    nota(nota_txt)


def salto():
    d.add_paragraph().add_run().add_break(WD_BREAK.PAGE)


def codigo(lineas):
    for l in lineas:
        par = d.add_paragraph()
        par.paragraph_format.space_after = Pt(0); par.paragraph_format.line_spacing = 1.0
        par.paragraph_format.left_indent = Cm(0.5)
        r = par.add_run(l if l else " "); r.font.name = "Liberation Mono"; r.font.size = Pt(8.5)
    d.add_paragraph().paragraph_format.space_after = Pt(2)
