## Pruebas unitarias de los casos clínicos (datos de Casos).
extends GutTest


func after_each() -> void:
	Juego.especialidad = ""


func test_todos_los_casos_tienen_los_campos_que_usa_el_hospital() -> void:
	for c in Casos.CASOS:
		for campo in ["diagnostico", "herramienta", "insumo", "falsos", "grave", "inicial"]:
			assert_true(c.has(campo), "%s sin %s" % [c.get("diagnostico", "?"), campo])


func test_la_herramienta_de_cada_caso_existe() -> void:
	for c in Casos.CASOS:
		assert_has(Casos.HERRAMIENTAS, c["herramienta"], c["diagnostico"])


func test_casos_leves_no_incluyen_graves() -> void:
	var leves := Casos.casos_leves()
	assert_gt(leves.size(), 0)
	assert_eq(leves.filter(func(c): return c["grave"]).size(), 0)


func test_la_especialidad_agrega_casos_e_insumos() -> void:
	var base_casos := Casos.casos_leves().size()
	var base_insumos := Casos.insumos_botiquin().size()
	Juego.especialidad = Juego.ESPECIALIDADES[0]
	assert_gt(Casos.casos_leves().size(), base_casos)
	assert_gte(Casos.insumos_botiquin().size(), base_insumos)


func test_caso_nocturno_es_una_copia_marcada() -> void:
	var c := Casos.caso_nocturno()
	assert_true(c.get("nocturno", false))
	assert_true(Casos.NOCTURNOS.has(c["diagnostico"]))
