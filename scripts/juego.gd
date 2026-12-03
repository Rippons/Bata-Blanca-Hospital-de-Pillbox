extends Node
## Autoload «Juego»: estado global de la partida.
## Reloj del día, necesidades de Walter, ropa, alarma, reputación,
## transiciones entre escenas y guardado.


# --- Constantes de diseño (ajustables) -----------------------------------
const MINUTOS_JUEGO_POR_SEGUNDO := 1.0           # 1 segundo real = 1 minuto de juego (turno ≈ 12 min reales)
const INICIO_TURNO := 7 * 60 + 30                  # 7:30 AM
const FIN_TURNO := 19 * 60 + 30                    # 7:30 PM
const MINUTOS_VIAJE := 20
const HORA_LIMITE_NOCHE := 26 * 60                 # 2:00 AM: Walter se desmaya
const TURNOS_HASTA_BATA_SUCIA := 3
const RUTA_GUARDADO := "user://partida.json"
const DIAS := ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo"]

# --- Estado de la partida -------------------------------------------------
var dia := 1
var minutos := 6.0 * 60.0        # minuto del día (puede pasar de 1440 de madrugada)
var higiene := 100.0
var energia := 80.0
var hambre := 60.0               # 100 = lleno, 0 = muerto de hambre
var estres := 10.0               # 0 = tranquilo, 100 = a punto de explotar
const ESTRES_ALTO := 60.0        # camina más lento
const ESTRES_MAXIMO := 80.0      # además se le caen las cosas de las manos
const FIN_EXTRA := 23 * 60       # la guardia nocturna (horas extra) termina a las 11:00 PM
var ropa := "pijama"             # "pijama" | "uniforme"
var turnos_bata := 0             # turnos desde la última lavada
var reputacion := 0
var rango := "Interno"
var especialidad := ""
var horas_estudio := 0.0
var dias_trabajados := 0

## Requisitos para tomar la primera capacitación y ser Residente
const REQ_REPUTACION := 150        # para Residente
const REQ_HORAS_ESTUDIO := 8.0
const REQ_DIAS := 6
## Escalera de rangos y lo que pide cada capacitación ("equipo" = compañeros con amistad 5+).
const RANGOS := ["Interno", "Residente", "Especialista", "Jefe de servicio", "Director"]
const REQUISITOS := {
	"Residente": {"reputacion": 150, "estudio": 8.0, "turnos": 6, "equipo": 0},
	"Especialista": {"reputacion": 350, "estudio": 16.0, "turnos": 15, "equipo": 0},
	"Jefe de servicio": {"reputacion": 650, "estudio": 24.0, "turnos": 25, "equipo": 4},
	"Director": {"reputacion": 1000, "estudio": 32.0, "turnos": 35, "equipo": 6},
}
const EQUIPO := ["Lucía", "Dr. Maximiliano Brown", "Erina", "Cristian Daniel", "Diego Quiroz", "Jinu Blake",
	"Sheyla Escobedo", "Dr. Zacarías Flores", "Dr. Wilder Noctis", "Doña Luz", "Dr. Máximo Stone", "Dr. Enzo Escobar"]
const ESPECIALIDADES := ["Urgencias", "Pediatría", "Cirugía"]
var racha_puntual := 0
var retrasos := 0
var alarma_puesta := false
var hora_alarma := 6 * 60
var dinero := 200
var comida := 6                 # comidas en la nevera
var cafetera := false           # desayuno completo en 10 min
var zapatos := false            # zapatos deportivos: permiten correr (Shift)
var corriendo := false          # Walter está corriendo en este momento
const PRECIO_ZAPATOS := 180
const VEL_CORRER := 1.6         # multiplica la velocidad al correr
const GASTO_CORRER := 0.15      # energía extra por minuto de juego corriendo
const ENERGETICAS_POR_DIA := 3
var cama_buena := false         # descansa 25 % más
var bicicleta := false          # viaje de 12 min (cansa un poco)
var auto := false               # viaje de 8 min ($10 de gasolina, a veces trancón)
var llanta_pinchada := false    # la bici no sirve hasta repararla
var medio_hoy := ""             # cómo llegó hoy al hospital: "pie" | "bici" | "auto"
var notas_viaje: Array = []     # lo que pasó en el camino (se muestra al llegar)
var mensajes: Array = []        # celular: {de, texto, opciones, leido, respondido}
var semana := {"turnos": 0, "atendidos": 0, "transferidos": 0, "retrasos": 0}
var derivados_semana := 0       # pacientes que Walter derivó por no estar seguro
const LIMITE_DERIVADOS := 4     # con tantos en la semana, Salgado llama a Walter y a Noctis
const PAGO_TURNO := {"Interno": 60, "Residente": 110, "Especialista": 160, "Jefe de servicio": 220, "Director": 300}
const ARRIENDO := 150
var amistad := {}               # nombre del NPC -> 0..10
var favores := {}               # nombre del NPC -> favores que le debe a Walter
var flags := {}                 # marcas de historias y cosas de una vez por día
const AMISTAD_INICIAL := 3

# Banderas del día
var banado_hoy := false
var desayuno_hoy := false
var cenado_hoy := false
var fue_al_hospital := false
var turno_terminado := false
var falto_hoy := false

# Estado de sesión (no se guarda)
var pausado := true              # el reloj solo corre dentro de casa/hospital
var escala_debug := 1.0          # Tab mantiene x10 para pruebas
var punto_entrada := "cama"      # dónde aparece Walter: "cama" | "puerta"
var insumo_cargado := ""
var boost_hasta := -1.0          # bebida energética: camina más rápido hasta esta hora
var respuestas_auto: Array = []  # usado por las pruebas automáticas
var ultimo_resumen := ""         # cómo amaneció Walter (se muestra al despertar)
var auto_dialogo := false        # pruebas: los diálogos no esperan a que se pulse E
var eventos_aleatorios := true   # pruebas: se apaga para que todo sea predecible
var tema: Theme

# Audio
var _musica: AudioStreamPlayer
var _musica_actual := ""
var _sfx: Array = []
var _sfx_i := 0
var _sonidos := {}

var _capa_fundido: CanvasLayer
var _fundido: ColorRect
var _texto_fundido: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	randomize()
	_crear_acciones()
	_crear_tema()
	_crear_fundido()
	_crear_audio()


func _process(delta: float) -> void:
	escala_debug = 10.0 if Input.is_action_pressed("acelerar") else 1.0
	if pausado:
		return
	avanzar(delta * MINUTOS_JUEGO_POR_SEGUNDO * escala_debug)


# --- Reloj y necesidades --------------------------------------------------
func avanzar(mins: float) -> void:
	minutos += mins
	energia -= 0.10 * mins
	hambre -= 0.12 * mins
	higiene -= 0.05 * mins
	if hambre < 25.0:
		energia -= 0.10 * mins     # con hambre se cansa el doble
	if corriendo:
		energia -= GASTO_CORRER * mins   # correr cansa más
	if fue_al_hospital and not turno_terminado:
		estres += (0.045 if minutos >= FIN_TURNO else 0.02) * mins   # trabajar estresa (más de noche)
	_limitar()


## Para acciones con duración (bañarse, desayunar...): adelanta el reloj.
func pasar_tiempo(mins: float) -> void:
	avanzar(mins)


func _limitar() -> void:
	higiene = clampf(higiene, 0.0, 100.0)
	energia = clampf(energia, 0.0, 100.0)
	hambre = clampf(hambre, 0.0, 100.0)
	estres = clampf(estres, 0.0, 100.0)


func hora_texto(m: float = -1.0) -> String:
	if m < 0.0:
		m = minutos
	var total := int(m) % 1440
	var h := total / 60
	var mm := total % 60
	var sufijo := "AM" if h < 12 else "PM"
	var h12 := h % 12
	if h12 == 0:
		h12 = 12
	return "%02d:%02d %s" % [h12, mm, sufijo]


func nombre_dia() -> String:
	return DIAS[(dia - 1) % 7]


func es_manana() -> bool:
	return not turno_terminado and not falto_hoy and not es_fin_de_semana()


func es_fin_de_semana() -> bool:
	return (dia - 1) % 7 >= 5


func es_viernes() -> bool:
	return (dia - 1) % 7 == 4


func huele_mal() -> bool:
	return higiene < 40.0


func huele_muy_mal() -> bool:
	return higiene < 20.0


func bata_sucia() -> bool:
	return turnos_bata >= TURNOS_HASTA_BATA_SUCIA


func velocidad_walter() -> float:
	var v := 72.0
	if energia < 10.0:
		v = 38.0
	elif energia < 30.0:
		v = 52.0
	if estres >= ESTRES_MAXIMO:
		v *= 0.72
	elif estres >= ESTRES_ALTO:
		v *= 0.86
	if minutos < boost_hasta:
		v *= 1.35
	if corriendo:
		v *= VEL_CORRER
	return v


## Puede correr si tiene zapatos deportivos y le queda algo de energía.
func puede_correr() -> bool:
	return zapatos and energia > 5.0


# --- Estrés ----------------------------------------------------------------------
## Suma (o resta, con n negativo) estrés. Devuelve el cambio real.
func sumar_estres(n: float) -> float:
	var antes := estres
	estres = clampf(estres + n, 0.0, 100.0)
	return estres - antes


func estado_estres() -> String:
	if estres >= ESTRES_MAXIMO:
		return "Agotado"
	if estres >= ESTRES_ALTO:
		return "Estresado"
	if estres >= 30.0:
		return "Tenso"
	return "Tranquilo"


## Con mucho estrés, a veces se le caen las cosas de las manos.
func se_le_cae() -> bool:
	return estres >= ESTRES_MAXIMO and not auto_dialogo and randf() < 0.25


## Requisitos de la capacitación: lista de [texto, cumplido].
func requisitos_residente() -> Array:
	return requisitos_de("Residente")


func siguiente_rango() -> String:
	var i := RANGOS.find(rango)
	return RANGOS[i + 1] if i >= 0 and i < RANGOS.size() - 1 else ""


func amigos_del_equipo() -> int:
	return EQUIPO.filter(func(n): return get_amistad(n) >= 5).size()


func requisitos_de(r: String) -> Array:
	var q: Dictionary = REQUISITOS[r]
	var l: Array = [
		["Reputación %d / %d" % [reputacion, q["reputacion"]], reputacion >= q["reputacion"]],
		["Horas de estudio %.1f / %.0f" % [horas_estudio, q["estudio"]], horas_estudio >= q["estudio"]],
		["Turnos trabajados %d / %d" % [dias_trabajados, q["turnos"]], dias_trabajados >= q["turnos"]],
	]
	if q["equipo"] > 0:
		l.append(["Compañeros con amistad 5+: %d / %d" % [amigos_del_equipo(), q["equipo"]], amigos_del_equipo() >= q["equipo"]])
	return l


func puede_ascender() -> bool:
	var sig := siguiente_rango()
	if sig == "":
		return false
	for r in requisitos_de(sig):
		if not r[1]:
			return false
	return true


func puede_ser_residente() -> bool:
	return rango == "Interno" and puede_ascender()


func sumar_reputacion(n: int) -> void:
	reputacion = maxi(reputacion + n, 0)


# --- Relaciones con los NPC --------------------------------------------------------
func get_amistad(nombre: String) -> int:
	return int(amistad.get(nombre, AMISTAD_INICIAL))


## Cambia la amistad. Subir tiene un tope de +2 por persona y por día.
## Devuelve cuánto cambió de verdad.
func cambiar_amistad(nombre: String, d: int) -> int:
	if d > 0:
		var clave := "amistad_hoy_%s_%d" % [nombre, dia]
		var ya: int = int(flags.get(clave, 0))
		d = mini(d, 2 - ya)
		if d <= 0:
			return 0
		flags[clave] = ya + d
	var antes := get_amistad(nombre)
	amistad[nombre] = clampi(antes + d, 0, 10)
	return int(amistad[nombre]) - antes


## Marca algo como hecho hoy; devuelve true solo la primera vez del día.
func una_vez_hoy(clave: String) -> bool:
	var k := "%s_%d" % [clave, dia]
	if flags.has(k):
		return false
	flags[k] = true
	return true


## Como una_vez_hoy, pero sin marcar: dice si todavía no se ha hecho hoy.
func una_vez_hoy_disponible(clave: String) -> bool:
	return not flags.has("%s_%d" % [clave, dia])


func dar_favor(nombre: String, n: int = 1) -> void:
	favores[nombre] = int(favores.get(nombre, 0)) + n


# --- Dormir y nuevo día -----------------------------------------------------
## Devuelve un texto que resume cómo amaneció Walter.
func dormir(desmayado: bool = false) -> String:
	var hora_dormir := minutos
	var con_pijama := ropa == "pijama"
	var desperto_tarde := false
	var despertar: float
	if alarma_puesta and not desmayado:
		despertar = float(hora_alarma)
	else:
		despertar = float(randi_range(7 * 60 + 15, 8 * 60 + 30))
		desperto_tarde = true
	var horas := (despertar + 1440.0 - hora_dormir) / 60.0
	if hora_dormir >= 1440.0:          # se durmió después de medianoche
		horas = (despertar - (hora_dormir - 1440.0)) / 60.0
	horas = clampf(horas, 0.0, 12.0)

	var recuperacion := horas * 12.5
	if not con_pijama:
		recuperacion *= 0.8
	if cama_buena:
		recuperacion *= 1.25
	energia = clampf(energia + recuperacion, 0.0, 100.0)
	hambre = clampf(hambre - horas * 2.0, 0.0, 100.0)
	var antes_estres := estres
	estres = clampf(estres - horas * (3.0 if horas >= 7.0 else 1.5) - (8.0 if es_fin_de_semana() else 0.0), 0.0, 100.0)
	higiene = clampf(higiene - 8.0, 0.0, 100.0)

	dia += 1
	minutos = despertar
	banado_hoy = false
	desayuno_hoy = false
	cenado_hoy = false
	fue_al_hospital = false
	turno_terminado = false
	falto_hoy = false
	alarma_puesta = false
	insumo_cargado = ""
	punto_entrada = "cama"
	var extra := _nuevo_dia()
	guardar()

	var t := "Dormiste %.1f horas." % horas
	if desmayado:
		t = "Te quedaste dormido en cualquier parte. " + t
	if desperto_tarde:
		t += " No sonó ninguna alarma: ¡son las %s!" % hora_texto()
	else:
		t += " Sonó la alarma: %s." % hora_texto()
	if not con_pijama:
		t += " Dormir sin pijama no te dejó descansar bien."
	if antes_estres - estres >= 15.0:
		t += " Despertaste mucho más tranquilo."
	elif estres >= ESTRES_ALTO:
		t += " Todavía te sientes estresado."
	return t + extra


# --- Dinero, semana y mensajes --------------------------------------------------------
func pago_por_turno() -> int:
	return int(PAGO_TURNO.get(rango, 60))


## Cosas que pasan al empezar un día nuevo: arriendo los lunes y mensajes nuevos.
func _nuevo_dia() -> String:
	var t := ""
	medio_hoy = ""
	if (dia - 1) % 7 == 0 and dia > 1:
		dinero -= ARRIENDO
		t += " Se pagó el arriendo de la semana (−$%d)." % ARRIENDO
		if dinero < 0:
			t += " ¡Quedaste en deuda!"
		mensaje("Banco", "Se debitaron $%d del arriendo. Saldo: $%d." % [ARRIENDO, dinero])
	if es_fin_de_semana():
		t += " Hoy es %s: no hay turno." % nombre_dia()
	_mensajes_del_dia()
	return t


func mensaje(de: String, texto: String, opciones: Array = []) -> void:
	mensajes.push_front({"de": de, "texto": texto, "opciones": opciones, "leido": false, "respondido": false})
	if mensajes.size() > 12:
		mensajes.resize(12)


func mensajes_nuevos() -> int:
	return mensajes.filter(func(m): return not m["leido"]).size()


func _mensajes_del_dia() -> void:
	var pool: Array = [
		["Mamá", "¿Estás comiendo bien, mijo? Te quiero mucho.", [
			{"texto": "Sí, mamá, tranquila.", "efecto": ""},
			{"texto": "La verdad, la nevera está vacía…", "efecto": "mama_dinero"}]],
		["Mamá", "¡Mi hijo el doctor! Ya les conté a todas mis amigas.", []],
		["Mamá", "Acuérdate de poner la alarma, que tú eres muy dormilón.", []],
		["Dr. Wilder Noctis", "Walter… ¿tienes algo para dormir? No es para mí. Es para un amigo. El amigo soy yo.", []],
		["Diego Quiroz", "Le dije a Jinu que Sheyla lo invitó a almorzar. ¡Lleva una hora esperando en la cafetería! Jajaja", []],
		["Erina", "¡Buenos días, doctor! Hoy hay sopa de pollo en la cafetería.", []],
	]
	if get_amistad("Lucía") >= 5:
		pool.append(["Lucía", "¡Buen trabajo ayer, doctor! Le guardé un café en la enfermería.", []])
	if flags.get("zac_final", "") == "bien":
		pool.append(["Dr. Zacarías Flores", "¡El café con la oficial Dakota fue increíble! Gracias por el consejo, doctor.", []])
	var m: Array = pool.pick_random()
	mensaje(m[0], m[1], m[2])


# --- Tienda y transporte (los usa el celular) -------------------------------------
const PRECIO_BICI := 350
const PRECIO_AUTO := 2000
const GASOLINA := 10
const REPARAR_LLANTA := 20


## Lo que se puede comprar ahora: [id, nombre, precio, descripción].
func articulos_tienda() -> Array:
	var a: Array = [["mercado", "Mercado de la semana", 90, "6 comidas para la nevera"],
		["domicilio", "Domicilio", 25, "Comer ya (tarda 15 min)"]]
	if not cafetera:
		a.append(["cafetera", "Cafetera", 250, "Desayuno completo en 10 min"])
	if not cama_buena:
		a.append(["cama", "Cama nueva", 400, "Descansas 25 % más"])
	if not zapatos:
		a.append(["zapatos", "Zapatos deportivos", PRECIO_ZAPATOS, "Corres con Shift (gastas más energía)"])
	if not bicicleta:
		a.append(["bicicleta", "Bicicleta", PRECIO_BICI, "Al hospital en 12 min"])
	if not auto:
		a.append(["auto", "Auto usado", PRECIO_AUTO, "Al hospital en 8 min (+gasolina)"])
	if bicicleta and llanta_pinchada:
		a.append(["llanta", "Reparar llanta", REPARAR_LLANTA, "La bici vuelve a funcionar"])
	return a


## Compra un artículo. Devuelve el mensaje para mostrar (vacío si no alcanzó).
func comprar(id: String) -> String:
	var art: Array = []
	for a in articulos_tienda():
		if a[0] == id:
			art = a
	if art.is_empty():
		return ""
	if dinero < int(art[2]):
		sonido("error", 1.0, -8.0)
		return "No te alcanza: tienes $%d." % dinero
	dinero -= int(art[2])
	sonido("exito", 1.2, -10.0)
	match id:
		"mercado":
			comida += 6
			return "Llegó el mercado: la nevera tiene %d comidas." % comida
		"domicilio":
			pasar_tiempo(15)
			hambre = minf(hambre + 45.0, 100.0)
			return "Llegó el domicilio y comiste. (+hambre)"
		"cafetera":
			cafetera = true
			return "¡Cafetera nueva! El desayuno completo ahora tarda 10 minutos."
		"cama":
			cama_buena = true
			return "¡Cama nueva! Ahora descansas mejor."
		"zapatos":
			zapatos = true
			return "¡Zapatos deportivos nuevos! Mantén Shift para correr (cansa más)."
		"bicicleta":
			bicicleta = true
			return "¡Bicicleta nueva! Te espera junto a la cerca del patio."
		"auto":
			auto = true
			return "¡Compraste un auto! Está estacionado frente a tu casa."
		"llanta":
			llanta_pinchada = false
			return "Llanta reparada. La bici está lista."
	return ""


## Medios para ir al hospital: [id, texto, minutos].
func medios_de_viaje() -> Array:
	var m: Array = [["pie", "Caminar (%d min)" % MINUTOS_VIAJE, MINUTOS_VIAJE]]
	if bicicleta and not llanta_pinchada:
		m.append(["bici", "Bicicleta (12 min)", 12])
	if auto and dinero >= GASOLINA:
		m.append(["auto", "Auto (8 min · $%d de gasolina)" % GASOLINA, 8])
	return m


## Hace el viaje al hospital y devuelve las notas del camino.
func viajar(medio: String) -> Array:
	var notas: Array = []
	var mins := MINUTOS_VIAJE
	medio_hoy = medio
	match medio:
		"bici":
			mins = 12
			energia = maxf(energia - 3.0, 0.0)
			if flags.get("calor_dia", -1) == dia:
				higiene = maxf(higiene - 8.0, 0.0)
				notas.append("Llegaste en bici… y sudado por el calor. (−higiene)")
			if randf() < 0.1:
				llanta_pinchada = true
				mins = 25
				notas.append("¡Se pinchó la llanta a mitad de camino! Terminaste caminando. Repárala desde el celular.")
		"auto":
			mins = 8
			dinero -= GASOLINA
			if randf() < 0.2:
				mins = 25
				notas.append("¡Trancón en la avenida! El viaje en auto tardó 25 minutos.")
	pasar_tiempo(mins)
	notas_viaje = notas
	return notas


func clima_de_hoy() -> Array:
	if flags.get("calor_dia", -1) == dia:
		return ["36 °C", "Ola de calor", "Toma mucha agua."]
	var opciones := [["24 °C", "Soleado", "Buen día para ir en bici."], ["21 °C", "Nublado", "Fresco y tranquilo."],
		["19 °C", "Lluvia ligera", "Lleva paraguas."], ["26 °C", "Soleado", "Mucho sol en el parque."]]
	return opciones[(dia * 7 + 3) % opciones.size()]


## Respuestas a mensajes del celular.
## Llamar por el celular (10 min). Hablar con mamá o con Gianna baja el estrés (una vez al día cada una).
func contactos() -> Array:
	var c: Array = ["Mamá"]
	if flags.get("gianna_numero", false):
		c.append("Gianna")
	return c


func llamar(quien: String) -> String:
	if not una_vez_hoy("llamada_" + quien):
		return "Ya hablaste hoy con %s." % quien
	pasar_tiempo(10)
	match quien:
		"Mamá":
			sumar_estres(-8)
			var l: Array = ["¿Estás comiendo bien, mijo? Te oigo cansado. Respira hondo, que tú puedes con todo.",
				"Tu tía Carmenza manda saludos. Y pregunta si ya eres director. Le dije que casi.",
				"Hoy hice el sudado que te gusta. Te guardé un tupper. Ven el fin de semana."]
			if flags.get("gianna_cita", false):
				l = ["¿Y la cita con Gianna? ¡Cuéntame TODO! …¿Cómo que «mamá, estoy trabajando»?"]
			elif flags.get("gianna_domingo", false):
				l = ["¿Gianna sí viene el domingo? Voy a hacer mi lasaña. ¡Ponte la camisa azul!"]
			return "Mamá: «%s» (−estrés)" % l.pick_random()
		"Gianna":
			sumar_estres(-6)
			cambiar_amistad("Gianna", 1)
			var lg: Array = ["¿Doctor? ¡Qué milagro! …No, no estaba esperando su llamada. Bueno, un poquito.",
				"Hoy Doña Luz quemó el arroz y me echó la culpa a mí. ¿Usted me defiende?",
				"¿Ya comió? No me mienta, se le nota en la voz."]
			return "Gianna: «%s» (−estrés, +amistad)" % lg.pick_random()
	return ""


func efecto_mensaje(efecto: String) -> String:
	match efecto:
		"mama_dinero":
			if una_vez_hoy("mama_dinero") and not flags.has("mama_dio_dinero_semana_%d" % ((dia - 1) / 7)):
				flags["mama_dio_dinero_semana_%d" % ((dia - 1) / 7)] = true
				dinero += 50
				return "Mamá: «¡Ay, mijo! Te mandé $50 para mercado. Come bien»."
			return "Mamá: «Ya te mandé esta semana, mijo. Administra bien»."
	return ""


## Evaluación del viernes: nota, comentario de Salgado, bono y sueldo.
func evaluacion_semanal() -> Array:
	var s := semana
	var puntaje: int = int(s["atendidos"]) * 2 - int(s["transferidos"]) * 3 - int(s["retrasos"]) * 4 - derivados_semana * 2
	var nota := "Debe mejorar"
	var bono_rep := 0
	if puntaje >= 30:
		nota = "Excelente"
		bono_rep = 6
	elif puntaje >= 15:
		nota = "Bien"
		bono_rep = 3
	elif puntaje < 0:
		nota = "Mal"
		bono_rep = -5
	sumar_reputacion(bono_rep)
	var sueldo: int = int(s["turnos"]) * pago_por_turno()
	dinero += sueldo
	var lineas := ["Pinkman, es viernes: hora de su evaluación semanal.",
		"Turnos: %d · Atendidos: %d · Transferidos: %d · Derivados: %d · Retrasos: %d." % [s["turnos"], s["atendidos"], s["transferidos"], derivados_semana, s["retrasos"]],
		"Nota de la semana: %s. (%+d reputación)" % [nota, bono_rep],
		"Su sueldo de la semana: $%d. Ya está en su cuenta." % sueldo]
	match nota:
		"Excelente": lineas.append("Así se trabaja en Pillbox. Estoy orgulloso.")
		"Bien": lineas.append("Buen trabajo. Puede dar más.")
		"Mal": lineas.append("Esto no puede repetirse. La próxima semana lo quiero puntual y atento.")
		_: lineas.append("Hay cosas por mejorar. Confío en usted.")
	mensaje("Banco", "Pago de nómina: +$%d. Saldo: $%d." % [sueldo, dinero])
	semana = {"turnos": 0, "atendidos": 0, "transferidos": 0, "retrasos": 0}
	derivados_semana = 0
	derivados_semana = 0
	return lineas


# --- Llegada y salida del hospital --------------------------------------------
## Devuelve la lista de comentarios al llegar (retraso, pijama, olor...).
func llegar_al_hospital() -> Array:
	fue_al_hospital = true
	var notas: Array = []
	if minutos > INICIO_TURNO:
		var tarde := int(minutos - INICIO_TURNO)
		retrasos += 1
		semana["retrasos"] += 1
		racha_puntual = 0
		var castigo := 5 if tarde <= 30 else 10
		sumar_reputacion(-castigo)
		notas.append("Dr. Salgado: «Pinkman, llegó %d minutos tarde. El turno empieza a las 7:30». (−%d reputación)" % [tarde, castigo])
	else:
		racha_puntual += 1
		if racha_puntual % 5 == 0:
			sumar_reputacion(3)
			notas.append("Dr. Salgado: «%d días seguidos puntual. Así me gusta». (+3 reputación)" % racha_puntual)
	if ropa == "pijama":
		sumar_reputacion(-3)
		notas.append("Lucía: «¡Doctor, vino en pijama!». En el vestidor (2.ª puerta del pasillo) hay batas. (−3 reputación)")
	elif bata_sucia():
		sumar_reputacion(-1)
		notas.append("Lucía: «Esa bata ya pide lavadora, doctor». (−1 reputación)")
	if huele_muy_mal():
		sumar_reputacion(-2)
		notas.append("Lucía se tapa la nariz: «Doctor… ¿se bañó hoy?». (−2 reputación)")
	return notas


func terminar_turno() -> void:
	turno_terminado = true
	dias_trabajados += 1
	semana["turnos"] += 1
	if ropa == "uniforme":
		turnos_bata += 1


func faltar_al_turno() -> void:
	falto_hoy = true
	racha_puntual = 0
	sumar_reputacion(-15)


# --- Partida: nueva, guardar, cargar ------------------------------------------------
func nueva_partida() -> void:
	dia = 1
	minutos = 6.0 * 60.0
	higiene = 70.0
	energia = 80.0
	hambre = 55.0
	estres = 10.0
	ropa = "pijama"
	turnos_bata = 0
	reputacion = 0
	rango = "Interno"
	racha_puntual = 0
	retrasos = 0
	alarma_puesta = false
	hora_alarma = 6 * 60
	banado_hoy = false
	desayuno_hoy = false
	cenado_hoy = false
	fue_al_hospital = false
	turno_terminado = false
	falto_hoy = false
	insumo_cargado = ""
	punto_entrada = "cama"
	ultimo_resumen = ""
	amistad = {}
	favores = {}
	flags = {}
	especialidad = ""
	horas_estudio = 0.0
	dias_trabajados = 0
	dinero = 200
	comida = 6
	cafetera = false
	cama_buena = false
	bicicleta = false
	zapatos = false
	corriendo = false
	auto = false
	llanta_pinchada = false
	medio_hoy = ""
	mensajes = [{"de": "Mamá", "texto": "¡Mucha suerte en tu primer día, mijo! Estoy muy orgullosa de ti.", "opciones": [], "leido": false, "respondido": false}]
	semana = {"turnos": 0, "atendidos": 0, "transferidos": 0, "retrasos": 0}
	derivados_semana = 0


## Hay partida si el archivo existe y es un JSON válido (un archivo dañado no habilita «Continuar»).
func hay_partida_guardada() -> bool:
	return not _leer_guardado().is_empty()


## Lee user://partida.json sin dejar errores en el Debugger: si no existe o está dañado, devuelve {}.
func _leer_guardado() -> Dictionary:
	if not FileAccess.file_exists(RUTA_GUARDADO):
		return {}
	var f := FileAccess.open(RUTA_GUARDADO, FileAccess.READ)
	if f == null:
		return {}
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return {}
	return json.data


## Empieza una partida nueva desde el inicio de un capítulo (rango). El capítulo 1 es una partida normal;
## los demás arrancan con los requisitos del rango ya cumplidos y el equipo necesario.
func empezar_capitulo(r: String) -> void:
	nueva_partida()
	var i := RANGOS.find(r)
	if i <= 0:
		return
	var q: Dictionary = REQUISITOS[r]
	rango = r
	especialidad = ESPECIALIDADES[0]
	reputacion = int(q["reputacion"])
	horas_estudio = float(q["estudio"])
	dias_trabajados = int(q["turnos"])
	dia = dias_trabajados + 1
	dinero += 150 * i
	for n in EQUIPO.slice(0, int(q["equipo"])):
		amistad[n] = 5
	flags["capitulo_inicial"] = r


func guardar() -> void:
	Menus.desbloquear_capitulo(rango)
	var datos := {
		"dia": dia, "minutos": minutos, "higiene": higiene, "energia": energia,
		"hambre": hambre, "estres": estres, "ropa": ropa, "turnos_bata": turnos_bata,
		"reputacion": reputacion, "rango": rango, "racha_puntual": racha_puntual,
		"retrasos": retrasos, "hora_alarma": hora_alarma,
		"amistad": amistad, "favores": favores, "flags": _flags_persistentes(),
		"especialidad": especialidad, "horas_estudio": horas_estudio, "dias_trabajados": dias_trabajados,
		"dinero": dinero, "comida": comida, "cafetera": cafetera, "cama_buena": cama_buena,
		"bicicleta": bicicleta, "zapatos": zapatos, "auto": auto, "llanta_pinchada": llanta_pinchada,
		"mensajes": mensajes, "semana": semana, "derivados_semana": derivados_semana,
	}
	var f := FileAccess.open(RUTA_GUARDADO, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(datos, "\t"))


## Solo se guardan las marcas de historia (las de «hoy» no hacen falta).
func _flags_persistentes() -> Dictionary:
	var f := {}
	var diaria := RegEx.create_from_string("_\\d+$")
	for k in flags:
		if diaria.search(str(k)) == null:
			f[k] = flags[k]
	return f


func cargar() -> bool:
	var datos := _leer_guardado()
	if datos.is_empty():
		return false
	nueva_partida()
	dia = int(datos.get("dia", 1))
	minutos = float(datos.get("minutos", 360.0))
	higiene = float(datos.get("higiene", 70.0))
	energia = float(datos.get("energia", 80.0))
	hambre = float(datos.get("hambre", 55.0))
	estres = float(datos.get("estres", 10.0))
	ropa = str(datos.get("ropa", "pijama"))
	turnos_bata = int(datos.get("turnos_bata", 0))
	reputacion = int(datos.get("reputacion", 0))
	rango = str(datos.get("rango", "Interno"))
	racha_puntual = int(datos.get("racha_puntual", 0))
	retrasos = int(datos.get("retrasos", 0))
	hora_alarma = int(datos.get("hora_alarma", 360))
	especialidad = str(datos.get("especialidad", ""))
	dinero = int(datos.get("dinero", 200))
	comida = int(datos.get("comida", 6))
	cafetera = bool(datos.get("cafetera", false))
	cama_buena = bool(datos.get("cama_buena", false))
	bicicleta = bool(datos.get("bicicleta", false))
	zapatos = bool(datos.get("zapatos", false))
	auto = bool(datos.get("auto", false))
	llanta_pinchada = bool(datos.get("llanta_pinchada", false))
	mensajes = datos.get("mensajes", [])
	semana = datos.get("semana", semana)
	derivados_semana = int(datos.get("derivados_semana", 0))
	horas_estudio = float(datos.get("horas_estudio", 0.0))
	dias_trabajados = int(datos.get("dias_trabajados", 0))
	amistad = datos.get("amistad", {})
	favores = datos.get("favores", {})
	flags = datos.get("flags", {})
	return true


# --- Música y sonidos -------------------------------------------------------------
func _crear_audio() -> void:
	Menus.asegurar_buses()
	_musica = AudioStreamPlayer.new()
	_musica.volume_db = -9.0
	_musica.bus = "Musica"
	add_child(_musica)
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx.append(p)
	Menus.cargar_ajustes()


func _stream(nombre: String) -> AudioStream:
	if not _sonidos.has(nombre):
		_sonidos[nombre] = load("res://audio/%s.wav" % nombre)
	return _sonidos[nombre]


## Cambia la música con un fundido corto: "casa", "hospital" o "" para silencio.
func musica(nombre: String) -> void:
	if nombre == _musica_actual:
		return
	_musica_actual = nombre
	var tw := create_tween()
	if _musica.playing:
		tw.tween_property(_musica, "volume_db", -40.0, 0.6)
	tw.tween_callback(func():
		if nombre == "":
			_musica.stop()
			return
		var st: AudioStreamWAV = _stream("musica_" + nombre)
		st.loop_mode = AudioStreamWAV.LOOP_FORWARD
		st.loop_begin = 0
		st.loop_end = int(st.get_length() * st.mix_rate)
		_musica.stream = st
		_musica.volume_db = -40.0
		_musica.play())
	if nombre != "":
		tw.tween_property(_musica, "volume_db", -9.0, 0.8)


func sonido(nombre: String, tono: float = 1.0, vol_db: float = -6.0) -> void:
	var p: AudioStreamPlayer = _sfx[_sfx_i]
	_sfx_i = (_sfx_i + 1) % _sfx.size()
	p.stream = _stream(nombre)
	p.pitch_scale = tono
	p.volume_db = vol_db
	p.play()


## Sonidito de voz (estilo retro) al escribir diálogos.
func blip(tono: float) -> void:
	sonido("blip", tono * randf_range(0.96, 1.04), -12.0)


# --- Escenas y fundidos -----------------------------------------------------------
func ir_a(ruta: String, texto: String = "") -> void:
	pausado = true
	await fundir(1.0, texto)
	get_tree().change_scene_to_file(ruta)
	await get_tree().process_frame
	await get_tree().process_frame
	await fundir(0.0)


## Fundido a negro (destino 1.0) o desde negro (destino 0.0), con texto opcional.
func fundir(destino: float, texto: String = "") -> void:
	_texto_fundido.text = texto
	var tw := create_tween()
	tw.tween_property(_fundido, "color:a", destino, 0.45)
	await tw.finished
	if destino >= 1.0 and texto != "":
		await get_tree().create_timer(1.1).timeout


## Fundido corto para acciones con duración («15 minutos después…»).
func fundido_accion(texto: String) -> void:
	await fundir(1.0, texto)
	await fundir(0.0)


func _crear_fundido() -> void:
	_capa_fundido = CanvasLayer.new()
	_capa_fundido.layer = 100
	add_child(_capa_fundido)
	_fundido = ColorRect.new()
	_fundido.color = Color(0, 0, 0, 0)
	_fundido.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fundido.set_anchors_preset(Control.PRESET_FULL_RECT)
	_capa_fundido.add_child(_fundido)
	_texto_fundido = Label.new()
	_texto_fundido.theme = tema
	_texto_fundido.add_theme_font_size_override("font_size", 12)
	_texto_fundido.set_anchors_preset(Control.PRESET_FULL_RECT)
	_texto_fundido.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto_fundido.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texto_fundido.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fundido.add_child(_texto_fundido)


func _crear_tema() -> void:
	tema = Theme.new()
	tema.default_font_size = 8


func _crear_acciones() -> void:
	var mapa := {
		"arriba": [KEY_W, KEY_UP], "abajo": [KEY_S, KEY_DOWN],
		"izquierda": [KEY_A, KEY_LEFT], "derecha": [KEY_D, KEY_RIGHT],
		"interactuar": [KEY_E, KEY_SPACE], "acelerar": [KEY_TAB], "celular": [KEY_C],
		"correr": [KEY_SHIFT], "pausa": [KEY_ESCAPE, KEY_P],
	}
	for accion in mapa:
		if not InputMap.has_action(accion):
			InputMap.add_action(accion)
		for tecla in mapa[accion]:
			var ev := InputEventKey.new()
			ev.physical_keycode = tecla
			InputMap.action_add_event(accion, ev)
