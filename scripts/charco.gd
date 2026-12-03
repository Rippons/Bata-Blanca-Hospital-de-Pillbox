class_name Charco
extends Area2D
## Charco de agua en el piso: un Area2D que cambia la física del movimiento.
## Mientras Walter lo pisa, su velocidad ya no cambia de golpe: acelera y frena
## con poca fricción, así que se desliza al soltar las teclas o al girar.

const RADIO := Vector2(26, 9)
const FRICCION := 90.0          # px/s² con los que Walter frena o acelera sobre el agua
const MINUTOS_SECADO := 150.0   # minutos de juego hasta que lo trapean

var hasta_minuto := INF
var _brillo := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1          # detecta cuerpos (Walter)
	monitoring = true
	monitorable = false
	var forma := CollisionShape2D.new()
	var capsula := CapsuleShape2D.new()
	capsula.radius = RADIO.y
	capsula.height = RADIO.x * 2.0
	forma.shape = capsula
	forma.rotation = PI / 2.0
	add_child(forma)
	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)


func _al_entrar(cuerpo: Node2D) -> void:
	if cuerpo is Walter:
		cuerpo.pisar_charco(1)
		if Juego.corriendo:
			Juego.sonido("error", 1.4, -10.0)


func _al_salir(cuerpo: Node2D) -> void:
	if cuerpo is Walter:
		cuerpo.pisar_charco(-1)


func _process(delta: float) -> void:
	_brillo = fmod(_brillo + delta * 0.6, 1.0)
	queue_redraw()
	if Juego.minutos >= hasta_minuto:
		secar()


## Lo trapean: Walter deja de deslizarse si estaba encima.
func secar() -> void:
	for cuerpo in get_overlapping_bodies():
		if cuerpo is Walter:
			cuerpo.pisar_charco(-1)
	queue_free()


func _draw() -> void:
	var puntos := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		var r := 1.0 + 0.12 * sin(a * 3.0)
		puntos.append(Vector2(cos(a) * RADIO.x * r, sin(a) * RADIO.y * r))
	draw_colored_polygon(puntos, Color(0.55, 0.78, 0.95, 0.55))
	draw_polyline(puntos + PackedVector2Array([puntos[0]]), Color(0.85, 0.95, 1.0, 0.7), 1.0)
	var x := lerpf(-RADIO.x * 0.6, RADIO.x * 0.6, _brillo)
	draw_line(Vector2(x - 4, -2), Vector2(x + 3, -3), Color(1, 1, 1, 0.8), 1.0)


## Letrero amarillo de «piso mojado» que acompaña al charco.
class Letrero extends Node2D:
	func _draw() -> void:
		var amarillo := Color("f2c230")
		draw_colored_polygon(PackedVector2Array([Vector2(-5, 0), Vector2(5, 0), Vector2(2, -14), Vector2(-2, -14)]), amarillo)
		draw_polyline(PackedVector2Array([Vector2(-5, 0), Vector2(-2, -14), Vector2(2, -14), Vector2(5, 0)]), Color("7a5a00"), 1.0)
		draw_circle(Vector2(0, -8), 1.6, Color("3a2a00"))
		draw_line(Vector2(-1, -5), Vector2(1, -4), Color("3a2a00"), 1.0)
