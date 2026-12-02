"""Gráficas del documento 2.0 (cronograma, riesgos, contribuciones, rendimiento y wireframes)."""
import json, re, os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, FancyBboxPatch
from datetime import date

IMG = os.path.join(os.path.dirname(__file__), "..", "img")
plt.rcParams.update({"font.family": "Carlito", "font.size": 10})

# --- Cronograma real (reconstruido del historial de commits) ---
iters = [("I1 · Base jugable", date(2026, 11, 13), date(2026, 11, 17), 10),
         ("I2 · Sistemas del hospital", date(2026, 11, 18), date(2026, 11, 18), 10),
         ("I3 · Mundo, eventos y cinemáticas", date(2026, 11, 20), date(2026, 11, 22), 12),
         ("I4 · Pulido, build y documento", date(2026, 12, 1), date(2026, 12, 1), 2)]
fig, ax = plt.subplots(figsize=(8, 2.8))
base = date(2026, 11, 12)
for k, (n, a, b, c) in enumerate(iters):
    ax.barh(k, (b - a).days + 1, left=(a - base).days, color=["#2f6ea3", "#4f8fc6", "#7fb0dc", "#f0a04b"][k])
    ax.text((b - base).days + 1.3, k, f"{c} commits", va="center", fontsize=9)
ax.set_yticks(range(4)); ax.set_yticklabels([i[0] for i in iters]); ax.invert_yaxis()
ticks = [0, 5, 10, 15, 20]
ax.set_xticks(ticks); ax.set_xticklabels([f"{(base.toordinal() + t) - base.toordinal() + 12} nov" if t < 19 else f"{t - 18} dic" for t in ticks])
ax.set_xlim(0, 23); ax.set_xlabel("Fecha (2026)"); ax.grid(axis="x", alpha=.3)
ax.set_title("Iteraciones con fecha real (según el historial de main)")
plt.tight_layout(); plt.savefig(f"{IMG}/cronograma.png", dpi=170); plt.close()

# --- Mapa de calor de riesgos ---
riesgos = json.load(open(os.path.join(os.path.dirname(__file__), "riesgos.json")))
fig, ax = plt.subplots(figsize=(5.2, 4.4))
for p in range(1, 6):
    for i in range(1, 6):
        e = p * i
        col = "#7cc47c" if e < 6 else ("#f3d36b" if e < 12 else "#ef7b6b")
        ax.add_patch(Rectangle((i - .5, p - .5), 1, 1, color=col, alpha=.85, ec="white"))
celdas = {}
for r in riesgos:
    celdas.setdefault((r["P"], r["I"]), []).append(r["id"])
for (p, i), ids in celdas.items():
    ax.text(i, p, "\n".join(ids), ha="center", va="center", fontsize=7.5)
ax.set_xlim(.5, 5.5); ax.set_ylim(.5, 5.5); ax.set_xlabel("Impacto (I)"); ax.set_ylabel("Probabilidad (P)")
ax.set_xticks(range(1, 6)); ax.set_yticks(range(1, 6)); ax.set_title("Mapa de calor de riesgos (exposición = P × I)")
plt.tight_layout(); plt.savefig(f"{IMG}/mapa_riesgos.png", dpi=170); plt.close()

# --- Contribuciones por integrante (commits en main) ---
nombres = ["Oscar Arciniegas\n(Rippons)", "Wilson Saavedra\n(GaussParadox)", "Hugo Cañas\n(HugoOrielso)", "Elkin Pérez"]
commits = [21, 7, 6, 0]
fig, ax = plt.subplots(figsize=(6.5, 2.8))
b = ax.bar(nombres, commits, color=["#2f6ea3", "#4f8fc6", "#7fb0dc", "#bbbbbb"])
for r, c in zip(b, commits):
    ax.text(r.get_x() + r.get_width() / 2, c + .4, str(c), ha="center")
ax.set_ylabel("Commits en main"); ax.set_ylim(0, 25); ax.set_title("Commits por integrante (git shortlog -sn, 1 dic 2026)")
plt.tight_layout(); plt.savefig(f"{IMG}/contribuciones.png", dpi=170); plt.close()

# --- Rendimiento (mediciones reales del 1 dic 2026) ---
med = open(os.path.join(os.path.dirname(__file__), "..", "..", "rendimiento", "mediciones_2026-12-01.txt")).read()
e1, e2 = [], []
for linea in med.splitlines():
    m = re.match(r"(E[12]) corrida (\d) (\{.*?\})", linea)
    if m:
        (e1 if m.group(1) == "E1" else e2).append(json.loads(m.group(3)))
fig, axs = plt.subplots(1, 2, figsize=(8, 2.8))
for ax, datos, t in [(axs[0], e1, "E1 · Urgencias en hora pico"), (axs[1], e2, "E2 · Transición casa → hospital")]:
    x = range(1, 4)
    ax.bar([i - .2 for i in x], [d["fps_prom"] for d in datos], .4, label="FPS promedio", color="#2f6ea3")
    ax.bar([i + .2 for i in x], [d["fps_min"] for d in datos], .4, label="FPS mínimo", color="#f0a04b")
    ax.set_xticks(list(x)); ax.set_xticklabels([f"Corrida {i}" for i in x]); ax.set_title(t); ax.set_ylim(0, 40)
axs[0].legend(fontsize=8); plt.tight_layout(); plt.savefig(f"{IMG}/rendimiento.png", dpi=170); plt.close()

# --- Wireframes de todas las pantallas ---
def marco(ax, titulo):
    ax.add_patch(Rectangle((0, 0), 48, 27, fill=False, lw=1.5)); ax.set_xlim(-1, 49); ax.set_ylim(-1, 30)
    ax.set_title(titulo, fontsize=10); ax.axis("off"); ax.set_aspect("equal")
def caja(ax, x, y, w, h, t="", fs=6.5, fc="#eeeeee"):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.2", fc=fc, ec="#555555", lw=.8))
    if t: ax.text(x + w / 2, y + h / 2, t, ha="center", va="center", fontsize=fs)
def hud(ax):
    caja(ax, 0.3, 25, 47.4, 1.7, "Hora · Día · Rango · Rep. · $ · Mensajes", 5.5)
    caja(ax, 0.6, 0.6, 10, 5, "Higiene\nEnergía\nHambre\nEstrés", 5.5); caja(ax, 36, 0.6, 11.4, 6, "Lista de tareas\n(sala · turno)", 5.5)
fig, axs = plt.subplots(4, 3, figsize=(10, 8.8))
a = axs.flat
ax = next(a); marco(ax, "1. Menú principal"); caja(ax, 12, 19, 24, 5, "BATA BLANCA · Hospital de Pillbox", 6.5, "#d6e6f5"); caja(ax, 2, 3, 13, 15, "Nueva partida\nContinuar\nMejores turnos\nOpciones\nCréditos\nSalir", 6, "#ffffff"); caja(ax, 0.3, 0.3, 47.4, 1.6, "Controles", 5.5)
ax = next(a); marco(ax, "2. HUD en juego (casa / hospital)"); hud(ax); caja(ax, 20, 11, 6, 5, "Walter", 6, "#fff3c4"); caja(ax, 17, 8, 12, 1.6, "E: acción cercana", 5.5)
ax = next(a); marco(ax, "3. Diálogo"); hud(ax); caja(ax, 11, 0.6, 24.5, 6, "Nombre del NPC\nTexto animado con voz retro", 6, "#ffffff")
ax = next(a); marco(ax, "4. Elección de opciones"); caja(ax, 8, 6, 32, 17, "Título\nTexto / pregunta\n1. Opción\n2. Opción\n3. Opción", 6.5, "#ffffff")
ax = next(a); marco(ax, "5. Celular (C)"); hud(ax); caja(ax, 17, 3, 14, 21, "Apps:\nChats · Tienda · Banco\nViajes · Agenda · Clima\nLlamar", 6, "#ffffff")
ax = next(a); marco(ax, "6. Minijuego clínico"); caja(ax, 9, 5, 30, 18, "Título (pulso / sutura / RCP)\n[zona de juego]\nInstrucción · contador", 6.5, "#e8eef5")
ax = next(a); marco(ax, "7. ¡Ascendiste!"); caja(ax, 6, 4, 36, 20, "¡ASCENDISTE!\nNuevo rango · nuevo sueldo\n+ desbloqueos\nPulsa E para continuar", 7, "#fff3c4")
ax = next(a); marco(ax, "8. Créditos finales"); caja(ax, 10, 3, 28, 22, "BATA BLANCA\nWalter Pinkman, Director\nIntegrantes · FESC\nPersonajes · Arte · Música\n¡Gracias por jugar!", 6.5, "#c9d6ea")
ax = next(a); marco(ax, "9. Fin del turno / fundido"); caja(ax, 0, 0, 48, 27, "Fundido a negro con texto\n«Fin del turno · Atendiste N · Reputación +X»", 6.5, "#bbbbbb")
ax = next(a); marco(ax, "10. Pausa (Esc)"); caja(ax, 13, 3, 22, 21, "Pausa\nhora · día · rango\nContinuar\nReiniciar el día\nOpciones\nVolver al menú", 6.5, "#c9d6ea")
ax = next(a); marco(ax, "11. Opciones"); caja(ax, 9, 4, 30, 19, "Opciones\nGeneral  [=====o--] 80 %\nMúsica   [=======o] 100 %\nEfectos  [====o---] 60 %\nListo", 6.5, "#c9d6ea")
ax = next(a); marco(ax, "12. Mejores turnos / Derrota"); caja(ax, 2, 4, 21, 19, "Mejores turnos\n# Puntos Atendidos\nDía Rango (×10)\nCerrar", 6, "#c9d6ea"); caja(ax, 25, 4, 21, 19, "DESPEDIDO\nresumen del día\nReintentar el día\nVer mejores turnos\nVolver al menú", 6, "#f3c1bd")
plt.tight_layout(); plt.savefig(f"{IMG}/wireframes.png", dpi=170); plt.close()
print("ok")
