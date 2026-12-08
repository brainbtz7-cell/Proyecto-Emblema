extends SceneTree
## Simulación del motor real. No abre escenas ni toca una partida.
var reglas: ReglasDeCombate = preload("res://nucleo/combate/reglas_especialista.tres")
var rng := RandomNumberGenerator.new()
const MUESTRAS := 1000

func _initialize() -> void:call_deferred("correr")

func correr() -> void:
	var informe: Array = []
	var base := reglas.leer()
	var enemigos: Dictionary = {"Uscita":base.enemy}
	var kit_actual: KitMuro = preload("res://nucleo/combate/kit_muro_prueba.tres")
	for nombre: String in ["asaltante","escarion","krabchio","desgarracarnes"]:
		enemigos[nombre]=load("res://nucleo/combate/%s_prueba.tres"%nombre).crear()
	for candidato in [
		{"id":"ajuste_actual","caras":kit_actual.caras_maza,"fijo":kit_actual.dano_fijo_maza,"precision":kit_actual.precision_maza,"base_represalia":kit_actual.base_descarga},
	]:
		for nivel in [2,3]:
			for nombre in ["Uscita","asaltante","escarion","krabchio","desgarracarnes"]:
				for estrategia in ["ofensiva","represalia","escudo","rebote"]:
					var turnos := 0
					var largas := 0
					var derrotas := 0
					var distribucion: Array[int] = []
					for muestra in MUESTRAS:
						rng.seed = muestra+10000
						var datos := base.duplicate(true)
						var estilo := EstiloDelClerigo.new()
						estilo.kit = estilo.kit.duplicate()
						estilo.kit.caras_maza = candidato.caras
						estilo.kit.dano_fijo_maza = candidato.fijo
						estilo.kit.precision_maza = candidato.precision
						estilo.elegir_activa("guardia_baluarte" if estrategia=="escudo" else "rebote_escudo" if estrategia=="rebote" else "quebrantaguardia",2,nivel)
						if nivel>=3:estilo.elegir_pasiva("guardia_paciente",nivel)
						estilo.aplicar_al_duelo(datos,nivel)
						datos.player.hpInitial=datos.player.hpMax
						datos.enemy=enemigos[nombre].duplicate(true)
						var m := MotorDeCombate.new(reglas,datos,func(caras: int) -> int:return rng.randi_range(1,caras))
						m.jugador.muro.kit = estilo.kit
						# Parámetro de ensayo usado por la descarga, sin alterar los recursos compartidos.
						m.jugador.muro.kit.base_descarga = candidato.base_represalia
						while not m.terminado() and m.jugador.turno<=30:
							if m.fase==MotorDeCombate.Fase.JUGADOR:
								if estrategia!="ofensiva" and m.jugador.turno==1:m.usar(1)
								elif m.puede_atacar():m.atacar()
								elif m.puede_usar(2):m.usar(2)
								else:m.cubrirse()
							elif m.fase==MotorDeCombate.Fase.RIVAL:m.responder()
							else:m.avanzar()
						var duracion := m.jugador.turno
						turnos += duracion
						distribucion.append(duracion)
						if duracion>5:largas+=1
						if m.fase!=MotorDeCombate.Fase.VICTORIA:derrotas+=1
					distribucion.sort()
					var fila := {"candidato":candidato.id,"nivel":nivel,"rival":nombre,"estrategia":estrategia,"media":snappedf(float(turnos)/MUESTRAS,.01),"hasta_cinco":100-float(largas)*100/MUESTRAS,"p90":distribucion[int(MUESTRAS*.9)],"derrotas":derrotas}
					informe.append(fila)
					print(JSON.stringify(fila))
	var argumentos := OS.get_cmdline_user_args()
	if not argumentos.is_empty():
		var archivo := FileAccess.open(argumentos[0],FileAccess.WRITE)
		archivo.store_string(JSON.stringify(informe,"\t"))
	quit()
