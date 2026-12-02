extends Node

var fallos := 0
var n_captura := 0


func ok(cond: bool, texto: String) -> void:
	print(("  OK   " if cond else "  FALLA ") + texto)
	if not cond:
		fallos += 1


func esperar(s: float) -> void:
	await get_tree().create_timer(s).timeout


## Toma una captura cuando una cinemática llega a su momento clave.
func vigilar_momento(hosp, nombre: String, archivo: String) -> void:
	var t := 0.0
	while t < 40.0:
		if is_instance_valid(hosp) and hosp.cin and hosp.cin.momento == nombre:
			await esperar(0.5)
			await captura(archivo)
			return
		await esperar(0.1)
		t += 0.1


## Toma una captura cuando aparece un minijuego en pantalla.
func vigilar_minijuego(tipo: String, archivo: String) -> void:
	var t := 0.0
	while t < 40.0:
		if Minijuego.activo == tipo:
			await esperar(0.5)
			await captura(archivo)
			return
		await esperar(0.05)
		t += 0.05


func caso_de(diagnostico: String) -> Dictionary:
	for c in Casos.CASOS:
		if c["diagnostico"] == diagnostico:
			return c
	return {}


## Toma una captura cuando aparece en pantalla un nodo con ese nombre (menús, pausa, derrota…).
func vigilar_nodo(nombre: String, archivo: String) -> void:
	var t := 0.0
	while t < 30.0:
		var n := get_tree().root.find_child(nombre, true, false)
		if n != null:
			await esperar(0.4)
			await captura(archivo)
			return
		await esperar(0.05)
		t += 0.05


func captura(nombre: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("user://capturas")
	n_captura += 1
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://capturas/%02d_%s.png" % [n_captura, nombre])


func estado() -> String:
	return "día %d %s · hig %.0f · ene %.0f · ham %.0f · ropa %s · rep %d" % [Juego.dia, Juego.hora_texto(), Juego.higiene, Juego.energia, Juego.hambre, Juego.ropa, Juego.reputacion]


func _ready() -> void:
	await esperar(0.3)
	print("== Día 1: mañana en casa")
	Juego.nueva_partida()
	Juego.auto_dialogo = true
	Juego.eventos_aleatorios = false
	await Juego.ir_a("res://escenas/casa.tscn", "Día 1 · Lunes")
	await esperar(0.5)
	var casa = get_tree().current_scene
	ok(casa.name == "Casa", "arranca en la casa")
	await captura("casa_despertar")
	var m0: float = Juego.minutos
	await casa.interactuar("ducha")
	ok(Juego.higiene == 100.0 and Juego.banado_hoy, "bañarse deja higiene en 100")
	ok(Juego.minutos >= m0 + 15.0, "bañarse gasta 15 min")
	var comida0: int = Juego.comida
	Juego.respuestas_auto = [1]
	await casa.interactuar("comer")
	ok(Juego.desayuno_hoy, "desayuno completo")
	ok(Juego.comida == comida0 - 1, "desayunar gasta una comida de la nevera")
	ok(Juego.mensajes_nuevos() >= 1, "hay un mensaje nuevo de mamá en el celular")
	Juego.respuestas_auto = [0]
	await casa.interactuar("armario")
	ok(Juego.ropa == "uniforme", "vestido con bata")
	casa.walter.position = Vector2(452, 92)
	await esperar(0.4)
	await captura("casa_lista")
	print("   ", estado())
	await casa.interactuar("puerta")
	await esperar(2.5)
	var frente = get_tree().current_scene
	ok(frente.name == "FrenteCasa", "al salir aparece el frente de la casa")
	ok(Juego._musica_actual == "barrio", "afuera suena la música del barrio")
	ok(frente.interactuables.has("arbol") and frente.interactuables.has("calle"), "hay árbol grande y portón")
	await esperar(0.6)
	await captura("frente_casa")
	Juego.respuestas_auto = [0]
	await frente.interactuar("calle")
	await esperar(3.0)

	print("== Día 1: hospital")
	var hosp = get_tree().current_scene
	ok(hosp.name == "Hospital", "llega al hospital")
	ok(hosp.sala_actual == "recepcion", "aparece en la recepción")
	ok(Juego.minutos < Juego.INICIO_TURNO, "llega puntual (%s)" % Juego.hora_texto())
	ok(Juego.racha_puntual == 1, "racha puntual = 1")
	await esperar(0.6)
	await captura("hospital_recepcion")
	await hosp.interactuar("ir_pasillo")
	ok(hosp.sala_actual == "pasillo", "recepción → pasillo")
	hosp.walter.position = hosp.SALAS["pasillo"]["origen"] + Vector2(400, 150)
	await esperar(0.6)
	await captura("hospital_pasillo")
	var v0: float = Juego.velocidad_walter()
	var en0: float = Juego.energia
	Juego.respuestas_auto = [0]
	await hosp.interactuar("energetica")
	ok(Juego.velocidad_walter() > v0 and Juego.energia >= minf(en0 + 14.0, 100.0), "la bebida energética da energía y velocidad")
	for k in 3:
		Juego.respuestas_auto = [0]
		await hosp.interactuar("energetica")
	ok(int(Juego.flags.get("energeticas_%d" % Juego.dia, 0)) == 3, "máximo 3 bebidas energéticas por día")
	for area in ["vestidor", "cafeteria", "direccion"]:
		await hosp.interactuar("puerta_" + area)
		ok(hosp.sala_actual == area, "pasillo → " + area)
		hosp.walter.position = hosp.SALAS[area]["origen"] + hosp.SALAS[area]["entrada"] + Vector2(-20, 40)
		await esperar(0.5)
		await captura("hospital_" + area)
		await hosp.interactuar("volver_" + area)
		ok(hosp.sala_actual == "pasillo", area + " → pasillo")
	ok(hosp.npcs.has("Erina") and hosp.npcs["Erina"].quieto, "Erina en recepción (no camina)")
	for nombre in ["Alejandro Reyes", "Jaiden Mendoza", "John McClane"]:
		ok(hosp.npcs.has(nombre) and hosp.npcs[nombre].figura.ropa == "policia", "policía " + nombre)
	await hosp.interactuar("npc:John McClane")
	await hosp.interactuar("recepcionista")
	var mc = hosp.npcs["John McClane"]
	var p0: Vector2 = mc.position
	await esperar(6.0)
	ok(mc.position.distance_to(p0) > 3.0, "los NPC caminan (McClane se movió %.0f px)" % mc.position.distance_to(p0))
	for nombre in ["Dr. Maximiliano Brown", "Dr. Máximo Stone", "Dr. Enzo Escobar", "Dr. Zacarías Flores", "Dr. Wilder Noctis", "Cristian Daniel", "Diego Quiroz"]:
		ok(hosp.npcs.has(nombre), "NPC " + nombre)
	await hosp.interactuar("npc:Dr. Wilder Noctis")
	ok(hosp.npcs["Alejandro Reyes"].figura._pelo.visible, "a los policías se les ve el pelo bajo la gorra")
	var fig := Personaje.new()
	add_child(fig)
	fig.mirando = Vector2.RIGHT
	fig.caminar(true, 0.0)
	ok(fig._col_dir == 6, "caminar a la derecha usa las columnas 6-11 (miran a la derecha)")
	fig.mirando = Vector2.LEFT
	fig.caminar(true, 0.0)
	ok(fig._col_dir == 18, "caminar a la izquierda usa las columnas 18-23")
	fig.queue_free()
	var erina = hosp.npcs["Erina"]
	ok(erina.figura.mirando == Vector2.DOWN, "Erina vuelve a mirar al mostrador después de hablar")
	var nombres_npc: Array = hosp.npcs.keys()
	ok(nombres_npc.size() >= 20, "%d NPC con nombre en el hospital" % nombres_npc.size())
	await hosp.interactuar("puerta_consultorios")
	ok(hosp.sala_actual == "pasillo", "consultorios está cerrado")
	await hosp.interactuar("puerta_urgencias")
	ok(hosp.sala_actual == "urgencias", "pasillo → urgencias (primera puerta)")
	if hosp.espera.is_empty():   # si una charla opcional (p. ej. cubrir a Wilder) ya gastó tiempo, el paciente pudo llegar
		Juego.minutos = hosp.agenda[0]["hora"] + 1.0
	await esperar(0.3)
	ok(hosp.espera.size() == 1 and hosp.pacientes[0] == null, "el paciente llega a la sala de espera, no directo a la camilla (%d en espera)" % hosp.espera.size())
	var e0: Dictionary = hosp.espera[0]
	ok(e0["triaje"] in ["verde", "amarillo", "rojo"], "Lucía le asigna triaje %s" % e0["triaje"])
	for k in 12:
		await esperar(1.0)
		if e0["npc"].position.distance_to(hosp.SALAS["urgencias"]["origen"] + hosp.PUESTOS_ESPERA[e0["puesto"]]) < 6.0:
			break
	var dist: float = e0["npc"].position.distance_to(hosp.SALAS["urgencias"]["origen"] + hosp.PUESTOS_ESPERA[e0["puesto"]])
	ok(dist < 6.0, "camina hasta su puesto en la sala de espera (a %.0f px)" % dist)
	await captura("sala_espera")
	Juego.respuestas_auto = ["Pase a la camilla 1."]
	await hosp.hablar_con(e0["nombre"])
	var p = hosp.pacientes[0]
	ok(p != null and hosp.espera.is_empty(), "Walter lo pasa a la camilla 1")
	ok(p.figura.piel == e0["apariencia"]["piel"] and p.figura.ropa == e0["apariencia"]["ropa"] and p.figura.pelo_fila == e0["apariencia"]["pelo_fila"],
		"en la camilla se ve igual que en la sala de espera")
	ok(int(p.caso["premio"]) <= 6, "un paciente da como máximo %d de reputación" % int(p.caso["premio"]))
	hosp.walter.position = hosp.SALAS["urgencias"]["origen"] + Vector2(150, 136)
	await esperar(0.5)
	await captura("hospital_urgencias")
	var rep: int = Juego.reputacion
	var falso: String = p.caso["falsos"][0]
	var est: float = p.estabilidad
	Juego.amistad["Lucía"] = 5
	Juego.respuestas_auto = [0]
	await hosp.interactuar("lucia")
	ok(p.vigilado_hasta > Juego.minutos, "con amistad, Lucía vigila al paciente (no empeora)")
	var otra: String = "Palpar" if p.caso["herramienta"] != "Palpar" else "Termómetro"
	Juego.respuestas_auto = [0, otra]
	await hosp.interactuar("camilla0")
	ok(p.conto_historia and not p.examinado, "el paciente cuenta su historia; herramienta equivocada no revela nada")
	ok(p.calmado or p.caso["grave"], "responder «Tranquilo…» calma al paciente")
	Juego.respuestas_auto = [p.caso["herramienta"], falso]
	await hosp.interactuar("camilla0")
	ok(p.examinado, "con %s se encuentra: %s" % [p.caso["herramienta"], p.caso["hallazgo"]])
	ok(p.estabilidad <= est - 9.0 and p.fallos == 1, "diagnóstico errado baja estabilidad")
	Juego.respuestas_auto = [p.caso["diagnostico"]]
	await hosp.interactuar("camilla0")
	ok(p.estado == "tratar", "diagnóstico correcto")
	Juego.respuestas_auto = [p.caso["insumo"]]
	await hosp.interactuar("botiquin_rojo" if p.caso["grave"] else "botiquin")
	ok(Juego.insumo_cargado == p.caso["insumo"], "toma el insumo %s" % p.caso["insumo"])
	await hosp.interactuar("camilla0")
	ok(Juego.reputacion == rep, "paciente estable; con un fallo no suma reputación (rep %d)" % Juego.reputacion)
	await esperar(3.0)
	ok(hosp.pacientes[0] == null, "camilla liberada")
	# Wilder: cubrirlo da un favor; cobrarlo hace que atienda a un paciente
	Juego.flags.erase("cubrir_wilder_%d" % Juego.dia)
	Juego.favores["Dr. Wilder Noctis"] = 0
	var m_w: float = Juego.minutos
	Juego.respuestas_auto = ["Está bien, te cubro (−20 min)."]
	await hosp.interactuar("npc:Dr. Wilder Noctis")
	ok(int(Juego.favores.get("Dr. Wilder Noctis", 0)) == 1 and Juego.minutos >= m_w + 20.0, "cubrir a Wilder: −20 min y te debe un favor")
	Juego.minutos = hosp.agenda[0]["hora"] + 1.0
	await esperar(0.3)
	hosp._pasar_a_camilla(hosp.espera[0], 0)
	var at0: int = hosp.atendidos
	Juego.respuestas_auto = ["Wilder, me debes una: atiende a un paciente."]
	await hosp.interactuar("npc:Dr. Wilder Noctis")
	ok(hosp.atendidos == at0 + 1 and int(Juego.favores["Dr. Wilder Noctis"]) == 0, "Wilder paga el favor atendiendo a un paciente")
	await esperar(2.5)
	# Brown orienta y derivar suma al contador
	Juego.minutos = hosp.agenda[0]["hora"] + 1.0
	await esperar(0.3)
	hosp._pasar_a_camilla(hosp.espera[0], 1)
	var q = hosp.pacientes[1]
	Juego.respuestas_auto = ["Dr. Brown, ¿me orienta con %s?" % q.nombre]
	await hosp.hablar_con("Dr. Maximiliano Brown")
	ok(q.orientado, "el Dr. Brown orienta con un paciente")
	var der0: int = Juego.derivados_semana
	Juego.respuestas_auto = [q.caso["herramienta"], "Derivar a otro médico (no estoy seguro)"]
	if not q.caso["historias"].is_empty():
		Juego.respuestas_auto.push_front(0)       # los graves no hablan: no hay pregunta para calmarlo
	await hosp.interactuar("camilla1")
	ok(hosp.pacientes[1] == null and Juego.derivados_semana == der0 + 1, "derivar libera la camilla y suma un derivado")
	# Diego: responder cambia la amistad
	var a_d: int = Juego.get_amistad("Diego Quiroz")
	Juego.respuestas_auto = ["Jaja, eres terrible."]
	await hosp.interactuar("npc:Diego Quiroz")
	ok(Juego.get_amistad("Diego Quiroz") == a_d + 1, "responder a Diego sube la amistad")
	# Personajes nuevos con hoja propia
	ok(hosp.npcs.has("Jinu Blake") and hosp.npcs["Jinu Blake"].figura.es_hoja(), "Jinu Blake está en el pasillo con su sprite propio")
	ok(hosp.npcs.has("Sheyla Escobedo"), "Sheyla Escobedo estudia en la cafetería")
	Juego.respuestas_auto = ["¡Bienvenido, Jinu! Cuenta conmigo."]
	await hosp.hablar_con("Jinu Blake")
	Juego.respuestas_auto = ["Se te nota un poquito, Jinu."]
	await hosp.hablar_con("Jinu Blake")
	ok(Juego.get_amistad("Jinu Blake") >= 2, "Jinu se lleva bien con Walter")
	Juego.respuestas_auto = ["Hablaré con él."]
	var sh: Dictionary = hosp._dialogo_sheyla()
	ok(str(sh["lineas"][0]).begins_with("Sheyla") or str(sh["lineas"][0]).begins_with("Comprendo"), "Sheyla habla como nerd")
	var enojo: Dictionary = hosp._dialogo_sheyla()
	ok(str(enojo["lineas"][0]).contains("Diego Quiroz"), "Sheyla se enoja con Diego por las bromas")
	# Cinemática de la broma
	await hosp.ir_a_sala("pasillo", hosp.npcs["Diego Quiroz"].position + Vector2(-20, 0))
	await hosp.hablar_con("Diego Quiroz")          # turno 1: anécdota
	Juego.respuestas_auto = ["Dile que Sheyla lo busca en la cafetería."]
	await hosp.hablar_con("Diego Quiroz")          # turno 2: la broma
	var t_c := 0.0
	while not hosp.cinematica_activa and t_c < 2.0:
		await esperar(0.1)
		t_c += 0.1
	ok(hosp.cinematica_activa, "empieza la cinemática de la broma")
	var vio_cafe := false
	t_c = 0.0
	while hosp.cinematica_activa and t_c < 40.0:
		await esperar(0.2)
		t_c += 0.2
		if not vio_cafe and hosp.sala_actual == "cafeteria" and hosp.npcs["Jinu Blake"].ruta.size() <= 1:
			vio_cafe = true
			await captura("cinematica_broma")
		if t_c > 2.9 and t_c < 3.2:
			await captura("cinematica_camara")
	ok(not hosp.cinematica_activa and t_c < 25.0, "la cinemática termina rápido (%.1f s) sin que Diego se trabe" % t_c)
	var jin: NPC = hosp.npcs["Jinu Blake"]
	var o_c: Vector2 = hosp.SALAS["cafeteria"]["origen"]
	ok(hosp.sala_actual == "cafeteria" and jin.position.distance_to(o_c + Vector2(282, 206)) < 6.0, "Jinu termina junto a Sheyla en la cafetería")
	ok(Juego.flags.get("jinu_sheyla", false) and not hosp.walter.bloqueado, "Jinu y Sheyla estudian juntos y Walter vuelve a moverse")
	ok(hosp.npcs["Diego Quiroz"].position.y < 2000.0, "Diego vuelve al pasillo")
	await captura("jinu_y_sheyla")
	# Policías nuevos
	ok(hosp._visita_marcos(3) and not hosp._visita_marcos(4), "el capitán Rojas visita cada 3 días")
	ok(hosp._dakota_en_recepcion(2) and hosp._dakota_en_recepcion(3), "Dakota aparece en recepción algunos días")
	var dm: Dictionary = hosp._dialogo_marcos()
	ok(str(dm["lineas"][0]).contains("Marcos Rojas"), "el capitán se presenta y pregunta por sus oficiales")
	var a_r: int = Juego.get_amistad("John McClane")
	hosp.efecto_npc("Capitán Marcos Rojas", "marcos:mcclane")
	ok(Juego.get_amistad("John McClane") == a_r - 1, "acusar a McClane con el capitán le baja la amistad")
	# segundo paciente: se deja transferir
	Juego.minutos = hosp.agenda[0]["hora"] + 1.0
	await esperar(0.3)
	Juego.reputacion = 20
	var rep2: int = Juego.reputacion
	Juego.minutos += 1000.0
	await esperar(0.3)
	ok(hosp.transferidos >= 1 and Juego.reputacion <= rep2 - 5, "paciente desatendido se transfiere (−5)")
	print("   ", estado())
	Juego.minutos = Juego.FIN_TURNO
	await esperar(4.0)

	print("== Día 1: noche en casa")
	var frente_n = get_tree().current_scene
	ok(frente_n.name == "FrenteCasa" and Juego.turno_terminado, "vuelve al frente de su casa tras el turno")
	ok(frente_n.walter.position.y > 200.0, "llega por el portón")
	Juego.minutos = maxf(Juego.minutos, 19 * 60 + 50)
	await esperar(0.8)
	await captura("frente_casa_noche")
	await frente_n.interactuar("puerta_casa")
	await esperar(2.5)
	casa = get_tree().current_scene
	ok(casa.name == "Casa", "entra a la casa")
	ok(Juego.turnos_bata == 1, "la bata suma un turno")
	await captura("casa_noche")
	Juego.respuestas_auto = [0]
	await casa.interactuar("comer")
	ok(Juego.cenado_hoy, "cenó")
	var h0: float = Juego.horas_estudio
	Juego.respuestas_auto = [1, 0]
	await casa.interactuar("escritorio")
	ok(Juego.horas_estudio >= h0 + 1.0, "estudiar 1 hora suma horas de estudio (%.1f h)" % Juego.horas_estudio)
	Juego.respuestas_auto = [1]
	await casa.interactuar("armario")
	ok(Juego.ropa == "pijama", "pijama puesta")
	Juego.respuestas_auto = [1]
	await casa.interactuar("despertador")
	ok(Juego.alarma_puesta and Juego.hora_alarma == 360, "alarma a las 6:00")
	print("   ", estado())
	Juego.respuestas_auto = [0]
	await casa.interactuar("cama")
	await esperar(3.5)

	print("== Día 2: sin alarma ni ducha")
	ok(Juego.dia == 2 and Juego.minutos >= 360.0 and Juego.minutos < 370.0, "amanece el día 2 a las 6:00 (%s)" % Juego.hora_texto())
	ok(Juego.hay_partida_guardada(), "se guardó la partida al dormir")
	print("   ", Juego.ultimo_resumen)
	casa = get_tree().current_scene
	Juego.higiene = 15.0
	Juego.minutos = 7 * 60 + 40
	await esperar(0.5)
	ok(casa.walter.figura.olor == 2, "con higiene baja se ve el olor")
	casa.walter.position = Vector2(200, 150)
	await esperar(0.6)
	await captura("casa_olor")
	Juego.reputacion = 40
	var rep3: int = Juego.reputacion
	await casa.interactuar("puerta")
	await esperar(2.5)
	Juego.respuestas_auto = [0]
	await get_tree().current_scene.interactuar("calle")
	await esperar(3.0)
	ok(Juego.retrasos == 1, "llegar 8:00 cuenta como retraso")
	ok(Juego.reputacion <= rep3 - 10, "retraso + pijama + olor bajan reputación (%d → %d)" % [rep3, Juego.reputacion])
	await esperar(0.5)
	await captura("hospital_tarde")

	print("== Eventos: apagón, Catelli, llamadas del director y hora pico")
	var h2 = get_tree().current_scene
	h2._iniciar_apagon()
	await esperar(1.0)
	ok(h2.apagon and h2.oscuridad.color.r < 0.5, "apagón: se oscurece el hospital")
	Juego.respuestas_auto = ["Llamemos al electricista, doctor."]
	await h2.hablar_con("Dr. Salgado")
	ok(h2.catelli_estado == "llamado", "Salgado llama a Paul Catelli")
	Juego.minutos = h2.catelli_llega + 1.0
	await esperar(0.4)
	ok(h2.npcs.has("Paul Catelli"), "Paul Catelli llega al pasillo")
	Juego.respuestas_auto = ["Revise todo el tablero, no solo el fusible."]
	await h2.hablar_con("Paul Catelli")
	ok(h2.catelli_estado == "arreglando" and int(Juego.flags.get("catelli_calidad", 0)) == 1, "un buen consejo mejora el trabajo de Catelli")
	Juego.minutos = h2.catelli_listo + 1.0
	await esperar(1.2)
	ok(not h2.apagon and not h2.npcs.has("Paul Catelli") and h2.oscuridad.color.r > 0.9, "vuelve la luz y Catelli se va")
	h2.apagon_hora = -1.0                 # que no vuelva a fallar al azar durante el resto de la prueba
	Juego.flags.erase("catelli_fallo")
	Juego.derivados_semana = Juego.LIMITE_DERIVADOS
	Juego.flags["llamado_derivados"] = true
	await esperar(0.4)
	ok(h2.llamado == "derivados" and h2.npcs.has("Dr. Wilder Noctis (llamado)"), "muchos derivados: llaman a Walter y a Noctis a la dirección")
	var r_ll: int = Juego.reputacion
	Juego.respuestas_auto = ["Tiene razón, doctor. Voy a mejorar."]
	await h2.hablar_con("Dr. Salgado")
	ok(h2.llamado == "" and Juego.derivados_semana == 0 and Juego.reputacion <= maxi(r_ll - 3, 0), "llamado de atención: −3 reputación")
	h2._llamar_a_direccion("rendimiento")
	Juego.respuestas_auto = ["Bien, aprendiendo mucho."]
	await h2.hablar_con("Dr. Salgado")
	ok(h2.llamado == "", "el director llama para hablar del rendimiento")
	h2.evento_pico = Juego.minutos
	await esperar(0.3)
	ok(h2.evento_pico < 0.0, "hora pico: aviso de accidente")

	print("== ESC-02: la ambulancia")
	var cama := 2
	for k in [2, 1, 0]:
		if h2.pacientes[k] == null:
			cama = k
			break
	Juego.amistad["Lucía"] = 0
	h2.iniciar_ambulancia(cama)
	var t_a := 0.0
	var vio_entrada := false
	while h2.ambulancia_estado != "activa" and t_a < 30.0:
		await esperar(0.2)
		t_a += 0.2
		if not vio_entrada and h2.sala_actual == "entrada" and t_a > 6.2:
			vio_entrada = true
			await captura("ambulancia_llega")
	ok(vio_entrada, "Walter sale a la entrada y llega la ambulancia")
	ok(h2.ambulancia_estado == "activa" and h2.sala_actual == "urgencias", "Cristian Daniel lleva a Andrés a urgencias")
	var andres = h2.pacientes[cama]
	ok(andres != null and andres.nombre == "Andrés" and andres.caso["insumo"] == "Epinefrina", "Andrés queda en la camilla %d" % (cama + 1))
	ok(h2.npcs["Cristian Daniel"].position.distance_to(h2.SALAS["urgencias"]["origen"] + Vector2(h2.CAMILLAS_X[cama] + 26.0, h2.CAMILLA_Y + 18.0)) < 6.0, "Cristian se queda junto a la camilla")
	ok(h2.codigo_rojo != "", "sin amistad con Lucía, el botiquín rojo tiene clave")
	await captura("ambulancia_urgencias")
	Juego.respuestas_auto = ["0-0-0"]
	await h2.interactuar("botiquin_rojo")
	ok(Juego.insumo_cargado == "" and h2.codigo_rojo != "", "con la clave equivocada no se abre")
	Juego.respuestas_auto = [h2.codigo_rojo, "Epinefrina"]
	await h2.interactuar("botiquin_rojo")
	ok(Juego.insumo_cargado == "Epinefrina" and h2.epinefrina == 0, "con la clave de Lucía se toma la única dosis de epinefrina")
	Juego.respuestas_auto = ["Estetoscopio", "Reacción alérgica grave"]
	await h2.interactuar("camilla%d" % cama)
	ok(andres.estado == "tratar", "diagnóstico: reacción alérgica grave")
	var rep_a: int = Juego.reputacion
	await h2.interactuar("camilla%d" % cama)
	ok(h2.ambulancia_estado == "resuelta" and Juego.reputacion >= rep_a + 8, "Andrés se estabiliza: +4 del caso y +4 extra")
	ok(h2.npcs["Cristian Daniel"].position.y < 2000.0 and not h2.npcs["Cristian Daniel"].quieto, "Cristian vuelve a su ronda")
	h2._epinefrina_perdida()
	ok(h2.epinefrina_repuesto > 0.0, "si se desperdicia la epinefrina, Cristian trae otra dosis")
	h2.epinefrina_repuesto = -1.0
	h2.ambulancia_estado = ""

	print("== Eventos nuevos")
	var evh: EventosHospital = h2.eventos
	var esperar_hasta := func(cond: Callable, limite: float) -> void:
		var tt := 0.0
		while not cond.call() and tt < limite:
			await esperar(0.2)
			tt += 0.2
	# 4. Falta de insumos
	evh.iniciar("insumos")
	var falta: String = evh.agotado
	ok(falta != "", "falta un insumo en el botiquín: %s" % falta)
	Juego.respuestas_auto = [evh.etiqueta_insumo(falta), "Cancelar"]
	await h2.interactuar("botiquin")
	ok(Juego.insumo_cargado == "", "el insumo agotado no se puede tomar")
	Juego.respuestas_auto = ["Cristian, ¿me traes %s de la farmacia?" % falta.to_lower()]
	await h2.hablar_con("Cristian Daniel")
	ok(evh.agotado_vuelve > 0.0, "Cristian va a la farmacia")
	Juego.minutos = evh.agotado_vuelve + 1.0
	await esperar(0.3)
	ok(evh.agotado == "", "Cristian trae el insumo")
	# 9. Estetoscopio escondido
	evh.iniciar("estetoscopio")
	Juego.respuestas_auto = ["Le voy a contar a Sheyla."]
	await h2.hablar_con("Diego Quiroz")
	await esperar(0.5)
	ok(not evh.sin_estetoscopio, "Diego devuelve el estetoscopio (y Sheyla lo regaña)")
	# 2. Paciente que se escapa
	h2._entra_a_espera({"nombre": "Prueba Fuga", "caso": Casos.casos_leves()[0]})
	evh.fuga = {}
	for e in h2.espera.duplicate():
		if e["nombre"] != "Prueba Fuga":
			pass
	evh.iniciar("fuga")
	var fugado: String = evh.fuga.get("nombre", "")
	ok(fugado != "" and h2.npcs.has(fugado) and h2.npcs[fugado].position.y < 2000.0, "un paciente se va por el pasillo")
	Juego.respuestas_auto = ["¡McClane, ayúdeme a detenerlo!"]
	await h2.hablar_con(fugado)
	await esperar_hasta.call(func(): return evh.fuga.is_empty(), 8.0)
	ok(evh.fuga.is_empty() and h2.espera.any(func(e): return e["nombre"] == fugado), "McClane lo trae de vuelta a la sala de espera")
	# 3. Inspección
	evh.iniciar("inspeccion")
	ok(h2.npcs.has("Inspectora Valdés"), "llega la inspectora al pasillo")
	evh.inspectora_evalua = Juego.minutos
	await esperar_hasta.call(func(): return not h2.npcs.has("Inspectora Valdés"), 5.0)
	ok(Juego.flags.has("inspeccion_resultado"), "la inspectora da su resultado (%s)" % Juego.flags.get("inspeccion_resultado", "?"))
	# 1. Incendio
	evh.iniciar("incendio")
	ok(evh.incendio == "humo", "sale humo de la cafetería")
	Juego.respuestas_auto = ["¡Evacuemos a recepción, ahora!"]
	h2.hablar_con("Lucía")
	var vio_bomberos := false
	var t_f := 0.0
	while (evh.incendio != "listo" or h2.cinematica_activa) and t_f < 30.0:
		await esperar(0.2)
		t_f += 0.2
		if not vio_bomberos and h2.sala_actual == "entrada" and t_f > 4.0:
			vio_bomberos = true
			await captura("evento_bomberos")
	ok(evh.incendio == "listo" and not h2.cinematica_activa, "evacuación y llegan los bomberos")
	# 7. Examen de Brown
	Juego.respuestas_auto = [0, 0, 0]
	await evh.iniciar("examen")
	ok(not h2.cinematica_activa and h2.npcs["Dr. Maximiliano Brown"].position.y > 1999.0, "examen sorpresa de Brown y todos vuelven a su sitio")
	# 6. Detenido con Dakota (día 2: Dakota está en recepción)
	evh.iniciar("detenido")
	ok(h2.espera.any(func(e): return e["nombre"] == "Detenido (LSPD)") or h2.agenda.any(func(a): return a["nombre"] == "Detenido (LSPD)"), "Dakota trae a un detenido")
	ok(h2.npcs["Dakota"].position.y > 1999.0, "Dakota lo custodia en urgencias")
	evh.paciente_curado("Detenido (LSPD)")
	ok(h2.npcs["Dakota"].position.y < 1000.0, "al curarlo, Dakota vuelve a recepción")
	# 10. Pawlak herida
	evh.iniciar("pawlak_herida")
	ok(evh.pawlak_herida and h2.npcs["Alejandro Reyes"].position.y > 1999.0, "Rhea Pawlak llega herida y Reyes la acompaña")
	Juego.respuestas_auto = ["Respira, Reyes. Está en buenas manos."]
	await h2.hablar_con("Alejandro Reyes")
	evh.paciente_curado("Oficial Rhea Pawlak")
	ok(not evh.pawlak_herida and h2.npcs["Alejandro Reyes"].position.y < 1000.0, "Reyes vuelve a la entrada")
	# 12. Calor
	evh.iniciar("calor")
	Juego.respuestas_auto = ["Un jugo de maracuyá, por favor."]
	await h2.hablar_con("Doña Luz")
	ok(evh.calor and evh.jugo_tomado, "ola de calor: jugo gratis de Doña Luz")
	# 14. Mamá
	evh.iniciar("mama")
	Juego.respuestas_auto = ["¡Gracias, mamá! Me lo como ya."]
	await h2.hablar_con("Mamá de Walter")
	ok(Juego.hambre >= 99.0, "mamá trae almuerzo")
	var de_erina = evh.dialogo("Erina")
	ok(de_erina is Array and str(de_erina[0]).contains("mamá"), "Erina comenta la visita de mamá")
	# 15. Arrendador
	var plata: int = Juego.dinero
	Juego.dinero = -50
	Juego.respuestas_auto = [0]
	await evh.iniciar("arrendador")
	ok(Juego.flags.get("arrendador_promesa", false), "llama el arrendador por la deuda")
	Juego.dinero = plata
	# 5. Ascensor
	evh.iniciar("ascensor")
	ok(evh.ascensor == "atrapado", "el capitán queda atrapado en el ascensor")
	evh.catelli_llega = Juego.minutos
	await esperar(0.3)
	ok(h2.npcs.has("Paul Catelli"), "llega Paul Catelli")
	Juego.respuestas_auto = ["Catelli, usted es el mejor electricista de Pillbox. Demuéstrelo."]
	await h2.hablar_con("Paul Catelli")
	await esperar_hasta.call(func(): return evh.ascensor == "listo" and not h2.npcs.has("Paul Catelli"), 5.0)
	ok(evh.ascensor == "listo" and h2.npcs.has("Capitán Marcos Rojas"), "Catelli lo saca y el capitán da las gracias")
	# 11. Accidente grande
	var vio_acc := false
	evh.iniciar("accidente")
	var t_c2 := 0.0
	while not h2.agenda.any(func(a): return str(a["nombre"]).contains("accidente")) and t_c2 < 30.0:
		await esperar(0.2)
		t_c2 += 0.2
		if not vio_acc and h2.sala_actual == "entrada" and t_c2 > 6.0:
			vio_acc = true
			await captura("evento_accidente")
	ok(h2.agenda.filter(func(a): return str(a["nombre"]).contains("accidente")).size() == 3, "accidente grande: llegan tres heridos")
	# 8. Cumpleaños de Erina
	evh.iniciar("cumple_erina")
	Juego.respuestas_auto = ["¡Sí! Démelo, Doña Luz."]
	await h2.hablar_con("Doña Luz")
	ok(evh.pastel, "Doña Luz entrega el pastel")
	Juego.respuestas_auto = ["Erina, ¿me ayudas a buscar una historia clínica en el archivo?"]
	await h2.hablar_con("Erina")
	ok(evh.distraida, "Walter distrae a Erina")
	await h2.ir_a_sala("recepcion", Vector2(240, 200))
	Juego.minutos = 15 * 60 + 1
	var vio_fiesta := false
	var t_b := 0.0
	while evh.cumple != "listo" and t_b < 10.0:
		await esperar(0.1)
		t_b += 0.1
		if not vio_fiesta and h2.cinematica_activa:
			vio_fiesta = true
			await esperar(0.2)
			await captura("evento_cumple_erina")
	await esperar_hasta.call(func(): return not h2.cinematica_activa, 5.0)
	ok(evh.cumple == "listo" and Juego.get_amistad("Erina") >= 2, "fiesta sorpresa para Erina")

	print("== Aspecto: Stone y policías")
	ok(h2.npcs["Dr. Máximo Stone"].figura.pelo_hoja == Personaje.PELO_STONE and h2.npcs["Dr. Máximo Stone"].figura.piel == 0, "Stone: piel blanca y pelo aguamarina")
	ok(h2.npcs["Alejandro Reyes"].figura._pelo.visible and h2.npcs["Alejandro Reyes"].figura.pelo_hoja == Personaje.PELOS_LSPD, "los policías tienen pelo bajo la gorra")
	print("== Más ambulancias")
	ok(h2.dias_de_ambulancia(1).size() == 2 and h2.dias_de_ambulancia(1).all(func(x): return x >= 8 and x <= 12), "2 ambulancias por semana, de lunes a viernes")
	var cama2 := -1
	for k in [2, 1, 0]:
		if h2.pacientes[k] == null:
			cama2 = k
			break
	if cama2 == -1:
		h2._liberar(2)
		cama2 = 2
	h2.amb = {}
	h2.iniciar_ambulancia(cama2)
	var t_a2 := 0.0
	while h2.ambulancia_estado != "activa" and t_a2 < 30.0:
		await esperar(0.2)
		t_a2 += 0.2
	var p2 = h2.pacientes[cama2]
	ok(p2 != null and p2.nombre != "Andrés" and p2.caso["grave"], "otra ambulancia trae un grave distinto (%s)" % (p2.nombre if p2 else "?"))
	await captura("ambulancia_2")
	p2.estabilidad = 0.5
	await esperar_hasta.call(func(): return h2.ambulancia_estado == "perdida", 6.0)
	ok(h2.ambulancia_estado == "perdida" and not h2.npcs.has(h2.PARAMEDICA), "si el paciente se pierde, el paramédico se va")
	h2.ambulancia_estado = ""
	print("== Cinemáticas")
	Juego.respuestas_auto = [0, 0, 0]
	vigilar_momento(h2, "parto", "cin_parto")
	await evh.iniciar("parto")
	ok(Juego.flags.get("bebe_walter", false) and not h2.cinematica_activa, "parto en el ascensor: nace Walter chiquito")
	Juego.respuestas_auto = [0]
	vigilar_momento(h2, "fuga", "cin_fuga")
	await evh.iniciar("fuga_psiq")
	ok(not h2.cinematica_activa and not h2.npcs.has("Don Ernesto"), "fuga de Don Ernesto: se calma y vuelve")
	Juego.respuestas_auto = [0]
	vigilar_momento(h2, "alcalde", "cin_alcalde")
	await evh.iniciar("alcalde")
	ok(Juego.flags.get("ev_alcalde", false) and not h2.cinematica_activa, "visita del alcalde")
	vigilar_momento(h2, "tormenta", "cin_tormenta")
	await evh.iniciar("tormenta")
	ok(h2.apagon and h2.agenda.any(func(a): return str(a["nombre"]).contains("tormenta")), "tormenta: se va la luz y llegan heridos")
	await esperar(1.0)   # deja terminar el oscurecimiento del apagón antes de restaurar la luz
	h2.cin._lluvia.queue_free()
	h2.cin._lluvia = null
	h2.apagon = false
	h2.oscuridad.color = Color.WHITE
	Juego.flags["zac_novios"] = true
	await h2.ir_a_sala("urgencias", Vector2(240, 180))
	evh.iniciar("cita_zac")
	var vio_cita := false
	var t_ci := 0.0
	while not Juego.flags.get("ev_cita_zac", false) or h2.cinematica_activa:
		await esperar(0.1)
		t_ci += 0.1
		if not vio_cita and h2.cin.momento == "cita":
			vio_cita = true
			await esperar(0.5)
			await captura("cin_cita_zac_dakota")
		if t_ci > 30.0:
			break
	ok(Juego.flags.get("ev_cita_zac", false) and vio_cita and h2.npcs["Dr. Zacarías Flores"].position.y < 4000.0, "Diego avisa y se ve la cita de Zacarías y Dakota")
	Juego.flags.erase("zac_novios")
	await h2.ir_a_sala("vestidor", Vector2(300, 180))
	if h2.npcs.has("Dakota"):
		h2.cin.cafe_zac()
		var vio_cafe2 := false
		var t_cf := 0.0
		while not Juego.flags.get("ev_cafe_zac", false) or h2.cinematica_activa:
			await esperar(0.1)
			t_cf += 0.1
			if not vio_cafe2 and h2.cin.momento == "cafe":
				vio_cafe2 = true
				await esperar(0.5)
				await captura("cin_cafe_zac_recepcion")
			if t_cf > 30.0:
				break
		ok(h2.sala_actual == "recepcion" and h2.npcs["Dr. Zacarías Flores"].position.y > 2999.0, "Zacarías invita a Dakota en recepción y vuelve al vestidor")
	Juego.flags["jinu_sheyla"] = true
	vigilar_momento(h2, "graduacion", "cin_graduacion_jinu")
	await evh.iniciar("graduacion_jinu")
	ok(Juego.flags.get("ev_graduacion_jinu", false) and not h2.cinematica_activa, "graduación de Jinu")
	vigilar_momento(h2, "wilder", "cin_wilder")
	await evh.iniciar("wilder_salva")
	ok(Juego.flags.get("ev_wilder_salva", false) and not h2.cinematica_activa, "Wilder salva a un paciente frente a Salgado")
	vigilar_momento(h2, "despedida", "cin_despedida_erina")
	await evh.iniciar("despedida_erina")
	var dia_e: int = Juego.dia
	Juego.dia = dia_e + 4
	ok(Cinematicas.erina_de_vacaciones(), "Erina se va de vacaciones (llega Brenda)")
	Juego.dia = dia_e

	print("== Capacitación y ascenso")
	Juego.respuestas_auto = ["Cerrar"]
	await h2.interactuar("tablon")
	ok(Juego.rango == "Interno", "sin requisitos no se puede ascender")
	Juego.reputacion = 90
	Juego.horas_estudio = 5.0
	Juego.dias_trabajados = 3
	ok(not Juego.puede_ser_residente(), "con 90 de reputación ya no alcanza (ahora se piden 150)")
	Juego.reputacion = 160
	Juego.horas_estudio = 8.0
	Juego.dias_trabajados = 6
	ok(Juego.puede_ser_residente(), "con 150+ de reputación, 8 h y 6 turnos se cumplen los requisitos")
	Juego.respuestas_auto = ["Pediatría"]
	await h2.interactuar("tablon")
	ok(Juego.rango == "Residente" and Juego.especialidad == "Pediatría", "asciende a Residente de Pediatría")
	ok(Casos.casos_leves().any(func(c): return c["diagnostico"] == "Bronquiolitis"), "llegan casos de Pediatría")
	ok(Casos.insumos_botiquin().has("Nebulización"), "el botiquín tiene los insumos de la especialidad")
	await h2.interactuar("ir_pasillo")
	await h2.interactuar("puerta_consultorios")
	ok(h2.sala_actual == "consultorios", "el consultorio se abre al ser Residente")
	h2.walter.position = h2.SALAS["consultorios"]["origen"] + Vector2(300, 170)
	await esperar(0.5)
	await captura("consultorio")

	print("== Historias de Zacarías y Wilder")
	var dia_real: int = Juego.dia
	Juego.respuestas_auto = ["Invítala a un café."]
	await h2.hablar_con("Dr. Zacarías Flores")
	ok(h2._etapa("zac") == 1, "Zacarías: el consejo abre su historia")
	await h2.hablar_con("Dr. Zacarías Flores")
	ok(h2._etapa("zac") == 1, "Zacarías: la historia espera al día siguiente")
	Juego.dia += 1
	Juego.respuestas_auto = ["¡Es una señal! Háblale mañana."]
	await h2.hablar_con("Dr. Zacarías Flores")
	ok(h2._etapa("zac") == 2, "Zacarías: día 2 de la historia")
	Juego.dia += 1
	await h2.hablar_con("Dr. Zacarías Flores")
	ok(Juego.flags.get("zac_final", "") == "bien", "Zacarías: con buenos consejos, Dakota acepta el café")
	Juego.respuestas_auto = ["Sí, está atendiendo a un paciente."]
	await h2.hablar_con("Dr. Salgado")
	ok(h2._etapa("wil") == 1 and Juego.flags.get("wil_camino", "") == "encubierto", "Wilder: Salgado pregunta y Walter lo encubre")
	Juego.dia += 1
	Juego.favores["Dr. Wilder Noctis"] = 0
	await h2.hablar_con("Dr. Wilder Noctis")
	ok(h2._etapa("wil") == 2 and int(Juego.favores["Dr. Wilder Noctis"]) == 1, "Wilder: agradece y queda debiendo un favor")
	Juego.dia += 1
	await h2.hablar_con("Dr. Wilder Noctis")
	ok(h2._wilder_redimido(), "Wilder: decide trabajar en urgencias")
	Juego.dia += 1
	Juego.respuestas_auto = ["Claro, te presto mis apuntes."]
	await h2.hablar_con("Dr. Wilder Noctis")
	ok(h2._etapa("wil") == 4, "Wilder: pide ayuda para estudiar")
	Juego.dia += 1
	await h2.hablar_con("Dr. Wilder Noctis")
	ok(h2._etapa("wil") == 5, "Wilder: saca 4 de 5 en el repaso de Brown")
	# Zacarías: regalo y cita
	Juego.respuestas_auto = ["Llévale donas. A los policías les encantan."]
	await h2.hablar_con("Dr. Zacarías Flores")
	ok(h2._etapa("zac") == 4, "Zacarías: pide consejo para el regalo")
	Juego.dia += 1
	await h2.hablar_con("Dr. Zacarías Flores")
	ok(Juego.flags.get("zac_novios", false), "Zacarías: con donas, él y Dakota son novios")
	# Rhea Pawlak y Alejandro Reyes
	ok(not h2._pawlak_de_guardia(7), "sin interés, Rhea no viene a hacer guardia")
	Juego.dia = 3
	Juego.flags["pawlak_conocida"] = true
	Juego.respuestas_auto = ["Está bien. Pregúntale tú mismo cuando venga."]
	await h2.hablar_con("Alejandro Reyes")
	ok(Juego.flags.get("reyes_consejo", "") == "hablar", "día 3: Reyes pregunta por Rhea y pide consejo")
	Juego.dia = 5
	Juego.flags["pawlak_visitas"] = 1
	Juego.respuestas_auto = ["Es buen tipo. Él también pregunta por ti."]
	await h2._historia_pawlak()
	ok(h2._pawlak_interes() == "si", "día 5: Rhea pregunta por Reyes y Walter la anima")
	ok(h2._pawlak_de_guardia(7) and h2._pawlak_de_guardia(10), "desde el día 7, Rhea viene a hacer guardia con Reyes cada pocos días")
	Juego.dia = 2
	h2.agenda.clear()
	h2._agenda_pawlak()
	ok(h2.agenda.size() == 1 and h2.agenda[0]["nombre"] == "Rhea Pawlak", "el día 2 Rhea llega como paciente (caída en moto)")
	h2.agenda.clear()
	Juego.dia = dia_real

	print("== Carga de partida")
	var dia_guardado: int = Juego.dia
	Juego.dia = 99
	ok(Juego.cargar() and Juego.dia == dia_guardado, "cargar() recupera el día guardado")
	ok(Juego.get_amistad("Lucía") == 5, "la amistad se guarda y se carga")

	print("== Dinero, celular y fin de semana")
	Juego.nueva_partida()
	Juego.auto_dialogo = true
	await Juego.ir_a("res://escenas/casa.tscn", "")
	await esperar(0.5)
	var c2 = get_tree().current_scene
	Juego.respuestas_auto = [1, "Mercado de la semana ($90)", 3]
	await c2.celular()
	ok(Juego.dinero == 110 and Juego.comida == 12, "comprar mercado por el celular (−$90, +6 comidas)")
	Juego.respuestas_auto = [0, 0, 1, 3]
	await c2.celular()
	ok(Juego.mensajes_nuevos() == 0, "leer el mensaje lo marca como leído")
	print("== Celular en pantalla, bicicleta y auto")
	var cel: Celular = c2.hud.celular
	cel.abrir()
	await esperar(0.4)
	ok(cel.abierto and c2.walter.bloqueado, "el celular se abre en pantalla y Walter se queda quieto")
	var m_cel: float = Juego.minutos
	await esperar(1.5)
	ok(Juego.minutos > m_cel + 0.5, "el tiempo sigue corriendo con el celular abierto")
	ok(c2.hud.ocupado(), "con el celular abierto no se interactúa con otras cosas")
	await captura("celular_inicio")
	Juego.dinero = 3000
	cel._ir("tienda")
	await esperar(0.3)
	await captura("celular_tienda")
	for nombre in ["Bicicleta", "Auto usado"]:
		for b in cel._botones(cel._contenido):
			if b.text.begins_with(nombre):
				b.pressed.emit()
				break
		await esperar(0.3)
	ok(Juego.bicicleta and Juego.auto and Juego.dinero == 3000 - Juego.PRECIO_BICI - Juego.PRECIO_AUTO, "comprar bicicleta y auto en la tienda del celular")
	cel._ir("banco")
	await esperar(0.6)
	await captura("celular_banco")
	cel._ir("mensajes")
	await esperar(0.3)
	var botones_msg: Array = cel._botones(cel._contenido)
	if not botones_msg.is_empty():
		botones_msg[0].pressed.emit()
		await esperar(0.4)
		ok(cel.pantalla == "chat", "abrir un chat en la app de mensajes")
		await captura("celular_chat")
	cel.cerrar()
	await esperar(0.4)
	ok(not cel.abierto and not c2.walter.bloqueado, "guardar el celular devuelve el control")
	ok(Juego.medios_de_viaje().size() == 3, "en el portón hay 3 formas de ir: a pie, bici y auto")
	var m_v: float = Juego.minutos
	var d_v: int = Juego.dinero
	Juego.viajar("auto")
	ok(Juego.dinero == d_v - Juego.GASOLINA and (Juego.minutos - m_v == 8.0 or Juego.minutos - m_v == 25.0), "en auto: 8 min (o trancón de 25) y $10 de gasolina")
	Juego.minutos = m_v
	Juego.dinero = d_v
	Juego.medio_hoy = ""
	Juego.semana = {"turnos": 5, "atendidos": 20, "transferidos": 1, "retrasos": 0}
	var din0: int = Juego.dinero
	var ev: Array = Juego.evaluacion_semanal()
	ok(Juego.dinero == din0 + 5 * 60 and int(Juego.semana["turnos"]) == 0, "evaluación del viernes: sueldo de 5 turnos ($300)")
	ok(str(ev[2]).contains("Excelente"), "con 20 atendidos la nota es Excelente")
	Juego.dia = 6
	ok(Juego.es_fin_de_semana() and not Juego.es_manana(), "el sábado no hay turno")
	Juego.minutos = 10 * 60
	var din1: int = Juego.dinero
	await c2.interactuar("puerta")
	await esperar(2.5)
	var fr2 = get_tree().current_scene
	ok(fr2._bici != null and fr2._auto != null, "la bici y el auto se ven frente a la casa")
	await captura("frente_con_vehiculos")
	Juego.respuestas_auto = ["Ir al mercado: 6 comidas por $70 (1 h)"]
	await get_tree().current_scene.interactuar("calle")
	ok(Juego.dinero == din1 - 70 and Juego.comida == 18, "el sábado se puede ir al mercado")
	Juego.minutos = 12 * 60 + 5
	await esperar(0.5)
	ok(not Juego.falto_hoy, "el fin de semana no cuenta como falta")
	Juego.dia = 7
	Juego.minutos = 22 * 60
	var din2: int = Juego.dinero
	Juego.alarma_puesta = true
	Juego.dormir()
	ok(Juego.nombre_dia() == "Lunes" and Juego.dinero == din2 - Juego.ARRIENDO, "el lunes se cobra el arriendo")

	print("== Ascenso hasta Director y final")
	Juego.dia = 9
	Juego.minutos = 9 * 60
	await Juego.ir_a("res://escenas/hospital.tscn", "")
	await esperar(2.0)
	var h3 = get_tree().current_scene
	Juego.rango = "Residente"
	Juego.reputacion = 360
	Juego.horas_estudio = 16.0
	Juego.dias_trabajados = 15
	Juego.respuestas_auto = ["Tomar la capacitación (1 h 30 min)"]
	await h3.interactuar("tablon")
	ok(Juego.rango == "Especialista", "asciende a Especialista (con ceremonia)")
	Juego.reputacion = 700
	Juego.horas_estudio = 24.0
	Juego.dias_trabajados = 25
	Juego.respuestas_auto = ["Cerrar"]
	await h3.interactuar("tablon")
	ok(Juego.rango == "Especialista", "Jefe de servicio pide un equipo de amigos")
	for n in ["Lucía", "Erina", "Cristian Daniel", "Diego Quiroz", "Jinu Blake", "Doña Luz"]:
		Juego.amistad[n] = 6
	vigilar_momento(h3, "celebracion", "celebracion_ascenso")
	Juego.respuestas_auto = ["Tomar la capacitación (1 h 30 min)"]
	h3.interactuar("tablon")
	var vio_cer := false
	var t_ce := 0.0
	while Juego.rango != "Jefe de servicio" or h3.cinematica_activa:
		await esperar(0.1)
		t_ce += 0.1
		if not vio_cer and h3.cin.momento == "ceremonia":
			vio_cer = true
			await esperar(0.5)
			await captura("cin_ceremonia_ascenso")
		if t_ce > 30.0:
			break
	ok(Juego.rango == "Jefe de servicio" and Juego.pago_por_turno() == 220, "asciende a Jefe de servicio")
	Juego.reputacion = 1000
	Juego.horas_estudio = 32.0
	Juego.dias_trabajados = 35
	Juego.respuestas_auto = ["Ir a la evaluación final", 0]
	h3.interactuar("tablon")
	var vio_cred := false
	var t_fi := 0.0
	while not Juego.flags.get("final_visto", false) or h3.cinematica_activa:
		await esperar(0.1)
		t_fi += 0.1
		if not vio_cred and h3.cin.momento == "creditos":
			vio_cred = true
			await esperar(0.3)
			await captura("cin_creditos")
		if t_fi > 90.0:
			break
	ok(Juego.rango == "Director" and Juego.flags.get("final_visto", false), "final: Walter es Director del Hospital de Pillbox")

	print("== Estrés")
	Juego.estres = 10.0
	var v_normal: float = Juego.velocidad_walter()
	Juego.sumar_estres(75.0)
	ok(Juego.estado_estres() == "Agotado" and Juego.velocidad_walter() < v_normal, "con estrés muy alto Walter camina más lento")
	var llamada: String = Juego.llamar("Mamá")
	ok(llamada.begins_with("Mamá") and Juego.estres < 85.0, "llamar a mamá baja el estrés")
	ok(Juego.llamar("Mamá").begins_with("Ya hablaste"), "solo una llamada a mamá por día")
	Juego.estres = 20.0

	print("== Rival: Dr. Bruno Vance")
	Juego.dia = 10
	Juego.minutos = 9 * 60
	Juego.rango = "Interno"
	Juego.especialidad = ""
	Juego.flags.erase("vance_intro")
	await Juego.ir_a("res://escenas/hospital.tscn", "")
	await esperar(2.0)
	var h4 = get_tree().current_scene
	ok(h4.npcs.has(RivalVance.NOMBRE) and h4.npcs[RivalVance.NOMBRE].musica == "villano", "Vance trabaja en urgencias y tiene su propio tema")
	var pos_vance: Vector2 = h4.npcs[RivalVance.NOMBRE].position - h4.SALAS["urgencias"]["origen"]
	ok(h4.SALAS["urgencias"]["interior"].has_point(pos_vance), "Vance aparece dentro de urgencias (no fuera de la pantalla)")
	await h4.ir_a_sala("urgencias", Vector2(240, 200))
	var musica_vance := [""]
	var vigila_musica := func():
		var tt := 0.0
		while tt < 20.0 and musica_vance[0] == "":
			if Juego._musica_actual == "villano":
				musica_vance[0] = "villano"
			await esperar(0.05)
			tt += 0.05
	vigila_musica.call()
	vigilar_momento(h4, "vance", "v2_vance_llega")
	Juego.respuestas_auto = [1]
	await h4.rival.intro()
	ok(Juego.flags.get("vance_intro", false) and musica_vance[0] == "villano" and Juego._musica_actual == "hospital", "Salgado presenta a Vance; suena su música y luego vuelve la del hospital")
	vigilar_momento(h4, "vance", "v2_vance_burla")
	Juego.respuestas_auto = [2]
	await h4.rival.burla()
	ok(Juego.flags.get("vance_apuesta", false) and not h4.cinematica_activa, "Vance se burla y Walter le apuesta quién atiende más")
	h4._entra_a_espera({"nombre": "Prueba Robo", "caso": Casos.casos_leves()[0]})
	await esperar(1.0)
	var vs0 := int(Juego.flags.get("vance_semana", 0))
	var robado: String = h4.rival._paciente_para_robar().get("nombre", "?")
	await h4.rival.robar()
	ok(robado != "?" and not h4.espera.any(func(e): return e["nombre"] == robado) and int(Juego.flags.get("vance_semana", 0)) == vs0 + 1, "Vance le roba un paciente de la sala de espera")
	Juego.flags["vance_semana"] = 2
	var rep_d: int = Juego.reputacion
	await h4.rival.duelo_semanal(5)
	ok(Juego.reputacion == rep_d + 4 and not Juego.flags.get("vance_apuesta", false), "viernes: Walter le gana el duelo a Vance (+2, +2 por la apuesta)")
	Juego.respuestas_auto = [0]
	await h4.rival.se_equivoca()
	ok(RivalVance.respeto(), "Walter corrige a Vance en privado: rivalidad con respeto")

	print("== Correr con zapatos deportivos")
	await h4.ir_a_sala("pasillo", Vector2(300, 186))
	Juego.energia = 80.0
	Juego.zapatos = false
	Input.action_press("derecha")
	Input.action_press("correr")
	await esperar(0.3)
	var v_sin: float = h4.walter.velocity.length()
	ok(not Juego.corriendo, "sin zapatos no se puede correr")
	Input.action_release("correr")
	Input.action_release("derecha")
	Juego.dinero = 500
	var msg_z: String = Juego.comprar("zapatos")
	ok(Juego.zapatos and Juego.dinero == 500 - Juego.PRECIO_ZAPATOS and msg_z.contains("Shift"), "se compran los zapatos deportivos en la tienda del celular")
	h4.walter.position = h4.SALAS["pasillo"]["origen"] + Vector2(200, 186)
	var e_correr: float = Juego.energia
	Input.action_press("derecha")
	Input.action_press("correr")
	await esperar(0.3)
	await captura("v2_correr")
	var v_con: float = h4.walter.velocity.length()
	await esperar(2.0)
	Input.action_release("correr")
	Input.action_release("derecha")
	var gasto_corriendo: float = e_correr - Juego.energia
	ok(v_con > v_sin * 1.4, "con zapatos y Shift Walter corre (%.0f → %.0f px/s)" % [v_sin, v_con])
	ok(gasto_corriendo > 0.2 * 2.3, "correr gasta más energía (%.2f en ~2,3 min)" % gasto_corriendo)
	await esperar(0.2)
	ok(not Juego.corriendo, "al soltar Shift deja de correr")

	print("== Charco resbaladizo (Area2D que cambia el movimiento)")
	var o_p: Vector2 = h4.SALAS["pasillo"]["origen"]
	h4.walter.position = o_p + Vector2(300, 150)
	await esperar(0.2)
	# referencia sin charco: al soltar la tecla Walter se detiene en seco
	Input.action_press("derecha")
	await esperar(0.5)
	Input.action_release("derecha")
	await esperar(0.05)
	var x_suelta: float = h4.walter.position.x
	await esperar(0.5)
	var desliz_seco: float = h4.walter.position.x - x_suelta
	ok(desliz_seco < 1.0, "sin charco Walter se detiene al soltar la tecla (%.1f px)" % desliz_seco)
	var ch = h4.poner_charco(Vector2(560, 150))
	h4.walter.position = o_p + Vector2(500, 150)
	await esperar(0.2)
	ok(is_instance_valid(ch) and ch is Area2D and not h4.walter.en_charco(), "aparece un charco (Area2D) con letrero en el pasillo")
	Input.action_press("derecha")
	await esperar(0.7)
	ok(h4.walter.en_charco(), "al caminar sobre el charco el Area2D lo detecta")
	Input.action_release("derecha")
	await esperar(0.05)
	x_suelta = h4.walter.position.x
	var v_suelta: float = h4.walter.velocity.length()
	await esperar(0.3)
	var desliz: float = h4.walter.position.x - x_suelta
	ok(v_suelta > 20.0 and desliz > 8.0, "sobre el charco sigue deslizándose al soltar la tecla (%.1f px)" % desliz)
	await captura("v2_charco")
	h4.walter.position = o_p + Vector2(300, 150)
	await esperar(0.2)
	ok(not h4.walter.en_charco(), "al salir del charco vuelve la fricción normal")
	ch.hasta_minuto = Juego.minutos
	await esperar(0.2)
	ok(not is_instance_valid(ch), "el charco se seca (lo trapean) después de un rato")

	print("== Rendimiento: culling del fondo y NPC fuera de cámara")
	ok(h4.fondo.trozos() >= 7, "el fondo del hospital se divide en un trozo por sala (%d trozos)" % h4.fondo.trozos())
	var paseante: NPC = null
	for nd in h4.npcs.values():
		if is_instance_valid(nd) and nd.ruta.is_empty() and not nd.quieto and not nd.guion and nd.global_position.y < 900.0:
			paseante = nd
			break
	if paseante:
		var pos_antes: Vector2 = paseante.global_position
		await esperar(2.0)
		ok(not paseante.en_pantalla() and paseante.global_position == pos_antes, "un NPC que pasea en otra sala no se mueve mientras no está en cámara (%s)" % paseante.nombre)
	else:
		ok(false, "hay un NPC que pasea en recepción para la prueba")

	print("== Minijuegos clínicos")
	h4.walter.position = h4.SALAS["urgencias"]["origen"] + Vector2(214, 150)
	h4._entra_a_espera({"nombre": "Don Corazón", "caso": caso_de("Infarto")})
	h4._pasar_a_camilla(h4.espera[-1], 0)
	var pi = h4.pacientes[0]
	vigilar_minijuego("pulso", "v2_minijuego_pulso")
	Juego.respuestas_auto = ["Tensiómetro", "Infarto"]
	await h4.interactuar("camilla0")
	ok(pi.examinado and pi.estado == "tratar", "con el tensiómetro se toma el pulso (minijuego) y se diagnostica")
	Juego.insumo_cargado = "Aspirina y oxígeno"
	var rep_m: int = Juego.reputacion
	vigilar_minijuego("rcp", "v2_minijuego_rcp")
	Juego.respuestas_auto = ["mini:0.3"]
	await h4.interactuar("camilla0")
	ok(pi.estado == "alta" and Juego.reputacion == rep_m, "infarto: RCP fuera de ritmo; Brown toma el relevo y no suma reputación")
	await esperar(3.0)
	h4._entra_a_espera({"nombre": "Señor Sangre", "caso": caso_de("Hemorragia grave")})
	h4._pasar_a_camilla(h4.espera[-1], 1)
	var ps = h4.pacientes[1]
	Juego.respuestas_auto = ["Tensiómetro", "Hemorragia grave"]
	await h4.interactuar("camilla1")
	Juego.insumo_cargado = "Suero y compresión"
	rep_m = Juego.reputacion
	vigilar_minijuego("sutura", "v2_minijuego_sutura")
	Juego.respuestas_auto = ["mini:1.0"]
	await h4.interactuar("camilla1")
	ok(ps.estado == "alta" and Juego.reputacion == rep_m + 5, "hemorragia: sutura perfecta (+4 y +1 extra)")
	await esperar(3.0)
	h4._entra_a_espera({"nombre": "Doña Seca", "caso": caso_de("Deshidratación")})
	h4._pasar_a_camilla(h4.espera[-1], 2)
	var pd = h4.pacientes[2]
	Juego.respuestas_auto = [0, "Tensiómetro", "mini:0"]
	await h4.interactuar("camilla2")
	ok(not pd.examinado, "si pierde la cuenta del pulso, hay que volver a tomarlo")
	h4._liberar(2)
	Juego.respuestas_auto = ["Practicar sutura (15 min)"]
	var est_antes: float = Juego.horas_estudio
	await h4._practicar()
	ok(Juego.horas_estudio == est_antes + 0.25, "practicar en el maniquí del vestidor suma estudio")

	print("== Gianna y mamá")
	Juego.flags.erase("gianna_intro")
	vigilar_momento(h4, "gianna", "v2_gianna_llega")
	await h4.ir_a_sala("cafeteria", Vector2(206, 196))
	var t_g := 0.0
	while (not Juego.flags.get("gianna_intro", false) or h4.cinematica_activa) and t_g < 20.0:
		await esperar(0.2)
		t_g += 0.2
	ok(h4.npcs.has("Gianna") and h4.npcs["Gianna"].figura.piel == 5 and Juego.flags.get("gianna_intro", false), "Doña Luz presenta a Gianna (morena, pelo castaño largo)")
	var am_luz: int = Juego.get_amistad("Doña Luz")
	h4.npcs["Doña Luz"]._turno = 0
	Juego.respuestas_auto = ["¡Huele delicioso, Doña Luz!"]
	await h4.hablar_con("Doña Luz")
	ok(Juego.get_amistad("Doña Luz") == am_luz + 1, "Doña Luz sí conversa con Walter (con Gianna en la cafetería)")
	Juego.amistad["Gianna"] = 7
	Juego.respuestas_auto = [0]
	vigilar_momento(h4, "mama_gianna", "v2_mama_gianna")
	await h4.eventos.iniciar("mama_gianna")
	ok(Juego.flags.get("gianna_cita", false) and h4.sala_actual == "urgencias", "mamá conoce a Gianna, Walter la invita… y el altavoz lo llama a urgencias")
	Juego.respuestas_auto = [0]
	await h4.hablar_con("Gianna")
	ok(Juego.flags.get("gianna_numero", false) and Juego.contactos().has("Gianna"), "Gianna le da su número")
	Juego.estres = 40.0
	Juego.respuestas_auto = ["Probar el plato del día de Gianna (15 min)"]
	await h4.hablar_con("Gianna")
	await esperar(3.5)
	ok(Juego.estres <= 32.5, "el plato de Gianna baja el estrés")

	print("== Horas extra")
	await h4.ir_a_sala("urgencias", Vector2(240, 200))
	Juego.minutos = Juego.FIN_TURNO - 0.3
	Juego.respuestas_auto = ["Quedarme a la guardia nocturna"]
	await esperar(2.0)
	ok(h4.guardia_nocturna and h4.agenda.any(func(a): return str(a["nombre"]).ends_with("(noche)")), "Walter se queda a la guardia nocturna con pacientes raros")
	var noche: Array = h4.agenda.filter(func(a): return str(a["nombre"]).ends_with("(noche)"))
	Juego.minutos = noche[0]["hora"] + 1.0
	await esperar(2.5)
	await captura("v2_guardia_nocturna")
	var din_e: int = Juego.dinero
	Juego.minutos = Juego.FIN_EXTRA + 0.5
	await esperar(3.0)
	ok(get_tree().current_scene.scene_file_path.ends_with("frente_casa.tscn") and Juego.dinero == din_e + 35, "a las 11 PM termina la guardia: +$35 de horas extra (Interno)")

	print("== Fin de semana con Gianna y guitarra")
	Juego.dia = 13
	Juego.minutos = 10 * 60
	Juego.dinero = 200
	Juego.respuestas_auto = ["Salir con Gianna (2 h, $30)"]
	await get_tree().current_scene.interactuar("calle")
	ok(Juego.flags.get("gianna_cita_hecha", false) and Juego.dinero == 170, "el sábado Walter sale con Gianna")
	await Juego.ir_a("res://escenas/casa.tscn", "")
	await esperar(1.5)
	var casa_v2 = get_tree().current_scene
	casa_v2.walter.position = Vector2(180, 222)
	await esperar(0.5)
	await captura("v2_guitarra")
	Juego.estres = 50.0
	Juego.respuestas_auto = ["Tocar (30 min)"]
	await casa_v2.interactuar("guitarra")
	ok(Juego.estres == 38.0, "tocar guitarra en casa baja el estrés")

	print("== Audio por buses y opciones")
	ok(AudioServer.get_bus_index("Musica") > 0 and AudioServer.get_bus_index("SFX") > 0, "existen los buses Master, Musica y SFX")
	ok(Juego._musica.bus == "Musica" and Juego._sfx[0].bus == "SFX", "la música va al bus Musica y los efectos al bus SFX")
	Menus.poner_volumen("Musica", 0.5)
	ok(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Musica")) - linear_to_db(0.5)) < 0.01, "el control lineal se convierte a decibelios con linear_to_db (0,5 → −6 dB)")
	Menus.poner_volumen("SFX", 0.0)
	ok(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "volumen en 0 silencia el bus")
	Menus.poner_volumen("SFX", 0.3)
	Menus.guardar_ajustes()
	Menus.poner_volumen("SFX", 1.0)
	Menus.cargar_ajustes()
	ok(absf(Menus.volumen("SFX") - 0.3) < 0.01, "los volúmenes se guardan en user://ajustes.cfg y se cargan")
	Menus.poner_volumen("SFX", 1.0)
	Menus.poner_volumen("Musica", 1.0)
	Menus.guardar_ajustes()

	print("== Menú de pausa")
	var casa_p = get_tree().current_scene
	casa_p.walter.bloqueado = false
	Juego.pausado = false
	ok(casa_p.puede_pausar(), "se puede pausar en casa")
	vigilar_nodo("Pausa", "v3_pausa")
	var min_p: float = Juego.minutos
	Juego.respuestas_auto = ["pausa:continuar"]
	var r_p: String = await casa_p.pausar()
	ok(r_p == "continuar" and not get_tree().paused and absf(Juego.minutos - min_p) < 0.5, "la pausa detiene el juego y «Continuar» lo reanuda")
	Juego.respuestas_auto = ["pausa:reiniciar"]
	casa_p.pausar()
	await esperar(3.0)
	ok(get_tree().current_scene.scene_file_path.ends_with("casa.tscn") and not get_tree().paused, "«Reiniciar el día» vuelve a la última partida guardada")

	print("== Partida guardada dañada (DEF-10)")
	var copia_p := FileAccess.get_file_as_string(Juego.RUTA_GUARDADO)
	var f_d := FileAccess.open(Juego.RUTA_GUARDADO, FileAccess.WRITE)
	f_d.store_string("{esto no es json válido ")
	f_d = null
	ok(not Juego.hay_partida_guardada() and not Juego.cargar(), "un partida.json dañado no habilita Continuar ni se carga (sin errores en el Debugger)")
	var f_r := FileAccess.open(Juego.RUTA_GUARDADO, FileAccess.WRITE)
	f_r.store_string(copia_p)
	f_r = null
	ok(Juego.hay_partida_guardada(), "con el archivo válido vuelve a haber partida para continuar")

	print("== Tabla de puntuaciones")
	var f_p := FileAccess.open(Menus.RUTA_PUNTUACIONES, FileAccess.WRITE)
	f_p.store_string("[{esto no es json")
	f_p = null
	ok(Menus.puntuaciones().is_empty(), "un archivo de puntuaciones dañado se ignora sin errores")
	for k in 12:
		Menus.registrar_puntaje({"puntos": 100 + k * 10, "atendidos": k, "dia": 1, "rango": "Interno"})
	var tabla_p := Menus.puntuaciones()
	ok(tabla_p.size() == 10 and int(tabla_p[0]["puntos"]) == 210 and int(tabla_p[9]["puntos"]) == 120, "la tabla guarda solo los 10 mejores, ordenados")
	ok(Menus.registrar_puntaje({"puntos": 50, "atendidos": 1, "dia": 1, "rango": "Interno"}) == 0, "un puntaje menor al décimo no entra")
	ok(Menus.puntaje_turno(8, 20, 0, 1, 2) == 164, "puntaje: 10×8 + 5×20 − 10×1 − 3×2 = 164")

	print("== Menú principal: opciones, créditos y mejores turnos")
	await Juego.ir_a("res://escenas/menu.tscn")
	await esperar(1.0)
	var menu = get_tree().current_scene
	var botones_m: Array = menu._botones.get_children().filter(func(b): return b is Button)
	var textos: Array = botones_m.map(func(b): return b.text)
	ok(textos == ["Nueva partida", "Continuar", "Capítulos", "Mejores turnos", "Opciones", "Créditos", "Salir"], "el menú tiene Nueva partida, Continuar, Capítulos, Mejores turnos, Opciones, Créditos y Salir")
	await captura("v3_menu_principal")
	for par in [["Opciones", "v3_opciones"], ["Mejores turnos", "v3_puntuaciones"], ["Créditos", "v3_creditos_menu"]]:
		var nodo: String = "Puntuaciones" if par[0] == "Mejores turnos" else ("Creditos" if par[0] == "Créditos" else par[0])
		vigilar_nodo(nodo, par[1])
		var b: Button = botones_m[textos.find(par[0])]
		b.pressed.emit()
		await esperar(0.2)
		var abierta = menu.find_child(nodo, false, false)
		var se_abrio: bool = abierta != null
		var t_m := 0.0
		while is_instance_valid(abierta) and t_m < 12.0:
			await esperar(0.1)
			t_m += 0.1
		ok(se_abrio and not is_instance_valid(abierta), "«%s» se abre desde el menú y se cierra" % par[0])

	print("== Capítulos (los rangos como niveles)")
	var cfg_cap := ConfigFile.new()
	cfg_cap.load(Menus.RUTA_AJUSTES)
	cfg_cap.set_value("progreso", "capitulo", 0)
	cfg_cap.save(Menus.RUTA_AJUSTES)
	ok(Menus.capitulo_maximo() == 0, "sin progreso solo está disponible el capítulo 1 (Interno)")
	Menus.desbloquear_capitulo("Especialista")
	Menus.desbloquear_capitulo("Residente")
	ok(Menus.capitulo_maximo() == 2, "al ascender se desbloquea el capítulo del rango y no baja con uno menor")
	Menus.poner_volumen("Musica", 0.5)
	Menus.guardar_ajustes()
	ok(Menus.capitulo_maximo() == 2, "guardar los volúmenes no borra el progreso de capítulos")
	Menus.poner_volumen("Musica", 1.0)
	Menus.guardar_ajustes()
	var pant_cap := Menus.Capitulos.new()
	Juego.auto_dialogo = false
	menu.add_child(pant_cap)
	await esperar(0.3)
	var habilitados: Array = []
	for i in Juego.RANGOS.size():
		habilitados.append(not (pant_cap.lista.get_node("Cap_%d" % i) as Button).disabled)
	ok(habilitados == [true, true, true, false, false], "la pantalla Capítulos muestra 5 capítulos y bloquea los no alcanzados")
	await captura("v3_capitulos")
	pant_cap.cerrar("")
	Juego.auto_dialogo = true
	await esperar(0.2)
	Juego.empezar_capitulo("Especialista")
	ok(Juego.rango == "Especialista" and Juego.reputacion == Juego.REQUISITOS["Especialista"]["reputacion"] and Juego.dias_trabajados == 15 and Juego.especialidad != "",
		"empezar el capítulo 3 arranca como Especialista con sus requisitos cumplidos")
	ok(Juego.puede_ascender() == false and Juego.siguiente_rango() == "Jefe de servicio", "desde el capítulo 3 el siguiente objetivo es Jefe de servicio")
	Juego.empezar_capitulo("Jefe de servicio")
	ok(Juego.amigos_del_equipo() >= 4, "el capítulo 4 empieza con el equipo de 4 compañeros que pide el rango")
	Juego.empezar_capitulo("Interno")
	ok(Juego.rango == "Interno" and Juego.dia == 1 and Juego.reputacion < 150, "el capítulo 1 es una partida nueva normal")
	Juego.respuestas_auto = ["capitulos:Residente"]
	vigilar_nodo("Capitulos", "v3_capitulos_auto")
	var boton_cap: Button = menu._botones.get_children().filter(func(b): return b is Button and b.text == "Capítulos")[0]
	boton_cap.pressed.emit()
	var t_cap := 0.0
	while get_tree().current_scene == menu and t_cap < 15.0:
		await esperar(0.2)
		t_cap += 0.2
	ok(Juego.rango == "Residente" and Juego.dia == 7, "elegir «Capítulo 2» en el menú empieza como Residente (día %d)" % Juego.dia)
	await esperar(1.5)

	print("== Derrota: despedido por errores")
	Juego.nueva_partida()
	Juego.dia = 3
	Juego.minutos = 9 * 60
	Juego.fue_al_hospital = true
	Juego.ropa = "uniforme"
	Juego.eventos_aleatorios = false
	await Juego.ir_a("res://escenas/hospital.tscn", "")
	await esperar(1.5)
	var h5 = get_tree().current_scene
	h5.atendidos = 30
	h5._rep_inicio = Juego.reputacion
	var puesto_t: int = h5._registrar_puntaje()
	ok(puesto_t == 1 and Menus.puntuaciones().any(func(e): return int(e["puntos"]) == 300), "al terminar un turno su puntaje entra a la tabla (30 atendidos = 300 puntos, puesto 1)")
	h5.atendidos = 0
	Juego.reputacion = 80
	for k in 7:
		h5._registrar_error("prueba")
	await esperar(0.5)
	ok(h5._amonestado and Juego.reputacion == 70 and not h5.despedido, "con reputación de 50 o más, 7 errores dan una amonestación (−10)")
	Juego.reputacion = 30
	vigilar_nodo("Derrota", "v3_derrota")
	Juego.respuestas_auto = ["derrota:menu"]
	h5._registrar_error("prueba")
	var t_d := 0.0
	while not get_tree().current_scene.scene_file_path.ends_with("menu.tscn") and t_d < 20.0:
		await esperar(0.2)
		t_d += 0.2
	ok(h5 == null or not is_instance_valid(h5) or h5.despedido, "con reputación menor a 50, el siguiente error despide a Walter")
	ok(get_tree().current_scene.scene_file_path.ends_with("menu.tscn") and not get_tree().paused, "la pantalla de derrota lleva al menú principal")

	print("RESULTADO: %d fallo(s)" % fallos)
	get_tree().quit(1 if fallos > 0 else 0)
