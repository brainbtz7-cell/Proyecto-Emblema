extends SceneTree
## Compara el porcentaje de la UI con todos los resultados del resolvedor real.
var fallos := 0
var total := 0
var reglas: ReglasDeCombate = preload("res://nucleo/combate/reglas_especialista.tres")
func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("ACIERTO: ",texto," = ",valor)
func crear(estilo: String,tecnica: String) -> MotorDeCombate:
	var datos := reglas.leer()
	var equipo := EstiloDelGuerrero.new()
	equipo.entrenar(estilo)
	equipo.elegir_tecnica(tecnica)
	equipo.aplicar_al_duelo(datos,3)
	datos.player.attributes.agilidad = 20
	datos.enemy.hpInitial = 100000
	datos.enemy.hpMax = 100000
	return MotorDeCombate.new(reglas,datos)
func enumerar(m: MotorDeCombate,casilla: int,ventaja := false,guardia := 0) -> float:
	var aciertos := 0
	var cantidad := 0
	for a in range(1,21):
		for b in range(1,21):
			for c in range(1,21) if ventaja else [1]:
				m.reiniciar()
				m.fase = MotorDeCombate.Fase.JUGADOR
				m.rival.guardia = guardia
				var dados: Array = [a,c,b] if ventaja else [a,b]
				m.tirar = func(_caras: int) -> int:return int(dados.pop_front()) if not dados.is_empty() else 1
				if casilla>0:m.usar(casilla)
				else:m.atacar()
				aciertos += int(m.historial.back().resultado!="Fallo")
				cantidad += 1
	return float(aciertos)*100/cantidad
func correr() -> void:
	var m := crear("especialista","punta_palanca")
	var esperado := m.probabilidad_acierto()
	var obtenido := enumerar(m,0)
	verificar(is_equal_approx(esperado,obtenido),"básico coincide con las 400 tiradas reales")
	m.reiniciar()
	esperado = m.probabilidad_acierto(2)
	verificar(esperado>m.probabilidad_acierto(),"Punta de Palanca refleja su Ataque y penetración")
	obtenido = enumerar(m,2)
	verificar(is_equal_approx(esperado,obtenido),"técnica coincide con las 400 tiradas reales")
	m = crear("barbaro","rompeguardia")
	m.rival.guardia = 2
	esperado = m.probabilidad_acierto(2)
	obtenido = enumerar(m,2,true,2)
	verificar(is_equal_approx(esperado,obtenido),"Rompeguardia coincide con 8000 tiradas con Ventaja y Guardia retirada")
	m = crear("especialista","punta_palanca")
	m.jugador.ventaja_siguiente = true
	m.jugador.linea_lista = true
	m.jugador.desventaja_siguiente = true
	m.jugador.presion_disponible_en = 4
	m.rival.guardia = 2
	m.jugador.preparados[1] = {"flatDamage":2}
	var estados := [m.jugador.ventaja_siguiente,m.jugador.desventaja_siguiente,m.jugador.linea_lista,m.jugador.presion_disponible_en,m.rival.guardia,m.jugador.preparados.duplicate(true),m.jugador.pv,m.rival.pv,m.fase,m.historial.duplicate(true)]
	var dados_usados := [0]
	m.tirar = func(_caras: int) -> int:dados_usados[0]+=1;return 1
	for i in 10:
		m.probabilidad_acierto()
		m.probabilidad_acierto(1)
		m.probabilidad_acierto(2)
	verificar(estados==[m.jugador.ventaja_siguiente,m.jugador.desventaja_siguiente,m.jugador.linea_lista,m.jugador.presion_disponible_en,m.rival.guardia,m.jugador.preparados,m.jugador.pv,m.rival.pv,m.fase,m.historial] and dados_usados[0]==0,"hover no consume estados, enfriamientos, turnos ni RNG")
	m.jugador.ventaja_siguiente = false
	m.jugador.desventaja_siguiente = false
	var normal := m.probabilidad_acierto()
	m.jugador.ventaja_siguiente = true
	verificar(m.probabilidad_acierto()>normal,"Ventaja aumenta el porcentaje")
	m.jugador.desventaja_siguiente = true
	verificar(is_equal_approx(m.probabilidad_acierto(),normal),"Ventaja y Desventaja se cancelan")
	m = crear("especialista","guardia_asta")
	verificar(m.probabilidad_acierto(2)<0,"no atribuye acierto a defensa")
	m = crear("barbaro","segundo_aliento")
	verificar(m.probabilidad_acierto(2)<0,"no atribuye acierto a curación")
	m = crear("barbaro","escorpion")
	verificar(m.probabilidad_acierto(2)<0,"postura no muestra un ataque inexistente")
	m = crear("barbaro","furia_encadenada")
	m.jugador.cadena_activa = true
	m.jugador.cadena_aciertos = 1
	verificar(m.probabilidad_acierto(2)<m.probabilidad_acierto(),"reactivar Furia estima el primer impacto, no el bono de una cadena anterior")
	print("ACIERTO_FINAL: %d comprobaciones · %d fallos" % [total,fallos])
	quit(0 if fallos==0 else 1)
