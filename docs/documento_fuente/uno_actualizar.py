"""Abre un .docx en LibreOffice, actualiza índices y campos, y guarda .docx y .pdf."""
import sys, os, subprocess, time, uno
from com.sun.star.beans import PropertyValue
def pv(n, v):
    p = PropertyValue(); p.Name = n; p.Value = v; return p
entrada = os.path.abspath(sys.argv[1]); salida_docx = os.path.abspath(sys.argv[2]); salida_pdf = os.path.abspath(sys.argv[3])
proc = subprocess.Popen(["soffice", "--headless", "--invisible", "--norestore", "--accept=socket,host=localhost,port=2002;urp;"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
ctx = None
local = uno.getComponentContext()
res = local.ServiceManager.createInstanceWithContext("com.sun.star.bridge.UnoUrlResolver", local)
for _ in range(60):
    try:
        ctx = res.resolve("uno:socket,host=localhost,port=2002;urp;StarOffice.ComponentContext"); break
    except Exception:
        time.sleep(0.5)
smgr = ctx.ServiceManager
desk = smgr.createInstanceWithContext("com.sun.star.frame.Desktop", ctx)
doc = desk.loadComponentFromURL(uno.systemPathToFileUrl(entrada), "_blank", 0, (pv("Hidden", True),))
for _ in range(2):
    doc.getTextFields().refresh()
    idx = doc.getDocumentIndexes()
    for i in range(idx.getCount()):
        idx.getByIndex(i).update()
    doc.refresh()
doc.storeToURL(uno.systemPathToFileUrl(salida_docx), (pv("FilterName", "MS Word 2007 XML"),))
doc.storeToURL(uno.systemPathToFileUrl(salida_pdf), (pv("FilterName", "writer_pdf_Export"),))
print("indices:", doc.getDocumentIndexes().getCount())
doc.close(True)
try: desk.terminate()
except Exception: pass
proc.wait(timeout=30)
