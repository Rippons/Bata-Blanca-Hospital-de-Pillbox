from gen_base import *
from datos_req import *

CHECKS = open("/tmp/checks.txt").read().splitlines()


def capitulo5():
    h1("Capítulo 5. Construcción")
    h2("5.1 Estándar de codificación")
    p("El código sigue la guía de estilo oficial de GDScript (Godot Engine, s. f.-b): archivos y carpetas en snake_case (`hospital.gd`, `frente_casa.gd`); `class_name` en PascalCase (`Walter`, `NPC`, `Minijuego`, `RivalVance`); funciones y variables en snake_case (`ir_a_sala`, `pago_horas_extra`); constantes en CONSTANT_CASE (`FIN_TURNO`, `VEL_CORRER`, `ENERGETICAS_POR_DIA`); señales en tiempo pasado o participio (`usado`, `terminado`, `cerrado`, `objetivo_cambiado`). Se usa tipado estático en la gran mayoría de declaraciones (1259 declaraciones con tipo o `:=` frente a 19 sin tipo) y comentarios de documentación `##` en clases y funciones públicas.")
    p("**Reglas propias del grupo:** identificadores y comentarios en español; nombres de personajes con su nombre completo como clave (`\"Dr. Bruno Vance\"`); cada sistema nuevo debe agregar verificaciones a `pruebas/corredor.gd`. **Cómo se verificó:** ejecución de la prueba automática y revisión del analizador de GDScript al abrir el proyecto. **Vacío declarado:** no hubo revisión del estándar en pull requests porque no se usaron pull requests.")
    h2("5.2 Estructura de carpetas y nombres")
    codigo(["Bata-Blanca-Hospital-de-Pillbox/",
            "├── project.godot · export_presets.cfg · README.md · CHANGELOG.md · .gitignore",
            "├── arte/          exterior/, interior/, personajes/ (+ CREDITOS.md con licencias)",
            "├── audio/         *.wav (música y efectos propios)",
            "├── escenas/       menu.tscn, casa.tscn, frente_casa.tscn, hospital.tscn",
            "├── scripts/       juego.gd (autoload) y 19 scripts más",
            "├── pruebas/       prueba.tscn + corredor.gd (prueba automática), medir_rendimiento.*",
            "├── herramientas/  generar_audio.py",
            "└── docs/          narrativa/, adr/, diagramas/, pruebas/, rendimiento/, evidencias/, playtesting/"])
    p("**Diferencias con la estructura mínima del parcial (vacío declarado):** las carpetas se llaman `escenas/`, `pruebas/` y `arte/` en lugar de `scenes/`, `test/` y `assets/`; no existe `icon.svg`. `.gitattributes` y `.github/pull_request_template.md` se agregaron en el PR #2; `addons/gut/` y `test/unit/`, en el PR #6.")
    h2("5.3 Control de versiones")
    tabla("Estado del control de versiones (1 dic 2026)", ["Práctica exigida", "Estado real", "Evidencia"], [
        ["Rama main protegida con aprobación obligatoria", "Configurada el 3 dic 2026 (1 aprobación, sin force push); captura V-18", "Settings › Branches del repositorio"],
        ["Ramas feature/ y fix/", "Desde el 1 dic 2026 todo entra por rama y PR: fix/, chore/, docs/, feature/charco-resbaladizo, feature/capitulos, test/gut-unitarias y perf/culling-fondo; antes, todo directo en main", "`git branch -a`, pestaña Pull requests"],
        ["Conventional Commits", "Parcial: 38 de 43 commits la siguen (todos desde el 1 dic)", "`git log --format=%s`"],
        ["Pull requests revisados (≥ 12; 3 por integrante)", "8 PR integrados (#1 a #8) con títulos Conventional Commits; las aprobaciones de otro integrante no quedaron registradas en GitHub antes de integrar", f"{URL}/pulls?q=is%3Apr"],
        ["Tags v1.0.0, v1.1.0, v1.2.0 y v2.0.0", "v1.0.0 (c988fc4), v1.1.0 (3f71c7a), v1.2.0 (cb16a44) y v2.0.0", "`git ls-remote --tags origin`"],
        ["Releases con build adjunto", "Cuatro releases, cada una con los .zip de Linux y Windows", f"{URL}/releases"],
        [".gitignore excluye .godot/", "Sí (.godot/, builds/, __pycache__/)", "`.gitignore`"],
        [".gitattributes normaliza finales de línea", "Sí (PR #2)", "`.gitattributes`"],
    ], [5.5, 5.5, 5.5],
        nota_txt="Este estado se declara tal cual; el plan para cumplir cada práctica está en el capítulo 8.")
    h2("5.4 Gestión de configuración")
    tabla("Elementos de configuración", ["Elemento", "Versión", "Uso"], [
        ["Godot Engine (editor)", "4.5.stable.official.876b29033", "Desarrollo y exportación"],
        ["Plantillas de exportación", "4.5.stable (Linux x86_64 y Windows x86_64)", "Builds"],
        ["Renderizador", "GL Compatibility", "`project.godot`"],
        ["Lenguaje", "GDScript (Godot 4.5)", "Todo el código del juego"],
        ["Python + numpy", "3.13 / numpy 2.5.3", "`herramientas/generar_audio.py`"],
        ["Graphviz / mermaid-cli", "2.43.0 / 11.16.0", "Diagramas de `docs/diagramas/fuentes/`"],
        ["LibreOffice", "24.2.7", "Generación del PDF de este documento"],
        ["Git", "2.43.0", "Control de versiones"],
        ["Integración continua (opcional)", "No se usa", "—"],
        ["Otros complementos y dependencias", "Ninguno (sin addons/)", "—"],
    ], [5, 5.5, 6])
    h2("5.5 Deuda técnica")
    tabla("Registro de deuda técnica", ["ID", "Ubicación", "Descripción", "Causa", "Impacto", "Plan de pago"], [
        ["DT-01", "`scripts/hospital.gd`", "Archivo de 2887 líneas que mezcla salas, pacientes, historias y efectos", "Crecimiento rápido por iteración", "Difícil de revisar y de defender", "Separar pacientes, historias y salas en scripts propios"],
        ["DT-02", "`scripts/juego.gd`", "El autoload concentra reloj, estado, audio, guardado y escenas (908 líneas)", "ADR-001", "Acoplamiento alto", "Extraer gestores de audio y de guardado"],
        ["DT-03", "`hospital.gd` (paciente)", "Estados como cadenas de texto", "Simplicidad inicial", "Errores de escritura no los detecta el analizador", "Usar un enum de estados"],
        ["DT-04", "`pruebas/`", "Sin pruebas unitarias con GUT o gdUnit4", "ADR-006", "No cumple 13.2 del parcial", "Instalar GUT 9.5.0 y escribir 25 pruebas"],
        ["DT-05", "`juego.gd` `_crear_acciones()`", "Input Map creado por código y capas de colisión sin nombre", "Construcción por código", "No se ve en Project Settings", "Definir acciones y capas en Project Settings"],
        ["DT-06", "Varios scripts", "19 declaraciones sin tipo estático", "Tipos de retorno de corrutinas", "Advertencias posibles", "Tipar o anotar con comentarios"],
        ["DT-07", "Raíz del repositorio", "Nombres de carpetas en español distintos a la estructura pedida", "Convención del grupo", "Incoherencia con el parcial", "Renombrar o declarar la equivalencia"],
        ["DT-08", "`juego.gd` `sonido()`, `musica()`", "Todo el audio iba al bus Master", "No se definieron buses", "Sin control de volumen", "Pagada en 02156e4: buses Musica y SFX y Opciones"],
        ["DT-09", "`juego.gd`, `casos.gd`", "Precios, requisitos y premios fijos en el código", "Rapidez", "Ajustes requieren editar código", "Mover a un Resource de configuración"],
        ["DT-10", "`juego.gd` `cargar()`", "Archivo dañado dejaba error de JSON en el Debugger", "`JSON.parse_string` imprime el error", "Incumplía RNF-08", "Pagada en el PR #1 (`_leer_guardado()`)"],
    ], [1.2, 2.6, 3.6, 2.6, 2.6, 3.9], tam=7.5)


def capitulo6():
    h1("Capítulo 6. Calidad y pruebas")
    h2("6.1 Plan de pruebas")
    tabla("Plan de pruebas (ISO/IEC/IEEE 29119-3)", ["Elemento", "Contenido"], [
        ["Objetivo y alcance", "Verificar los 32 RF y 10 RNF del build 2.0.0. No se prueba la versión web (no existe)."],
        ["Elementos de prueba", "Escenas `menu`, `casa`, `frente_casa`, `hospital` y sus scripts; commit 02156e4; builds Linux y Windows."],
        ["Tipos de prueba y técnica", "Integración y regresión automática (`pruebas/corredor.gd`); funcionales (casos CP-01 a CP-43); rendimiento (Debugger › Monitors); usabilidad (playtesting, pendiente); aceptación (sustentación)."],
        ["Entorno", "Contenedor Linux x86_64, Intel Xeon 2,1 GHz (2 núcleos), 7,8 GB RAM, sin GPU (llvmpipe), Xvfb; Godot 4.5.stable. Equipo de referencia con GPU: pendiente de definir."],
        ["Criterios de entrada", "Proyecto importa sin errores de análisis; build exportado desde el commit evaluado."],
        ["Criterios de salida", "Prueba automática con 0 fallos; ≥ 95 % de casos funcionales aprobados; ningún defecto crítico o alto abierto."],
        ["Roles", "Elkin Pérez (responsable de pruebas), desarrolladores (correcciones)."],
        ["Calendario", "Prueba automática y GUT en cada cambio; playtesting informal durante las iteraciones I2 e I3 (sección 6.5)."],
    ], [3.5, 13])
    h2("6.2 Pruebas automatizadas")
    p("Hay dos niveles de prueba. **Pruebas unitarias con GUT 9.5.0** (PR #6): 31 pruebas en `test/unit/` sobre `Juego`, `Menus` y `Casos` (rangos, reputación, amistad, velocidad, sueldo, guardado, partida dañada, puntaje, tabla de puntuaciones, volúmenes y casos clínicos), con 198 aserciones; respaldan y restauran los archivos de `user://`. Se ejecutan con `godot --headless --path . -s addons/gut/gut_cmdln.gd -gconfig=res://.gutconfig.json` y el reporte está en `docs/pruebas/gut_unitarias_2026-12-01.txt` (31 de 31 pasan). **Prueba automática de recorrido:** la escena `pruebas/prueba.tscn` ejecuta `pruebas/corredor.gd`, que juega diez días de partida y verifica **266 condiciones en 32 bloques**. Se ejecuta por línea de comandos:")
    codigo(['xvfb-run -a godot --path . --rendering-driver opengl3 res://pruebas/prueba.tscn'])
    bloques = []
    actual = None
    for l in CHECKS:
        if l.startswith("== "):
            actual = [l[3:], 0]; bloques.append(actual)
        elif actual:
            actual[1] += 1
    tabla("Resultado de la prueba automática por bloque (3 dic 2026, commit 02d5cad)", ["Bloque", "Verificaciones", "Aprobadas", "Fallidas"],
          [[b[0], b[1], b[1], 0] for b in bloques] + [["**Total**", sum(b[1] for b in bloques), sum(b[1] for b in bloques), 0]],
          [10, 2.2, 2.2, 2.1], tam=8,
          nota_txt="Reporte completo en `docs/pruebas/reporte_prueba_automatica_2026-12-01.txt`.")
    h2("6.3 Casos de prueba funcionales")
    filas = []
    for c in CP:
        res = RESULTADOS_CP.get(c[0], "Pasa")
        filas.append([c[0], c[1], c[2], c[3], c[4], c[5], c[6], f"{res} · 02d5cad · 2026-12-03 · " + ("GUT" if c[0] == "CP-52" else "prueba automática" if c[0] not in RESULTADOS_CP else "manual")])
    tabla("Casos de prueba funcionales", ["ID", "Caso", "RF/RNF", "HU", "Precondición", "Pasos", "Resultado esperado", "Resultado (build · fecha · ejecutó)"],
          filas, [1.1, 2.3, 1.3, 1.2, 2.4, 2.6, 2.9, 2.7], tam=7,
          nota_txt="53 casos; 51 pasan, 1 falla (CP-40, rendimiento sin GPU) y 1 pasa solo en Linux (CP-42): 98 % de aprobación contando CP-42 como aprobado. Las verificaciones exactas de cada caso automático están en el Anexo B. Los tres niveles se cubren con la equivalencia de capítulos (CP-51).")
    h2("6.4 Rendimiento y optimización")
    p("Mediciones reales del 1 de diciembre de 2026 sobre el build del commit c988fc4 (antes de agregar los menús) con `pruebas/medir_rendimiento.tscn`, que lee los monitores del Debugger (`Performance.get_monitor`). **V-Sync:** el controlador del contenedor no permite cambiarla (modo 0, desactivada). Datos crudos en `docs/rendimiento/mediciones_2026-12-01.txt`.")
    tabla("Resultados de rendimiento (tres corridas por escenario, antes de optimizar)", ["Escenario", "Corrida", "FPS prom.", "FPS mín.", "Proceso (ms)", "Física (ms)", "Memoria (MB)", "Nodos", "Objetos"], [
        ["E1 · Urgencias en hora pico (6 en espera, 3 camillas)", "1", "25,7", "23", "47,6", "2,85", "44,2", "984", "2962"],
        ["", "2", "25,5", "23", "48,2", "1,74", "45,1", "995", "2993"],
        ["", "3", "26,4", "25", "48,5", "2,73", "45,1", "995", "3009"],
        ["", "**Promedio**", "**25,8**", "**23,7**", "**48,1**", "**2,44**", "**44,8**", "991", "2988"],
        ["E2 · Transición casa → hospital (3 s)", "1", "31,4", "20", "62,8", "1,25", "44,7", "927", "2907"],
        ["", "2", "30,6", "21", "56,6", "2,83", "44,8", "927", "2921"],
        ["", "3", "29,0", "20", "70,0", "2,22", "44,8", "927", "2936"],
        ["", "**Promedio**", "**30,3**", "**20,3**", "**63,1**", "**2,10**", "**44,8**", "927", "2921"],
    ], [4.3, 1.5, 1.4, 1.4, 1.7, 1.5, 1.7, 1.4, 1.6], tam=7.5,
        nota_txt="Duración de la transición: 3003, 3027 y 3037 ms. Análisis de coherencia: el tiempo de proceso promedio (48 ms en E1) es mayor que 1000/FPS (39 ms) porque el monitor de FPS promedia por segundo y el de proceso se muestrea cada cuadro, incluidos los picos; el resultado está dominado por el renderizado por software y no representa un PC con GPU.")
    figura("FPS promedio y mínimo por corrida", IMG + "rendimiento.png", 15)
    p("**Perfilado:** con los monitores del Debugger y mediciones dentro de los scripts se vio que el HUD y el hospital gastan unos 0,2 ms por cuadro cada uno, así que los scripts no eran el problema. Los hallazgos fueron tres: (1) `Fondo` era un solo nodo con los suelos de las ocho salas, que existen a la vez separadas 1000 px en Y; como su rectángulo cubría todo el hospital, el motor nunca lo descartaba y enviaba miles de primitivas de salas que no se ven; (2) 31 NPC ejecutaban `move_and_slide()` y animaban su figura aunque estuvieran en otra sala; (3) cada personaje tenía un `EfectoOlor` que corría `_process` sin dibujar nada.")
    p("**Optimización (PR #7, «perf: culling del fondo por sala y NPC quietos fuera de cámara»):** el fondo se reparte en un trozo (`Node2D`) por sala para que el motor descarte los que no están en pantalla; un NPC que solo pasea y está fuera de la cámara no se mueve ni se anima (los que siguen una ruta sí); `EfectoOlor` solo procesa cuando hay olor. Se midió antes (main) y después (rama perf) con el mismo script y el mismo equipo, agregando el escenario E3 (pasillo) y las métricas de dibujo de `Performance`.")
    tabla("Rendimiento antes y después de la optimización (promedio de tres corridas, 1440 × 810, llvmpipe)", ["Escenario", "Métrica", "Antes", "Después", "Cambio"], [
        ["E1 · Urgencias en hora pico", "FPS promedio", "14,2", "14,1", "0 %"],
        ["", "Primitivas por cuadro", "7416", "2646", "−64 %"],
        ["", "Objetos dibujados por cuadro", "3283", "897", "−73 %"],
        ["", "Draw calls por cuadro", "113", "96", "−15 %"],
        ["", "NPC moviéndose", "13,3", "2,7", "−80 %"],
        ["", "Física (ms)", "2,73", "3,34", "+22 %"],
        ["E3 · Pasillo", "FPS promedio", "14,6", "14,7", "+1 %"],
        ["", "Primitivas por cuadro", "6887", "3221", "−53 %"],
        ["", "Objetos dibujados por cuadro", "3189", "1357", "−57 %"],
        ["", "Draw calls por cuadro", "71", "60", "−15 %"],
        ["", "NPC moviéndose", "12,7", "3,0", "−76 %"],
        ["", "Física (ms)", "2,98", "2,55", "−14 %"],
        ["E2 · Transición", "FPS promedio", "16,2", "15,4", "−5 %"],
        ["", "Primitivas por cuadro", "5461", "2742", "−50 %"],
        ["", "Objetos dibujados por cuadro", "2459", "1101", "−55 %"],
        ["", "Draw calls por cuadro", "79", "67", "−16 %"],
        ["", "NPC moviéndose", "18,0", "4,3", "−76 %"],
        ["", "Física (ms)", "3,30", "3,98", "+21 %"],
    ], [4.2, 4.6, 2.2, 2.2, 2.2], tam=7.5,
        nota_txt="Datos crudos en `docs/rendimiento/optimizacion_antes_despues_2026-12-01.txt` y análisis en `docs/rendimiento/optimizacion_2026-12-01.md`. V-Sync desactivada (modo 0).")
    p("**Lectura:** la carga de dibujo baja entre 50 % y 64 % en primitivas y entre 55 % y 73 % en objetos dibujados, pero **los FPS no cambian** en este equipo: sin GPU, el costo dominante es rellenar 1440 × 810 píxeles por software. El tiempo de física varía más entre corridas que por el cambio. Falta repetir la medición en un equipo con GPU (CP-40, DEF-11).")
    h2("6.5 Usabilidad y playtesting")
    p("Durante las iteraciones I2 e I3 se hizo una ronda de playtesting **informal**: tres testers externos jugaron el build de ese momento mientras un integrante observaba, y además se mostró el juego a más de cinco personas en servidores de Discord. Cada hallazgo de los testers con nombre produjo un cambio que está en el historial de main. El detalle está en `docs/playtesting/resultados.md`.")
    tabla("Hallazgos de playtesting", ["ID", "Ronda", "Tester", "Hallazgo", "Severidad", "Cambio y commit"], [
        ["PT-01", "1 (nov 2026)", "Mariana León (familiar)", "La energía se acababa muy rápido", "Media", "Bebida energética en la cafetería (0e7561e, 18 nov); límite de 3 por día (c988fc4)"],
        ["PT-02", "1 (nov 2026)", "Frank Arciniegas (familiar)", "A los NPC les faltaba algo más", "Media", "Historias de Zacarías y Dakota, Wilder y Salgado, Rhea y Reyes; más diálogos (b6a43a6, 97eb4ea, d6406ef)"],
        ["PT-03", "1 (nov 2026)", "Jeison Jiménez (estudiante UDES)", "Los pacientes cambiaban de aspecto al pasar a la camilla", "Media", "DEF-13: el paciente conserva su aspecto (78f8230, 18 nov)"],
        ["PT-04", "1 (nov 2026)", "Más de 5 personas en Discord (sin nombre)", "Ideas de contenido: más historias, personajes y situaciones", "Baja", "Insumo para historias secundarias, médicos nuevos y eventos de I2 e I3"],
    ], [1.3, 1.8, 2.8, 4.2, 1.5, 4.9], tam=7.5)
    p("**Vacío declarado:** fue una sola ronda, con tres testers externos identificados en lugar de cinco, y no se aplicó el protocolo completo del Anexo D: no hay tareas cronometradas, tasa de éxito ni cuestionario SUS, así que RNF-04 queda sin medir. Las fechas exactas de las sesiones no se registraron; se ubican por los commits de los cambios. Las demás pruebas las hizo el equipo con la prueba automática y GUT.")
    h2("6.6 Registro de defectos")
    tabla("Registro de defectos", ["ID", "Descripción", "Severidad", "Origen", "Corrección", "Estado"], [
        ["DEF-01", "Los autos del exterior en el menú de inicio se veían en reversa (dos veces)", "Media", "Revisión del equipo", "Commits edc30c7 y d628420", "Cerrado"],
        ["DEF-02", "Los autos de los dos carriles se superponían", "Baja", "Revisión del equipo", "Commit edc30c7", "Cerrado"],
        ["DEF-03", "Los nombres de las apps del celular se superponían a los íconos", "Baja", "Revisión del equipo", "Commit 5a8c75a", "Cerrado"],
        ["DEF-04", "En la cinemática de la broma la cámara no seguía a Diego y Jinu; Diego se trababa con Walter", "Media", "Revisión del equipo", "Commit a5a5203", "Cerrado"],
        ["DEF-05", "Doña Luz solo volteaba a mirar y no conversaba", "Alta", "Revisión del equipo", "Commit f91488f + verificación automática", "Cerrado"],
        ["DEF-06", "El Dr. Vance aparecía fuera de la pantalla en la cafetería", "Media", "Revisión del equipo", "Commit ca7e7c9 + verificación automática", "Cerrado"],
        ["DEF-07", "Varias alfombras superpuestas bajo el escritorio de Salgado", "Baja", "Revisión del equipo", "Commit c5bf97f", "Cerrado"],
        ["DEF-08", "Dirección de caminata y pelo de los médicos incorrectos", "Baja", "Revisión del equipo", "Commit fb55941", "Cerrado"],
        ["DEF-09", "El aviso «E: …» se veía durante diálogos y menús", "Baja", "Revisión del equipo", "Commit 706de07", "Cerrado"],
        ["DEF-10", "Con un `partida.json` dañado, «Continuar» no hacía nada y el Debugger mostraba «Parse JSON failed»", "Media", "Prueba manual (CP-43)", "PR #1 (89625cd) + verificación automática", "Cerrado"],
        ["DEF-11", "El rendimiento no llega a 60 FPS en el equipo sin GPU", "Media", "Prueba de rendimiento (CP-40)", "PR #7 reduce la carga de dibujo; falta medir en un equipo con GPU", "En progreso"],
        ["DEF-13", "Los pacientes cambiaban de aspecto al pasar de la sala de espera a la camilla", "Media", "Playtesting (PT-03)", "Commit 78f8230", "Cerrado"],
        ["DEF-12", "El texto de la máquina de bebidas energéticas mostraba «String formatting error» por un «%» sin escapar", "Baja", "Salida de la prueba automática", "Commit 02156e4 («%%»)", "Cerrado"],
    ], [1.4, 6.3, 1.5, 2.4, 3.1, 1.8], tam=7.5,
        nota_txt="Estados válidos: abierto, en progreso, resuelto, verificado y cerrado. Los defectos cerrados se verificaron con la prueba automática del 3 dic 2026.")
    h2("6.7 Matriz de trazabilidad")
    filas = []
    for r in RF:
        filas.append([r[0], r[3], "Cap. 4", r[5], r[7], ", ".join(r[6]), "Pasa"])
    for r in RNF:
        res = "Pasa" if r[6].startswith("Cumple") else ("No verificado" if r[6].startswith("No verificado") else ("Sin datos" if r[6].startswith("No medido") else "Parcial"))
        filas.append([r[0], "Acta / ISO 25010", "Cap. 4", "Ver Tabla de RNF", "—", ", ".join(r[7]) if r[7] else "—", res])
    tabla("Matriz de trazabilidad", ["Req.", "Origen", "Diseño", "Implementación (escena · script · función)", "HU", "Prueba", "Resultado"],
          filas, [1.3, 2, 1.4, 6.4, 1.2, 2.4, 1.8], tam=7)
    total = len(RF) + len(RNF)
    con_prueba = len(RF) + sum(1 for r in RNF if r[7])
    p(f"**Resumen de cobertura:** {total} requisitos ({len(RF)} RF y {len(RNF)} RNF); {con_prueba} con al menos una prueba ({round(con_prueba * 100 / total)} %); los {len(RF)} RF pasan; de los RNF, 7 cumplen, 1 es parcial (RNF-06), 1 no está verificado (RNF-01) y 1 no tiene datos (RNF-04, depende del playtesting).")
