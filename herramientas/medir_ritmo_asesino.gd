extends SceneTree
## Matriz de todas las elecciones implementadas frente a perfiles actuales, no enemigos inventados.
var reglas: ReglasDeCombate=preload("res://nucleo/combate/reglas_especialista.tres")
var rng:=RandomNumberGenerator.new()
func _initialize() -> void:call_deferred("correr")
func correr() -> void:
	var argumentos:=OS.get_cmdline_user_args()
	var muestras:=int(argumentos[1]) if argumentos.size()>1 else 200
	var base:=reglas.leer();var kit: KitAsesino=preload("res://nucleo/combate/kit_asesino_prueba.tres")
	var enemigos: Dictionary={"Uscita":base.enemy}
	for id in ["asaltante","escarion","krabchio","desgarracarnes"]:enemigos[id]=load("res://nucleo/combate/%s_prueba.tres"%id).crear()
	var informe: Array=[]
	for nivel in [2,3,4]:
		for tecnica: String in kit.activas()[2]:
			for pasiva: String in (kit.pasivas() if nivel>=3 else [""]):
				for avanzada: String in (kit.activas()[4] if nivel>=4 else [""]):
					for nombre: String in enemigos:
						var duraciones: Array[int]=[];var derrotas:=0;var dentro:=0;var suma:=0
						var inferior: bool=nivel>int(enemigos[nombre].level)
						var limite:=3 if inferior else 5
						for semilla in muestras:
							rng.seed=semilla+41000
							var datos:=base.duplicate(true)
							var estilo:=EstiloDelPicaro.new("asesino")
							estilo.elegir_activa(tecnica,2,nivel);estilo.elegir_pasiva(pasiva,nivel);estilo.elegir_activa(avanzada,4,nivel)
							estilo.aplicar_al_duelo(datos,nivel);datos.player.hpInitial=datos.player.hpMax
							datos.enemy=enemigos[nombre].duplicate(true)
							var m:=MotorDeCombate.new(reglas,datos,func(caras: int) -> int:return rng.randi_range(1,caras))
							while not m.terminado() and m.jugador.turno<20:
								if m.fase==MotorDeCombate.Fase.JUGADOR:
									if m.puede_usar(1):m.usar(1)
									if m.puede_usar(3):m.usar(3)
									elif m.puede_usar(2):m.usar(2)
									else:m.atacar()
								elif m.fase==MotorDeCombate.Fase.RIVAL:m.responder()
								else:m.avanzar()
							duraciones.append(m.jugador.turno);suma+=m.jugador.turno
							if m.jugador.turno<=limite:dentro+=1
							if m.fase!=MotorDeCombate.Fase.VICTORIA:derrotas+=1
						duraciones.sort()
						var fila:={"nivel":nivel,"tecnica":tecnica,"pasiva":pasiva,"avanzada":avanzada,"rival":nombre,"nivel_rival":enemigos[nombre].level,"relacion":"inferior" if inferior else "mismo","muestras":muestras,"objetivo":limite,"media":snappedf(float(suma)/muestras,.01),"p90":duraciones[floori(muestras*.9)],"dentro_objetivo":float(dentro)*100/muestras,"derrotas":derrotas}
						informe.append(fila);print(JSON.stringify(fila))
	if not argumentos.is_empty():
		var archivo:=FileAccess.open(argumentos[0],FileAccess.WRITE);archivo.store_string(JSON.stringify(informe,"\t"))
	quit()
