extends RefCounted
## Banco compartido: usa fichas y elecciones válidas del juego, sin modificar partidas.
const REGLAS := preload("res://nucleo/combate/reglas_especialista.tres")
const VARIANTES := {"especialista":"Guerrero","barbaro":"Guerrero","muro":"Clérigo","asedio":"Clérigo","duelista":"Pícaro","asesino":"Pícaro"}
const TECNICAS := {"especialista":"punta_palanca","barbaro":"furia_encadenada","muro":"quebrantaguardia","asedio":"descarga_asedio","duelista":"","asesino":"filo_envenenado"}
const PASIVAS := {"especialista":"presion_de_palanca","barbaro":"furia_ascendente","muro":"peso_maza","asedio":"aura_intensificada","duelista":"","asesino":"paciencia_letal"}

static func estilo(id: String,nivel: int,tecnica: String,pasiva: String) -> EstiloDelGuerrero:
	var e := CatalogoDeClases.crear(VARIANTES[id],id)
	assert(e!=null,"Variante no jugable")
	if not tecnica.is_empty() and nivel>=2:
		var elegida: bool=e.elegir_activa(tecnica,2,nivel) if e is EstiloConHitos else e.elegir_tecnica(tecnica)
		assert(elegida,"Técnica inválida para "+id+": "+tecnica)
	if not pasiva.is_empty() and nivel>=3:assert(e.elegir_pasiva(pasiva,nivel),"Pasiva inválida")
	return e

static func crear(id: String,nivel: int,rival: FichaRival,semilla: int,piezas := 1,tecnica := "",pasiva := "",historico := false) -> MotorDeCombate:
	var e := estilo(id,nivel,tecnica,pasiva)
	return crear_para_estilo(e,nivel,rival,semilla,piezas,historico)

## Permite medir un núcleo nuevo antes de ofrecerlo en Nueva partida.
static func crear_para_estilo(e: EstiloDelGuerrero,nivel: int,rival: FichaRival,semilla: int,piezas := 1,historico := false) -> MotorDeCombate:
	var datos := REGLAS.leer()
	var id: String=e.estilo
	e.aplicar_al_duelo(datos,nivel)
	datos.player.hpInitial=datos.player.hpMax
	var equipo := EquipoJugador.new()
	var orden := ["casco_sencillo","protector_cola","brazales_sencillos"]
	for i in mini(piezas-1,3):
		assert(equipo.recibir(orden[i]),"Pieza no disponible en catálogo")
		assert(equipo.equipar(orden[i],nivel,e.clase),"Pieza no equipable")
	datos.player.armor=equipo.para_combate()
	if rival!=null:datos.enemy=rival.crear()
	if historico and id in ["barbaro","duelista","asesino"]:datos.player.weapon.flatDamage=1 if id=="barbaro" else 7
	var azar := RandomNumberGenerator.new()
	azar.seed=semilla
	var motor := MotorDeCombate.new(REGLAS,datos,func(caras: int) -> int:return azar.randi_range(1,caras))
	if historico and motor.jugador.asedio!=null:
		motor.jugador.asedio.kit=motor.jugador.asedio.kit.duplicate(true)
		motor.jugador.asedio.kit.aura_por_carga=2
	return motor

static func actuar(m: MotorDeCombate,plan := "ofensivo") -> void:
	if plan=="piedad":
		if m.puede_retirar_anclaje():m.retirar_anclaje()
		else:m.cubrirse()
		return
	if m.jugador.duelista!=null and plan=="defensivo" and m.jugador.turno==1:m.cambiar_guardia_duelo("cerrada")
	for casilla in [2,3]:
		var opcion := m.jugador.habilidad(casilla)
		if opcion.get("actionType","")=="heal" and m.jugador.pv<int(m.jugador.datos.hpMax)*.5 and m.puede_usar(casilla):m.usar(casilla);return
	if m.jugador.asesino!=null and m.puede_preparar(1):m.preparar(1)
	if m.jugador.muro!=null:
		# Ante fauna, usar el golpe elegido entre básicos evita preparar tres turnos innecesarios.
		if m.encuentro==null and not m.puede_atacar() and m.jugador.habilidad(2).get("actionType","")=="attack" and m.puede_usar(2):m.usar(2);return
		# Preparar Represalia antes del mecanismo deja libre su golpe certero.
		var preparar: bool=m.encuentro!=null and not m.encuentro.inmovilizado
		if m.puede_usar(1) and (preparar or plan=="defensivo" or not m.puede_atacar()):m.usar(1);return
		if m.puede_atacar():m.atacar();return
	if m.jugador.asedio!=null and "Carga potente" in m.intencion_rival():
		var escudo := m.jugador.habilidad(2)
		if escudo.get("actionType","")=="defend" and m.puede_usar(2):m.usar(2);return
	if m.jugador.duelista!=null and plan=="defensivo" and m.jugador.duelista.lecturas<m.jugador.duelista.kit.maximo_lecturas and (m.encuentro==null or not m.encuentro.inmovilizado) and m.puede_usar(1):m.usar(1);return
	for casilla in [1,2,3]:
		var opcion := m.jugador.habilidad(casilla)
		if opcion.get("actionType","") in ["attack","preparation","main"] and m.puede_usar(casilla):
			m.usar(casilla)
			if m.fase!=MotorDeCombate.Fase.JUGADOR:return
	if m.puede_atacar():m.atacar()
	elif m.puede_despejar():m.despejar_obstaculo()
	elif m.jugador.muro!=null and m.puede_usar(2):m.usar(2)
	else:m.cubrirse()

static func resolver(m: MotorDeCombate,plan := "ofensivo") -> void:
	var pasos:=0
	while not m.terminado() and m.jugador.turno<=30 and pasos<240:
		pasos+=1
		match m.fase:
			MotorDeCombate.Fase.JUGADOR:actuar(m,plan)
			MotorDeCombate.Fase.RIVAL:m.responder()
			MotorDeCombate.Fase.RESOLVIENDO:m.avanzar()
