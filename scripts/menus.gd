class_name Menus
extends Object
## Menús y pantallas compartidas: opciones de audio, pausa, créditos, puntuaciones y derrota.
## También guarda los ajustes de audio (user://ajustes.cfg) y la tabla de puntuaciones (user://puntuaciones.json).

const RUTA_AJUSTES := "user://ajustes.cfg"
const RUTA_PUNTUACIONES := "user://puntuaciones.json"
const BUSES := ["Master", "Musica", "SFX"]
const MAX_PUNTUACIONES := 10
const GRUPO := ["Oscar Andrés Arciniegas Bustos", "Wilson Alejandro Saavedra Arenales",
	"Hugo Orielso Cañas Lozano", "Elkin Sebastian Perez Marquez"]


# --- Ajustes de audio ---------------------------------------------------------------
## Crea los buses Musica y SFX si el proyecto no los trae (respaldo de default_bus_layout.tres).
static func asegurar_buses() -> void:
	for nombre in ["Musica", "SFX"]:
		if AudioServer.get_bus_index(nombre) == -1:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, nombre)
			AudioServer.set_bus_send(i, "Master")


## Volumen lineal (0 a 1) de un bus.
static func volumen(bus: String) -> float:
	var i := AudioServer.get_bus_index(bus)
	if i == -1 or AudioServer.is_bus_mute(i):
		return 0.0
	return clampf(db_to_linear(AudioServer.get_bus_volume_db(i)), 0.0, 1.0)


## Cambia el volumen de un bus: el control es lineal y el bus trabaja en decibelios.
static func poner_volumen(bus: String, lineal: float) -> void:
	var i := AudioServer.get_bus_index(bus)
	if i == -1:
		return
	lineal = clampf(lineal, 0.0, 1.0)
	AudioServer.set_bus_mute(i, lineal <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(lineal, 0.001)))


static func guardar_ajustes() -> void:
	var cfg := ConfigFile.new()
	cfg.load(RUTA_AJUSTES)          # conserva las demás secciones (p. ej. capítulos)
	for b in BUSES:
		cfg.set_value("audio", b, volumen(b))
	cfg.save(RUTA_AJUSTES)


## Carga los volúmenes guardados. Si el archivo no existe o está dañado, deja los valores por defecto.
static func cargar_ajustes() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(RUTA_AJUSTES) != OK:
		return
	for b in BUSES:
		var v = cfg.get_value("audio", b, 1.0)
		if v is float or v is int:
			poner_volumen(b, float(v))


# --- Capítulos (los rangos funcionan como niveles) -------------------------------------
## Cada rango es un capítulo con su propia dificultad: más casos, más requisitos y más responsabilidad.
const CAPITULOS := {
	"Interno": ["Capítulo 1 · Interno", "Primer mes: casos verdes y amarillos, aprender la rutina."],
	"Residente": ["Capítulo 2 · Residente", "Consultorio propio, especialidad y casos de mayor riesgo."],
	"Especialista": ["Capítulo 3 · Especialista", "Más pacientes por turno y el rival Vance compitiendo."],
	"Jefe de servicio": ["Capítulo 4 · Jefe de servicio", "Liderar al equipo: hacen falta 4 compañeros con amistad 5+."],
	"Director": ["Capítulo 5 · Director", "La evaluación final del Dr. Salgado y el final del juego."],
}


## Índice del capítulo más alto que se ha alcanzado (0 = Interno). Se guarda en user://ajustes.cfg.
static func capitulo_maximo() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(RUTA_AJUSTES) != OK:
		return 0
	var v = cfg.get_value("progreso", "capitulo", 0)
	return clampi(int(v), 0, Juego.RANGOS.size() - 1) if (v is int or v is float) else 0


## Desbloquea el capítulo del rango dado (si es más alto que el guardado).
static func desbloquear_capitulo(rango: String) -> void:
	var i: int = Juego.RANGOS.find(rango)
	if i <= capitulo_maximo():
		return
	var cfg := ConfigFile.new()
	cfg.load(RUTA_AJUSTES)
	cfg.set_value("progreso", "capitulo", i)
	cfg.save(RUTA_AJUSTES)


# --- Tabla de puntuaciones ------------------------------------------------------------
## Puntaje de un turno: 10 por paciente atendido, 5 por punto de reputación ganado,
## 5 extra por paciente de la guardia nocturna, −10 por transferido y −3 por error. Nunca baja de 0.
static func puntaje_turno(atendidos: int, rep_ganada: int, nocturnos: int, transferidos: int, errores: int) -> int:
	return maxi(atendidos * 10 + maxi(rep_ganada, 0) * 5 + nocturnos * 5 - transferidos * 10 - errores * 3, 0)


static func puntuaciones() -> Array:
	if not FileAccess.file_exists(RUTA_PUNTUACIONES):
		return []
	var f := FileAccess.open(RUTA_PUNTUACIONES, FileAccess.READ)
	if f == null:
		return []
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK or not (json.data is Array):
		return []          # archivo dañado: se ignora sin errores
	return (json.data as Array).filter(func(e): return e is Dictionary and e.has("puntos"))


## Registra un turno. Entra a la tabla si hay menos de 10 o supera al último. Devuelve el puesto (1-10) o 0.
static func registrar_puntaje(entrada: Dictionary) -> int:
	var lista := puntuaciones()
	if int(entrada.get("puntos", 0)) <= 0:
		return 0
	lista.append(entrada)
	lista.sort_custom(func(a, b): return int(a["puntos"]) > int(b["puntos"]))
	var puesto := lista.find(entrada) + 1
	lista = lista.slice(0, MAX_PUNTUACIONES)
	var f := FileAccess.open(RUTA_PUNTUACIONES, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(lista, "  "))
	return puesto if puesto <= MAX_PUNTUACIONES else 0


# --- Piezas de interfaz ----------------------------------------------------------------
static func caja(fondo: Color, borde: Color) -> StyleBoxFlat:
	var c := StyleBoxFlat.new()
	c.bg_color = fondo
	c.border_color = borde
	c.set_border_width_all(2)
	c.set_corner_radius_all(6)
	c.content_margin_left = 10
	c.content_margin_right = 10
	c.content_margin_top = 6
	c.content_margin_bottom = 8
	c.shadow_color = Color(0, 0, 0, 0.4)
	c.shadow_size = 4
	return c


static func etiqueta(t: String, tam: int, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 2)
	return l


static func boton(t: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(150, 18)
	b.add_theme_font_size_override("font_size", 9)
	b.pressed.connect(func():
		Juego.sonido("seleccion", 1.0, -10.0)
		accion.call())
	return b


## Capa base: fondo oscuro, panel centrado y procesamiento aunque el árbol esté en pausa.
class Pantalla extends CanvasLayer:
	signal cerrada(resultado: String)
	var panel: PanelContainer
	var lista: VBoxContainer
	var _ancho := 220.0

	func _init(capa := 40, ancho := 220.0) -> void:
		layer = capa
		_ancho = ancho
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _ready() -> void:
		var fondo := ColorRect.new()
		fondo.color = Color(0.02, 0.04, 0.08, 0.72)
		fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(fondo)
		var centro := CenterContainer.new()
		centro.set_anchors_preset(Control.PRESET_FULL_RECT)
		centro.theme = Juego.tema
		add_child(centro)
		panel = PanelContainer.new()
		panel.add_theme_stylebox_override("panel", Menus.caja(Color(0.07, 0.13, 0.22, 0.97), Color("8fd3ff")))
		panel.custom_minimum_size = Vector2(_ancho, 0)
		centro.add_child(panel)
		lista = VBoxContainer.new()
		lista.add_theme_constant_override("separation", 5)
		panel.add_child(lista)
		construir()
		await get_tree().process_frame
		for n in lista.get_children():
			if n is Button and not n.disabled:
				n.grab_focus()
				break
		if Juego.auto_dialogo:
			_auto()

	func construir() -> void:
		pass

	## Pruebas automáticas: toma la respuesta de Juego.respuestas_auto («pantalla:valor») o la primera opción.
	func _auto() -> void:
		await get_tree().create_timer(0.6, true, false, true).timeout
		var r := ""
		if not Juego.respuestas_auto.is_empty() and str(Juego.respuestas_auto[0]).begins_with(name.to_lower() + ":"):
			r = str(Juego.respuestas_auto.pop_front()).split(":")[1]
		auto_elegir(r)

	func auto_elegir(_r: String) -> void:
		cerrar("cerrar")

	func cerrar(resultado: String) -> void:
		cerrada.emit(resultado)
		queue_free()

	func _unhandled_input(event: InputEvent) -> void:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pausa"):
			get_viewport().set_input_as_handled()
			al_cancelar()

	func al_cancelar() -> void:
		cerrar("cerrar")


## Opciones: volumen de Master, Musica y SFX con controles deslizantes.
class Opciones extends Pantalla:
	func _init() -> void:
		super(45, 240.0)
		name = "Opciones"

	func construir() -> void:
		lista.add_child(Menus.etiqueta("Opciones", 14, Color("ffd166")))
		for b in Menus.BUSES:
			var fila := HBoxContainer.new()
			fila.add_theme_constant_override("separation", 6)
			var l := Menus.etiqueta({"Master": "General", "Musica": "Música", "SFX": "Efectos"}[b], 9)
			l.custom_minimum_size = Vector2(56, 0)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			fila.add_child(l)
			var s := HSlider.new()
			s.name = "Volumen" + b
			s.min_value = 0.0
			s.max_value = 1.0
			s.step = 0.05
			s.value = Menus.volumen(b)
			s.custom_minimum_size = Vector2(120, 14)
			s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var pct := Menus.etiqueta("%d %%" % roundi(s.value * 100), 8)
			pct.custom_minimum_size = Vector2(34, 0)
			s.value_changed.connect(func(v):
				Menus.poner_volumen(b, v)
				pct.text = "%d %%" % roundi(v * 100)
				if b != "Musica":
					Juego.sonido("seleccion", 1.0, -8.0))
			fila.add_child(s)
			fila.add_child(pct)
			lista.add_child(fila)
		lista.add_child(Menus.etiqueta("Los volúmenes se guardan en este equipo.", 7, Color(1, 1, 1, 0.6)))
		lista.add_child(Menus.boton("Listo", func(): cerrar("cerrar")))

	func cerrar(resultado: String) -> void:
		Menus.guardar_ajustes()
		super(resultado)


## Menú de pausa (Esc): continuar, reiniciar el día, opciones y volver al menú principal.
class Pausa extends Pantalla:
	var _pausado_antes := false

	func _init() -> void:
		super(40, 200.0)
		name = "Pausa"

	func construir() -> void:
		_pausado_antes = Juego.pausado
		Juego.pausado = true
		get_tree().paused = true
		lista.add_child(Menus.etiqueta("Pausa", 16, Color("ffd166")))
		lista.add_child(Menus.etiqueta("%s · Día %d · %s" % [Juego.hora_texto(), Juego.dia, Juego.rango], 8, Color(1, 1, 1, 0.75)))
		lista.add_child(Menus.boton("Continuar", func(): cerrar("continuar")))
		var r := Menus.boton("Reiniciar el día", func(): cerrar("reiniciar"))
		r.tooltip_text = "Vuelve a la última partida guardada (se guarda al dormir)."
		lista.add_child(r)
		lista.add_child(Menus.boton("Opciones", _opciones))
		lista.add_child(Menus.boton("Volver al menú principal", func(): cerrar("menu")))
		lista.add_child(Menus.etiqueta("Lo que no se haya guardado (al dormir) se pierde al reiniciar o salir.", 7, Color(1, 1, 1, 0.6)))

	func _opciones() -> void:
		var o := Menus.Opciones.new()
		add_child(o)
		await o.cerrada

	func auto_elegir(r: String) -> void:
		cerrar(r if r != "" else "continuar")

	func al_cancelar() -> void:
		cerrar("continuar")

	func cerrar(resultado: String) -> void:
		get_tree().paused = false
		Juego.pausado = _pausado_antes
		cerrada.emit(resultado)
		queue_free()
		match resultado:
			"reiniciar":
				Menus.reiniciar_dia()
			"menu":
				Juego.pausado = true
				Juego.ir_a("res://escenas/menu.tscn")


## Vuelve al último guardado (o a una partida nueva si no hay).
static func reiniciar_dia() -> void:
	if not Juego.cargar():
		Juego.nueva_partida()
	Juego.ir_a("res://escenas/casa.tscn", "Día %d" % Juego.dia)


## Créditos que suben por la pantalla. Se saltan con E o Esc.
class Creditos extends CanvasLayer:
	signal cerrada(resultado: String)
	var final := false             # true: créditos del final (Walter ya es Director)
	var _caja: VBoxContainer
	var _fondo: ColorRect
	var _saltar := false

	func _init() -> void:
		layer = 45
		name = "Creditos"
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _ready() -> void:
		_fondo = ColorRect.new()
		_fondo.color = Color(0.02, 0.04, 0.08, 0.0)
		_fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(_fondo)
		_caja = VBoxContainer.new()
		_caja.position = Vector2(40, 280)
		_caja.custom_minimum_size = Vector2(400, 0)
		_caja.add_theme_constant_override("separation", 6)
		add_child(_caja)
		var lineas: Array = [["BATA BLANCA", 22, Color.WHITE], ["Hospital de Pillbox", 10, Color("9fe6ff")], ["", 6, Color.WHITE]]
		if final:
			lineas += [["Walter Pinkman, Director", 9, Color("ffd166")], ["", 6, Color.WHITE]]
		lineas.append(["Un juego de", 8, Color("9fb3c8")])
		for n in Menus.GRUPO:
			lineas.append([n, 9, Color.WHITE])
		lineas += [["", 6, Color.WHITE], ["Multimedia y Videojuegos · FESC", 8, Color("9fb3c8")], ["", 6, Color.WHITE],
			["Personajes", 8, Color("9fb3c8")],
			["Erina · Lucía · Dr. Salgado · Dr. Maximiliano Brown · Cristian Daniel", 7, Color.WHITE],
			["Diego Quiroz · Jinu Blake · Sheyla Escobedo · Doña Luz", 7, Color.WHITE],
			["Dr. Zacarías Flores · Dakota · Dr. Wilder Noctis · Paul Catelli", 7, Color.WHITE],
			["Gianna · Dr. Bruno Vance (el rival)", 7, Color.WHITE],
			["Alejandro Reyes · John McClane · Jaiden Mendoza · Rhea Pawlak · Capitán Marcos Rojas", 7, Color.WHITE],
			["", 6, Color.WHITE], ["Arte: MetroCity de JIK-A-4, con ediciones del equipo", 7, Color("9fb3c8")],
			["Música y sonidos: originales del equipo", 7, Color("9fb3c8")], ["Hecho con Godot 4.5", 7, Color("9fb3c8")],
			["", 10, Color.WHITE], ["¡Gracias por jugar!", 12, Color("ffd166")]]
		for l in lineas:
			var lab := Menus.etiqueta(l[0], l[1], l[2])
			lab.custom_minimum_size = Vector2(400, 0)
			_caja.add_child(lab)
		var pie := Menus.etiqueta("E / Esc: saltar", 7, Color(1, 1, 1, 0.5))
		pie.position = Vector2(380, 258)
		pie.size = Vector2(96, 10)
		add_child(pie)
		_correr()

	func _correr() -> void:
		var tw := create_tween()
		tw.tween_property(_fondo, "color:a", 0.94, 0.8)
		await tw.finished
		await get_tree().process_frame
		var dur := 1.0 if Juego.auto_dialogo else 16.0
		var tw2 := create_tween()
		tw2.tween_property(_caja, "position:y", 135.0 - _caja.size.y, dur)
		while tw2.is_running() and not _saltar:
			await get_tree().process_frame
		tw2.kill()
		if not _saltar:
			var t := 0.0
			while t < (0.5 if Juego.auto_dialogo else 2.0) and not _saltar:
				await get_tree().process_frame
				t += get_process_delta_time()
		var tw3 := create_tween()
		tw3.tween_property(_fondo, "color:a", 0.0, 0.6)
		tw3.parallel().tween_property(_caja, "modulate:a", 0.0, 0.6)
		await tw3.finished
		cerrada.emit("cerrar")
		queue_free()

	func _unhandled_input(event: InputEvent) -> void:
		if event.is_action_pressed("interactuar") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
			get_viewport().set_input_as_handled()
			_saltar = true


## Tabla de los 10 mejores turnos.
class Puntuaciones extends Pantalla:
	var resaltar := 0

	func _init() -> void:
		super(45, 300.0)
		name = "Puntuaciones"

	func construir() -> void:
		lista.add_child(Menus.etiqueta("Mejores turnos", 14, Color("ffd166")))
		var datos := Menus.puntuaciones()
		if datos.is_empty():
			lista.add_child(Menus.etiqueta("Todavía no hay turnos registrados. ¡Termina tu primer turno!", 8))
		else:
			var g := GridContainer.new()
			g.columns = 5
			g.add_theme_constant_override("h_separation", 10)
			for t in ["#", "Puntos", "Atendidos", "Día", "Rango"]:
				g.add_child(_celda(t, Color("9fe6ff")))
			for i in datos.size():
				var e: Dictionary = datos[i]
				var col := Color("ffd166") if i + 1 == resaltar else Color.WHITE
				for v in [str(i + 1), str(int(e["puntos"])), str(int(e.get("atendidos", 0))), str(int(e.get("dia", 0))), str(e.get("rango", ""))]:
					g.add_child(_celda(v, col))
			lista.add_child(g)
		var c := CenterContainer.new()
		if lista.get_child_count() > 1 and lista.get_child(1) is GridContainer:
			var g2 := lista.get_child(1)
			lista.remove_child(g2)
			c.add_child(g2)
			lista.add_child(c)
		lista.add_child(Menus.etiqueta("Puntos = 10 × atendidos + 5 × reputación ganada + 5 × nocturnos − 10 × transferidos − 3 × errores", 6, Color(1, 1, 1, 0.55)))
		lista.add_child(Menus.boton("Cerrar", func(): cerrar("cerrar")))

	func _celda(t: String, col: Color) -> Label:
		return Menus._celda_tabla(t, col)


## Selección de capítulo: los rangos alcanzados se pueden volver a jugar desde su inicio.
class Capitulos extends Pantalla:
	func _init() -> void:
		super(45, 300.0)
		name = "Capitulos"

	func construir() -> void:
		lista.add_child(Menus.etiqueta("Capítulos", 14, Color("ffd166")))
		var maximo := Menus.capitulo_maximo()
		for i in Juego.RANGOS.size():
			var r: String = Juego.RANGOS[i]
			var datos: Array = Menus.CAPITULOS[r]
			var b := Menus.boton(datos[0] if i <= maximo else "%s  (bloqueado)" % datos[0], cerrar.bind(r))
			b.name = "Cap_%d" % i
			b.disabled = i > maximo
			b.tooltip_text = datos[1]
			lista.add_child(b)
			lista.add_child(Menus.etiqueta(datos[1] if i <= maximo else "Asciende a %s para desbloquearlo." % r, 7, Color(1, 1, 1, 0.65 if i <= maximo else 0.4)))
		lista.add_child(Menus.boton("Volver", func(): cerrar("")))

	func auto_elegir(r: String) -> void:
		cerrar(r if r in Juego.RANGOS and Juego.RANGOS.find(r) <= Menus.capitulo_maximo() else "")

	func al_cancelar() -> void:
		cerrar("")


## Celda de la tabla: sin ajuste de línea para que no se parta letra por letra.
static func _celda_tabla(t: String, col: Color) -> Label:
	var l := etiqueta(t, 8, col)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	return l


## Pantalla de derrota: Walter es despedido.
class Derrota extends Pantalla:
	var resumen := ""

	func _init() -> void:
		super(46, 260.0)
		name = "Derrota"

	func construir() -> void:
		get_tree().paused = true
		Juego.pausado = true
		lista.add_child(Menus.etiqueta("DESPEDIDO", 22, Color("ef5350")))
		lista.add_child(Menus.etiqueta("El Dr. Salgado le quitó el carné a Walter.", 9))
		lista.add_child(Menus.etiqueta(resumen, 8, Color(1, 1, 1, 0.8)))
		var r := Menus.boton("Reintentar el día", func(): cerrar("reiniciar"))
		r.disabled = not Juego.hay_partida_guardada()
		lista.add_child(r)
		lista.add_child(Menus.boton("Ver mejores turnos", _ver_puntuaciones))
		lista.add_child(Menus.boton("Volver al menú principal", func(): cerrar("menu")))

	func _ver_puntuaciones() -> void:
		var p := Menus.Puntuaciones.new()
		add_child(p)
		await p.cerrada

	func auto_elegir(r: String) -> void:
		cerrar(r if r != "" else "menu")

	func al_cancelar() -> void:
		pass                       # no se puede cerrar la derrota con Esc

	func cerrar(resultado: String) -> void:
		get_tree().paused = false
		cerrada.emit(resultado)
		queue_free()
		if resultado == "reiniciar":
			Menus.reiniciar_dia()
		else:
			Juego.ir_a("res://escenas/menu.tscn")
