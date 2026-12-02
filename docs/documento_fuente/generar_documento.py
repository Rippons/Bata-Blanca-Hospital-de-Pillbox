"""Genera el documento v2.0 de Bata Blanca (docx) a partir de los datos del repositorio."""
import sys
sys.path.insert(0, ".")
from gen_base import d
import cap0_1, cap2, cap3_4, cap5_6, cap7_8
cap0_1.portada()
cap0_1.preliminares()
cap0_1.capitulo1()
cap2.capitulo2()
cap3_4.capitulo3()
cap3_4.capitulo4()
cap5_6.capitulo5()
cap5_6.capitulo6()
cap7_8.capitulo7()
cap7_8.capitulo8()
cap7_8.referencias()
cap7_8.anexos()
d.save("borrador.docx")
print("ok")
