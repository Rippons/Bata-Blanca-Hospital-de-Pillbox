from gen_base import *
from datos_req import *


def capitulo3():
    h1("Capítulo 3. Especificación de requisitos")
    h2("3.1 Introducción")
    p("La especificación sigue la estructura de IEEE Std 830-1998 y su sucesora ISO/IEC/IEEE 29148:2018. **Propósito:** definir lo que hace la versión 2.0.0 de Bata Blanca y cómo se verifica. **Alcance:** el build exportado para Windows y Linux. **Perspectiva del producto:** juego autónomo para un jugador, sin red. **Usuarios:** jugadores de 12 años o más que usan teclado. **Restricciones:** Godot 4.5 con GDScript, resolución base 480×270. **Supuestos y dependencias:** plantillas de exportación 4.5.stable. Prioridad con MoSCoW; cada requisito se redacta como «El sistema debe…».")
    h2("3.2 Requisitos funcionales")
    tabla("Requisitos funcionales", ["ID", "Descripción («El sistema debe…»)", "Prioridad", "Origen", "Criterio de aceptación verificable", "Estado"],
          [[r[0], r[1], r[2], r[3], r[4], "nuevo en 2.0.0"] for r in RF], [1.3, 5.4, 1.4, 1.7, 5, 1.7], tam=8,
          nota_txt="Todos los RF están implementados en el build del commit 02d5cad. RF-33 y RF-34 son nuevos en la 1.2.0; los demás existen desde la 1.0.0 o la 1.1.0 (CHANGELOG).")
    p("Los requisitos del parcial que todavía **no están implementados** se declaran aparte para que no se confundan con funcionalidades del build. Se tratan como **Won't (no se tendrán en esta versión)** mientras no se implementen; si se implementan antes de la entrega, pasan a la Tabla de requisitos funcionales y a la matriz de trazabilidad.")
    tabla("Requisitos del parcial pendientes (vacíos declarados)", ["ID", "Requisito del parcial", "Fuente", "Estado en el build"],
          [list(r) for r in PENDIENTES], [1.3, 8, 2.6, 4.6], tam=8)
    h2("3.3 Requisitos no funcionales")
    tabla("Requisitos no funcionales (ISO/IEC 25010:2023)", ["ID", "Característica", "Requisito", "Métrica", "Umbral", "Método", "Resultado"],
          [[r[0], r[1], r[2], r[3], r[4], r[5], r[6]] for r in RNF], [1.3, 2, 4.6, 2, 1.6, 2.4, 2.6], tam=7.5,
          nota_txt="Equipo donde se midió: contenedor Linux con procesador Intel Xeon a 2,1 GHz (2 núcleos), 7,8 GB de RAM, sin GPU (renderizado por software llvmpipe) y V-Sync no disponible en el controlador. No es el equipo de referencia; por eso RNF-01 queda «no verificado».")
    h2("3.4 Reglas de negocio")
    tabla("Reglas de negocio", ["ID", "Regla", "Requisitos que la implementan"], [list(r) for r in RN], [1.4, 11.6, 3.5],
          nota_txt="RN-03 regula la progresión entre rangos, RN-09 la derrota y RN-10 el ingreso a la tabla de puntuaciones.")
    h2("3.5 Product backlog e historias de usuario")
    p("El backlog tiene 29 historias con formato de Cohn (2004) y criterios Dado/Cuando/Entonces (Cucumber, s. f.). Los puntos son una **estimación retrospectiva** (sección 1.5); la columna Responsable indica quién integró la historia según el historial de commits.")
    filas = []
    for h in HU:
        filas.append([h[0], f"Como {h[1]}, quiero {h[2]}, para {h[3]}.", f"Dado que {h[4]}, cuando {h[5]}, entonces {h[6]}.", h[7], h[8], h[9], h[10], h[11], h[12]])
    tabla("Product backlog (historias de usuario)", ["ID", "Historia", "Criterio (Dado / Cuando / Entonces)", "Pts.*", "Prior.", "Iter.", "Responsable", "RF", "Pruebas"],
          filas, [1.1, 4, 4.3, 0.8, 1.1, 0.8, 1.9, 1.3, 1.6], tam=7,
          nota_txt="* Puntos estimados después de construir (vacío declarado). Estado de todas las historias: terminada en main.")
    h2("3.6 Casos de uso")
    figura("Diagrama de casos de uso", IMG + "casos_uso.png", 15)
    casos = [
        ("CU-06 Correr (movimiento especial)", "Jugador", "Walter compró los zapatos y tiene energía > 5", "1. El jugador mantiene una dirección.\n2. Mantiene Shift.\n3. `walter.gd` consulta `Juego.puede_correr()` y activa `Juego.corriendo`.\n4. La velocidad se multiplica por 1,6 y aparece polvo en los pies.\n5. Al soltar Shift, vuelve a caminar.", "2a. Sin zapatos: camina normal.\n3a. Energía ≤ 5: deja de correr.", "Walter avanzó más rápido y gastó 0,15 de energía extra por minuto.", "RN-06 · RF-11", "`walter.gd` `_physics_process`, `juego.gd` `velocidad_walter`"),
        ("CU-10 Guardar y cargar la partida", "Jugador; secundario: sistema de guardado (user://)", "Walter está en casa de noche", "1. El jugador duerme en la cama.\n2. `Juego.dormir()` avanza al día siguiente.\n3. `Juego.guardar()` escribe `user://partida.json`.\n4. Al abrir el juego, el jugador pulsa Continuar.\n5. `Juego.cargar()` restaura el estado y abre la casa.", "4a. No hay archivo o está dañado: Continuar está deshabilitado y no hay errores en el Debugger.", "La partida continúa en el día guardado.", "RF-26 · RNF-08", "`juego.gd` `guardar`, `cargar`; `menu.gd` `_continuar`"),
        ("CU-04 Atender a un paciente", "Jugador", "Hay un paciente en la sala de espera y una camilla libre", "1. Walter lo pasa a la camilla.\n2. Escucha su historia y elige una respuesta.\n3. Examina con una herramienta.\n4. Elige el diagnóstico.\n5. Toma el insumo del botiquín y lo aplica.\n6. El paciente queda estable y sube la reputación.", "3a. Herramienta equivocada: no revela nada.\n4a. Diagnóstico errado: baja la estabilidad.\n5a. Diagnóstico con minijuego: se juega CU-05.", "Paciente de alta; camilla libre.", "RN-01, RN-02 · RF-08", "`hospital.gd` `_camilla`, `_botiquin`"),
        ("CU-05 Jugar un minijuego clínico", "Jugador", "Paciente con infarto, corte profundo o hemorragia, o examen con tensiómetro", "1. Aparece la capa del minijuego y el reloj se detiene.\n2. El jugador pulsa E al ritmo o al cruzar la herida.\n3. `Minijuego` emite `terminado(valor)`.\n4. `hospital.gd` convierte la calidad en reputación.", "2a. Pulso fallido: hay que repetir el examen.\n4a. Calidad < 0,6: Brown toma el relevo y el premio es 0.", "El tratamiento termina con la calidad registrada.", "RN-01 · RF-10", "`minijuegos.gd` `jugar`; `hospital.gd` `_minijuego_de`"),
        ("CU-09 Ascender de rango (paso de nivel)", "Jugador", "Cumple los requisitos del siguiente rango", "1. Walter usa el tablón del pasillo.\n2. El sistema muestra los requisitos marcados.\n3. El jugador toma la capacitación.\n4. Ceremonia en dirección.\n5. Pantalla «¡Ascendiste!»; se cierra con E.", "2a. No cumple: el tablón muestra lo que falta.\n3a. Residente: elige especialidad.\n3b. Director: CU del final con créditos.", "Nuevo rango, sueldo y desbloqueos.", "RN-03 · RF-18, RF-19", "`hospital.gd` `_tablon`; `cinematicas.gd` `ceremonia`, `celebracion`"),
        ("CU-03 Viajar al hospital", "Jugador", "Walter está vestido en el frente de la casa (día de semana)", "1. Usa el portón.\n2. Elige a pie, bici o auto.\n3. `Juego.viajar()` suma los minutos y el costo.\n4. `Juego.ir_a()` hace el fundido y cambia a `hospital.tscn`.\n5. `Juego.llegar_al_hospital()` evalúa la puntualidad.", "2a. Llanta pinchada: la bici no está disponible.\n5a. Después de 7:30: retraso.", "Walter aparece en recepción.", "RN-04 · RF-04, RF-05", "`frente_casa.gd` `interactuar`; `juego.gd` `viajar`, `ir_a`"),
    ]
    for c in casos:
        tabla(f"Especificación de caso de uso: {c[0]}", ["Campo", "Contenido"], [
            ["Actor principal y secundarios", c[1]], ["Precondición", c[2]], ["Flujo principal", c[3]],
            ["Flujos alternos", c[4]], ["Postcondición", c[5]], ["Reglas de negocio y requisitos", c[6]], ["Escenas y scripts que lo implementan", c[7]],
        ], [4.2, 12.3], tam=8)
    tabla("Especificación de caso de uso: CU-12 Ajustar el volumen en Opciones", ["Campo", "Contenido"], [
        ["Actor principal y secundarios", "Jugador; secundario: archivo de ajustes (user://ajustes.cfg)"],
        ["Precondición", "Está en el menú principal o en el menú de pausa"],
        ["Flujo principal", "1. Elige «Opciones».\n2. Mueve el control de General, Música o Efectos.\n3. `Menus.poner_volumen()` convierte el valor lineal con `linear_to_db()` y lo aplica al bus.\n4. Pulsa «Listo» o Esc.\n5. `Menus.guardar_ajustes()` escribe el archivo."],
        ["Flujos alternos", "2a. Valor 0: el bus se silencia (`set_bus_mute`).\n5a. El archivo no existe o está dañado al iniciar: se usan los valores por defecto."],
        ["Postcondición", "El volumen queda aplicado y se recupera al abrir el juego."],
        ["Reglas de negocio y requisitos", "RF-30"],
        ["Escenas y scripts que lo implementan", "`menus.gd` `Menus.Opciones`, `poner_volumen`, `guardar_ajustes`, `cargar_ajustes`; `default_bus_layout.tres`"],
    ], [4.2, 12.3], tam=8)


def capitulo4():
    h1("Capítulo 4. Análisis y diseño")
    h2("4.1 Arquitectura (modelo C4)")
    p("La arquitectura se documenta con el modelo C4 (Brown, s. f.) en tres niveles.")
    figura("C4 nivel 1: contexto del sistema", IMG + "c4_contexto.png", 15)
    p("El jugador usa el juego en su PC; el juego usa el sistema operativo para la ventana, el audio y la carpeta `user://`. GitHub Releases distribuye el build.")
    figura("C4 nivel 2: contenedores", IMG + "c4_contenedores.png", 15)
    p("El ejecutable de Godot lleva el paquete de recursos incrustado (`binary_format/embed_pck=true`) y guarda la partida en `user://partida.json`.")
    figura("C4 nivel 3: componentes del ejecutable", IMG + "c4_componentes.png", 16, alto_max_cm=13)
    p("Los gestores son el autoload `Juego` (tiempo, estado, audio, guardado y escenas), `Menus` (pausa, opciones, créditos, mejores turnos, derrota, ajustes de audio y puntuaciones), `Hospital` (salas y pacientes), `EventosHospital`, `Cinematicas`, `RivalVance` y `Minijuego`. **Vacío declarado:** no hay un gestor de niveles porque la progresión es por rangos.")
    h2("4.2 Patrones de diseño")
    tabla("Patrones de diseño aplicados", ["Patrón", "Dónde se aplica (escena, script)", "Problema que resuelve", "Consecuencias (ventajas y costos)"], [
        ["Máquina de estados", "Paciente (`estado`: diagnosticar → tratar → alta) en `hospital.gd`; Walter (quieto, caminando, corriendo, bloqueado); ciclo del juego", "Ordenar el flujo de atención y qué acciones se permiten", "Flujo claro y verificable; los estados son cadenas, no clases (DT-03)"],
        ["Autoload (singleton)", "`Juego` en `project.godot`", "Estado y servicios compartidos entre escenas", "Acceso simple; acoplamiento alto (DT-02)"],
        ["Observador (señales)", "`Walter.objetivo_cambiado`, `Interactuable.usado`, `NPC.efecto_dialogo`, `HUD.opcion_elegida`, `Minijuego.terminado`, `Celebracion.cerrada`", "Desacoplar quien emite de quien reacciona", "Las salas reaccionan sin conocer el detalle; flujo más difícil de seguir"],
        ["Composición de escenas y nodos", "`Personaje` dentro de `Walter` y de cada `NPC`; `Sala` compone Walter, HUD, NPC y zonas", "Reutilizar el mismo personaje por capas", "Un cambio en `Personaje` afecta a todos; se construye por código, no en el editor"],
    ], [2.8, 5, 3.8, 4.9], tam=8)
    p("Fragmentos del repositorio que muestran cada patrón:")
    codigo(['# walter.gd — observador: Walter avisa cuando cambia la zona cercana',
            'signal objetivo_cambiado(objetivo: Interactuable)',
            '# sala.gd — la sala se suscribe',
            'walter.objetivo_cambiado.connect(_on_objetivo_cambiado)',
            '',
            '# minijuegos.gd — el minijuego emite su resultado y quien lo llamó espera',
            'signal terminado(valor: float)',
            'var valor: float = await m.terminado',
            '',
            '# hospital.gd — estados del paciente en la camilla',
            'if p.estado == "diagnosticar": ...  elif p.estado == "tratar": ...',
            '',
            '# npc.gd — composición: cada NPC contiene un Personaje por capas',
            'figura = Personaje.new(); add_child(figura)'])
    h2("4.3 Diagramas UML")
    figura("Diagrama de clases (scripts principales)", IMG + "clases.png", 16, alto_max_cm=14)
    figura("Secuencia: guardado y carga de la partida", IMG + "sec_guardar_cargar.png", 16, alto_max_cm=13)
    figura("Secuencia: transición de la casa al hospital (cambio de escena)", IMG + "sec_transicion.png", 16, alto_max_cm=11)
    figura("Secuencia: movimiento especial (correr)", IMG + "sec_correr.png", 13, alto_max_cm=11)
    figura("Secuencia: ascenso con ceremonia y celebración", IMG + "sec_ascenso.png", 16, alto_max_cm=11)
    figura("Máquina de estados del jugador (Walter)", IMG + "est_walter.png", 12, alto_max_cm=9)
    figura("Máquina de estados del paciente (obstáculo del turno)", IMG + "est_paciente.png", 11, alto_max_cm=13)
    p("El juego no tiene enemigos con combate; el **paciente** cumple el papel de obstáculo con comportamiento propio: llega, espera, empeora y puede perderse.")
    figura("Máquina de estados del ciclo del juego", IMG + "est_juego.png", 14, alto_max_cm=12)
    figura("Diagrama de actividades del core loop", IMG + "actividad_core.png", 9, alto_max_cm=19)
    h2("4.4 Escenas, señales, entradas y colisiones")
    figura("Diagrama de escenas y cambios entre ellas", IMG + "escenas.png", 16)
    p("Las cuatro escenas (`menu.tscn`, `casa.tscn`, `frente_casa.tscn` y `hospital.tscn`) tienen un nodo raíz con su script; el resto de nodos (Walter, HUD, NPC, muebles y zonas) se crea por código en `_ready()`. El cambio de escena siempre pasa por `Juego.ir_a()`, que usa `change_scene_to_file()`.")
    tabla("Mapa de señales", ["Señal", "Emisor", "Receptor", "Conexión", "Propósito"], [
        ["`objetivo_cambiado(objetivo)`", "`Walter`", "`Sala._on_objetivo_cambiado`", "Código (`sala.gd`)", "Mostrar el aviso «E: …»"],
        ["`usado(id)`", "`Interactuable`", "`Sala._on_usado` → `interactuar(id)`", "Código (`sala.gd`)", "Ejecutar la acción de la zona"],
        ["`efecto_dialogo(nombre, efecto)`", "`NPC`", "`Sala.efecto_npc` (sobrescrita en `hospital.gd`)", "Código (`sala.gd`)", "Aplicar consecuencias de una respuesta"],
        ["`opcion_elegida(indice)`", "`HUD`", "`HUD.elegir()` (await)", "Código (`hud.gd`)", "Devolver la opción elegida"],
        ["`terminado(valor)`", "`Minijuego`", "`Minijuego.jugar()` (await)", "Código (`minijuegos.gd`)", "Calidad del minijuego"],
        ["`cerrada`", "`Celebracion`", "`Cinematicas.celebracion()` (await)", "Código", "Cerrar «¡Ascendiste!»"],
        ["`cerrado`", "`Celular`", "`Sala` (await en `sala.gd`)", "Código (`sala.gd`)", "Devolver el control al cerrar el celular"],
        ["`cerrada(resultado)`", "`Menus.Pantalla` (pausa, opciones, puntuaciones, derrota, créditos)", "`Sala.pausar()`, `menu.gd` `_abrir()`, `Hospital._despedir()`", "Código", "Saber cómo se cerró la pantalla"],
        ["`value_changed(valor)`", "`HSlider` de Opciones", "`Menus.poner_volumen()`", "Código (`menus.gd`)", "Cambiar el volumen del bus"],
        ["`pressed`", "Botones del menú y del celular", "Funciones del menú y apps", "Código (`connect`)", "Navegar por la interfaz"],
    ], [3.8, 2.2, 4, 2.6, 3.9], tam=8)
    tabla("Input Map", ["Acción", "Teclas", "Uso"], [
        ["`arriba`, `abajo`, `izquierda`, `derecha`", "W, S, A, D y flechas", "Movimiento (`Input.get_vector`)"],
        ["`correr`", "Shift", "Movimiento especial"],
        ["`interactuar`", "E, Espacio", "Usar zonas, avanzar diálogos, minijuegos"],
        ["`celular`", "C", "Abrir y cerrar el celular"],
        ["`pausa`", "Esc, P", "Menú de pausa"],
        ["`acelerar`", "Tab", "Tiempo ×10 (desarrollo)"],
        ["`ui_accept`, `ui_cancel`", "Enter / Espacio, Esc", "Menús (acciones integradas de Godot)"],
    ], [5.5, 4.5, 6.5],
        nota_txt="Las acciones se crean por código en `Juego._crear_acciones()` y no en Project Settings › Input Map (deuda técnica DT-05).")
    tabla("Capas y máscaras de colisión", ["Capa", "Nombre", "Nodos que están en la capa (collision_layer)", "Nodos que la detectan (collision_mask)"], [
        ["1", "mundo", "Walter; muebles y paredes (`solido_rect`)", "Walter (máscara 1); NPC (máscara 1)"],
        ["2", "interactuables", "Zonas `Interactuable` (Area2D)", "Detector de Walter (Area2D, máscara 2)"],
        ["3", "npc", "NPC (valor 4 = capa 3)", "Ninguno: Walter no choca con los NPC"],
    ], [1.3, 2.7, 6.2, 6.3],
        nota_txt="Durante las cinemáticas `NPC.ir_a()` pone la máscara en 0 para que el camino no se trabe. Vacío declarado: las capas no tienen nombre en Project Settings › Layer Names › 2D Physics.")
    h2("4.5 Modelo de datos y persistencia")
    tabla("Persistencia de la partida", ["Aspecto", "Valor"], [
        ["Qué se guarda", "Progreso: día, hora, necesidades, estrés, ropa, reputación, rango, especialidad, horas de estudio, turnos, dinero, comida, compras (cafetera, cama, bici, zapatos, auto), amistad, favores, banderas de historia, mensajes y resumen semanal"],
        ["Formato y ruta", "JSON en `user://partida.json` (`Juego.RUTA_GUARDADO`)"],
        ["Cuándo", "Al dormir (`Juego.dormir()` → `guardar()`) y al terminar el final de Director"],
        ["Carga", "`Juego.cargar()` desde Continuar; valida que el JSON sea un diccionario"],
        ["Archivo ausente o dañado", "`Juego._leer_guardado()` usa `JSON.new().parse()`: si falta o está dañado devuelve un diccionario vacío; Continuar queda deshabilitado y no hay errores en el Debugger"],
        ["Ajustes de audio", "`user://ajustes.cfg` (ConfigFile, sección `audio`: Master, Musica, SFX); se guarda al cerrar Opciones y se carga al iniciar"],
        ["Mejores turnos", "`user://puntuaciones.json` (lista de 10: puntos, atendidos, día, rango, fecha); un archivo dañado se ignora con `JSON.new().parse()` sin errores"],
    ], [4, 12.5], tam=8.5)
    codigo(['{', '  "dia": 9, "minutos": 360.0, "higiene": 100.0, "energia": 85.0, "hambre": 70.0,',
            '  "estres": 10.0, "ropa": "pijama", "reputacion": 180, "rango": "Residente",',
            '  "especialidad": "Pediatría", "horas_estudio": 9.0, "dias_trabajados": 7,',
            '  "dinero": 320, "comida": 4, "zapatos": true, "auto": false,',
            '  "amistad": {"Lucía": 6, "Gianna": 4}, "flags": {"vance_intro": true}, ...', '}'])
    tabla("Buses de audio", ["Bus", "Envía a", "Reproductores asignados", "Control de volumen"], [
        ["Master", "Salida", "Recibe Musica y SFX", "«General» en Opciones"],
        ["Musica", "Master", "`Juego._musica` (todas las pistas de música)", "«Música» en Opciones"],
        ["SFX", "Master", "Los 6 `AudioStreamPlayer` de efectos de `Juego._sfx` (voces, minijuegos, avisos)", "«Efectos» en Opciones"],
    ], [2.5, 2.5, 7.5, 4],
        nota_txt="Buses definidos en `default_bus_layout.tres` (con respaldo por código en `Menus.asegurar_buses()`). El control es lineal (0 a 1) y se convierte con `linear_to_db()` antes de `AudioServer.set_bus_volume_db()`; con 0 se usa `set_bus_mute()`.")
    h2("4.6 Registros de decisiones de arquitectura (ADR)")
    tabla("Registros de decisiones de arquitectura", ["ADR", "Título", "Estado", "Archivo"], [
        ["ADR-001", "Un autoload «Juego» para el estado global y los servicios", "Aceptada", "`docs/adr/ADR-001.md`"],
        ["ADR-002", "Las ocho salas del hospital en una sola escena con orígenes desplazados", "Aceptada", "`docs/adr/ADR-002.md`"],
        ["ADR-003", "Persistencia en JSON en user://partida.json", "Aceptada", "`docs/adr/ADR-003.md`"],
        ["ADR-004", "Personajes por capas con las hojas de MetroCity y hojas propias", "Aceptada", "`docs/adr/ADR-004.md`"],
        ["ADR-005", "Música y efectos originales generados por código", "Aceptada", "`docs/adr/ADR-005.md`"],
        ["ADR-006", "Prueba automática propia en lugar de GUT o gdUnit4", "Aceptada (temporal)", "`docs/adr/ADR-006.md`"],
        ["ADR-007", "Cinemáticas en un módulo propio (nueva en 2.0.0)", "Aceptada", "`docs/adr/ADR-007.md`"],
        ["ADR-008", "Minijuegos como capa que detiene el reloj (nueva en 2.0.0)", "Aceptada", "`docs/adr/ADR-008.md`"],
    ], [1.8, 8.2, 2.7, 3.8],
        nota_txt="Formato de Nygard (2011). Los ADR se registraron el 1 de diciembre de 2026 a partir de decisiones ya tomadas; cada archivo indica el commit donde se aplicó la decisión.")
    p("Ejemplo completo (ADR-003):")
    tabla("Registro de decisión de arquitectura ADR-003", ["Campo", "Contenido"], [
        ["Título", "Persistencia en JSON en user://partida.json"], ["Estado", "Aceptada"],
        ["Contexto", "La partida debe continuar entre sesiones: día, hora, necesidades, reputación, rango, amistad, dinero, compras y banderas de historia."],
        ["Decisión", "`Juego.guardar()` serializa un diccionario con `JSON.stringify()` al dormir; `Juego.cargar()` lee con `_leer_guardado()`, que valida el archivo y el tipo antes de restaurar. Las banderas diarias no se guardan."],
        ["Consecuencias", "Archivo legible y fácil de depurar. La lectura con `JSON.new().parse()` tolera archivos dañados sin errores (DEF-10, corregido en el PR #1). Los ajustes de audio y las puntuaciones usan archivos propios."],
    ], [3, 13.5], tam=8.5)
