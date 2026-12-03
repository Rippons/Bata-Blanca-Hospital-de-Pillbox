## Pruebas unitarias de Menus: puntaje, tabla de puntuaciones y volúmenes por bus.
extends GutTest

const Respaldo := preload("res://test/unit/respaldo_user.gd")
var _respaldo := Respaldo.new()


func before_all() -> void:
	_respaldo.guardar()
	Menus.asegurar_buses()


func after_all() -> void:
	for b in Menus.BUSES:
		Menus.poner_volumen(b, 1.0)
	_respaldo.restaurar()


func before_each() -> void:
	if FileAccess.file_exists(Menus.RUTA_PUNTUACIONES):
		DirAccess.remove_absolute(Menus.RUTA_PUNTUACIONES)


func _escribir(ruta: String, texto: String) -> void:
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	f.store_string(texto)
	f.close()


func test_puntaje_suma_atendidos_reputacion_y_nocturnos() -> void:
	assert_eq(Menus.puntaje_turno(3, 2, 1, 0, 0), 45, "10×3 + 5×2 + 5×1")


func test_puntaje_resta_transferidos_y_errores() -> void:
	assert_eq(Menus.puntaje_turno(5, 0, 0, 1, 2), 34, "50 − 10 − 6")


func test_puntaje_nunca_es_negativo() -> void:
	assert_eq(Menus.puntaje_turno(0, 0, 0, 3, 7), 0)


func test_reputacion_perdida_no_resta_puntos() -> void:
	assert_eq(Menus.puntaje_turno(2, -5, 0, 0, 0), 20)


func test_tabla_vacia_sin_archivo() -> void:
	assert_eq(Menus.puntuaciones(), [])


func test_registrar_puntaje_ordena_y_devuelve_puesto() -> void:
	Menus.registrar_puntaje({"puntos": 50, "dia": 1})
	Menus.registrar_puntaje({"puntos": 120, "dia": 2})
	var puesto := Menus.registrar_puntaje({"puntos": 80, "dia": 3})
	assert_eq(puesto, 2)
	var puntos: Array = Menus.puntuaciones().map(func(e): return int(e["puntos"]))
	assert_eq(puntos, [120, 80, 50])


func test_tabla_guarda_maximo_diez() -> void:
	for i in 12:
		Menus.registrar_puntaje({"puntos": i * 10, "dia": i})
	var tabla := Menus.puntuaciones()
	assert_eq(tabla.size(), Menus.MAX_PUNTUACIONES)
	assert_eq(int(tabla[0]["puntos"]), 110)


func test_tabla_danada_se_ignora() -> void:
	_escribir(Menus.RUTA_PUNTUACIONES, "{esto no es json")
	assert_eq(Menus.puntuaciones(), [])


func test_volumen_se_guarda_en_el_bus() -> void:
	Menus.poner_volumen("Musica", 0.5)
	assert_almost_eq(Menus.volumen("Musica"), 0.5, 0.01)


func test_volumen_cero_silencia_el_bus() -> void:
	Menus.poner_volumen("SFX", 0.0)
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")))
	Menus.poner_volumen("SFX", 1.0)
	assert_false(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")))


func test_ajustes_se_guardan_y_se_cargan() -> void:
	Menus.poner_volumen("Master", 0.3)
	Menus.guardar_ajustes()
	Menus.poner_volumen("Master", 1.0)
	Menus.cargar_ajustes()
	assert_almost_eq(Menus.volumen("Master"), 0.3, 0.01)
