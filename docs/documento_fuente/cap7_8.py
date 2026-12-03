from gen_base import *
from datos_req import *


def capitulo7():
    h1("Capítulo 7. Despliegue y cierre")
    h2("7.1 Manual de usuario")
    p("**Requisitos mínimos:** PC con Windows 10 o posterior, o Linux x86_64; tarjeta gráfica compatible con OpenGL 3.3; 4 GB de RAM; 150 MB libres. **Descarga y ejecución:** descomprima `BataBlanca-windows-x86_64.zip` y abra `BataBlanca.exe`, o descomprima `BataBlanca-linux-x86_64.zip` y ejecute `BataBlanca.x86_64`. No necesita instalar Godot.")
    p("**Objetivo:** llevar al Dr. Walter Pinkman de Interno a Director del Hospital de Pillbox. Cada día prepárese en casa, llegue antes de las 7:30, atienda pacientes y cuide su energía, su hambre, su higiene y su estrés.")
    figura("Menú principal del build de Linux ejecutado sin el editor", CAP + "build_linux_menu.png", 13, "Captura del build exportado desde el commit 02156e4.")
    p("**Menú principal:** «Nueva partida» empieza el día 1; «Continuar» carga la última partida guardada (se guarda sola al dormir); «Mejores turnos» muestra la tabla de puntajes; «Opciones» ajusta el volumen; «Créditos» muestra los créditos; «Salir» cierra el juego. Los controles están en la franja inferior: WASD o flechas para moverse, Shift para correr (con zapatos), E para interactuar, C para el celular, Esc para pausar y 1-9 para elegir opciones.")
    figura("HUD en casa: barras de necesidades, hora y lista de tareas", CAP + "casa_despertar.png", 13, "Captura del build en el commit 02156e4.")
    p("**HUD:** arriba, la hora, el día, el rango, la reputación, el dinero y los mensajes sin leer; abajo a la izquierda, las barras de higiene, energía, hambre y estrés; abajo a la derecha, la lista de tareas de la sala. Cuando hay algo cerca, aparece «E: acción».")
    figura("Urgencias: camillas, sala de espera y botiquines", CAP + "hospital_urgencias.png", 13, "Captura del build en el commit 02156e4.")
    p("**Atender pacientes:** acérquese a la sala de espera y pase al paciente a una camilla libre. Escuche su historia, examínelo con la herramienta adecuada, elija el diagnóstico, tome el insumo del botiquín y aplíquelo. En infartos, cortes profundos y hemorragias se juega un minijuego: pulse E al ritmo (RCP) o cuando la aguja cruce la herida (sutura). Con el tensiómetro se cuenta el pulso durante 6 segundos.")
    figura("Minijuego de sutura", CAP + "v2_minijuego_sutura.png", 12, "Captura del build en el commit 02156e4.")
    figura("Celular en pantalla con sus apps", CAP + "celular_inicio.png", 12, "Captura del build en el commit 02156e4.")
    p("**Pausa (Esc o P):** detiene el juego y el reloj. «Continuar» vuelve al juego; «Reiniciar el día» carga la última partida guardada (al dormir); «Opciones» ajusta el volumen; «Volver al menú principal» sale sin guardar. **Opciones:** tres controles (General, Música y Efectos) que se recuerdan al volver a abrir el juego.")
    figura("Menú de pausa", CAP + "v3_pausa.png", 12, "Captura del build en el commit 02156e4.")
    p("**Perder:** cada diagnóstico o insumo equivocado, paciente transferido o minijuego fallido cuenta como error del día (la lista de tareas muestra «Errores hoy: N de 7»). Con 7 errores en un día y la reputación por debajo de 50, el Dr. Salgado despide a Walter. Desde la pantalla «DESPEDIDO» se puede reintentar el día o volver al menú. **Mejores turnos:** al terminar cada turno se calcula un puntaje; los 10 mejores se ven en «Mejores turnos» del menú principal.")
    figura("Pantalla de derrota", CAP + "v3_derrota.png", 12, "Captura del build en el commit 02156e4.")
    p("**Celular (C):** Chats, Tienda (mercado, domicilio, cafetera, cama, zapatos, bicicleta, auto), Banco, Viajes, Agenda (requisitos del siguiente rango), Clima y Llamar. El tiempo sigue corriendo mientras se usa. **Ascensos:** cuando la Agenda muestra los requisitos cumplidos, vaya al tablón del pasillo; habrá una ceremonia y la pantalla «¡Ascendiste!» (cierre con E). **Guardado:** la partida se guarda al dormir; para continuar, use «Continuar» en el menú.")
    tabla("Solución de problemas frecuentes", ["Problema", "Solución"], [
        ["«Continuar» está gris", "No hay partida guardada: juegue hasta dormir en casa al menos una vez."],
        ["Walter no corre", "Compre los zapatos deportivos en la Tienda del celular y mantenga Shift; con energía muy baja no se puede correr."],
        ["Walter camina muy lento", "Energía baja o estrés alto: coma, duerma, toque guitarra o llame a mamá."],
        ["No se oye la música o los efectos", "Abra Opciones (menú principal o pausa) y suba el control correspondiente."],
        ["La pantalla se ve muy pequeña", "El juego usa 480×270 escalado; maximice la ventana."],
    ], [5, 11.5])
    p("**Créditos:** ver los créditos finales del juego y la sección 2.7.")
    h2("7.2 Manual técnico")
    vinetas([
        f"Clonar el repositorio: `git clone {URL}.git`.",
        "Instalar Godot 4.5.stable (estándar, no .NET) y las plantillas de exportación 4.5.stable en Editor › Manage Export Templates….",
        "Abrir el Project Manager, elegir Import y seleccionar `project.godot`. No hay complementos que activar en Project › Project Settings › Plugins.",
        "Ejecutar con F5: arranca `escenas/menu.tscn`.",
        "Ejecutar la prueba automática: abrir `pruebas/prueba.tscn` y pulsar F6, o por consola `godot --path . res://pruebas/prueba.tscn`; al final imprime «RESULTADO: 0 fallo(s)».",
        "Exportar: Project › Export…, presets «Linux» y «Windows», Export Project…; o por consola `godot --headless --path . --export-release \"Linux\" builds/linux/BataBlanca.x86_64` (igual con \"Windows\" y `builds/windows/BataBlanca.exe`).",
        "Publicar la release: en GitHub, Releases › Draft a new release, crear el tag (p. ej. v2.0.0) sobre el commit de la versión, pegar las notas de su sección del CHANGELOG y adjuntar los dos .zip de los builds.",
        "Regenerar el audio (opcional): `python3 herramientas/generar_audio.py` (requiere numpy).",
    ], numerada=True)
    p("**Validación externa (vacío declarado):** ninguna persona ajena al grupo ha seguido todavía este manual; se registrará su nombre, fecha y resultado en un anexo cuando ocurra.")
    h2("7.3 Notas de versión")
    p("`CHANGELOG.md` sigue Keep a Changelog con versionado semántico. Versiones publicadas como tag y release con los builds de Linux y Windows: **v1.0.0** (c988fc4, juego base con correr y presets de exportación), **v1.1.0** (3f71c7a, menús, pausa, opciones, derrota, mejores turnos y guardado robusto), **v1.2.0** (cb16a44, charco y Capítulos) y **v2.0.0** (entrega final: GUT, optimización y documento). Resumen: se agregó la rutina diaria, el hospital de ocho áreas, la atención de pacientes con minijuegos, correr con zapatos, NPC con historias, el rival, eventos y cinemáticas, cinco rangos con ceremonia y final, economía, estrés, horas extra, celular, guardado, menú de pausa, opciones con volumen por buses, derrota, mejores turnos, presets de exportación, charco, Capítulos, pruebas GUT y optimización; se corrigieron DEF-01 a DEF-10, DEF-12 y DEF-13. **Limitaciones conocidas:** los niveles son los capítulos por rango; build de Windows sin probar; rendimiento sin medir en un equipo con GPU.")
    h2("7.4 Métricas de proceso")
    tabla("Contribuciones por integrante (main en el commit 02d5cad, 3 dic 2026)", ["Integrante", "Usuario Git", "Commits", "Líneas +/−", "PR creados", "PR revisados", "Historias terminadas"], [
        ["Oscar Andrés Arciniegas Bustos", "Rippons", "27", "+34940 / −878", "2", "0", "14"],
        ["Wilson Alejandro Saavedra Arenales", "GaussParadox", "8 (+2 como coautor)", "+2886 / −159", "3", "0", "4"],
        ["Hugo Orielso Cañas Lozano", "HugoOrielso", "7 (+2 como coautor)", "+4292 / −149", "3", "0", "11"],
        ["Elkin Sebastian Perez Marquez", "—", "0", "0", "0", "0", "0"],
    ], [5, 2.4, 1.6, 2.6, 1.6, 1.7, 1.6],
        nota_txt="Fuente: `git shortlog -sn --no-merges`, `git log --shortstat` y los trailers Co-authored-by. Los PR #3 a #6 se integraron con «squash», que dejó como autor a Rippons y a Wilson o Hugo como coautores; por eso las líneas de Rippons incluyen las de GUT (≈ 25 000, código de terceros) y las de esos PR. «PR creados» cuenta al autor de los commits del PR. Diferencias de participación: Oscar integró la base del juego en las dos primeras iteraciones; Elkin no tiene commits porque su rol fue la documentación y las pruebas fuera del repositorio. Según la sección 17.6 del parcial, un integrante sin commits ni revisiones en main recibe 0,0 en build y sustentación; Elkin queda a cargo de revisar los PR en GitHub.")
    figura("Commits por integrante", IMG + "contribuciones.png", 13)
    p("**Velocidad y burndown (vacío declarado):** no se pueden calcular porque los puntos no se estimaron antes de cada iteración (sección 1.5). Los puntos retrospectivos suman 164 en 29 historias.")
    h2("7.5 Retrospectiva y lecciones aprendidas")
    p("**Qué funcionó:** la prueba automática detectó regresiones (DEF-05, DEF-06) en minutos; construir las salas por código permitió agregar contenido rápido; el audio propio evitó problemas de licencia. **Qué no funcionó:** se priorizó el contenido sobre el proceso (sin pull requests, tags ni tablero); el trabajo quedó concentrado en un integrante; varios requisitos del parcial pensados para juegos de plataformas no se planearon desde el inicio. **Qué se haría distinto:** proteger main desde el primer día, estimar en el tablero antes de construir, planear los requisitos del parcial como historias desde la primera iteración y repartir las historias por integrante.")
    tabla("Lecciones aprendidas", ["ID", "Lección", "Evidencia", "Acción futura"], [
        ["LA-01", "Una prueba automática de recorrido ahorra mucho tiempo de verificación", "266 verificaciones; DEF-05, DEF-06 y DEF-12 detectados", "Mantenerla junto con las 31 pruebas GUT"],
        ["LA-02", "El proceso se tiene que ver en el repositorio, no solo en el juego", "0 PR y 0 tags hasta el 1 dic; 8 PR y 4 releases después (sección 5.3)", "Rama protegida y PR revisados desde el inicio"],
        ["LA-07", "El playtesting cambia el juego aunque sea informal", "PT-01 a PT-03 produjeron las bebidas, más historias y DEF-13", "Aplicar el protocolo completo con SUS desde la primera ronda"],
        ["LA-03", "El crecimiento sin límites de un archivo lo vuelve difícil de defender", "`hospital.gd` con 2821 líneas (DT-01)", "Dividir por responsabilidad"],
        ["LA-04", "Estimar después de construir no sirve para planear", "Puntos retrospectivos (sección 1.5)", "Planning poker antes de cada iteración"],
        ["LA-05", "Medir en el equipo real importa", "26 FPS en contenedor sin GPU (CP-40)", "Definir un equipo de referencia con GPU"],
        ["LA-06", "Declarar el uso de IA y repartir el estudio del código evita sorpresas en la sustentación", "Declaración de uso de IA", "Cada integrante estudia los scripts de su RACI"],
    ], [1.3, 5.6, 4.6, 5])
    p("**Trabajo futuro:** segundo movimiento especial (RP-07), una ronda de playtesting con el protocolo completo y SUS (RP-09), medir en un equipo con GPU, decisiones del Director y finales alternativos.")


def capitulo8():
    h1("Capítulo 8. Respuesta a la retroalimentación y verificación de afirmaciones")
    h2("8.1 Respuesta a la retroalimentación")
    p("Se responden los hallazgos del grupo 3 en el Anexo A del enunciado y los errores repetidos en el curso. Estados válidos: resuelto (con evidencia), parcialmente resuelto y no resuelto (con causa y plan).")
    tabla("Respuesta a la retroalimentación", ["ID", "Hallazgo de la revisión anterior", "Acción tomada y evidencia", "Estado"], [
        ["H-01", "El documento afirmaba ADR en docs/adr/ que no existían", "Ocho ADR en `docs/adr/ADR-001.md` a `ADR-008.md` (sección 4.6); se publican con el commit de esta versión del documento", "Parcialmente resuelto (falta publicarlos)"],
        ["H-02", "Se afirmaba main protegida y PR revisados, pero había cero PR", "Desde el 1 dic todo entra por PR: 8 PR integrados (#1 a #8). Las aprobaciones de otro integrante no quedaron registradas en GitHub antes de integrar (sección 5.3)", "Parcialmente resuelto"],
        ["H-03", "Los tags citados como evidencia no existían", "Tags y releases v1.0.0, v1.1.0, v1.2.0 y v2.0.0 con builds (sección 7.3)", "Resuelto"],
        ["H-04", "Las fuentes de los diagramas no estaban en el repositorio", "Fuentes en `docs/diagramas/fuentes/` (.dot, .mmd, .py) e imágenes en `docs/diagramas/img/`", "Parcialmente resuelto (falta publicarlas)"],
        ["H-05", "Un solo autor de commits y casi ningún mensaje con Conventional Commits", "3 de 4 integrantes con commits; 38 de 43 mensajes con Conventional Commits (sección 7.4)", "Parcialmente resuelto (Elkin sin commits)"],
        ["H-06", "Faltaban menú, pausa, créditos, obstáculos con comportamiento, derrota y segundo elemento de física", "Menú principal con opciones y créditos, menú de pausa, pantalla de derrota (RN-09), pacientes con comportamiento propio (figura de estados del paciente). Segundo elemento de física: el charco (PR #4)", "Resuelto"],
        ["H-07", "No hubo playtesting", "Ronda informal con 3 testers externos y más de 5 opiniones por Discord; 3 cambios en el juego (sección 6.5). Sin SUS ni segunda ronda", "Parcialmente resuelto"],
        ["H-08", "Rendimiento medido una vez y con promedios incoherentes", "Tres escenarios con tres corridas, optimización en el PR #7 y medición antes y después (sección 6.4); falta medir con GPU", "Parcialmente resuelto"],
        ["H-09", "No se presentaron velocidad ni burndown", "Declarado como vacío: no hubo estimación previa (sección 7.4)", "No resuelto"],
        ["H-10", "Sin roles Scrum, tablero con marcadores sin diligenciar y fechas de sprint erróneas", "Roles asignados (sección 1.3); iteraciones con fechas reales del historial. Falta el tablero público", "Parcialmente resuelto"],
        ["H-11", "Faltaban wireframes, una licencia sin confirmar y la atribución en créditos", "Wireframes de todas las pantallas existentes; licencias confirmadas en la tabla de recursos; MetroCity acreditado en los créditos finales", "Resuelto para las pantallas existentes"],
        ["H-12", "Matriz con RNF faltante, filas desplazadas y notas contradictorias", "La matriz se genera de la misma fuente que las tablas de requisitos, en el mismo orden, con resumen de cobertura (sección 6.7)", "Resuelto"],
        ["H-13", "PDF con marcadores sin diligenciar, campos rotos y anexos faltantes", "Tabla de contenido y listas generadas por el procesador; anexos A a F; sin marcadores", "Resuelto"],
        ["H-14", "Video en una carpeta que pedía iniciar sesión", "Todavía no hay video demo", "No resuelto (plan: video no listado en YouTube)"],
        ["H-15", "Errores del curso: playtesting externo, enlaces privados y PR sin revisión", "Repositorio público (abre sin sesión); playtesting informal hecho; revisiones de PR sin registrar (H-02, H-07)", "Parcialmente resuelto"],
    ], [1.2, 4.4, 7.3, 3.6], tam=7.5)
    h2("8.2 Registro de verificación de afirmaciones")
    p("Cada afirmación la verifica un integrante distinto del autor, abriendo la evidencia sin sesión iniciada. Las evidencias de `docs/` quedan disponibles cuando se publique el commit de esta versión del documento.")
    tabla("Registro de verificación de afirmaciones", ["ID", "Afirmación del documento (sección)", "Evidencia (enlace o ruta)", "Verificó", "Fecha", "Resultado"], [
        ["V-01", "El repositorio es público (portada)", URL, "", "", ""],
        ["V-02", "El build se exporta con los presets Linux y Windows (5.4, 7.2)", f"{URL}/blob/main/export_presets.cfg", "", "", ""],
        ["V-03", "Commit evaluado 02d5cad (6.2)", f"{URL}/commit/02d5cad", "", "", ""],
        ["V-04", "Prueba automática con 266 verificaciones y 0 fallos (6.2)", "`docs/pruebas/reporte_prueba_automatica_2026-12-03.txt`", "", "", ""],
        ["V-05", "Mediciones de rendimiento en dos escenarios (6.4)", "`docs/rendimiento/mediciones_2026-12-01.txt`", "", "", ""],
        ["V-06", "Ocho ADR (4.6)", "`docs/adr/`", "", "", ""],
        ["V-07", "Fuentes de los diagramas (4.1–4.4)", "`docs/diagramas/fuentes/`", "", "", ""],
        ["V-08", "Licencias de los recursos (2.7)", "`arte/CREDITOS.md`", "", "", ""],
        ["V-09", "Guardado dañado o ausente (CP-43)", f"{URL}/pull/1", "", "", ""],
        ["V-10", "Defectos corregidos (6.6)", f"{URL}/commits/main", "", "", ""],
        ["V-11", "Commits por integrante (7.4)", "`git shortlog -sn --no-merges`", "", "", ""],
        ["V-12", "CHANGELOG en formato Keep a Changelog (7.3)", "`CHANGELOG.md`", "", "", ""],
        ["V-13", "Pull requests #1 a #8 (5.3)", f"{URL}/pulls?q=is%3Apr", "", "", ""],
        ["V-14", "Releases v1.0.0 a v2.0.0 con builds (7.3)", f"{URL}/releases", "", "", ""],
        ["V-15", "Pruebas GUT 31 de 31 (6.2)", "`docs/pruebas/gut_unitarias_2026-12-01.txt`", "", "", ""],
        ["V-16", "Resultados del playtesting (6.5)", "`docs/playtesting/resultados.md`", "", "", ""],
        ["V-17", "Optimización antes y después (6.4)", "`docs/rendimiento/optimizacion_2026-12-01.md`", "", "", ""],
        ["V-18", "Captura de la protección de main (5.3)", "`docs/evidencias/capturas/proteccion_main.png`", "", "", ""],
    ], [1.1, 4.6, 5.6, 2, 1.4, 1.8], tam=7.5,
        nota_txt="Las columnas Verificó, Fecha y Resultado las diligencia a mano el integrante que abre cada evidencia antes de la entrega.")


def referencias():
    h1("Referencias")
    refs = [
        "Anthropic. (2026). *Claude* [Modelo de lenguaje grande]. https://claude.ai",
        "Brooke, J. (1996). SUS: A \"quick and dirty\" usability scale. En P. W. Jordan, B. Thomas, B. A. Weerdmeester e I. L. McClelland (Eds.), *Usability evaluation in industry* (pp. 189–194). Taylor & Francis.",
        "Brown, S. (s. f.). *The C4 model for visualising software architecture*. https://c4model.com",
        "Cohn, M. (2004). *User stories applied: For agile software development*. Addison-Wesley.",
        "Conventional Commits. (s. f.). *Conventional Commits 1.0.0*. https://www.conventionalcommits.org/es/v1.0.0/",
        "Cucumber. (s. f.). *Gherkin reference*. https://cucumber.io/docs/gherkin/reference/",
        "Entertainment Software Rating Board. (s. f.). *Ratings guide*. https://www.esrb.org/ratings-guide/",
        "Godot Engine. (s. f.-a). *Exporting projects*. https://docs.godotengine.org/en/4.5/tutorials/export/exporting_projects.html",
        "Godot Engine. (s. f.-b). *GDScript style guide*. https://docs.godotengine.org/en/4.5/tutorials/scripting/gdscript/gdscript_styleguide.html",
        "Godot Engine. (s. f.-c). *Singletons (Autoload)*. https://docs.godotengine.org/en/4.5/tutorials/scripting/singletons_autoload.html",
        "Godot Engine. (s. f.-d). *The Profiler* y *Debugger panel*. https://docs.godotengine.org/en/4.5/tutorials/scripting/debug/the_profiler.html",
        "Godot Engine. (s. f.-e). *Using signals*. https://docs.godotengine.org/en/4.5/getting_started/step_by_step/signals.html",
        "Institute of Electrical and Electronics Engineers. (1998). *IEEE recommended practice for software requirements specifications* (IEEE Std 830-1998).",
        "International Organization for Standardization. (2018). *Systems and software engineering — Life cycle processes — Requirements engineering* (ISO/IEC/IEEE 29148:2018).",
        "International Organization for Standardization. (2021). *Software and systems engineering — Software testing — Part 3: Test documentation* (ISO/IEC/IEEE 29119-3:2021).",
        "International Organization for Standardization. (2023). *Systems and software engineering — Product quality model* (ISO/IEC 25010:2023).",
        "JIK-A-4. (s. f.-a). *MetroCity: Free top down character pack* [Recurso gráfico]. itch.io. https://jik-a-4.itch.io/metrocity-free-topdown-character-pack",
        "JIK-A-4. (s. f.-b). *MetroCity: Free top down interior asset pack* [Recurso gráfico]. itch.io. https://jik-a-4.itch.io/metrocity",
        "Keep a Changelog. (s. f.). *Keep a Changelog 1.1.0*. https://keepachangelog.com/es-ES/1.1.0/",
        "Nygard, M. (2011). *Documenting architecture decisions*. Cognitect. https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions",
        "Nystrom, R. (2014). *Game programming patterns*. Genever Benning. https://gameprogrammingpatterns.com",
        "Object Management Group. (2017). *Unified Modeling Language (UML) version 2.5.1*. https://www.omg.org/spec/UML/2.5.1",
        "PEGI. (s. f.). *What do the labels mean?* https://pegi.info/what-do-the-labels-mean",
        "Preston-Werner, T. (s. f.). *Versionado semántico 2.0.0*. https://semver.org/lang/es/",
        "Project Management Institute. (2021). *A guide to the project management body of knowledge (PMBOK guide)* (7.ª ed.).",
        "Schwaber, K. y Sutherland, J. (2020). *La guía de Scrum*. https://scrumguides.org",
    ]
    for r in refs:
        par = d.add_paragraph()
        par.paragraph_format.left_indent = Cm(1.27); par.paragraph_format.first_line_indent = Cm(-1.27)
        _texto_apa(par, r)


def _texto_apa(par, t):
    import re
    for s in re.split(r"(\*[^*]+\*)", t):
        if not s:
            continue
        r = par.add_run(s[1:-1] if s.startswith("*") else s)
        r.italic = True if s.startswith("*") else None


def anexos():
    h1("Anexos")
    h2("Anexo A. Lista de chequeo de entrega")
    items = [
        ("Enlaces abren sin sesión y los verificó otro integrante", "Parcial: repositorio y releases abren; video y tablero no existen"),
        ("Clon nuevo abre en Godot 4.5 y corre con F5 sin errores; .godot/ no está en el repositorio", "Cumple (.godot/ excluido)"),
        ("Tags v1.0.0, v1.1.0, v1.2.0 y v2.0.0 publicados; release v2.0.0 con build", "Cumple"),
        ("Build sin Godot con tres niveles y elementos de las Tablas 3 y 4", "Cumple con la equivalencia: el build abre con menú, Capítulos (rangos como niveles), pausa, opciones, derrota, puntuaciones y charco"),
        ("Guarda progreso, volúmenes y puntuaciones; inicia sin errores si se borra o daña el archivo", "Cumple (CP-43, CP-45, CP-46)"),
        ("La historia se ve al iniciar una partida nueva y el video la muestra", "Parcial: se ve en cada partida nueva; no hay video"),
        ("PDF con portada, control de cambios, contenido, listas, ocho capítulos y referencias APA 7, sin marcadores", "Cumple"),
        ("Mínimos de la Tabla 5 para grupo de 4", "Parcial: faltan el segundo movimiento especial (RP-07) y el playtesting con protocolo completo (RP-09)"),
        ("Estimaciones con fecha anterior a los commits", "No cumple (estimación retrospectiva)"),
        ("Cada integrante con commits, 3 PR propios y 3 revisiones", "Parcial: Wilson y Hugo con 3 PR, Oscar con 2; revisiones sin registrar; Elkin sin commits"),
        ("Commits y títulos de PR con Conventional Commits; main protegida con captura", "Parcial: 38 de 43 commits; los 8 títulos de PR cumplen; protección de main con captura (V-18)"),
        ("ADR y fuentes de diagramas en docs/", "Cumple (PR #3)"),
        ("Pruebas unitarias por línea de comandos y reporte v2.0.0 en docs/", "Cumple: 31 pruebas GUT y prueba automática con reportes en docs/pruebas/"),
        ("Rendimiento: dos escenarios, tres mediciones antes y después de optimizar, V-Sync declarada", "Cumple (sección 6.4); falta un equipo con GPU"),
        ("Playtesting con cinco testers externos por ronda", "Parcial: una ronda informal con 3 testers externos y más de 5 opiniones por Discord"),
        ("Matriz de trazabilidad con todos los requisitos en orden", "Cumple"),
        ("Licencias confirmadas en la tabla, el README y los créditos", "Cumple (tabla y créditos); README remite a `arte/CREDITOS.md`"),
        ("Manual técnico seguido por una persona ajena", "No cumple"),
        ("Hallazgos del Anexo A respondidos; afirmaciones con evidencia verificada", "Parcial: respondidos; verificación por firmar"),
        ("Cada integrante puede explicar cualquier parte del código y del documento", "Se comprueba en la sustentación"),
    ]
    tabla("Lista de chequeo de entrega (estado al 1 dic 2026)", ["#", "Ítem", "Estado"], [[i + 1, a, b] for i, (a, b) in enumerate(items)], [0.8, 10, 5.7], tam=8)
    p("Firmas de los integrantes:")
    for n in ["Oscar Andrés Arciniegas Bustos", "Wilson Alejandro Saavedra Arenales", "Hugo Orielso Cañas Lozano", "Elkin Sebastian Perez Marquez"]:
        p(f"______________________________  {n}", despues=10)
    h2("Anexo B. Verificaciones de la prueba automática")
    checks = open("/tmp/checks.txt").read().splitlines()
    filas = []
    bloque = ""
    n = 0
    for l in checks:
        if l.startswith("== "):
            bloque = l[3:]
        else:
            n += 1
            filas.append([n, bloque, l.strip()])
    tabla("Verificaciones de `pruebas/corredor.gd` (todas aprobadas el 1 dic 2026)", ["#", "Bloque", "Verificación"], filas, [0.9, 4.6, 11], tam=7)
    h2("Anexo C. Actas de planeación")
    p("**Vacío declarado:** no existen actas de planning, review ni retrospectiva con fecha de las iteraciones I1 a I4. A partir de la siguiente iteración se registrarán con esta plantilla: fecha, asistentes, objetivo, historias comprometidas con sus puntos, decisiones y enlace al tablero.")
    h2("Anexo D. Protocolo y plantillas de playtesting")
    tabla("Protocolo de playtesting", ["Elemento", "Contenido"], [
        ["Objetivo", "Medir si un jugador nuevo completa el primer turno y entiende cómo atender pacientes y ascender."],
        ["Participantes", "5 por ronda + 1 de reserva; externos al grupo; 12 años o más; consentimiento firmado; datos anonimizados (T1…T6)."],
        ["Tareas", "T1 iniciar partida nueva; T2 prepararse y llegar antes de 7:30; T3 atender un paciente; T4 jugar un minijuego; T5 comprar los zapatos y correr; T6 guardar y continuar."],
        ["Guion del observador", "No ayudar salvo bloqueo de más de 2 minutos; pedir pensamiento en voz alta; anotar errores y tiempos."],
        ["Métricas", "Éxito por tarea, tiempo por tarea, errores, pacientes transferidos por zona y SUS."],
    ], [3.5, 13])
    tabla("Cuestionario SUS (escala de 1 a 5)", ["#", "Afirmación"], [
        [1, "Creo que me gustaría jugar este juego con frecuencia."], [2, "El juego me pareció innecesariamente complejo."],
        [3, "El juego fue fácil de usar."], [4, "Necesitaría ayuda de alguien para poder jugarlo."],
        [5, "Las funciones del juego estaban bien integradas."], [6, "Había demasiadas inconsistencias."],
        [7, "La mayoría de las personas aprendería a jugarlo muy rápido."], [8, "El juego me pareció muy incómodo de usar."],
        [9, "Me sentí seguro jugándolo."], [10, "Tuve que aprender muchas cosas antes de poder jugarlo."],
    ], [1, 15.5], nota_txt="Adaptado de Brooke (1996). Puntaje = (suma de [ítems impares − 1] + suma de [5 − ítems pares]) × 2,5.")
    h2("Anexo E. Ficha de medición de rendimiento")
    tabla("Ficha de medición", ["Campo", "E1 · Urgencias en hora pico", "E2 · Transición casa → hospital"], [
        ["Escena y condición", "`hospital.tscn`, 11:00, 6 en espera, 3 camillas ocupadas", "`casa.tscn` → `hospital.tscn` con `Juego.ir_a()`"],
        ["Duración de cada medición", "10 s", "3 s (desde el inicio del cambio)"],
        ["Corridas", "3", "3"],
        ["Equipo", "Contenedor Linux, Xeon 2,1 GHz (2 núcleos), 7,8 GB, llvmpipe", "Igual"],
        ["V-Sync", "Desactivada (modo 0; no se puede cambiar)", "Igual"],
        ["Herramienta", "`pruebas/medir_rendimiento.tscn` (monitores del Debugger)", "Igual"],
        ["Resultado", "25,8 FPS prom.; 23,7 mín.; 44,8 MB", "30,3 FPS prom.; 3,02 s de transición"],
    ], [3.5, 6.5, 6.5])
    h2("Anexo F. Capturas del build")
    for titulo, f in [("Cinemática del parto en el ascensor", "cin_parto.png"), ("Cinemática de la tormenta con apagón", "cin_tormenta.png"),
                      ("Cita de Zacarías y Dakota", "cin_cita_zac_dakota.png"), ("Presentación del rival, Dr. Bruno Vance", "v2_vance_llega.png"),
                      ("Ceremonia de ascenso en dirección", "cin_ceremonia_ascenso.png"), ("Créditos finales", "cin_creditos.png"),
                      ("Guardia nocturna (horas extra)", "v2_guardia_nocturna.png"), ("Walter corriendo con los zapatos deportivos", "v2_correr.png"),
                      ("Opciones de audio", "v3_opciones.png"), ("Tabla de mejores turnos", "v3_puntuaciones.png")]:
        figura(titulo, CAP + f, 12, "Captura del build en el commit 02156e4.")
