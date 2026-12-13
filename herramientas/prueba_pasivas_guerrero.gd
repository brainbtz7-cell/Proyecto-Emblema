extends SceneTree
## Reglas de N3 con dados controlados: límites, consumo, enfriamiento y reinicio por encuentro.
var fallos := 0
var comprobaciones := 0
var reglas: ReglasDeCombate = preload("res://nucleo/combate/reglas_especialista.tres")

func _initialize() -> void:
	call_deferred("_correr")

func verificar(valor: bool, texto: String) -> void:
	comprobaciones += 1
	if not valor:
		fallos += 1
	print("PASIVAS: ",texto," = ",valor)

func crear(estilo: String, id: String) -> MotorDeCombate:
	var datos := reglas.leer()
	# Perfil neutro: conserva las tiradas de referencia de las pasivas.
	datos.enemy.erase("acierto_base_minimo_jugador")
	datos.rules["ajustar_ritmo"]=false
	var equipo := EstiloDelGuerrero.new()
	equipo.entrenar(estilo)
	equipo.elegir_pasiva(id,3)
	equipo.aplicar_al_duelo(datos,3)
	datos.player.hpInitial = 36
	datos.player.attributes.fuerza = 10
	datos.player.attributes.agilidad = 20
	datos.player.weapon.flatDamage = 0
	datos.player.weapon.damageDice = {"count":1,"sides":4}
	datos.enemy.attributes.fuerza = 10
	datos.enemy.attributes.agilidad = 10
	datos.enemy.hpMax = 200
	datos.enemy.hpInitial = 200
	datos.enemy.weapon.flatDamage = 0
	datos.enemy.weapon.damageDice = {"count":1,"sides":4}
	datos.enemy.armor = [{"id":"proteccion","slot":"torso","defense":3}]
	return MotorDeCombate.new(reglas,datos)

func dados(m: MotorDeCombate, valores: Array) -> void:
	var cola := valores.duplicate()
	m.tirar = func(_caras: int) -> int: return int(cola.pop_front()) if not cola.is_empty() else 1

func basico(m: MotorDeCombate, valores: Array) -> Dictionary:
	dados(m,valores)
	m.fase = MotorDeCombate.Fase.JUGADOR
	m.atacar()
	return m.historial.back()

func siguiente(m: MotorDeCombate) -> void:
	m._iniciar_turno(true)

func enemigo(m: MotorDeCombate, valores: Array) -> void:
	dados(m,valores)
	m._resolver_ataque(m.rival,m.jugador)

func _correr() -> void:
	var e := EstiloDelGuerrero.new()
	verificar(not e.elegir_pasiva("linea_inmovil",2), "bloqueo antes de nivel 3")
	verificar(not e.elegir_pasiva("furia_ascendente",3), "no aprende la pasiva de otro estilo")
	verificar(e.elegir_pasiva("linea_inmovil",3), "elección válida")
	verificar(not e.elegir_pasiva("presion_de_palanca",3), "elección no reemplazable sin respec")
	e.entrenar("barbaro")
	verificar(e.pasiva_elegida().is_empty() and e.elegir_pasiva("furia_ascendente",3), "cada estilo conserva una elección propia")
	var copia := EstiloDelGuerrero.new()
	copia.restaurar(e.a_diccionario())
	verificar(copia.pasiva_elegida() == "furia_ascendente", "pasiva restaurada")
	copia.entrenar("especialista")
	verificar(copia.pasiva_elegida() == "linea_inmovil" and copia.clase == "Guerrero", "volver de estilo recupera elección y mantiene clase")
	var datos := reglas.leer()
	copia.elegir_tecnica("punta_palanca")
	copia.aplicar_al_duelo(datos,2)
	verificar(datos.player.passives.is_empty() and datos.player.abilities.size() == 2, "nivel insuficiente no aplica pasiva ni ocupa activa")
	copia.restaurar({"pasivas":{"especialista":"inventada","barbaro":"linea_inmovil"}})
	verificar(copia.pasiva_elegida().is_empty(), "rechaza pasivas desconocidas o de otro estilo al cargar")
	copia.restaurar({})
	verificar(copia.pasiva_elegida().is_empty(), "partida anterior no recibe una elección automática")

	var m := crear("barbaro","furia_ascendente")
	var a := basico(m,[16,2,4])
	verificar(a.dano == 4 and m.jugador.furia_acumulada == 1, "primer básico genera Furia después del impacto")
	siguiente(m)
	a = basico(m,[16,2,4])
	verificar(a.dano == 5 and m.jugador.furia_acumulada == 2, "segundo básico recibe +1 y alcanza dos acumulaciones")
	siguiente(m)
	a = basico(m,[16,2,4])
	verificar(a.dano == 6 and m.jugador.furia_acumulada == 2, "máximo dos Furia y +2 daño")
	dados(m,[16,2,4])
	m._resolver_ataque(m.jugador,m.rival,false)
	verificar(m.historial.back().dano == 4 and m.jugador.furia_acumulada == 2, "ataque que no es básico no cobra ni aumenta Furia")
	siguiente(m)
	basico(m,[1,2])
	verificar(m.jugador.furia_acumulada == 0, "fallo del básico pierde acumulaciones")
	siguiente(m)
	verificar(basico(m,[16,2,4]).dano == 4, "tras fallar vuelve al daño sin Furia")
	verificar("Furia ascendente 1/2" in m.estados(m.jugador), "Furia visible en estados")
	m.reiniciar()
	verificar(m.jugador.furia_acumulada == 0, "Furia no pasa al siguiente encuentro")

	m = crear("barbaro","piel_de_guerra")
	var defensa := m.jugador.defensa()
	m.jugador.pv = 22
	enemigo(m,[20,2])
	verificar(m.jugador.pv == 18 and not m.jugador.piel_activada, "exactamente 50 % no activa Piel")
	enemigo(m,[18,1,1])
	verificar(m.jugador.pv == 17 and m.jugador.piel_activada and m.jugador.defensa() == defensa+1, "Piel al bajar del umbral suma Defensa")
	verificar(m.jugador.ventaja_siguiente and "Piel de Guerra" in m.estados(m.jugador), "Piel prepara Ventaja y se muestra")
	a = basico(m,[3,17,2,2])
	verificar(a.ofensivo == 17 and not m.jugador.ventaja_siguiente, "Ventaja de Piel se consume en el siguiente básico")
	m.jugador.pv = 36
	enemigo(m,[20,2])
	m.jugador.pv = 18
	enemigo(m,[18,1,1])
	verificar(not m.jugador.ventaja_siguiente and m.jugador.defensa() == defensa+1, "Piel solo activa una vez y no acumula Defensa")
	m.reiniciar()
	verificar(not m.jugador.piel_activada and m.jugador.defensa() == defensa, "reinicio limpia Piel")
	m.jugador.pv = 18
	m.jugador.sangrado_restante = 1
	m.cubrirse();m.avanzar()
	dados(m,[1,1]);m.responder();m.avanzar()
	verificar(m.jugador.piel_activada, "daño de Sangrado también puede activar Piel")

	m = crear("especialista","presion_de_palanca")
	a = basico(m,[16,2,4])
	verificar(a.penetracion == 0, "primer básico no obtiene Presión")
	siguiente(m)
	a = basico(m,[3,17,2,4])
	verificar(a.ofensivo == 17 and a.penetracion == 1, "Presión concede Ventaja y un punto de penetración")
	verificar(m.jugador.presion_disponible_en == m.jugador.turno+2 and "CD 2" in m.estados(m.jugador), "marca disponibilidad después de un turno de enfriamiento")
	siguiente(m)
	a = basico(m,[16,2,4])
	verificar(a.penetracion == 0 and "CD 1" in m.estados(m.jugador), "turno de enfriamiento no activa Presión")
	siguiente(m)
	a = basico(m,[3,17,2,4])
	verificar(a.penetracion == 1, "Presión vuelve al terminar el enfriamiento")
	siguiente(m)
	basico(m,[1,2])
	siguiente(m)
	a = basico(m,[16,2,4])
	verificar(a.penetracion == 0, "básico anterior fallado no habilita Presión")
	siguiente(m)
	m.rival.datos.armor = []
	a = basico(m,[3,17,2,4])
	verificar(a.penetracion == 0, "penetración nunca reduce Defensa base sin armadura")

	m = crear("especialista","presion_de_palanca")
	m.jugador.pasivas = m.jugador.pasivas.duplicate()
	m.jugador.pasivas.penetracion_presion = 2
	m.jugador.ultimo_basico_acerto = true
	a = basico(m,[3,17,2,4])
	verificar(a.penetracion == 2, "magnitud editable de Presión usada por el motor")

	m = crear("especialista","linea_inmovil")
	var sin_pasiva := crear("especialista","")
	verificar(m.jugador.defensa() == sin_pasiva.jugador.defensa()+1, "Línea da +1 Defensa permanente")
	enemigo(m,[1,16])
	enemigo(m,[1,16])
	verificar(m.jugador.linea_lista, "fallos enemigos dejan un único bono pendiente")
	a = basico(m,[16,2,4])
	verificar(a.ataque == 16+m.jugador.ataque()+1 and not m.jugador.linea_lista, "dos fallos dan +1, no +2, y se consume")
	siguiente(m)
	verificar(basico(m,[16,2,4]).ataque == 16+m.jugador.ataque(), "siguiente básico no reutiliza el bono")
	enemigo(m,[1,16])
	siguiente(m)
	m.cubrirse()
	verificar(m.jugador.linea_lista, "defender conserva el bono para el próximo básico")
	siguiente(m)
	basico(m,[1,2])
	verificar(not m.jugador.linea_lista, "básico fallado también consume el bono")
	m.reiniciar()
	verificar(not m.jugador.linea_lista, "reiniciar limpia el bono de Línea")
	print("PASIVAS_N3_FINAL: ",comprobaciones," comprobaciones, ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
