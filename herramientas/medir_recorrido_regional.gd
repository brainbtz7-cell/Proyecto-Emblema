extends "res://herramientas/medir_ritmo_clases.gd"
## Desgaste entre descansos; no reinicia vida entre los rivales de una misma tanda.
func correr() -> void:
	var base:=reglas.leer()
	var argumentos:=OS.get_cmdline_user_args()
	var muestras:=int(argumentos[1]) if argumentos.size()>1 else 200
	var informe: Array=[]
	var variantes: Array[String]=["especialista","barbaro","muro","asedio","duelista","asesino"]
	if argumentos.size()>2:variantes.assign(argumentos[2].split(","))
	var conjuntos := {"pesca_7_uscita":["Uscita","Uscita","Uscita","Uscita","Uscita","Uscita","Uscita"],"reconocimiento_7":["asaltante","asaltante","asaltante","asaltante","asaltante","asaltante","asaltante"],"emboscada_3":["asaltante","asaltante","asaltante"],"cayo_7":["krabchio","krabchio","krabchio","krabchio","krabchio","krabchio","krabchio"],"canteras_5":["desgarracarnes","desgarracarnes","desgarracarnes","desgarracarnes","desgarracarnes"]}
	for id: String in variantes:
		print("MIDIENDO_RECORRIDO: ",id)
		for nivel in [2,3]:
			for tanda: String in conjuntos:
				var vencidos:=0
				var total_turnos:=0
				var dentro:=0
				var combates:=0
				var curativos:=0
				for semilla in muestras:
					rng.seed=81000+semilla
					var plantilla:=base.duplicate(true)
					var estilo: EstiloDelGuerrero=EstiloDelPicaro.new(id) if id in ["duelista","asesino"] else EstiloDelClerigo.new(id) if id in ["muro","asedio"] else EstiloDelGuerrero.new(id)
					if id=="asesino":estilo.elegir_activa("filo_envenenado",2,nivel)
					elif id in ["muro","asedio"]:estilo.elegir_activa("quebrantaguardia" if id=="muro" else "descarga_asedio",2,nivel)
					elif id in ["especialista","barbaro"]:estilo.elegir_tecnica("punta_palanca" if id=="especialista" else "rompeguardia")
					estilo.aplicar_al_duelo(plantilla,nivel)
					var vida: int=plantilla.player.hpMax
					var restantes:=2
					for enemigo: String in conjuntos[tanda]:
						var datos:=plantilla.duplicate(true)
						datos.player.hpInitial=vida
						datos.enemy=base.enemy.duplicate(true) if enemigo=="Uscita" else load("res://nucleo/combate/%s_prueba.tres"%enemigo).crear()
						var m:=MotorDeCombate.new(reglas,datos,func(caras: int) -> int:return rng.randi_range(1,caras))
						while not m.terminado() and m.jugador.turno<=30:
							if m.fase==MotorDeCombate.Fase.JUGADOR:
								if id=="asesino":
									if m.puede_usar(1):m.usar(1)
									if m.puede_usar(2):m.usar(2)
									else:m.atacar()
								else:accion(m,id,"nucleo")
							elif m.fase==MotorDeCombate.Fase.RIVAL:m.responder()
							else:m.avanzar()
						combates+=1
						total_turnos+=m.jugador.turno
						var limite:=3 if nivel>int(datos.enemy.level) else 5
						if m.jugador.turno<=limite:dentro+=1
						vida=m.jugador.pv
						if m.fase!=MotorDeCombate.Fase.VICTORIA:break
						# En la emboscada no hay acciones entre combates, como en la aventura.
						if tanda!="emboscada_3" and restantes>0 and vida<int(plantilla.player.hpMax*.5):
							vida=mini(vida+6,int(plantilla.player.hpMax))
							restantes-=1
							curativos+=1
					if vida<=0:vencidos+=1
				informe.append({"variante":id,"nivel":nivel,"tramo":tanda,"muestras":muestras,"derrotas":vencidos,"combates":combates,"turnos_media":float(total_turnos)/maxi(1,combates),"dentro_objetivo":float(dentro)/maxi(1,combates)*100,"pociones_media":float(curativos)/muestras})
	var args:=OS.get_cmdline_user_args()
	if not args.is_empty():
		var f:=FileAccess.open(args[0],FileAccess.WRITE)
		f.store_string(JSON.stringify(informe,"\t"))
	var progreso:=ProgresoJugador.new()
	var repeticion:=0.0
	for i in 100:repeticion+=progreso.por_combate(1,true,false,"repeticion_%d"%i)
	print("RECORRIDO_REGIONAL: ",informe.size()," casos; 100 victorias repetibles de nivel 1 a nivel 2 = ",repeticion," % EXP")
	for fila: Dictionary in informe:
		if fila.derrotas>0 or fila.dentro_objetivo<90:print("REVISAR_DESGASTE: ",JSON.stringify(fila))
	quit()
