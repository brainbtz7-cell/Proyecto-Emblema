extends SceneTree
## Duelo real reproducible, sin escenas ni partidas. Argumentos: JSON de salida, muestras por caso.
var reglas: ReglasDeCombate=preload("res://nucleo/combate/reglas_especialista.tres")
var rng:=RandomNumberGenerator.new()

func _initialize() -> void:call_deferred("correr")

func correr() -> void:
	var args:=OS.get_cmdline_user_args()
	var muestras:=int(args[1]) if args.size()>1 else 1000
	var base:=reglas.leer()
	var enemigos: Dictionary={"Uscita":base.enemy}
	for nombre in ["asaltante","escarion","krabchio","desgarracarnes"]:enemigos[nombre]=load("res://nucleo/combate/%s_prueba.tres"%nombre).crear()
	var informe: Array=[]
	var variantes: Array=["especialista","barbaro","muro","asedio","duelista"]
	if args.size()>2:variantes=Array(args[2].split(","))
	for id: String in variantes:
		for nivel in [2,3]:
			for nombre: String in enemigos:
				for estrategia in (["basicos","nucleo","cerrada"] if id=="duelista" else ["basicos","nucleo"]):
					var duraciones: Array[int]=[]
					var derrotas:=0
					for muestra in muestras:
						rng.seed=muestra+31000
						var datos:=base.duplicate(true)
						var estilo: EstiloDelGuerrero=EstiloDelPicaro.new() if id=="duelista" else EstiloDelClerigo.new(id) if id in ["muro","asedio"] else EstiloDelGuerrero.new(id)
						if estilo is EstiloDelClerigo:
							estilo.elegir_activa(("guardia_baluarte" if estrategia=="nucleo" else "quebrantaguardia") if id=="muro" else "descarga_asedio",2,nivel)
							if nivel>=3:estilo.elegir_pasiva(("guardia_paciente" if estrategia=="nucleo" else "peso_maza") if id=="muro" else "vampirismo_resonante",nivel)
						elif id!="duelista":
							estilo.elegir_tecnica("punta_palanca" if id=="especialista" else "rompeguardia")
							if nivel>=3:estilo.elegir_pasiva("linea_inmovil" if id=="especialista" else "furia_ascendente",nivel)
						estilo.aplicar_al_duelo(datos,nivel)
						datos.player.hpInitial=datos.player.hpMax
						datos.enemy=enemigos[nombre].duplicate(true)
						var m:=MotorDeCombate.new(reglas,datos,func(caras: int) -> int:return rng.randi_range(1,caras))
						while not m.terminado() and m.jugador.turno<=30:
							if m.fase==MotorDeCombate.Fase.JUGADOR:accion(m,id,estrategia)
							elif m.fase==MotorDeCombate.Fase.RIVAL:m.responder()
							else:m.avanzar()
						duraciones.append(m.jugador.turno)
						if m.fase!=MotorDeCombate.Fase.VICTORIA:derrotas+=1
					var suma:=0
					for n: int in duraciones:suma+=n
					duraciones.sort()
					var inferior: bool=nivel>int(enemigos[nombre].level)
					var limite:=3 if inferior else 5
					var dentro:=0
					for n: int in duraciones:
						if n<=limite:dentro+=1
					var fila:={"variante":id,"nivel":nivel,"rival":nombre,"nivel_rival":enemigos[nombre].level,"estrategia":estrategia,"relacion":"inferior" if inferior else "mismo","objetivo":limite,"muestras":muestras,"media":snappedf(float(suma)/muestras,.01),"p90":duraciones[floori(muestras*.9)],"dentro_objetivo":float(dentro)*100/muestras,"derrotas":derrotas}
					informe.append(fila)
					print(JSON.stringify(fila))
	if not args.is_empty():
		var archivo:=FileAccess.open(args[0],FileAccess.WRITE)
		archivo.store_string(JSON.stringify(informe,"\t"))
	quit()

func accion(m: MotorDeCombate, id: String, estrategia: String) -> void:
	if id=="duelista" and m.jugador.turno==1:
		if estrategia=="cerrada":m.cambiar_guardia_duelo("cerrada")
		if estrategia!="basicos":
			m.usar(1)
			return
	if estrategia=="nucleo":
		if id in ["asedio","muro"] and m.jugador.turno==1 and m.puede_usar(1):
			m.usar(1)
			return
		if id=="asedio" and m.puede_usar(2):
			m.usar(2)
			return
		if id in ["especialista","barbaro"]:
			if m.puede_usar(1):
				m.usar(1)
				return
			if m.puede_usar(2):
				m.usar(2)
				return
	if m.puede_atacar():m.atacar()
	elif m.puede_usar(2):m.usar(2)
	else:m.cubrirse()
