extends SceneTree
const REGLAS := preload("res://nucleo/combate/reglas_especialista.tres")
var resultados: Array[Dictionary]=[]
func _initialize() -> void:correr.call_deferred()
func crear(id: String,semilla: int) -> MotorDeCombate:
	var d := REGLAS.leer()
	var estilo: EstiloDelGuerrero=EstiloDelClerigo.new(id) if id in ["muro","asedio"] else EstiloDelPicaro.new(id) if id in ["duelista","asesino"] else EstiloDelGuerrero.new(id)
	if estilo is EstiloConHitos:
		estilo.elegir_activa("descarga_asedio" if id=="asedio" else "quebrantaguardia" if id=="muro" else "toque_letal" if id=="asesino" else "parry",2,3)
	else:
		estilo.elegir_tecnica("punta_palanca" if id=="especialista" else "furia_encadenada")
		estilo.elegir_pasiva("presion_de_palanca" if id=="especialista" else "furia_ascendente",3)
	estilo.aplicar_al_duelo(d,3)
	d.player.hpInitial=d.player.hpMax
	d.player.armor=[]
	for slot in ["head","body","arms","tail"]:d.player.armor.append({"id":slot,"slot":slot,"defense":1})
	d.enemy=preload("res://nucleo/combate/serrabeak_prueba.tres").crear()
	var azar := RandomNumberGenerator.new()
	azar.seed=semilla
	return MotorDeCombate.new(REGLAS,d,func(caras: int) -> int:return azar.randi_range(1,caras))
func actuar(m: MotorDeCombate,pacifica: bool) -> void:
	if pacifica and m.puede_retirar_anclaje():m.retirar_anclaje();return
	if pacifica:
		m.cubrirse()
		return
	for casilla in [2,3]:
		var h := m.jugador.habilidad(casilla)
		if h.get("actionType","")=="heal" and m.jugador.pv<int(m.jugador.datos.hpMax)*.5 and m.puede_usar(casilla):m.usar(casilla);return
	if m.jugador.asesino!=null and m.puede_preparar(1):m.preparar(1)
	if m.jugador.muro!=null and m.puede_usar(1):m.usar(1);return
	for casilla in [1,2,3]:
		var h := m.jugador.habilidad(casilla)
		if h.get("actionType","") in ["attack","preparation","main"] and m.puede_usar(casilla):
			m.usar(casilla)
			if m.fase!=MotorDeCombate.Fase.JUGADOR:return
	if m.puede_atacar():m.atacar()
	elif m.puede_despejar():m.despejar_obstaculo()
	else:m.cubrirse()
func correr() -> void:
	for id in ["especialista","barbaro","muro","asedio","duelista","asesino"]:
		for pacifica in [false,true]:
			var ganadas:=0
			var rondas: Array[int]=[]
			for semilla in range(1,101):
				var m := crear(id,semilla)
				var intentos:=0
				while not m.terminado() and intentos<90:
					intentos+=1
					match m.fase:
						MotorDeCombate.Fase.JUGADOR:actuar(m,pacifica)
						MotorDeCombate.Fase.RIVAL:m.responder()
						MotorDeCombate.Fase.RESOLVIENDO:m.avanzar()
				if m.fase==MotorDeCombate.Fase.VICTORIA:
					ganadas+=1
					rondas.append(m.encuentro.rondas)
			rondas.sort()
			var resultado := {"estilo":id,"pacifica":pacifica,"muestras":100,"victorias":ganadas,"mediana_rondas":rondas[rondas.size()/2] if not rondas.is_empty() else -1,"min":rondas[0] if not rondas.is_empty() else -1,"max":rondas.back() if not rondas.is_empty() else -1}
			resultados.append(resultado)
			print(JSON.stringify(resultado))
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		var f := FileAccess.open(args[0],FileAccess.WRITE)
		f.store_string(JSON.stringify(resultados,"  "))
	quit()
