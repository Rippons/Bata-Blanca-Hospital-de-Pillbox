extends Node
func muestra(seg: float) -> Dictionary:
	var fps: Array = []
	var proc: Array = []
	var fis: Array = []
	var dc: Array = []
	var prim: Array = []
	var objs: Array = []
	var t := 0.0
	while t < seg:
		await get_tree().process_frame
		t += get_process_delta_time()
		fps.append(Performance.get_monitor(Performance.TIME_FPS))
		proc.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		fis.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
		dc.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		prim.append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		objs.append(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	var prom = func(a): return a.reduce(func(x, y): return x + y, 0.0) / a.size()
	return {"fps_prom": prom.call(fps), "fps_min": fps.min(), "proc_ms": prom.call(proc), "fis_ms": prom.call(fis),
		"draw_calls": prom.call(dc), "primitivas": prom.call(prim), "objetos_dibujados": prom.call(objs),
		"npc_moviendose": get_tree().current_scene.find_children("*", "CharacterBody2D", true, false).filter(func(x): return x is NPC and x.velocity != Vector2.ZERO).size(), "mem_mb": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		"objetos": Performance.get_monitor(Performance.OBJECT_COUNT), "nodos": Performance.get_monitor(Performance.OBJECT_NODE_COUNT)}
func _ready():
	await get_tree().process_frame
	Juego.auto_dialogo = true
	print("V-Sync modo: ", DisplayServer.window_get_vsync_mode(), " · ", RenderingServer.get_video_adapter_name())
	for corrida in 3:
		# Escenario 1: urgencias en hora pico (sala de espera llena, 3 camillas ocupadas)
		Juego.nueva_partida()
		Juego.dia = 9
		Juego.minutos = 11 * 60
		Juego.fue_al_hospital = true
		Juego.ropa = "uniforme"
		Juego.eventos_aleatorios = false
		await Juego.ir_a("res://escenas/hospital.tscn", "")
		await get_tree().create_timer(1.0).timeout
		var h = get_tree().current_scene
		await h.ir_a_sala("urgencias", Vector2(240, 200))
		var casos: Array = Casos.casos_leves()
		for k in 6:
			if h.espera.size() >= h.PUESTOS_ESPERA.size():
				break
			h._entra_a_espera({"nombre": "Paciente %d" % k, "caso": casos[k % casos.size()]})
		await get_tree().create_timer(1.0).timeout
		for k in 3:
			if h.espera.size() > 0:
				h._pasar_a_camilla(h.espera[0], k)
		await get_tree().create_timer(1.0).timeout
		var r1 = await muestra(10.0)
		print("E1 corrida %d %s espera=%d" % [corrida + 1, JSON.stringify(r1), h.espera.size()])
		# Escenario 3: pasillo (la sala más grande) con sus NPC caminando
		await h.ir_a_sala("pasillo", Vector2(480, 150))
		await get_tree().create_timer(1.0).timeout
		var r3 = await muestra(6.0)
		print("E3 corrida %d %s" % [corrida + 1, JSON.stringify(r3)])
		# Escenario 2: transición casa -> hospital (cambio de escena con fundido)
		Juego.minutos = 7 * 60
		await Juego.ir_a("res://escenas/casa.tscn", "")
		await get_tree().create_timer(1.0).timeout
		var t0 := Time.get_ticks_msec()
		Juego.ir_a("res://escenas/hospital.tscn", "")
		var r2 = await muestra(3.0)
		print("E2 corrida %d %s transicion_ms=%d" % [corrida + 1, JSON.stringify(r2), Time.get_ticks_msec() - t0])
	print("FIN_MEDICION")
	get_tree().quit()
