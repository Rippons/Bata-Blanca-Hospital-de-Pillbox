## Pruebas unitarias del autoload Juego: rangos, reputación, amistad, velocidad, sueldo y guardado.
extends GutTest

const Respaldo := preload("res://test/unit/respaldo_user.gd")
var _respaldo := Respaldo.new()


func before_all() -> void:
	_respaldo.guardar()


func after_all() -> void:
	Juego.nueva_partida()
	_respaldo.restaurar()


func before_each() -> void:
	Juego.nueva_partida()


func test_partida_nueva_empieza_el_dia_uno_como_interno() -> void:
	assert_eq(Juego.dia, 1)
	assert_eq(Juego.rango, "Interno")
	assert_eq(Juego.reputacion, 0)


func test_siguiente_rango_de_interno_es_residente() -> void:
	assert_eq(Juego.siguiente_rango(), "Residente")


func test_director_no_tiene_siguiente_rango() -> void:
	Juego.rango = "Director"
	assert_eq(Juego.siguiente_rango(), "")
	assert_false(Juego.puede_ascender())


func test_reputacion_no_baja_de_cero() -> void:
	Juego.sumar_reputacion(-50)
	assert_eq(Juego.reputacion, 0)


func test_amistad_sube_maximo_dos_por_dia() -> void:
	var n := "Lucía"
	assert_eq(Juego.cambiar_amistad(n, 3), 2)
	assert_eq(Juego.cambiar_amistad(n, 1), 0)
	assert_eq(Juego.get_amistad(n), Juego.AMISTAD_INICIAL + 2)


func test_requisitos_de_jefe_incluyen_al_equipo() -> void:
	assert_eq(Juego.requisitos_de("Residente").size(), 3)
	assert_eq(Juego.requisitos_de("Jefe de servicio").size(), 4)


func test_no_asciende_al_empezar() -> void:
	assert_false(Juego.puede_ascender())


func test_asciende_con_los_requisitos_cumplidos() -> void:
	var q: Dictionary = Juego.REQUISITOS["Residente"]
	Juego.reputacion = q["reputacion"]
	Juego.horas_estudio = q["estudio"]
	Juego.dias_trabajados = q["turnos"]
	assert_true(Juego.puede_ascender())


func test_poca_energia_vuelve_lento_a_walter() -> void:
	Juego.energia = 80.0
	var normal := Juego.velocidad_walter()
	Juego.energia = 20.0
	var cansado := Juego.velocidad_walter()
	Juego.energia = 5.0
	assert_gt(normal, cansado)
	assert_gt(cansado, Juego.velocidad_walter())


func test_estres_alto_vuelve_lento_a_walter() -> void:
	var normal := Juego.velocidad_walter()
	Juego.estres = Juego.ESTRES_MAXIMO
	assert_lt(Juego.velocidad_walter(), normal)


func test_sin_zapatos_no_puede_correr() -> void:
	Juego.zapatos = false
	assert_false(Juego.puede_correr())
	Juego.zapatos = true
	assert_true(Juego.puede_correr())


func test_sueldo_sube_con_el_rango() -> void:
	var anterior := 0
	for r in Juego.RANGOS:
		Juego.rango = r
		assert_gt(Juego.pago_por_turno(), anterior, r)
		anterior = Juego.pago_por_turno()


func test_guardar_y_cargar_conserva_el_progreso() -> void:
	Juego.dia = 9
	Juego.reputacion = 321
	Juego.rango = "Especialista"
	Juego.guardar()
	Juego.nueva_partida()
	assert_true(Juego.cargar())
	assert_eq(Juego.dia, 9)
	assert_eq(Juego.reputacion, 321)
	assert_eq(Juego.rango, "Especialista")


func test_partida_danada_no_habilita_continuar() -> void:
	var f := FileAccess.open(Juego.RUTA_GUARDADO, FileAccess.WRITE)
	f.store_string("{roto")
	f.close()
	assert_false(Juego.hay_partida_guardada())
	assert_false(Juego.cargar())


func test_sin_archivo_no_hay_partida() -> void:
	if FileAccess.file_exists(Juego.RUTA_GUARDADO):
		DirAccess.remove_absolute(Juego.RUTA_GUARDADO)
	assert_false(Juego.hay_partida_guardada())
