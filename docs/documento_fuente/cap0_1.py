from gen_base import *
import json

INTEGRANTES = [
    ("Oscar Andrés Arciniegas Bustos", "Developer", "Rippons"),
    ("Wilson Alejandro Saavedra Arenales", "Product Owner", "GaussParadox"),
    ("Hugo Orielso Cañas Lozano", "Developer", "HugoOrielso"),
    ("Elkin Sebastian Perez Marquez", "Scrum Master; documentación y pruebas", "—"),
]


def portada():
    s0 = d.sections[0]
    s0.header.is_linked_to_previous = False
    s0.footer.is_linked_to_previous = False
    s0.header.paragraphs[0].text = ""
    s0.footer.paragraphs[0].text = ""
    for _ in range(2):
        p("")
    p("Fundación de Estudios Superiores Comfanorte — FESC", negrita=True, tam=13, alin="c", despues=2)
    p("Ingeniería de Software · Semestre IX", tam=11, alin="c", despues=2)
    p("Diseño Multimedia y Videojuegos", tam=11, alin="c", despues=30)
    t = d.add_paragraph(style="Title"); t.alignment = WD_ALIGN_PARAGRAPH.CENTER; t.add_run("Bata Blanca: Hospital de Pillbox")
    p("Parcial final: juego completo y documentación versionada", italica=True, tam=13, alin="c", despues=4)
    p("Documento del proyecto · Versión 2.1 · Grupo 3 (4 integrantes)", tam=11, alin="c", despues=24)
    p("Docente: Yeison Sanabria Ascanio", alin="c", despues=14)
    p("Integrantes y roles", negrita=True, alin="c", despues=2)
    for n, r, g in INTEGRANTES:
        p(f"{n} — {r}" + (f" (GitHub: {g})" if g != "—" else ""), alin="c", despues=0)
    p("", despues=18)
    p("Enlaces", negrita=True, alin="c", despues=2)
    p(f"Repositorio: {URL}", alin="c", tam=10, despues=0)
    p("Release v2.0.0 con builds: https://github.com/Rippons/Bata-Blanca-Hospital-de-Pillbox/releases/tag/v2.0.0 · Video demo y tablero: no publicados (ver capítulo 8).", alin="c", tam=10, despues=18)
    p("San José de Cúcuta, 3 de diciembre de 2026", alin="c")


def preliminares():
    h = d.add_heading("Control de cambios del documento", 1)
    p("El documento se versiona junto con el repositorio. Cada versión publicada queda como PDF en la carpeta `docs/` con un commit propio.")
    tabla("Control de cambios del documento",
          ["Versión", "Fecha", "Secciones modificadas", "Motivo del cambio", "Autor"],
          [["1.0", "2026-11-13", "Premisa, personajes, curva de tensión, guion jugable, storyboard y mapa de recursos (`docs/narrativa/`).", "Versión inicial: diseño narrativo del juego.", "Oscar Arciniegas"],
           ["2.0", "2026-12-01", "Documento completo: capítulos 1 a 8, referencias y anexos A a G.", "Requisitos del parcial final; estado real del build en el commit 3f71c7a.", "Equipo (redacción asistida con IA, ver declaración)"],
           ["2.1", "2026-12-03", "Charco, capítulos, GUT, optimización, playtesting, releases, PR y estadísticas (capítulos 0, 1, 3, 5, 6, 7 y anexos).", "Integración de los PR #4 a #7 y resultados del playtesting; estado real en el commit 02d5cad.", "Equipo (redacción asistida con IA, ver declaración)"]],
          [1.8, 2, 5.8, 4.9, 3])
    h2("Declaración de uso de inteligencia artificial")
    p("En cumplimiento de la sección 17.7 del parcial, el equipo declara que usó Claude (Anthropic) como asistente para generar código GDScript, los sprites editados, el audio sintetizado por código, los diagramas y la redacción de este documento. Los commits del repositorio aparecen a nombre de los integrantes que pidieron e integraron cada cambio. Cada integrante es responsable de comprender y defender el código y el texto que integró. Los datos de este documento (commits, pruebas, mediciones y defectos) se tomaron del repositorio y de ejecuciones reales; donde no hay evidencia se declara el vacío.")
    # Sección con numeración desde la tabla de contenido
    nueva = d.add_section(WD_SECTION.NEW_PAGE)
    nueva.footer.is_linked_to_previous = False
    nueva.header.is_linked_to_previous = False
    pg = nueva.footer.paragraphs[0]; pg.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = pg.add_run("Página "); r.font.size = Pt(9); campo(pg, "PAGE", "1").font.size = Pt(9)
    hp = nueva.header.paragraphs[0]; hp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    r = hp.add_run("Bata Blanca: Hospital de Pillbox · Documento v2.1 · Grupo 3"); r.font.size = Pt(8.5); r.italic = True
    pgNumType = OxmlElement("w:pgNumType"); pgNumType.set(qn("w:start"), "1"); nueva._sectPr.append(pgNumType)
    h = d.add_heading("Tabla de contenido", 1); h.paragraph_format.page_break_before = False
    campo(d.add_paragraph(), 'TOC \\o "1-3" \\h \\z \\u', "Actualice los campos para generar la tabla de contenido.")
    d.add_heading("Lista de tablas", 1)
    campo(d.add_paragraph(), 'TOC \\h \\z \\c "Tabla"', "Lista de tablas.")
    d.add_heading("Lista de figuras", 1)
    campo(d.add_paragraph(), 'TOC \\h \\z \\c "Figura"', "Lista de figuras.")
    d.add_heading("Glosario de términos y siglas", 1)
    tabla("Glosario de términos y siglas", ["Término", "Definición"], [
        ["ADR", "Architecture Decision Record: registro de una decisión de arquitectura (Nygard, 2011)."],
        ["Autoload", "Script o escena que Godot carga al iniciar y que queda disponible en todas las escenas (singleton). En el juego: `Juego`."],
        ["Build", "Versión exportada del juego que se ejecuta sin el editor de Godot."],
        ["C4", "Modelo de diagramas de arquitectura por niveles: contexto, contenedores, componentes y código (Brown, s. f.)."],
        ["CanvasLayer", "Nodo de Godot que dibuja su contenido en una capa fija de la pantalla (HUD, minijuegos, celebraciones)."],
        ["Core loop", "Ciclo principal que el jugador repite: prepararse, viajar, atender pacientes, descansar y ascender."],
        ["Game feel", "Sensación de control y respuesta del juego (fundidos, polvo al correr, confeti, sonidos)."],
        ["GDD", "Game Design Document: documento de diseño del juego."],
        ["HUD", "Head-Up Display: información en pantalla (barras, hora, lista de tareas)."],
        ["Insumo", "Material del botiquín que cura al paciente (glucosa, vendaje, epinefrina…)."],
        ["MoSCoW", "Priorización Must, Should, Could y Won't."],
        ["NPC", "Non-Player Character: personaje que no controla el jugador."],
        ["RCP", "Reanimación cardiopulmonar; uno de los minijuegos clínicos."],
        ["RF / RNF", "Requisito funcional / requisito no funcional."],
        ["SUS", "System Usability Scale (Brooke, 1996): cuestionario de usabilidad de 10 ítems."],
        ["Triaje", "Clasificación del paciente por urgencia (verde, amarillo, rojo) que hace Lucía en la sala de espera."],
        ["user://", "Carpeta de datos del usuario que Godot asigna al juego en cada sistema operativo."],
        ["WIP", "Work in progress: trabajo en curso."],
    ], [3, 13.5])


def capitulo1():
    h1("Capítulo 1. Inicio y planeación")
    h2("1.1 Acta de constitución del proyecto")
    tabla("Acta de constitución del proyecto (versión 2.0)", ["Elemento", "Contenido"], [
        ["Proyecto y juego", "Bata Blanca: Hospital de Pillbox, juego 2D de simulación y vida diaria hecho en Godot 4.5."],
        ["Objetivo general", "Entregar la versión 2.0.0 de un juego en el que el Dr. Walter Pinkman asciende desde Interno hasta Director del Hospital de Pillbox, con su documentación de ingeniería coherente con el repositorio."],
        ["Objetivos específicos", "OE1. Implementar el ciclo diario casa–hospital con al menos 20 requisitos funcionales verificables.\nOE2. Presentar la historia dentro del juego con diálogos y al menos 10 cinemáticas.\nOE3. Verificar el build con una prueba automática de 0 fallos en cada cambio.\nOE4. Exportar builds para Windows y Linux (x86_64) desde el mismo proyecto.\nOE5. Documentar los capítulos 1 a 8 con trazabilidad completa de los requisitos."],
        ["Justificación", "El curso exige un juego completo con un proceso de ingeniería verificable. La temática hospitalaria permite contar una historia de crecimiento personal con decisiones y consecuencias."],
        ["Alcance 2.0.0 (implementado)", "Rutina en casa; viaje a pie, en bici o en auto; hospital de ocho áreas; pacientes con triaje, examen, diagnóstico e insumos; minijuegos de pulso, sutura y RCP; correr con zapatos; NPC con amistad e historias; eventos; cinemáticas; rival; cinco rangos con ceremonia y final; economía; estrés; horas extra; celular; guardado JSON; menú de pausa; opciones con volumen por buses; derrota por errores; tabla de mejores turnos; builds Linux y Windows."],
        ["Fuera de alcance / futuro", "Segundo movimiento especial; versión web; decisiones del Director y finales alternativos. (Los tres niveles se cubren con la pantalla Capítulos; el segundo elemento de física es el charco.)"],
        ["Supuestos", "Los integrantes tienen Godot 4.5 instalado; los recursos de MetroCity permiten uso en proyectos académicos; hay acceso a cinco testers externos por ronda."],
        ["Restricciones", "Godot 4.5 con GDScript; grupo de 4 integrantes; recursos con licencia libre o propios; fecha de entrega fijada por el docente."],
        ["Criterios de éxito", "Build que abre fuera del editor; prueba automática en verde; todos los RF trazados a escena, script y prueba; cada integrante defiende su parte."],
        ["Integrantes", "; ".join(f"{n} ({r})" for n, r, _ in INTEGRANTES)],
        ["Patrocinador", "Docente Yeison Sanabria Ascanio (cliente). Fecha de aprobación del acta 2.0: pendiente de la revisión del docente."],
    ], [4, 12.5])
    h2("1.2 Registro de interesados")
    tabla("Registro de interesados", ["Interesado", "Rol", "Interés", "Influencia", "Estrategia"], [
        ["Yeison Sanabria Ascanio", "Docente, cliente y patrocinador", "Juego completo y proceso verificable", "Alta", "Revisiones por iteración; acta aprobada"],
        ["Oscar Arciniegas", "Developer", "Jugador, hospital, historia", "Alta", "Daily por chat del grupo"],
        ["Wilson Saavedra", "Product Owner", "Backlog priorizado y entrega a tiempo", "Alta", "Refinamiento del backlog"],
        ["Hugo Cañas", "Developer", "Sprites, minijuegos, estrés, builds", "Alta", "Daily por chat del grupo"],
        ["Elkin Pérez", "Scrum Master; documentación y pruebas", "Documento coherente, pruebas y playtesting", "Alta", "Revisión de cada capítulo y de la matriz"],
        ["Público objetivo", "Jugadores de 12 años en adelante", "Historia y humor", "Media", "Playtesting (sección 6.5)"],
        ["Testers externos", "Mariana León, Frank Arciniegas, Jeison Jiménez y personas de Discord", "Juego claro y estable", "Media", "Playtesting informal (sección 6.5)"],
        ["Validador externo del manual técnico", "Persona ajena al grupo", "Manual reproducible", "Baja", "Seguir el manual y obtener el build (pendiente)"],
    ], [3.5, 3.3, 3.7, 2, 4])
    h2("1.3 Metodología, roles e iteraciones")
    p("El proyecto se gestiona con **Scrum** (Schwaber y Sutherland, 2020). Roles: **Product Owner**, Wilson Saavedra; **Scrum Master**, Elkin Pérez, que además coordina la documentación y las pruebas; **Developers**, Oscar Arciniegas y Hugo Cañas. Iteraciones de duración variable (1 a 5 días calendario), canal de comunicación por chat del grupo y repositorio en GitHub.")
    p("**Definición de listo:** la historia tiene criterio de aceptación Dado/Cuando/Entonces y sabe qué escena y script toca. **Definición de terminado:** la prueba automática (`pruebas/prueba.tscn`) termina con 0 fallos, hay capturas del cambio y el commit sigue Conventional Commits.")
    tabla("Registro de iteraciones (reconstruido del historial de main)", ["Iteración", "Fechas", "Objetivo", "Commits", "Historias terminadas", "Evidencia"], [
        ["I1 · Base jugable", "13–17 nov 2026", "Rutina casa–hospital, NPC, casos y diálogos", "10", "HU-01 a HU-06", "d0362bc … 706de07"],
        ["I2 · Sistemas del hospital", "18 nov 2026", "Amistad, ascenso a Residente, triaje, sueldo, eventos, historias", "10", "HU-07 a HU-13", "d0f5469 … 4d08457"],
        ["I3 · Mundo, eventos y cinemáticas", "20–22 nov 2026", "Sprites de Walter, ambulancia, 14 eventos, casa, celular, vehículos, cinemáticas, rangos, estrés, rival y Gianna", "12", "HU-14 a HU-21", "a5a5203 … f91488f"],
        ["I4 · Pulido, menús, build y documento", "1 dic 2026", "Correcciones, correr, celebración, pausa, opciones, derrota, mejores turnos, guardado robusto, presets de exportación y documento 2.0", "5", "HU-22 a HU-27", "ca7e7c9, c988fc4, 02156e4, PR #1, PR #2"],
        ["I5 · Física, capítulos, pruebas y rendimiento", "1–3 dic 2026", "Charco resbaladizo, pantalla Capítulos, 31 pruebas GUT, optimización perf, documento y releases", "6", "HU-28, HU-29", "PR #3 a #8"],
    ], [3.3, 2.3, 5, 1.5, 2.3, 2.6],
        nota_txt="Ninguna iteración concentra más de la mitad de los 43 commits de main (máximo: 12, 28 %). Vacío declarado: no hay actas de planning, review ni retrospectiva con fecha para cada iteración ni tablero público; las iteraciones se reconstruyeron a partir de las fechas de los commits.")
    figura("Cronograma con las fechas reales de cada iteración", IMG + "cronograma.png", 15)
    h2("1.4 Estructura de desglose del trabajo (EDT)")
    figura("Estructura de desglose del trabajo", IMG + "edt.png", 12, alto_max_cm=15)
    tabla("Diccionario de la EDT", ["Código", "Paquete", "Entregable que produce", "Responsable", "Historias"], [
        ["1.1.1", "Acta y alcance", "Acta 2.0 (sección 1.1)", "Wilson Saavedra", "—"],
        ["1.1.2", "Iteraciones y tablero", "Registro de iteraciones", "Elkin Pérez", "—"],
        ["1.1.3", "Riesgos y RACI", "Tablas de riesgos y RACI", "Elkin Pérez", "—"],
        ["1.2.1", "Historia y personajes", "GDD 2.2, cinemáticas", "Oscar Arciniegas", "HU-12, HU-17"],
        ["1.2.2", "Mecánicas y reglas", "GDD 2.3, reglas de negocio", "Wilson Saavedra", "HU-04 a HU-08"],
        ["1.2.3", "UI/UX y wireframes", "GDD 2.6", "Hugo Cañas", "HU-15"],
        ["1.2.4", "Arte y audio", "Sprites propios, `generar_audio.py`", "Hugo Cañas", "HU-14"],
        ["1.3.1", "Jugador y movimiento", "`walter.gd`, correr", "Hugo Cañas", "HU-22"],
        ["1.3.2", "Hospital, casos y NPC", "`hospital.gd`, `casos.gd`, `npc.gd`", "Oscar Arciniegas", "HU-03 a HU-09"],
        ["1.3.3", "Casa, celular y economía", "`casa.gd`, `celular.gd`", "Wilson Saavedra", "HU-01, HU-02, HU-11, HU-16"],
        ["1.3.4", "Cinemáticas y eventos", "`cinematicas.gd`, `eventos.gd`, `rival.gd`", "Oscar Arciniegas / Wilson Saavedra", "HU-13, HU-17, HU-19"],
        ["1.3.5", "Guardado", "`Juego.guardar()` / `cargar()`", "Oscar Arciniegas", "HU-20"],
        ["1.3.6", "Menús e interfaz", "`menu.gd`, `hud.gd`, `menus.gd`, celebración", "Hugo Cañas", "HU-15, HU-23 a HU-27"],
        ["1.4.1", "Prueba automatizada", "`pruebas/corredor.gd`", "Elkin Pérez", "todas"],
        ["1.4.2–1.4.4", "Casos, rendimiento, playtesting", "Capítulo 6", "Elkin Pérez", "—"],
        ["1.5.1", "Builds y releases", "`export_presets.cfg`, builds", "Hugo Cañas", "HU-23"],
        ["1.5.2–1.5.3", "Manuales y documento 2.0", "Capítulo 7 y este PDF", "Elkin Pérez", "—"],
    ], [1.8, 3.6, 5, 3.4, 2.7])
    h2("1.5 Estimación y cronograma")
    p("Escala de puntos de historia: serie de Fibonacci 1, 2, 3, 5, 8, 13, con planning poker como técnica acordada. **Vacío declarado:** las historias no se estimaron antes de construirlas y no hay un tablero con fechas de estimación; los puntos que aparecen en el backlog (sección 3.5) son una **estimación retrospectiva** hecha el 1 de diciembre de 2026 y no deben leerse como compromiso previo. Por la misma razón no se calcula velocidad prevista.")
    tabla("Hitos del proyecto", ["Hito", "Fecha prevista", "Fecha real", "Criterio de cumplimiento (evidencia)"], [
        ["H1 Diseño narrativo", "13 nov 2026", "13 nov 2026", "Commit 0628f90 con `docs/narrativa/`"],
        ["H2 Versión jugable del día completo", "17 nov 2026", "17 nov 2026", "Commit d0362bc y prueba automática en verde"],
        ["H3 Ascensos y final", "21 nov 2026", "21 nov 2026", "Commit d8acf49 (cinemáticas, rangos, créditos)"],
        ["H4 Builds exportados", "1 dic 2026", "1 dic 2026", "Commit c988fc4 (`export_presets.cfg`) y builds locales"],
        ["H5 Releases v1.0.0 a v1.2.0", "1–3 dic 2026", "Publicadas", "Tags y releases con builds de Linux y Windows"],
        ["H6 Release v2.0.0 y sustentación", "3 dic 2026 / fecha del docente", "Release publicada; video pendiente", "Tag v2.0.0, builds adjuntos, video"],
    ], [4.5, 3, 3, 6])
    h2("1.6 Gestión de riesgos")
    riesgos = json.load(open(REPO + "/docs/diagramas/fuentes/riesgos.json"))
    tabla("Matriz de riesgos", ["ID", "Riesgo", "Tipo", "P", "I", "Exp.", "Plan de mitigación", "Responsable", "Estado"],
          [[r["id"], r["riesgo"], r["tipo"], r["P"], r["I"], r["P"] * r["I"], r["plan"], r["resp"], r["estado"]] for r in riesgos],
          [1, 4.6, 1.6, 0.6, 0.6, 0.9, 4.6, 2.2, 2], tam=8,
          nota_txt="Los riesgos con exposición de 12 o más (R01 a R05, R10 y R11) tienen plan de mitigación activo. Riesgos materializados: R02, R03, R04 y R12.")
    figura("Mapa de calor de probabilidad frente a impacto", IMG + "mapa_riesgos.png", 9.5)
    h2("1.7 Matriz RACI")
    tabla("Matriz RACI", ["Actividad / entregable", "Oscar", "Wilson", "Hugo", "Elkin"], [
        ["Cap. 1 Inicio y planeación", "C", "A", "C", "R"],
        ["Cap. 2 GDD", "R", "A", "R", "C"],
        ["Cap. 3 Requisitos", "C", "A", "C", "R"],
        ["Cap. 4 Análisis y diseño", "R", "C", "R", "A"],
        ["Cap. 5 Construcción", "R", "C", "R", "A"],
        ["Cap. 6 Calidad y pruebas", "C", "I", "C", "A, R"],
        ["Cap. 7 Despliegue y cierre", "C", "A", "R", "R"],
        ["Cap. 8 Retroalimentación", "C", "A", "C", "R"],
        ["Sistema: jugador y movimiento", "C", "I", "A, R", "C"],
        ["Sistema: hospital, pacientes y NPC", "A, R", "C", "C", "I"],
        ["Sistema: eventos, cinemáticas y rival", "A, R", "R", "C", "I"],
        ["Sistema: interfaz, HUD, celular y menú", "C", "R", "A, R", "I"],
        ["Sistema: audio", "C", "I", "A, R", "I"],
        ["Sistema: persistencia", "A, R", "C", "C", "I"],
        ["Pruebas automatizadas", "R", "C", "R", "A"],
        ["Exportación y releases", "C", "A", "R", "I"],
        ["Sustentación", "R", "A", "R", "R"],
    ], [7, 2.3, 2.3, 2.3, 2.6],
        nota_txt="R: realiza; A: rinde cuentas; C: se consulta; I: se informa. Cada fila tiene exactamente una A.")
