from gen_base import *


def capitulo2():
    h1("Capítulo 2. Diseño del juego (GDD)")
    h2("2.1 Concepto")
    tabla("Ficha del concepto", ["Elemento", "Descripción"], [
        ["Título", "Bata Blanca: Hospital de Pillbox"],
        ["Pitch", "Vive los turnos del Dr. Walter Pinkman: prepárate en casa, llega a tiempo, atiende pacientes con tus propias manos y gánate a tus compañeros hasta convertirte en el Director del hospital."],
        ["Género y subgénero", "Simulación de vida y gestión (life sim) con elementos narrativos y minijuegos de habilidad."],
        ["Público objetivo", "Jugadores de 12 años en adelante. Clasificación estimada ESRB Teen / PEGI 12: situaciones médicas sin sangre explícita, humor leve y referencias a lesiones (Entertainment Software Rating Board, s. f.; PEGI, s. f.)."],
        ["Plataforma y entrada", "PC con Windows 10 o posterior y Linux x86_64; teclado (y ratón en menús)."],
        ["Referentes", "Stardew Valley (rutina diaria, energía y relaciones con vecinos); Two Point Hospital (hospital con humor y pacientes con problemas absurdos); Papers, Please (decisiones rápidas con reglas y consecuencias en el trabajo diario)."],
        ["Propuesta de valor", "A diferencia de los referentes, el jugador no administra un hospital desde arriba: es un médico concreto que tiene que bañarse, comer, llegar a tiempo, atender con sus manos (minijuegos) y lidiar con compañeros, un rival y su mamá."],
    ], [3.5, 13])
    h2("2.2 Historia y personajes")
    p("**Premisa.** Walter Pinkman acaba de entrar como interno al Hospital de Pillbox. **Conflicto.** Debe equilibrar su vida personal (higiene, comida, dinero, estrés) con turnos de 12 horas, mientras se gana la confianza de sus compañeros y compite con un interno arrogante, el Dr. Bruno Vance. **Estructura.** Inicio: primer día, rutina y presentación del hospital. Desarrollo: casos cada vez más difíciles, eventos (apagón, incendio, ambulancias, tormenta), historias de los compañeros y ascensos por cinco rangos. Cierre: el Dr. Salgado se jubila, Walter es nombrado Director, recorre el hospital despidiéndose de todos y aparecen los créditos.")
    tabla("Piezas narrativas y escena de Godot donde se implementan", ["Pieza", "Forma", "Escena / script"], [
        ["Inicio de partida nueva", "Walter despierta en casa; mensaje de mamá; Lucía y Erina presentan el hospital el día 1", "`escenas/casa.tscn` (`casa.gd`), `escenas/hospital.tscn` (`hospital.gd`)"],
        ["Diálogos y respuestas", "Diálogos con voz retro, opciones de respuesta y amistad", "`hud.gd` (`dialogo`, `elegir`), `npc.gd` (`hablar`)"],
        ["Historias de compañeros", "Zacarías y Dakota, Wilder y Salgado, Rhea y Reyes, Jinu y Sheyla, Gianna", "`hospital.gd`, `cinematicas.gd`"],
        ["Cinemáticas", "Broma de Diego, ambulancia, parto, fuga, alcalde, tormenta, cita, graduación, Wilder, vacaciones de Erina, rival, Gianna y mamá", "`cinematicas.gd`, `eventos.gd`, `rival.gd`"],
        ["Ascensos", "Ceremonia en dirección y pantalla «¡Ascendiste!»", "`cinematicas.gd` (`ceremonia`, `celebracion`)"],
        ["Cierre", "Jubilación de Salgado, recorrido final y créditos", "`cinematicas.gd` (`final_director`, `creditos`)"],
    ], [3.5, 7, 6])
    p("La historia se ve **cada vez que se inicia una partida nueva**: `Juego.nueva_partida()` reinicia todas las banderas de historia, así que el día 1 vuelve a mostrar la presentación aunque el juego ya se haya abierto antes en el equipo.")
    tabla("Fichas de personajes", ["Nombre", "Rol", "Motivación", "Habilidades / comportamiento"], [
        ["Dr. Walter Pinkman (jugable)", "Interno que asciende a Director", "Ser un buen médico y ayudar a su gente", "Camina, corre con zapatos, examina, diagnostica, juega minijuegos; sprite exclusivo rubio con cola de caballo"],
        ["Erina", "Recepcionista", "Que el hospital funcione y que la quieran", "Fija en recepción; comenta la vida de todos; se va de vacaciones (la reemplaza Brenda)"],
        ["Lucía", "Enfermera jefe de urgencias", "Proteger a los pacientes", "Hace el triaje; vigila pacientes si es amiga de Walter; da la clave del botiquín rojo"],
        ["Dr. Salgado", "Director", "Jubilarse dejando el hospital en buenas manos", "Evalúa cada viernes; llama a dirección; entrega los carnés"],
        ["Dr. Maximiliano Brown", "Mentor", "Formar buenos médicos", "Orienta cuando Walter se equivoca; examen sorpresa; toma el relevo en minijuegos fallidos"],
        ["Dr. Bruno Vance", "Rival", "Ganar los ascensos", "Burlas con música de villano, roba pacientes, duelo de los viernes"],
        ["Dr. Zacarías Flores", "Médico tímido", "Conquistar a Dakota", "Pide consejos; cita en la cafetería"],
        ["Dr. Wilder Noctis", "Médico perezoso", "Evitar el trabajo… hasta redimirse", "Duerme en el turno; Walter decide encubrirlo o delatarlo"],
        ["Cristian Daniel", "Camillero y paramédico", "Ser paramédico", "Trae ambulancias y busca insumos"],
        ["Diego Quiroz", "Enfermero bromista", "Divertirse", "Bromas, cinemáticas de humor"],
        ["Jinu Blake y Sheyla Escobedo", "Interno y estudiante nerd", "Aprobar el examen", "Estudian juntos; Sheyla dice «Comprendo»"],
        ["Doña Luz y Gianna", "Cafetería", "Alimentar al personal", "Almuerzo, ola de calor; Gianna siente atracción por Walter"],
        ["Policías (Reyes, McClane, Mendoza, Pawlak, Dakota, Cap. Rojas)", "Seguridad", "Cuidar el hospital", "Persiguen pacientes que huyen, custodian detenidos"],
        ["Mamá de Walter", "Familia", "Que su hijo coma y se case", "Mensajes, llamadas, visitas; casamentera con Gianna"],
        ["Pacientes", "Obstáculos del turno", "Ser atendidos", "Llegan por agenda; empeoran si esperan; triaje verde, amarillo o rojo"],
    ], [3.6, 3, 3.6, 6.3], tam=8)
    figura("Personajes en el juego: cinemática de la broma de Diego con Jinu y Sheyla", CAP + "cinematica_broma.png", 12, "Captura del build en el commit 02156e4.")
    h2("2.3 Mecánicas, core loop y reglas")
    tabla("Mecánicas principales y secundarias", ["Mecánica", "Tipo", "Propósito", "Parámetros (valor en el código)"], [
        ["Reloj del día", "Principal", "Dar ritmo y presión de tiempo", "1 s real = 1 min de juego; turno 7:30–19:30 (`Juego.FIN_TURNO`)"],
        ["Necesidades", "Principal", "Consecuencias de la vida personal", "Energía −0,10/min, hambre −0,12/min, higiene −0,05/min (`Juego.avanzar`)"],
        ["Atención de pacientes", "Principal", "Núcleo del trabajo", "Herramienta → diagnóstico → insumo; premio +2 común, +4 grave, +3 especialidad, 0 con error"],
        ["Minijuegos clínicos", "Principal", "Habilidad manual", "Pulso 6 s; sutura 5 puntos (±6 px); RCP 12 compresiones a 110/min (±0,12 s)"],
        ["Correr", "Principal (movimiento especial)", "Moverse rápido a cambio de energía", "×1,6 velocidad; +0,15 energía/min; requiere zapatos ($180) y energía > 5"],
        ["Amistad", "Secundaria", "Ventajas sociales", "0 a 10 por NPC; máximo +2 por día y NPC"],
        ["Estrés", "Secundaria", "Equilibrio trabajo–descanso", "0–100; ≥60 camina ×0,86; ≥80 ×0,72 y 25 % de soltar insumos"],
        ["Economía", "Secundaria", "Comprar mejoras", "Sueldo $60–$300 por turno; arriendo semanal; tienda en el celular"],
        ["Horas extra", "Secundaria", "Dinero a cambio de estrés", "Guardia 19:30–23:00, pago doble por hora"],
        ["Ascenso", "Progresión", "Objetivo a largo plazo", "Ver reglas RN-03 (reputación, estudio, turnos y equipo)"],
        ["Errores y despido", "Derrota", "Castigar el trabajo descuidado", "7 errores en un día con reputación < 50 (RN-09)"],
        ["Mejores turnos", "Puntaje", "Rejugabilidad", "Puntaje por turno y tabla de 10 (RN-10)"],
    ], [3, 3, 3.6, 6.9], tam=8)
    figura("Diagrama del core loop", IMG + "core_loop.png", 10.5)
    p("**Condición de victoria:** llegar a Director (rango 5): ceremonia, «¡Ascendiste!» y final con créditos. **Condición de derrota:** cometer 7 errores en un mismo día (diagnóstico o insumo equivocado, paciente transferido o minijuego fallido) con reputación menor a 50: el Dr. Salgado despide a Walter y aparece la pantalla «DESPEDIDO» (RN-09). Con reputación de 50 o más, el séptimo error da una amonestación (−10). **Puntaje:** cada turno da un puntaje (RN-10) que entra a la tabla de los 10 mejores turnos; la reputación es el puntaje de progresión.")
    tabla("Controles (coinciden con el Input Map de la sección 4.4)", ["Acción", "Tecla o botón", "Efecto"], [
        ["Moverse", "W A S D / flechas", "Camina en 8 direcciones"],
        ["Correr", "Shift (mantener)", "Corre si tiene zapatos deportivos"],
        ["Interactuar", "E o Espacio", "Usa la zona cercana, habla, avanza diálogos, juega minijuegos"],
        ["Elegir opción", "1-9 o clic", "Elige en menús de opciones; Esc cancela"],
        ["Celular", "C", "Abre o cierra el celular"],
        ["Pausa", "Esc o P", "Menú de pausa: continuar, reiniciar el día, opciones, volver al menú"],
        ["Acelerar el tiempo", "Tab (mantener)", "×10 para pruebas (herramienta de desarrollo)"],
    ], [3.5, 4, 9])
    h2("2.4 Movimientos especiales")
    tabla("Especificación de movimientos especiales", ["Movimiento", "Acción (Input Map)", "Parámetros (valor y unidad)", "Condición", "Estado en el diagrama", "Código"], [
        ["Correr", "`correr` (Shift)", "VEL_CORRER = 1,6 (multiplicador); GASTO_CORRER = 0,15 energía/min; polvo cada 0,09 s, vida 0,35 s", "`Juego.zapatos` y energía > 5", "Corriendo (figura 15)", "`walter.gd` `_physics_process`; `juego.gd` `velocidad_walter`, `avanzar`, `puede_correr`"],
    ], [1.8, 2.2, 4.6, 2.4, 2.2, 3.3], tam=8,
        nota_txt="Vacío declarado: el parcial pide dos movimientos especiales; el equipo decidió implementar uno solo en esta versión.")
    h2("2.5 Niveles y progresión")
    p("El juego no tiene tres niveles separados: la progresión se organiza por **cinco rangos** que cambian los casos, el sueldo y lo que se desbloquea. El hospital tiene ocho áreas (figura 7). Para el requisito de «tres niveles con selección», la pantalla **Capítulos** presenta los cinco rangos como niveles: cada uno sube la dificultad (más casos y de mayor riesgo, el rival, el equipo que hay que formar y la evaluación final), se desbloquea al ascender y se puede volver a jugar desde su inicio (RF-34). En el pasillo aparece además un **charco** que cambia cómo se mueve Walter (RF-33).")
    tabla("Progresión por rangos", ["Rango", "Requisitos (reputación / estudio / turnos / amigos)", "Qué introduce", "Sueldo"], [
        ["Interno", "Inicio de partida", "Casos comunes, triaje, minijuegos", "$60"],
        ["Residente", "150 / 8 h / 6 / —", "Especialidad (Urgencias, Pediatría o Cirugía), consultorio y casos de especialidad", "$110"],
        ["Especialista", "350 / 16 h / 15 / —", "Casos más difíciles de la especialidad", "$160"],
        ["Jefe de servicio", "650 / 24 h / 25 / 4 amigos", "Respaldo del equipo", "$220"],
        ["Director", "1000 / 32 h / 35 / 6 amigos", "Final con créditos; se puede seguir jugando", "$300"],
    ], [2.6, 5, 6.4, 2.5])
    figura("Mapa de las áreas del hospital y sus conexiones", IMG + "salas_hospital.png", 13)
    h2("2.6 Interfaz y experiencia de usuario")
    figura("Wireframes de las pantallas del build", IMG + "wireframes.png", 16)
    figura("Diagrama de flujo de pantallas", IMG + "flujo_pantallas.png", 16)
    p("**Decisiones de usabilidad:** textos con contorno sobre fondo oscuro; el aviso «E: acción» aparece sobre la zona cercana y se oculta en diálogos; cada personaje tiene un tono de voz propio; las barras cambian de color en valores críticos; menús navegables con teclado, números y ratón. **Accesibilidad:** volumen independiente de música y efectos en Opciones; la pausa está siempre disponible con Esc o P; no hay reasignación de teclas (vacío declarado).")
    h2("2.7 Arte y audio")
    p("Estilo pixel art de 480×270 píxeles escalado con `canvas_items` y filtro de textura «nearest». Paleta: blancos y azules clínicos del hospital, maderas cálidas en casa y cafetería. El arte base proviene de MetroCity (JIK-A-4); los sprites de Walter, Dakota, Jinu, Sheyla, Marcos, Gianna, el pelo de Stone y de los policías son ediciones propias. Todo el audio es original, sintetizado con `herramientas/generar_audio.py`.")
    tabla("Pistas de música y efectos", ["Archivo", "Cuándo suena", "Bus"], [
        ["`musica_hospital.wav`", "En el hospital y en el menú", "Musica"],
        ["`musica_casa.wav`, `musica_barrio.wav`", "En casa y frente a la casa", "Musica"],
        ["`musica_villano.wav`", "Cuando el Dr. Vance habla con Walter", "Musica"],
        ["`blip.wav`", "Voz de los diálogos", "SFX"],
        ["`altavoz.wav`, `alarma.wav`, `sirena.wav`", "Avisos y emergencias", "SFX"],
        ["`exito.wav`, `error.wav`, `seleccion.wav`", "Resultado de acciones", "SFX"],
        ["`latido.wav`, `aguja.wav`", "Minijuegos de pulso, RCP y sutura", "SFX"],
        ["`aplausos.wav`, `fanfarria.wav`", "Ceremonias y «¡Ascendiste!»", "SFX"],
        ["`llanto.wav`, `trueno.wav`, `guitarra.wav`, `puerta.wav`", "Cinemáticas y acciones en casa", "SFX"],
    ], [6, 6.5, 4])
    tabla("Recursos y licencias", ["Recurso (ruta en el proyecto)", "Autor / fuente", "Licencia", "Atribución exigida y dónde se cumple", "Uso de IA"], [
        ["`arte/interior/` (Hospital, Home)", "JIK-A-4, MetroCity Free Top Down Interior Asset Pack", "CC0 1.0", "No exige atribución; se acredita en los créditos finales y en `arte/CREDITOS.md`", "No"],
        ["`arte/personajes/metrocity1/`, `metrocity2/`", "JIK-A-4, MetroCity Free Top Down Character Pack (v1 y 2.0)", "Uso libre, incluido comercial (página del autor)", "Crédito no obligatorio; se acredita en los créditos finales", "No"],
        ["`arte/personajes/propios/*`, `arte/personajes/walter/*`", "Equipo (hojas aportadas y ediciones de MetroCity)", "Obra derivada propia", "`arte/CREDITOS.md`", "Sí (edición asistida)"],
        ["`arte/exterior/*`", "Recortes de MetroCity 1, 2, 2.0 y 2.1 (JIK-A-4) y cerca recoloreada", "Misma licencia que MetroCity", "`arte/CREDITOS.md`", "No"],
        ["`audio/*.wav`", "Equipo (síntesis con numpy)", "Propio", "Créditos finales: «Música y sonidos: originales del equipo»", "Sí (código asistido)"],
        ["Motor Godot 4.5", "Godot Engine contributors", "MIT", "README", "No"],
    ], [4.4, 3, 3.2, 4, 1.9], tam=8,
        nota_txt="Licencias tomadas de `arte/CREDITOS.md` y de las páginas del autor en itch.io (JIK-A-4, s. f.-a, s. f.-b).")
    h2("2.8 Game feel y pulido")
    tabla("Técnicas de game feel", ["Técnica", "Propósito", "Parámetros (valor y unidad)", "Lugar en el código"], [
        ["Fundido entre escenas", "Transición suave casa ↔ hospital", "Tween de alfa en 0,45 s; texto visible 1,1 s", "`juego.gd` `fundir()`"],
        ["Polvo al correr", "Sensación de velocidad", "Cada 0,09 s; radio 1,5 → 4 px; vida 0,35 s", "`walter.gd` `_soltar_polvo()`, clase `Polvo`"],
        ["Cámara que sigue la acción", "Mostrar a varios personajes en cinemáticas", "lerp con factor delta × 4,0 hacia el promedio del foco", "`hospital.gd` `_seguir_foco()`"],
        ["Celebración con confeti", "Recompensar el ascenso", "70 piezas; título escala 0,2 → 1,15 → 1,0 en 0,5 s (TRANS_BACK)", "`cinematicas.gd` clase `Celebracion`"],
        ["Relámpagos", "Dramatismo de la tormenta", "Alfa 0,85 → 0 en 0,5 s y destello de 0,6", "`cinematicas.gd` clase `Lluvia` `relampago()`"],
        ["Voz retro en diálogos", "Personalidad de cada NPC", "45 letras/s; blip cada 2 letras; tono por personaje (0,72–1,42)", "`hud.gd` `VELOCIDAD_TEXTO`, `juego.gd` `blip()`"],
        ["Retroalimentación sonora diferenciada", "Distinguir acierto y error", "exito/error/aguja con tono y volumen propios", "`minijuegos.gd`, `hospital.gd`"],
    ], [3.3, 3.6, 5.4, 4.2], tam=8)
    figura("Pantalla «¡Ascendiste!» con confeti", CAP + "celebracion_ascenso.png", 12, "Captura del build en el commit 02156e4.")
