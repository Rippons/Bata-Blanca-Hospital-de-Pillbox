class_name Walter
extends CharacterBody2D
## Dr. Walter Pinkman, el personaje del jugador.

signal objetivo_cambiado(objetivo: Interactuable)

var figura: Personaje
var camara: Camera2D
var detector: Area2D
var objetivo: Interactuable
var bloqueado := false
var charcos := 0               # charcos que está pisando (Area2D de Charco)
var _polvo_t := 0.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 6)
	forma.shape = rect
	forma.position = Vector2(0, -2)
	add_child(forma)

	figura = Personaje.new()
	figura.piel = 0
	figura.pelo_hoja = Personaje.PELOS
	figura.pelo_fila = 0
	figura.unico = true
	add_child(figura)

	camara = Camera2D.new()
	camara.position = Vector2(0, -12)
	add_child(camara)
	limitar_camara(Rect2(0, 0, 480, 270))

	detector = Area2D.new()
	detector.collision_layer = 0
	detector.collision_mask = 2
	detector.monitorable = false
	var fd := CollisionShape2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = 12.0
	fd.shape = circulo
	fd.position = Vector2(0, -6)
	detector.add_child(fd)
	add_child(detector)
	actualizar_aspecto()


func _physics_process(delta: float) -> void:
	var dir := Vector2.ZERO
	if not bloqueado and not Juego.pausado:
		dir = Input.get_vector("izquierda", "derecha", "arriba", "abajo")
	Juego.corriendo = dir != Vector2.ZERO and Input.is_action_pressed("correr") and Juego.puede_correr()
	var deseada := dir * Juego.velocidad_walter()
	if en_charco():
		# sobre el agua hay poca fricción: la velocidad cambia de a poco y Walter se desliza
		velocity = velocity.move_toward(deseada, Charco.FRICCION * delta)
	else:
		velocity = deseada
	move_and_slide()
	if dir != Vector2.ZERO:
		figura.mirando = dir
	figura.caminar(dir != Vector2.ZERO, delta * (1.6 if Juego.corriendo else 1.0))
	if Juego.corriendo:
		_polvo_t -= delta
		if _polvo_t <= 0.0:
			_polvo_t = 0.09
			_soltar_polvo()
	_buscar_objetivo()


## Nubecita de polvo en los pies al correr (game feel).
func _soltar_polvo() -> void:
	var p := Polvo.new()
	p.position = position + Vector2(randf_range(-3, 3), 0)
	p.z_index = -1
	get_parent().add_child(p)


class Polvo extends Node2D:
	var _t := 0.0
	func _process(d: float) -> void:
		_t += d
		position.y -= d * 6.0
		queue_redraw()
		if _t > 0.35:
			queue_free()
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 1.5 + _t * 7.0, Color(0.85, 0.82, 0.75, 0.55 * (1.0 - _t / 0.35)))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interactuar") and not bloqueado and not Juego.pausado:
		if objetivo and objetivo.activo:
			get_viewport().set_input_as_handled()
			objetivo.usar()


func _buscar_objetivo() -> void:
	if objetivo != null and not is_instance_valid(objetivo):
		objetivo = null                 # su NPC desapareció (p. ej. al final de una cinemática)
		objetivo_cambiado.emit(null)
	var mejor: Interactuable = null
	var mejor_d := INF
	for area in detector.get_overlapping_areas():
		if area is Interactuable and area.activo:
			var d := global_position.distance_to(area.global_position)
			if d < mejor_d:
				mejor_d = d
				mejor = area
	if mejor != objetivo:
		objetivo = mejor
		objetivo_cambiado.emit(objetivo)


func en_charco() -> bool:
	return charcos > 0


func pisar_charco(cambio: int) -> void:
	charcos = maxi(charcos + cambio, 0)


## La cámara no sale del rectángulo de la sala actual.
func limitar_camara(r: Rect2) -> void:
	camara.limit_left = int(r.position.x)
	camara.limit_top = int(r.position.y)
	camara.limit_right = int(r.end.x)
	camara.limit_bottom = int(r.end.y)
	camara.reset_smoothing()


## Cambia la ropa según Juego.ropa, la bata sucia y el olor.
func actualizar_aspecto() -> void:
	var olor := 2 if Juego.huele_muy_mal() else (1 if Juego.huele_mal() else 0)
	var tinte := Color("e6d6a8") if (Juego.ropa == "uniforme" and Juego.bata_sucia()) else Color.WHITE
	if figura.ropa == Juego.ropa and figura.olor == olor and figura.tinte_ropa == tinte:
		return
	figura.ropa = Juego.ropa
	figura.olor = olor
	figura.tinte_ropa = tinte
	figura.aplicar()
