extends SceneTree
const BANCO := preload("res://herramientas/banco_balance_acto_1.gd")
var resultados: Array[Dictionary]=[]

func _initialize() -> void:correr.call_deferred()

func resolver(m: MotorDeCombate,piedad := false) -> void:
	var pasos := 0
	while not m.terminado() and m.jugador.turno<31 and pasos<240:
		pasos+=1
		match m.fase:
			MotorDeCombate.Fase.JUGADOR:
				if piedad:
					if m.puede_retirar_anclaje():m.retirar_anclaje()
					else:m.cubrirse()
				elif m.puede_usar(1):m.usar(1)
				elif m.puede_atacar():m.atacar()
				elif m.puede_despejar():m.despejar_obstaculo()
				else:m.cubrirse()
			MotorDeCombate.Fase.RIVAL:m.responder()
			MotorDeCombate.Fase.RESOLVIENDO:m.avanzar()

func medir(nivel: int,nombre: String,vinculo: bool,muestras: int,piedad := false) -> void:
	var ficha: FichaRival=null if nombre=="uscita" else load("res://nucleo/combate/%s_prueba.tres"%nombre)
	var duraciones: Array[int]=[]
	var cumple := 0
	var acierto := 0.0
	for semilla in muestras:
		var e := EstiloDelExplorador.new()
		if vinculo:
			e.cacerias.avistar("uscita")
			e.cacerias.registrar_victoria("uscita",2,"uscita_especial_bajios")
		var m: MotorDeCombate=BANCO.crear_para_estilo(e,nivel,ficha,93000+semilla,1 if nivel==2 else 4)
		acierto=m.probabilidad_acierto()
		resolver(m,piedad)
		if m.fase==MotorDeCombate.Fase.VICTORIA:
			var turnos: int=m.encuentro.rondas if m.encuentro!=null else m.jugador.turno
			duraciones.append(turnos)
			if turnos<=(15 if nombre=="serrabeak" else 3 if nivel>int(m.rival.datos.level) else 5):cumple+=1
	duraciones.sort()
	var victorias := duraciones.size()
	var fila := {"nivel":nivel,"especie":nombre,"vinculo":vinculo,"piedad":piedad,"muestras":muestras,"victorias":victorias,"acierto":acierto,"dentro_objetivo":100.0*cumple/muestras,"mediana":duraciones[victorias/2] if victorias>0 else -1,"p90":duraciones[mini(victorias-1,floori(victorias*.9))] if victorias>0 else -1}
	resultados.append(fila)
	print(JSON.stringify(fila))

func correr() -> void:
	var argumentos := OS.get_cmdline_user_args()
	var muestras := int(argumentos[1]) if argumentos.size()>1 else 100
	for vinculo in [false,true]:
		for nivel in [2,3]:
			for nombre in ["uscita","uscita_especial","escarion","krabchio","asaltante","desgarracarnes"]:medir(nivel,nombre,vinculo,muestras)
	medir(3,"serrabeak",true,muestras)
	medir(3,"serrabeak",true,muestras,true)
	if not argumentos.is_empty():
		var salida := FileAccess.open(argumentos[0],FileAccess.WRITE)
		salida.store_string(JSON.stringify(resultados,"  "))
	print("BALANCE_DOMADOR_FINAL: ",resultados.size()," casos de ",muestras," semillas")
	quit()
