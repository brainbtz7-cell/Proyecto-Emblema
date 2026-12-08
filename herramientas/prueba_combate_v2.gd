extends SceneTree
## Pruebas deterministas: sin modelos, animación ni decisiones aleatorias.

var comprobaciones := 0
var fallos: Array[String] = []
var reglas: ReglasDeCombate = preload("res://nucleo/combate/reglas_especialista.tres")

func _initialize() -> void:
	call_deferred("_correr")

func _comprobar(valor: bool, mensaje: String) -> void:
	comprobaciones += 1
	if not valor:
		fallos.append(mensaje)
		push_error(mensaje)

func _crear(secuencia: Array[int] = [], ajustes: Dictionary = {}) -> MotorDeCombate:
	var datos := reglas.leer()
	# Perfil neutro para comprobar empates y dados conocidos; la ayuda de caza se prueba aparte.
	datos.enemy.erase("acierto_base_minimo_jugador")
	datos.rules["ajustar_ritmo"]=false
	datos.player.attributes.agilidad = 13
	for clave: String in ajustes:
		datos.player[clave] = ajustes[clave]
	var cola := secuencia.duplicate()
	var dados := func(caras: int) -> int:
		if cola.is_empty():
			return 1
		var numero: int = int(cola.pop_front())
		assert(numero <= caras)
		return numero
	return MotorDeCombate.new(reglas, datos, dados)

func _correr() -> void:
	var inicial := MotorDeCombate.new(reglas, reglas.leer())
	_comprobar(inicial.fase == MotorDeCombate.Fase.RIVAL, "Uscita primero por Agilidad")
	_comprobar(inicial.jugador.ataque() >= 19 and inicial.jugador.defensa() == 12 and inicial.rival.defensa() == 10, "Derivadas v2 con facilidad inicial de caza y nivel")
	_comprobar(not inicial.atacar() and not inicial.cubrirse() and not inicial.preparar(1), "Bloqueo en turno enemigo")
	var empate := _crear([7, 13])
	empate.atacar()
	_comprobar(empate.historial[0].ataque == 23 and empate.historial[0].defensa == 23 and empate.historial[0].resultado == "Fallo", "Empate 23/23")
	var impacto := _crear([8, 13, 4])
	impacto.atacar()
	_comprobar(impacto.historial[0].dano == 6 and impacto.rival.pv == 6, "Impacto 24/23, daño separado")
	var punta := _crear([7, 13, 1])
	_comprobar(punta.preparar(2) and punta.fase == MotorDeCombate.Fase.JUGADOR and punta.historial.is_empty(), "Preparación adicional")
	_comprobar(not punta.preparar(1) and not punta.preparar(2), "Una preparación por turno")
	punta.atacar()
	_comprobar(punta.historial[0].ataque == 25 and punta.historial[0].dano == 3, "Punta +2")
	_comprobar(not punta.atacar() and not punta.cubrirse(), "Doble clic bloqueado")
	var critico := _crear([20, 20])
	critico.rival.concentrado = true
	critico.atacar()
	_comprobar(critico.historial[0].dano == 8 and not critico.rival.concentrado, "Crítico ante 20 defensivo: 8 e interrumpe")
	var insignia := _crear([20, 20])
	insignia.preparar(1)
	insignia.atacar()
	_comprobar(insignia.historial[0].dano == 10, "Crítico con insignia: 10")
	var uno := _crear([1, 1])
	uno.preparar(1)
	uno.atacar()
	_comprobar(uno.historial[0].dano == 0 and uno.jugador.preparados.is_empty(), "Natural 1 y consumo en fallo")
	var guardia := _crear([12, 10])
	guardia.preparar(1)
	guardia.cubrirse()
	_comprobar(guardia.jugador.defensa() == 14 and guardia.jugador.preparados.has(1), "Guardia y preparación guardada")
	guardia.avanzar()
	guardia.responder()
	_comprobar(guardia.historial[0].dano == 0 and guardia.historial[0].ataque == 24 and guardia.historial[0].defensa == 24, "Guardia empate 24/24 falla")
	guardia.avanzar()
	_comprobar(guardia.jugador.defensa() == 12 and guardia.jugador.turno == 2, "Guardia expira en turno propio")
	var guardia_golpe := _crear([13, 10, 2])
	guardia_golpe.cubrirse()
	guardia_golpe.avanzar()
	guardia_golpe.responder()
	_comprobar(guardia_golpe.historial[0].dano == 2, "Guardia no reduce daño al impactar")
	for dado in range(1,4):
		var uscita := _crear([13,10,dado])
		uscita.cubrirse()
		uscita.avanzar()
		uscita.responder()
		_comprobar(uscita.historial[0].dano == dado, "Uscita hace 1–3: resultado del dado %d"%dado)
	var critico_uscita := _crear([20,20])
	critico_uscita.cubrirse()
	critico_uscita.avanzar()
	critico_uscita.responder()
	_comprobar(critico_uscita.historial[0].dano == 3, "Crítico del Uscita usa el nuevo máximo 3")
	var cd := _crear()
	cd.preparar(2)
	cd.atacar()
	for turno in range(2, 5):
		cd.avanzar()
		cd.responder()
		cd.avanzar()
		_comprobar(cd.jugador.turno == turno and cd.puede_preparar(2) == (turno == 4), "CD disponible en 4, turno %d" % turno)
		if turno < 4:
			cd.cubrirse()
	var combinadas := _crear([1, 1, 20, 20])
	combinadas.preparar(1)
	combinadas.cubrirse()
	combinadas.avanzar()
	combinadas.responder()
	combinadas.avanzar()
	_comprobar(combinadas.preparar(2), "Preparación de otro turno puede coexistir")
	combinadas.atacar()
	_comprobar(combinadas.historial.size() == 2 and combinadas.historial.back().dano == 10 and combinadas.jugador.preparados.is_empty(), "Un solo ataque consume ambas")
	var ventaja := _crear([7, 8, 13, 2])
	ventaja.jugador.ventaja_ataque = 3
	ventaja.atacar()
	_comprobar(ventaja.historial[0].ofensivo == 8 and ventaja.historial[0].ataque == 24, "Ventaja no suma dados")
	var desventaja := _crear([7, 8, 13])
	desventaja.jugador.desventaja_ataque = 1
	desventaja.atacar()
	_comprobar(desventaja.historial[0].ofensivo == 7 and desventaja.historial[0].dano == 0, "Desventaja elige menor")
	var defensiva := _crear([8, 9, 15])
	defensiva.rival.ventaja_defensa = 1
	defensiva.atacar()
	_comprobar(defensiva.historial[0].defensivo == 15 and defensiva.historial[0].dano == 0, "Ventaja defensiva")
	var canceladas := _crear([7, 13])
	canceladas.jugador.ventaja_ataque = 2
	canceladas.jugador.desventaja_ataque = 1
	canceladas.rival.ventaja_defensa = 1
	canceladas.rival.desventaja_defensa = 2
	canceladas.atacar()
	_comprobar(canceladas.historial[0].ofensivo == 7 and canceladas.historial[0].defensivo == 13, "Cancelación independiente")
	var piezas := _crear()
	piezas.jugador.equipar({"id": "mejora", "slot": "body", "defense": 2})
	piezas.jugador.equipar({"id": "mejora", "slot": "body", "defense": 2})
	_comprobar(piezas.jugador.defensa() == 13 and piezas.jugador.pv == 27 and piezas.jugador.datos.armor.size() == 1, "Mejora sustituye pieza sin sumar PV")
	piezas.jugador.equipar({"id": "escudo", "slot": "shield", "defense": 1})
	_comprobar(piezas.jugador.defensa() == 14 and piezas.jugador.datos.armor.size() == 2, "Slot distinto para escudo")
	var victoria := _crear([20, 20, 1, 1, 20, 20])
	victoria.atacar()
	victoria.avanzar()
	victoria.responder()
	victoria.avanzar()
	victoria.atacar()
	_comprobar(victoria.fase == MotorDeCombate.Fase.VICTORIA and victoria.rival.pv == 0, "Victoria")
	_comprobar(not victoria.responder() and not victoria.avanzar() and not victoria.atacar(), "Muerto no responde")
	var derrota := _crear([20, 20], {"hpInitial": 2})
	derrota.preparar(1)
	derrota.cubrirse()
	derrota.avanzar()
	derrota.responder()
	_comprobar(derrota.fase == MotorDeCombate.Fase.DERROTA and derrota.jugador.pv == 0, "Derrota")
	derrota.reiniciar()
	_comprobar(derrota.historial.is_empty() and derrota.jugador.pv == 2 and derrota.jugador.disponibles.is_empty() and derrota.jugador.preparados.is_empty(), "Reintento limpio")
	var largo := _crear()
	for i in 20:
		largo.cubrirse()
		largo.avanzar()
		largo.responder()
		largo.avanzar()
	_comprobar(largo.jugador.turno == 21 and not largo.terminado(), "Sin límite de 15 rondas")
	print("COMBATE_V2: %d comprobaciones, %d fallos" % [comprobaciones, fallos.size()])
	quit(0 if fallos.is_empty() else 1)
