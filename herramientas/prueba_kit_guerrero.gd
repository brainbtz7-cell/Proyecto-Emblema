extends SceneTree
var fallos := 0
var comprobaciones := 0
var reglas: ReglasDeCombate = preload("res://nucleo/combate/reglas_especialista.tres")

func _initialize() -> void:
	call_deferred("_correr")

func comprobar(valor: bool, nombre: String) -> void:
	comprobaciones += 1
	print("KIT: ", nombre, " = ", valor)
	if not valor:
		fallos += 1

func crear(estilo: String, tecnica: String, dados: Array[int] = []) -> MotorDeCombate:
	var datos := reglas.leer()
	# Aísla los coeficientes del kit con la ficha de referencia, sin ayuda de caza.
	datos.enemy.erase("acierto_base_minimo_jugador")
	datos.rules["ajustar_ritmo"]=false
	var equipo := EstiloDelGuerrero.new()
	equipo.entrenar(estilo)
	equipo.elegir_tecnica(tecnica)
	equipo.aplicar_al_duelo(datos)
	# Arma neutra para aislar los bonos; el balance equipado se mide en otro banco.
	datos.player.weapon.flatDamage = 1
	datos.player.attributes.agilidad = 20
	datos.enemy.hpMax = 200
	datos.enemy.hpInitial = 200
	var cola := dados.duplicate()
	var rng := func(caras: int) -> int:
		return int(cola.pop_front()) if not cola.is_empty() else 1
	return MotorDeCombate.new(reglas, datos, rng)

func ronda(m: MotorDeCombate) -> void:
	m.avanzar()
	m.responder()
	m.avanzar()

func _correr() -> void:
	var m := crear("barbaro", "segundo_aliento")
	comprobar(not m.usar(2), "Segundo Aliento bloqueado con PV completos")
	m.jugador.pv = 24
	comprobar(m.usar(2) and m.jugador.pv == 27, "curación limitada a PV máximos")
	comprobar(not m.atacar() and not m.usar(2), "curar consume la principal")
	ronda(m)
	comprobar(m.jugador.espera(2) == 3 and not m.puede_usar(2), "CD3 bloquea tres turnos propios")
	for i in 3:
		m.cubrirse()
		ronda(m)
	m.jugador.pv = 10
	comprobar(m.puede_usar(2), "Segundo Aliento vuelve tras CD3")
	m = crear("barbaro", "rompeguardia", [8, 17, 1, 3])
	m.rival.guardia = 2
	m.usar(2)
	comprobar(m.fase == MotorDeCombate.Fase.RESOLVIENDO and m.historial.size() == 1, "Rompeguardia refuerza y golpea en una acción")
	m.atacar()
	comprobar(m.rival.guardia == 0 and m.historial[0].ofensivo == 17, "rompe Guardia y obtiene Ventaja")
	m = crear("barbaro", "rompeguardia", [1,1])
	m.usar(1)
	comprobar(m.historial.size() == 1 and not m.historial[0].basico, "Insignia hace golpe inmediato")
	comprobar(m.jugador.preparados.has(1) and m.jugador.preparado("flatDamage") == 2, "Insignia prepara siguiente básico")
	comprobar(not m.atacar(), "Insignia ofensiva ocupa la principal")
	ronda(m)
	m.rival.concentrado = true
	m.tirar = func(caras: int) -> int: return caras
	m.atacar()
	comprobar(m.historial.back().dano == 10 and not m.rival.concentrado, "básico reforzado interrumpe")
	m = crear("barbaro", "furia_encadenada", [15,1,3,1,1,15,1,3])
	m.usar(2)
	m.atacar()
	comprobar(m.jugador.cadena_aciertos == 1, "primer básico acertado inicia cadena")
	ronda(m)
	m.atacar()
	comprobar(m.historial.back().ataque == 32 and m.historial.back().dano == 6, "segundo básico +1 Ataque y daño")
	comprobar(not m.jugador.cadena_activa, "bono de cadena se consume")
	m = crear("barbaro", "furia_encadenada", [1,1])
	m.usar(2)
	m.atacar()
	comprobar(not m.jugador.cadena_activa, "fallar termina cadena")
	m = crear("especialista", "guardia_asta", [1,1])
	m.usar(2)
	comprobar(m.jugador.defensa() == 14 and not m.atacar(), "Guardia de Asta +2 consume principal")
	ronda(m)
	comprobar(m.jugador.ventaja_siguiente and m.jugador.guardia == 0, "fallo rival concede Ventaja que sobrevive al turno")
	m.tirar = func(_caras: int) -> int: return 1
	m.atacar()
	comprobar(not m.jugador.ventaja_siguiente, "Ventaja se consume aunque falle el básico")
	m = crear("especialista", "contencion", [15,1,3])
	m.usar(2)
	comprobar(m.rival.desventaja_siguiente and not m.historial[0].basico, "Contención acertada aplica Desventaja")
	ronda(m)
	comprobar(not m.rival.desventaja_siguiente, "Desventaja consumida por ataque rival")
	m = crear("especialista", "contencion", [1,1])
	m.usar(2)
	comprobar(not m.rival.desventaja_siguiente, "Contención fallida no aplica estado")
	m = crear("especialista", "punta_palanca", [10,1,3])
	m.rival.datos.armor = [{"id":"placa","slot":"body","defense":3}]
	m.usar(2)
	m.atacar()
	comprobar(m.historial[0].penetracion == 1 and m.historial[0].defensa == 13, "Punta penetra un punto de armadura")
	m = crear("especialista", "escorpion", [15,1,3])
	comprobar(m.jugador.postura and m.fase == MotorDeCombate.Fase.JUGADOR and not m.puede_usar(2), "postura equipada desde el inicio sin casilla activa")
	m.atacar()
	comprobar(m.rival.herida and m.rival.sangrado_restante == 0, "Escorpión abre herida antes de Maestría")
	ronda(m)
	comprobar(m.jugador.turnos_en_postura == 2, "Maestría al segundo turno consecutivo")
	m.tirar = func(caras: int) -> int: return caras
	m.atacar()
	comprobar(m.rival.sangrado_restante == 2 and not m.rival.herida, "Maestría transforma herida en Sangrado")
	var pv := m.rival.pv
	m.avanzar()
	comprobar(m.rival.pv == pv and m.rival.sangrado_restante == 2, "Sangrado espera la acción rival")
	m.responder()
	comprobar(m.rival.pv == pv - 1 and m.rival.sangrado_restante == 1, "Sangrado al cierre de ronda")
	m.avanzar()
	m.usar(2)
	comprobar(m.jugador.postura and m.jugador.turnos_en_postura == 3, "no puede apagar la postura durante la pelea")
	m.reiniciar()
	comprobar(m.jugador.postura and m.jugador.turnos_en_postura == 1 and m.rival.sangrado_restante == 0 and m.jugador.disponibles.is_empty(), "reintento reinicia maduración, mantiene postura y limpia estados y CD")
	m = crear("barbaro", "escorpion")
	m.rival.datos.armor = [{"id":"placa","slot":"body","defense":5}]
	m.usar(2)
	m.atacar()
	comprobar(m.historial[0].penetracion == 1, "Escorpión de Bárbaro penetra antes de Cólera")
	ronda(m)
	m.atacar()
	comprobar(m.historial.back().penetracion == 3, "Cólera escala la penetración con Fuerza y nivel")
	m = crear("especialista", "escorpion")
	m.usar(2)
	m.cubrirse()
	ronda(m)
	m.rival.sangrado_restante = 1
	m.tirar = func(caras: int) -> int: return caras
	m.atacar()
	comprobar(m.rival.sangrado_restante == 2, "Sangrado se renueva sin apilar duración")
	m.avanzar()
	m.responder()
	m.avanzar()
	m.rival.pv = 1
	m.cubrirse()
	m.avanzar()
	comprobar(m.fase == MotorDeCombate.Fase.RIVAL, "Sangrado letal espera el cierre")
	m.responder()
	comprobar(m.fase == MotorDeCombate.Fase.VICTORIA and not m.responder(), "Sangrado letal termina tras las acciones directas")
	var perfil_n1 := reglas.leer()
	var principiante := EstiloDelGuerrero.new()
	principiante.aplicar_al_duelo(perfil_n1, 1)
	comprobar(perfil_n1.player.abilities.size() == 1, "nivel 1 conserva solo la insignia")
	var equipo := EstiloDelGuerrero.new()
	equipo.elegir_tecnica("contencion")
	equipo.entrenar("barbaro")
	comprobar(not equipo.elegir_tecnica("contencion"), "técnicas restringidas por estilo")
	var datos := equipo.a_diccionario()
	var restaurado := EstiloDelGuerrero.new()
	restaurado.restaurar(datos)
	restaurado.entrenar("especialista")
	var perfil := reglas.leer()
	restaurado.aplicar_al_duelo(perfil)
	comprobar(perfil.player.abilities[1].id == "contencion", "selección se conserva por estilo y guardado")
	print("KIT_FINAL: ", comprobaciones, " comprobaciones, ", fallos, " fallos")
	quit(0 if fallos == 0 else 1)
