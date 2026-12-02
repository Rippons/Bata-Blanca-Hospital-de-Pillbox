class_name Fondo
extends Node2D
## Dibuja suelos y paredes repitiendo una región de un tileset.
##
## Optimización: las capas se reparten en un «trozo» (Node2D hijo) por cada sala,
## según la altura del destino (las salas del hospital están separadas 1000 px en Y).
## Así el motor descarta (culling) los trozos de las salas que no están en pantalla
## en vez de enviar cada cuadro los miles de comandos de dibujo de todo el hospital.

const ALTO_TROZO := 1000.0

var _trozos := {}   # índice de sala (int) -> Trozo


func agregar(destino: Rect2, textura: Texture2D, region: Rect2) -> void:
	_trozo(destino).agregar([destino, textura, region])


func agregar_color(destino: Rect2, color: Color) -> void:
	_trozo(destino).agregar([destino, color])


## Cantidad de trozos (para las pruebas y las mediciones).
func trozos() -> int:
	return _trozos.size()


func _trozo(destino: Rect2) -> Trozo:
	var k := roundi(destino.position.y / ALTO_TROZO)
	if not _trozos.has(k):
		var t := Trozo.new()
		t.name = "Trozo_%d" % k
		_trozos[k] = t
		add_child(t)
	return _trozos[k]


class Trozo extends Node2D:
	var capas: Array = []   # [destino: Rect2, textura: Texture2D, region: Rect2] o [destino, Color]

	func agregar(capa: Array) -> void:
		capas.append(capa)
		queue_redraw()

	func _draw() -> void:
		for c in capas:
			var destino: Rect2 = c[0]
			if c.size() == 2:
				draw_rect(destino, c[1])
				continue
			var tex: Texture2D = c[1]
			var reg: Rect2 = c[2]
			var y := destino.position.y
			while y < destino.end.y:
				var alto := minf(reg.size.y, destino.end.y - y)
				var x := destino.position.x
				while x < destino.end.x:
					var ancho := minf(reg.size.x, destino.end.x - x)
					draw_texture_rect_region(tex, Rect2(x, y, ancho, alto), Rect2(reg.position, Vector2(ancho, alto)))
					x += reg.size.x
				y += reg.size.y
