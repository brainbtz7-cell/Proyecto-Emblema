class_name MotorDeCombate
extends RefCounted
## No conoce escenas, animaciones ni reloj. El presentador avanza tras mostrar el resultado.

signal cambiado
signal victoria
signal derrota

enum Fase { JUGADOR, RIVAL, RESOLVIENDO, VICTORIA, DERROTA }

class Combatiente extends RefCounted:
	var datos: Dictionary
	var pv: int
	var turno := 0
	var guardia := 0
	var preparaciones_usadas := 0
	var disponibles: Dictionary = {}
	var preparados: Dictionary = {}
	var ventaja_ataque := 0
	var desventaja_ataque := 0
	var ventaja_defensa := 0
	var desventaja_defensa := 0
	var concentrado := false
	var guardia_de_asta := false
	var ventaja_siguiente := false
	var desventaja_siguiente := false
	var ceguera_siguiente := false
	var postura := false
	var postura_actual := ""
	var buey_base_consumida := false
	var buey_ultimo_turno_rival := -1
	var respuesta_buey := false
	var bono_martillo := 0
	var unicos_usados: Dictionary = {}
	var ultimo_dano_rival_en := -2
	var sin_guardia_hasta := 0
	var quebranto_hasta := 0
	var turnos_en_postura := 0
	var cambio_postura := false
	var herida := false
	var sangrado_restante := 0
	var sangrado_dano := 0
	var veneno_restante := 0
	var veneno_dano := 0
	var cadena_activa := false
	var cadena_aciertos := 0
	var furia_acumulada := 0
	var piel_activada := false
	var ultimo_basico_acerto := false
	var presion_disponible_en := 0
	var linea_lista := false
	var pasivas: PasivasGuerrero = preload("res://nucleo/combate/pasivas_guerrero_nivel_3.tres")
	var reglas: ReglasDeCombate
	var muro: CombateMuro
	var debilidad_defensa := 0
	var acciones_anuladas := 0
	var precision_del_encuentro := 0
	var asedio: CombateAsedio
	var duelista: CombateDuelista
	var asesino: CombateAsesino
	var domador: CombateDomador
	var cazador: RefCounted
	var reducciones_defensa: Dictionary = {}

	func _init(definicion: Dictionary, convenciones: ReglasDeCombate) -> void:
		datos = definicion.duplicate(true)
		reglas = convenciones
		pv = int(datos.hpInitial)
		if CombateMuro.corresponde(self):muro = CombateMuro.new()
		if CombateAsedio.corresponde(self):
			asedio=CombateAsedio.new()
			asedio.maximo=maxi(1,int(datos.level))
		if CombateDuelista.corresponde(self):duelista=CombateDuelista.new(datos)
		if CombateAsesino.corresponde(self):asesino=CombateAsesino.new()
		if CombateDomador.corresponde(self):domador=CombateDomador.new()
		if datos.get("class","")=="Explorador" and datos.get("variant","")=="Cazador":cazador=load("res://nucleo/combate/combate_cazador.gd").new()
		var id_postura:=str(datos.get("postura",""))
		if datos.get("class","")=="Guerrero" and id_postura in EstiloDelGuerrero.POSTURAS and int(datos.level)>=int(EstiloDelGuerrero.POSTURAS[id_postura].nivel):postura_actual=id_postura
		postura = postura_actual=="escorpion"

	func atributo(nombre: String) -> int:
		var valor := int(datos.attributes.get(nombre, 0))
		for bono: Dictionary in datos.get("permanentBonuses", []):
			if bono.attribute == nombre:
				valor += int(bono.amount)
		return valor

	func entrenamiento() -> int:
		return (int(datos.level) - 1) * reglas.entrenamiento_por_nivel

	func armadura() -> int:
		var total := 0
		for pieza: Dictionary in datos.armor:
			total += int(pieza.defense)
		return total

	func equipar(pieza: Dictionary) -> void:
		assert(int(pieza.defense) >= 0)
		for i in range(datos.armor.size() - 1, -1, -1):
			if datos.armor[i].id == pieza.id or datos.armor[i].slot == pieza.slot:
				datos.armor.remove_at(i)
		datos.armor.append(pieza.duplicate())

	func ataque() -> int:
		return atributo(datos.offensiveAttribute) + int(datos.weapon.accuracy) + entrenamiento() + int(datos.get("bonos_companero",{}).get("ataque",0)) + precision_del_encuentro + (asedio.bono_ataque() if asedio!=null else 0) + (duelista.bono_ataque() if duelista!=null else 0) + (asesino.precision(self) if asesino!=null else 0)

	func iniciativa() -> int:
		return atributo("agilidad") + int(datos.get("bonos_companero",{}).get("iniciativa",0))

	func defensa() -> int:
		var reduccion:=0
		for valor: int in reducciones_defensa.values():reduccion+=valor
		var kit_guerrero: KitGuerrero=preload("res://nucleo/combate/kit_guerrero_prueba.tres")
		var defensa_buey:=kit_guerrero.defensa_buey if postura_actual=="buey" and datos.get("variant")=="Bárbaro" else 0
		return int(datos.defenseBase) + entrenamiento() + armadura() + guardia + defensa_pasiva() + bono_martillo + defensa_buey + int(datos.get("defensa_escudo",0)) - debilidad_defensa - reduccion + (muro.defensa(self) if muro != null else 0) + (asedio.bono_defensa() if asedio!=null else 0) + (duelista.bono_defensa() if duelista!=null else 0)

	func tiene_pasiva(id: String) -> bool:
		if int(datos.level) < 3 or datos.get("variant") not in ["Bárbaro","Especialista"]:
			return false
		var estilo := "barbaro" if datos.get("variant") == "Bárbaro" else "especialista"
		if not pasivas.valida(estilo,id):
			return false
		for opcion: Dictionary in datos.get("passives", []):
			if opcion.get("id") == id:
				return true
		return false

	func defensa_pasiva() -> int:
		return (pasivas.defensa_piel if piel_activada else 0) + (pasivas.defensa_linea if tiene_pasiva("linea_inmovil") else 0)

	func bono_dano() -> int:
		return int(datos.weapon.flatDamage) + floori((atributo(datos.offensiveAttribute) - 10) / 2.0)

	func habilidad(casilla: int) -> Dictionary:
		for opcion: Dictionary in datos.abilities:
			if int(opcion.slot) == casilla:
				return opcion
		return {}

	func espera(casilla: int) -> int:
		return maxi(0, int(disponibles.get(casilla, 0)) - turno)

	func preparado(clave: String) -> int:
		var suma := 0
		for efecto: Dictionary in preparados.values():
			suma += int(efecto.get(clave, 0))
		return suma

	func iniciar_turno() -> void:
		turno += 1
		guardia = 0
		bono_martillo=0
		guardia_de_asta = false
		cambio_postura = false
		if not postura_actual.is_empty():
			turnos_en_postura += 1
		preparaciones_usadas = 0
		if muro != null:muro.iniciar_turno(self)
		if asedio!=null:asedio.iniciar_turno(self)
		if duelista!=null:duelista.iniciar_turno()
		if cazador!=null:cazador.iniciar_turno(self)
		if asesino!=null:asesino.iniciar_turno(self)
		if not reglas.guardar_preparaciones:
			preparados.clear()

var reglas: ReglasDeCombate
var datos: Dictionary
var jugador: Combatiente
var rival: Combatiente
var fase: Fase
var historial: Array[Dictionary] = []
var ultimo_mensaje := ""
var tirar: Callable
var _siguiente_jugador := false
var kit: KitGuerrero = preload("res://nucleo/combate/kit_guerrero_prueba.tres")
var _muro_rival_primero := false
var _accion_diferida := ""
var encuentro: EncuentroCiclico
var ronda := 1
var _actuo_jugador := false
var _actuo_rival := false

func _init(configuracion: ReglasDeCombate, definicion: Dictionary, dados := Callable()) -> void:
	reglas = configuracion
	datos = definicion.duplicate(true)
	tirar = dados if dados.is_valid() else func(caras: int) -> int: return randi_range(1, caras)
	reiniciar()

func reiniciar() -> void:
	jugador = Combatiente.new(datos.player, reglas)
	rival = Combatiente.new(datos.enemy, reglas)
	_configurar_acierto_inicial()
	historial.clear()
	ronda=1
	_actuo_jugador=false
	_actuo_rival=false
	var perfil: Dictionary = rival.datos.get("encuentro_ciclico",{})
	encuentro = EncuentroCiclico.new(perfil) if not perfil.is_empty() else null
	var primero := jugador.iniciativa() > rival.iniciativa()
	if jugador.iniciativa() == rival.iniciativa():
		primero = reglas.empate_iniciativa_para_jugador
	_muro_rival_primero = jugador.muro != null and not primero
	_accion_diferida = ""
	if jugador.muro != null:primero = true
	_iniciar_turno(primero)
	ultimo_mensaje = "Tu turno" if primero else "Turno de %s" % rival.datos.get("species", "rival")
	cambiado.emit()

func terminado() -> bool:
	return fase in [Fase.VICTORIA, Fase.DERROTA]

## Una preparación o respuesta no cuenta como otra principal. Una baja cancela el cierre.
func _cerrar_accion(propia: bool) -> void:
	if terminado():return
	if not historial.is_empty() and not historial.back().has("ronda"):
		var evento: Dictionary=historial.back()
		evento["ronda"]=ronda
		evento["pv_jugador"]=jugador.pv
		evento["pv_rival"]=rival.pv
	if propia:_actuo_jugador=true
	else:_actuo_rival=true
	if not _actuo_jugador or not _actuo_rival:return
	_resolver_pasivos()
	_actuo_jugador=false
	_actuo_rival=false
	ronda+=1

func _resolver_pasivos() -> void:
	var jugador_primero:=jugador.iniciativa()>rival.iniciativa() or (jugador.iniciativa()==rival.iniciativa() and reglas.empate_iniciativa_para_jugador)
	var fuentes: Array=[jugador,rival] if jugador_primero else [rival,jugador]
	for fuente: Combatiente in fuentes:
		if terminado():return
		var objetivo:=rival if fuente==jugador else jugador
		if fuente.asedio!=null:fuente.asedio.al_cerrar_ronda(self,fuente,objetivo)
		if terminado():return
		# En el duelo actual, Sangrado y Veneno son causados por el adversario del afectado.
		if objetivo.sangrado_restante>0:
			objetivo.sangrado_restante-=1
			_infligir_estado(fuente,objetivo,objetivo.sangrado_dano if objetivo.sangrado_dano>0 else kit.sangrado,"Sangrado","sangrado")
		if terminado():return
		if objetivo.veneno_restante>0:
			objetivo.veneno_restante-=1
			_infligir_estado(fuente,objetivo,objetivo.veneno_dano,"Veneno","veneno")

func _infligir_estado(fuente: Combatiente,objetivo: Combatiente,dano: int,nombre: String,tipo: String) -> void:
	var antes_j:=jugador.pv
	var antes_r:=rival.pv
	# Como antes, los estados persistentes no tiran dados, mitigan ni disparan contraataques.
	var efectivo:=mini(objetivo.pv,maxi(0,dano))
	objetivo.pv=maxi(0,objetivo.pv-maxi(0,dano))
	_activar_piel(objetivo)
	_registrar_pasivo(fuente,objetivo,maxi(0,dano),efectivo,nombre,tipo,antes_j,antes_r)

func _registrar_pasivo(fuente: Combatiente,objetivo: Combatiente,dano: int,efectivo: int,nombre: String,tipo: String,antes_j: int,antes_r: int) -> void:
	historial.append({"propio":fuente==jugador,"objetivo":"jugador" if objetivo==jugador else "rival","fuente_iniciativa":fuente.iniciativa(),"dano":dano,"efectivo":efectivo,"resultado":"Efecto","basico":false,"evento":nombre,"tipo":tipo,"instancia":"pasivos","ronda":ronda,"pv_jugador_antes":antes_j,"pv_rival_antes":antes_r,"pv_jugador":jugador.pv,"pv_rival":rival.pv})
	ultimo_mensaje="Cierre de ronda %d · %s: %d de daño"%[ronda,nombre,dano]
	_comprobar_final()

func _iniciar_turno(propio: bool) -> void:
	var limite := int(datos.rules.get("limiteTurnosPropios", 0))
	if encuentro==null and propio and limite > 0 and jugador.turno >= limite:
		fase = Fase.DERROTA
		ultimo_mensaje = "Se acabaron los %d turnos" % limite
		derrota.emit()
		return
	fase = Fase.JUGADOR if propio else Fase.RIVAL
	var actor := jugador if propio else rival
	var guardia_previa := actor.guardia
	var respuesta_previa := actor.muro.respuesta if actor.muro != null else 0.0
	actor.iniciar_turno()
	if not propio and rival.turno>rival.quebranto_hasta:rival.reducciones_defensa.erase("quebranto_asta")
	if propio and jugador.duelista!=null and jugador.duelista.finta_hasta<=jugador.turno:
		rival.reducciones_defensa.erase("finta_duelista")
	if propio and jugador.asedio!=null:jugador.asedio.al_iniciar_turno(self)
	# Muro decide antes de la iniciativa rival; su acción ordinaria sigue ocurriendo después.
	if propio and _muro_rival_primero:
		actor.guardia = guardia_previa
		actor.muro.respuesta = respuesta_previa
	if propio and not _muro_rival_primero and jugador.muro != null and jugador.muro.reduccion_defensa_hasta <= jugador.turno:
		rival.debilidad_defensa = 0

func puede_preparar(casilla: int) -> bool:
	if fase != Fase.JUGADOR or jugador.preparaciones_usadas >= int(datos.rules.preparationLimitPerOwnTurn):
		return false
	var opcion := jugador.habilidad(casilla)
	if opcion.is_empty() or opcion.actionType != "preparation":
		return false
	if jugador.espera(casilla) > 0 or jugador.preparados.has(casilla):
		return false
	if jugador.unicos_usados.has(opcion.id):return false
	if opcion.id=="cambio_presa" and not jugador.cambio_postura:return false
	if opcion.id=="replica_salvaje" and jugador.ultimo_dano_rival_en!=jugador.turno-1:return false
	if jugador.asesino!=null:return not jugador.asesino.camuflado
	return reglas.combinar_preparaciones or jugador.preparados.is_empty()

func preparar(casilla: int) -> bool:
	if not puede_preparar(casilla):
		return false
	var opcion := jugador.habilidad(casilla)
	if jugador.asesino!=null:
		jugador.asesino.activar(jugador)
		jugador.disponibles[casilla]=jugador.turno+int(opcion.cooldownOwnTurns)+1
		jugador.preparaciones_usadas+=1
		ultimo_mensaje="Camuflaje listo · Elegí básico o técnica este turno"
		cambiado.emit()
		return true
	jugador.preparados[casilla] = opcion.get("nextBasic", {}).duplicate()
	if opcion.get("unico_por_combate",false):jugador.unicos_usados[opcion.id]=true
	if opcion.id=="martillo_manada":jugador.bono_martillo=kit.defensa_martillo
	if opcion.id == "furia_encadenada":
		jugador.cadena_activa = true
		jugador.cadena_aciertos = 0
	jugador.disponibles[casilla] = jugador.turno + int(opcion.cooldownOwnTurns) + 1
	jugador.preparaciones_usadas += 1
	ultimo_mensaje = "%s preparada. Elegí Atacar o Guardia." % opcion.label
	cambiado.emit()
	return true

func puede_usar(casilla: int) -> bool:
	var opcion := jugador.habilidad(casilla)
	if opcion.is_empty() or fase != Fase.JUGADOR or jugador.espera(casilla) > 0:
		return false
	if encuentro!=null and _ofensiva(opcion) and encuentro.obstruye(jugador.datos.weapon.get("tipo","")=="magico"):return false
	if jugador.muro != null:return jugador.muro.puede(jugador,opcion)
	if jugador.asedio!=null:return jugador.asedio.puede(jugador,opcion)
	if jugador.domador!=null:return jugador.domador.puede(jugador,opcion)
	if jugador.duelista!=null:return jugador.duelista.puede(str(opcion.id))
	if opcion.actionType == "preparation":
		return puede_preparar(casilla)
	if opcion.actionType == "posture":
		return false # Las posturas son modos equipados; su cambio gratuito usa un control separado.
	if opcion.actionType == "heal":
		return jugador.pv < int(jugador.datos.hpMax)
	return true


func usar(casilla: int) -> bool:
	if not puede_usar(casilla):
		return false
	var opcion := jugador.habilidad(casilla)
	if jugador.cazador!=null:
		fase=Fase.RESOLVIENDO
		_siguiente_jugador=false
		jugador.disponibles[casilla]=jugador.turno+int(opcion.cooldownOwnTurns)+1
		_resolver_ataque(jugador,rival,false,{"habilidad_cazador":str(opcion.id),"evento":str(opcion.label)})
		_cerrar_accion(true)
		cambiado.emit()
		return true
	if jugador.duelista!=null:
		fase=Fase.RESOLVIENDO
		_siguiente_jugador=false
		jugador.disponibles[casilla]=jugador.turno+int(opcion.cooldownOwnTurns)+1
		if opcion.actionType=="defend":
			jugador.duelista.preparar(str(opcion.id))
			if opcion.id=="contratiempo":rival.desventaja_siguiente=true
			ultimo_mensaje=str(opcion.label)+" · Parry activo"
			historial.append({"propio":true,"dano":0,"resultado":"Efecto","evento":str(opcion.label),"tipo":"proteccion"})
		else:
			_resolver_ataque(jugador,rival,false,{"habilidad_duelista":str(opcion.id),"factor":jugador.duelista.factor(str(opcion.id)),"evento":str(opcion.label)})
		_cerrar_accion(true)
		cambiado.emit()
		return true
	if jugador.asesino!=null:
		if opcion.id=="camuflaje":return preparar(casilla)
		fase=Fase.RESOLVIENDO
		_siguiente_jugador=false
		jugador.disponibles[casilla]=jugador.turno+int(opcion.cooldownOwnTurns)+1
		_resolver_ataque(jugador,rival,false,{"habilidad_asesino":str(opcion.id),"evento":str(opcion.label)})
		_cerrar_accion(true)
		cambiado.emit()
		return true
	if jugador.domador!=null:
		fase=Fase.RESOLVIENDO
		_siguiente_jugador=false
		jugador.disponibles[casilla]=jugador.turno+int(opcion.cooldownOwnTurns)+1
		_resolver_ataque(jugador, rival, false, {
			"habilidad_domador": str(opcion.id),
			"factor": float(jugador.domador.kit.factores_ordenes.get(str(opcion.id), 1.0)),
			"evento": str(opcion.label),
		})
		_cerrar_accion(true)
		cambiado.emit()
		return true
	if jugador.asedio!=null:
		fase=Fase.RESOLVIENDO
		_siguiente_jugador=false
		jugador.disponibles[casilla]=jugador.turno+int(opcion.cooldownOwnTurns)+1
		jugador.asedio.activar(self,opcion)
		_cerrar_accion(true)
		cambiado.emit()
		return true
	if jugador.muro != null:
		if opcion.id != "represalia" and _diferir_muro(str(casilla)):return true
		_ejecutar_muro(casilla)
		_cerrar_accion(true)
		cambiado.emit()
		return true
	if opcion.actionType == "preparation":
		if not preparar(casilla):
			return false
		return atacar() if opcion.get("ataque_inmediato", false) else true
	fase = Fase.RESOLVIENDO
	_siguiente_jugador = false
	jugador.disponibles[casilla] = jugador.turno + int(opcion.cooldownOwnTurns) + 1
	match str(opcion.id):
		"parry":
			jugador.duelista.parry_activo=true
			ultimo_mensaje="Parry · Defensa +%d hasta tu próximo turno"%jugador.duelista.kit.defensa_parry
			historial.append({"propio":true,"dano":0,"resultado":"Efecto","evento":"Parry","tipo":"proteccion"})
		"segundo_aliento":
			var antes := jugador.pv
			jugador.pv = mini(int(jugador.datos.hpMax), jugador.pv + kit.curacion)
			ultimo_mensaje = "Segundo Aliento · +%d PV" % (jugador.pv - antes)
		"guardia_asta":
			jugador.guardia = 2
			jugador.guardia_de_asta = true
			ultimo_mensaje = "Guardia de Asta · +2 Defensa"
		"barbarian_signature":
			_resolver_ataque(jugador, rival, false)
			# La apertura se aplica después del golpe de la insignia.
			jugador.preparados[casilla] = opcion.nextBasic.duplicate()
		"contencion":
			_resolver_ataque(jugador, rival, false)
			if int(historial.back().dano) > 0:
				rival.desventaja_siguiente = true
	_cerrar_accion(true)
	cambiado.emit()
	return true


func estados(actor: Combatiente) -> String:
	var lista := PackedStringArray()
	if actor.asesino!=null:lista.append(actor.asesino.resumen())
	if actor.domador!=null:
		var vinculo := actor.domador.resumen(actor)
		if not vinculo.is_empty():lista.append(vinculo)
	if actor.cazador!=null:
		lista.append(actor.cazador.resumen(actor))
		if actor.cazador.protegido:lista.append("Repliegue · Ventaja defensiva")
	if actor==rival and jugador.cazador!=null and jugador.cazador.restante(jugador)>0:lista.append("En la mira · próximo intento del Cazador")
	if actor==rival and jugador.domador!=null and jugador.domador.restante(jugador)>0:lista.append("Rastreado · %d turnos"%jugador.domador.restante(jugador))
	if actor==rival and jugador.domador!=null and jugador.domador.tambaleo_activo(jugador):lista.append("Tambaleo · próximo látigo puede aturdir")
	if actor.duelista!=null:lista.append(actor.duelista.resumen())
	if actor.asedio!=null:lista.append(actor.asedio.resumen())
	if actor==rival and jugador.asedio!=null and jugador.asedio.vulnerable_hasta>0:lista.append("Vulnerable al aura")
	if actor.muro != null and not actor.muro.resumen().is_empty():lista.append(actor.muro.resumen())
	if actor.acciones_anuladas > 0:lista.append("Aturdido · pierde la próxima acción")
	if actor.guardia > 0:
		lista.append("Guardia +%d" % actor.guardia)
	if actor.postura:
		var estado := "Cólera" if actor.datos.get("variant") == "Bárbaro" else "Maestría"
		lista.append("Escorpión" + (" · " + estado if actor.turnos_en_postura >= 2 else ""))
	if actor.postura_actual=="buey":lista.append("Buey"+(" · "+("Cólera" if actor.datos.get("variant")=="Bárbaro" else "Maestría") if actor.turnos_en_postura>=2 else ""))
	if actor.bono_martillo>0:lista.append("Martillo · Defensa +%d"%actor.bono_martillo)
	if actor.preparado("critical")>0:lista.append("Siguiente básico · crítico y Derribo")
	if actor==rival and rival.turno<=rival.sin_guardia_hasta and rival.sin_guardia_hasta>0:lista.append("No puede cubrirse el próximo turno")
	if actor.reducciones_defensa.has("quebranto_asta"):lista.append("Quebranto · Defensa −%d"%actor.reducciones_defensa["quebranto_asta"])
	if actor.cadena_activa:
		lista.append("Furia · %d/2" % actor.cadena_aciertos)
	if actor.tiene_pasiva("furia_ascendente"):
		lista.append("Furia ascendente %d/%d" % [actor.furia_acumulada, actor.pasivas.furia_maxima])
	if actor.piel_activada:
		lista.append("Piel de Guerra · Defensa +%d" % actor.pasivas.defensa_piel)
	if actor.tiene_pasiva("presion_de_palanca"):
		var espera := maxi(0,actor.presion_disponible_en - actor.turno)
		if espera > 0:
			lista.append("Presión · CD %d" % espera)
		elif actor.ultimo_basico_acerto:
			lista.append("Presión lista")
	if actor.tiene_pasiva("linea_inmovil"):
		lista.append("Línea · Defensa +%d" % actor.pasivas.defensa_linea)
		if actor.linea_lista:
			lista.append("Siguiente básico · Ataque +%d" % actor.pasivas.ataque_linea)
	if actor.herida:
		lista.append("Herida")
	if actor.sangrado_restante > 0:
		lista.append("Sangrado %d" % actor.sangrado_restante)
	if actor.veneno_restante>0:lista.append("Veneno %d · %d PV/cierre"%[actor.veneno_restante,actor.veneno_dano])
	if actor.ventaja_siguiente:
		lista.append("Ventaja en el próximo básico")
	if actor.concentrado:
		lista.append("Preparado")
	if actor.desventaja_siguiente:
		lista.append("Próximo ataque con Desventaja")
	if actor.ceguera_siguiente:lista.append("Ceguera · próximo ataque con Desventaja")
	return " · ".join(lista)


func ataque_es_rastreo() -> bool:
	return jugador.domador != null and jugador.datos.get("vinculo_persecucion", false) and jugador.domador.restante(jugador) == 0


func atacar() -> bool:
	if not puede_atacar():
		return false
	if _diferir_muro("basico"):return true
	fase = Fase.RESOLVIENDO
	_siguiente_jugador = false
	if ataque_es_rastreo():
		_resolver_ataque(jugador, rival, false, {
			"habilidad_domador": jugador.domador.kit.insignia(),
			"factor": jugador.domador.kit.factor_rastreo,
			"impacto_asegurado": true,
			"evento": "Rastrear",
		})
	else:
		_resolver_ataque(jugador, rival)
	_cerrar_accion(true)
	cambiado.emit()
	return true

func cubrirse() -> bool:
	if fase != Fase.JUGADOR:
		return false
	if _diferir_muro("guardia"):return true
	fase = Fase.RESOLVIENDO
	jugador.guardia = int(datos.rules.guard.defenseBonus)
	if jugador.asesino!=null:jugador.asesino.camuflado=false
	_siguiente_jugador = false
	ultimo_mensaje = "Defender · Defensa reforzada"
	_cerrar_accion(true)
	cambiado.emit()
	return true

func responder() -> bool:
	if fase != Fase.RIVAL:
		return false
	fase = Fase.RESOLVIENDO
	_siguiente_jugador = true
	if encuentro!=null:return _responder_ciclo()
	if rival.acciones_anuladas > 0:
		rival.acciones_anuladas -= 1
		rival.concentrado = false
		ultimo_mensaje = "El rival pierde su acción"
		_finalizar_respuesta_muro()
		_cerrar_accion(false)
		cambiado.emit()
		return true
	match intencion_rival():
		"Cubrirse":
			rival.guardia = int(datos.rules.guard.defenseBonus)
			ultimo_mensaje = str(rival.datos.species) + " se cubre · +%d Defensa" % rival.guardia
		"Preparar embestida":
			rival.concentrado = true
			ultimo_mensaje = str(rival.datos.species) + " prepara una embestida"
		_:
			var ventaja := rival.ventaja_ataque
			if intencion_rival() == "Embestir" and rival.concentrado:
				rival.ventaja_ataque += 1
			_resolver_ataque(rival, jugador)
			rival.ventaja_ataque = ventaja
			rival.concentrado = false
	_finalizar_respuesta_muro()
	_cerrar_accion(false)
	cambiado.emit()
	return true

func intencion_rival() -> String:
	if encuentro!=null:return encuentro.intencion()
	var patron: Array = rival.datos.get("patron", [])
	if patron.is_empty():
		return "Atacar"
	var indice := rival.turno if fase == Fase.JUGADOR else maxi(0, rival.turno - 1)
	var id: String = str(patron[indice % patron.size()])
	var proximo_turno:=rival.turno+1 if fase==Fase.JUGADOR else rival.turno
	if id=="guardia" and proximo_turno<=rival.sin_guardia_hasta:id="golpe"
	return str({"guardia":"Cubrirse", "carga":"Preparar embestida", "embestida":"Embestir"}.get(id, "Atacar"))

func avanzar() -> bool:
	if fase != Fase.RESOLVIENDO:
		return false
	if encuentro!=null and not _siguiente_jugador and encuentro.rondas>=int(encuentro.reglas.rondas_maximas):
		fase=Fase.DERROTA
		ultimo_mensaje="El mecanismo no resiste otro ciclo · Volvé a prepararte"
		derrota.emit()
		cambiado.emit()
		return true
	_iniciar_turno(_siguiente_jugador)
	cambiado.emit()
	return true

func _dado(caras: int) -> int:
	var resultado: int = int(tirar.call(caras))
	assert(resultado >= 1 and resultado <= caras, "Dado fuera de rango.")
	return resultado

func _d20(ventaja: int, desventaja: int) -> int:
	var primero := _dado(20)
	if (ventaja > 0) == (desventaja > 0):
		return primero
	var segundo := _dado(20)
	return maxi(primero, segundo) if ventaja > 0 else mini(primero, segundo)

func _ajustes_ataque(atacante: Combatiente, defensor: Combatiente, basico := true, extra := {}) -> Dictionary:
	var ventaja := atacante.ventaja_ataque
	var desventaja := atacante.desventaja_ataque + int(atacante.desventaja_siguiente) + int(atacante.ceguera_siguiente)
	var penetracion := 0
	var bono_ataque := 0
	var bono_dano := 0
	var cadena := basico and atacante.cadena_activa and atacante.cadena_aciertos == 1 and int(extra.get("chain",0)) == 0
	if basico:
		ventaja += int(atacante.ventaja_siguiente)
		if (atacante.preparado("breakGuard")+int(extra.get("breakGuard",0))) > 0 and defensor.guardia > 0:
			ventaja += 1
		penetracion = (atacante.preparado("penetration")+int(extra.get("penetration",0)))
		bono_ataque = (atacante.preparado("attackBonus")+int(extra.get("attackBonus",0))) + int(cadena)
		bono_dano = (atacante.preparado("flatDamage")+int(extra.get("flatDamage",0))) + int(cadena)
		if atacante.postura and atacante.datos.get("variant") == "Bárbaro":
			penetracion += kit.penetracion
			if atacante.turnos_en_postura >= 2:
				penetracion += maxi(0, floori((atacante.atributo("fuerza") - 10) / 2.0)) * kit.colera_por_fuerza
				penetracion += floori(int(atacante.datos.level) / 2.0) * kit.colera_por_dos_niveles
		if atacante.tiene_pasiva("furia_ascendente"):
			bono_dano += atacante.furia_acumulada * atacante.pasivas.dano_por_furia
		if atacante.tiene_pasiva("presion_de_palanca") and atacante.ultimo_basico_acerto and atacante.turno >= atacante.presion_disponible_en:
			ventaja += 1
			penetracion += atacante.pasivas.penetracion_presion
		if atacante.tiene_pasiva("linea_inmovil") and atacante.linea_lista:
			bono_ataque += atacante.pasivas.ataque_linea
		if atacante.preparado("ignoreDisadvantage")+int(extra.get("ignoreDisadvantage",0))>0:desventaja=0
	if atacante.asesino!=null and atacante.asesino.camuflado:
		ventaja+=1
	if atacante.duelista!=null:
		var tecnica:=atacante.duelista.ajustes(str(extra.get("habilidad_duelista","")))
		bono_ataque+=int(tecnica.attackBonus)
		penetracion+=int(tecnica.penetration)
		if tecnica.ignorar_desventaja:desventaja=0
	if atacante.cazador!=null:
		var disparo: Dictionary=atacante.cazador.ajustes(atacante,str(extra.get("habilidad_cazador","")))
		bono_ataque+=int(disparo.ataque)
		penetracion+=int(disparo.penetracion)
	penetracion = mini(penetracion,defensor.armadura())
	var quitar_guardia := defensor.guardia if basico and (atacante.preparado("breakGuard")+int(extra.get("breakGuard",0)))>0 else 0
	return {"ventaja":ventaja,"desventaja":desventaja,"penetracion":penetracion,"ataque":atacante.ataque()+bono_ataque,"defensa":defensor.defensa()-quitar_guardia-penetracion,"bono_dano":bono_dano}

func _resolver_ataque(atacante: Combatiente, defensor: Combatiente, basico := true, efecto := {}) -> void:
	var antes_j:=jugador.pv
	var antes_r:=rival.pv
	var con_insignia:=false
	var con_palanca:=false
	for casilla: int in atacante.preparados:
		var id:=str(atacante.habilidad(casilla).get("id",""))
		con_insignia=con_insignia or id=="specialist_signature"
		con_palanca=con_palanca or id=="punta_palanca"
	var ajustes := _ajustes_ataque(atacante,defensor,basico,efecto)
	ajustes.ataque += int(efecto.get("bono_ataque",0))
	atacante.desventaja_siguiente = false
	atacante.ceguera_siguiente = false
	if basico:
		atacante.ventaja_siguiente = false
		if atacante.preparado("breakGuard")>0 and defensor.guardia>0:
			defensor.guardia = 0
			defensor.guardia_de_asta = false
		if atacante.tiene_pasiva("presion_de_palanca") and atacante.ultimo_basico_acerto and atacante.turno>=atacante.presion_disponible_en:
			atacante.presion_disponible_en = atacante.turno+atacante.pasivas.enfriamiento_presion+1
		if atacante.tiene_pasiva("linea_inmovil") and atacante.linea_lista:atacante.linea_lista = false
	var penetracion: int = ajustes.penetracion
	var bono_dano: int = ajustes.bono_dano
	var ofensivo := _d20(int(ajustes.ventaja), int(ajustes.desventaja))
	var magico: bool = efecto.get("tipo",atacante.datos.weapon.get("tipo", "fisico")) == "magico"
	var defensa_magica := defensor.muro.defensa_magica if defensor.muro != null and magico else 0
	var defensivo := _d20(defensor.ventaja_defensa, defensor.desventaja_defensa)
	var ataque := ofensivo + int(ajustes.ataque)
	var defensa := defensivo + int(ajustes.defensa) + defensa_magica
	var garantizado := encuentro!=null and atacante==jugador and encuentro.inmovilizado
	var critico_preparado:=basico and atacante.preparado("critical")>0
	var critico := (reglas.veinte_critico and ofensivo == 20) or critico_preparado
	var impacto := ataque > defensa if reglas.empate_para_defensor else ataque >= defensa
	if critico:
		impacto = true
	if reglas.uno_falla and ofensivo == 1:
		impacto = false
		critico = false
	if critico_preparado:
		impacto=true
		critico=true
	if efecto.get("impacto_asegurado",false):impacto=true
	if encuentro!=null and atacante==jugador and encuentro.obstruye(magico):
		impacto=false
		critico=false
	if garantizado:
		impacto=true
		encuentro.consumir_impacto()
	var dano := 0
	var absorbido:=0
	if impacto:
		var dado: Dictionary = atacante.datos.weapon.damageDice
		for i in int(dado.count):
			dano += int(dado.sides) if critico else _dado(int(dado.sides))
		dano = maxi(1, dano + atacante.bono_dano() + bono_dano)
		var factor: float = float(efecto.get("factor",1.0)) * (atacante.muro.ajustes_basico(atacante,basico) if atacante.muro != null else 1.0)
		if basico and atacante.duelista!=null:factor*=atacante.duelista.factor_basico()
		if atacante.asesino!=null:factor*=atacante.asesino.factor(atacante,defensor,str(efecto.get("habilidad_asesino","")))
		if atacante.cazador!=null:factor*=atacante.cazador.factor(atacante,str(efecto.get("habilidad_cazador","")))
		dano = maxi(1,roundi(dano*factor))
		if efecto.has("dano_fijo"):dano = int(efecto.dano_fijo)
		var aplicacion:=_aplicar_dano(atacante,defensor,dano,magico)
		dano=aplicacion.dano
		absorbido=aplicacion.absorbido
		if (critico or efecto.get("interrumpe",false) or (basico and atacante.preparado("interrupt") > 0)) and not (encuentro!=null and defensor==rival and encuentro.no_interrumpible()):
			defensor.concentrado = false
		if basico and atacante.postura and atacante.datos.get("variant") == "Especialista":
			defensor.herida = true
			if atacante.turnos_en_postura >= 2:
				defensor.herida = false
				defensor.sangrado_restante = kit.duracion_sangrado
				defensor.sangrado_dano=0
		if basico and atacante.preparado("denyGuard")>0:defensor.sin_guardia_hasta=defensor.turno+1
		if basico and atacante.preparado("quebranto")>0:
			defensor.reducciones_defensa["quebranto_asta"]=kit.reduccion_quebranto
			defensor.quebranto_hasta=defensor.turno+kit.duracion_quebranto
		if basico and atacante.preparado("derribo")>0 and not "derribo" in defensor.datos.get("inmunidades",[]) and not "aturdimiento" in defensor.datos.get("inmunidades",[]) and not (encuentro!=null and defensor==rival and encuentro.no_interrumpible()):defensor.acciones_anuladas=maxi(1,defensor.acciones_anuladas)
	else:
		if defensor.guardia_de_asta:
			defensor.ventaja_siguiente = true
		if defensor.tiene_pasiva("linea_inmovil"):
			defensor.linea_lista = true
	if basico:
		if atacante.muro != null:atacante.muro.despues_basico(atacante,defensor,impacto)
		atacante.ultimo_basico_acerto = impacto
		if atacante.tiene_pasiva("furia_ascendente"):
			atacante.furia_acumulada = mini(atacante.pasivas.furia_maxima, atacante.furia_acumulada + 1) if impacto else 0
		atacante.preparados.clear()
		if atacante.cadena_activa:
			if impacto and atacante.cadena_aciertos == 0:
				atacante.cadena_aciertos = 1
			else:
				atacante.cadena_activa = false
				atacante.cadena_aciertos = 0
	var resultado := "Crítico" if critico else ("Impacto" if impacto else "Fallo")
	historial.append({"ofensivo": ofensivo, "defensivo": defensivo, "ataque": ataque, "defensa": defensa,
		"dano": dano, "resultado": resultado, "basico": basico, "penetracion": penetracion,"propio":atacante==jugador,"evento":efecto.get("evento",""),"tipo":"magico" if magico else "fisico","instancia":"respuesta" if efecto.get("es_respuesta",false) else "directos","ronda":ronda,"insignia":con_insignia,"palanca":con_palanca,"pv_jugador_antes":antes_j,"pv_rival_antes":antes_r,"pv_jugador":jugador.pv,"pv_rival":rival.pv})
	ultimo_mensaje = resultado + (" · %d de daño" % dano if impacto else "") + (" · Barrera absorbió %d"%absorbido if absorbido>0 else "")
	if atacante.asesino!=null:
		var estados_aplicados:=atacante.asesino.despues_ataque(atacante,defensor,impacto,str(efecto.get("habilidad_asesino","")))
		historial.back()["efectos_estado"]=estados_aplicados
		if not estados_aplicados.is_empty():ultimo_mensaje+=" · "+", ".join(estados_aplicados)
	if atacante==jugador and atacante.domador!=null:atacante.domador.despues_ataque(self,impacto,dano,str(efecto.get("habilidad_domador","")),basico)
	if atacante.cazador!=null:
		var efectos_disparo: Array[String]=atacante.cazador.despues_ataque(atacante,defensor,impacto,str(efecto.get("habilidad_cazador","")))
		historial.back()["efectos_estado"]=efectos_disparo
		if not efectos_disparo.is_empty():ultimo_mensaje+=" · "+", ".join(efectos_disparo)
	if impacto and atacante.duelista!=null and efecto.get("habilidad_duelista","")=="finta_apertura":
		defensor.reducciones_defensa["finta_duelista"]=atacante.duelista.kit.reduccion_finta
		atacante.duelista.finta_hasta=atacante.turno+1
	if encuentro!=null and defensor==rival and encuentro.no_interrumpible():
		rival.acciones_anuladas=0
		rival.concentrado=encuentro.accion_siguiente()==int(encuentro.reglas.periodo)
	_comprobar_final()
	if defensor.respuesta_buey:
		defensor.respuesta_buey=false
		if not terminado() and not efecto.get("es_respuesta",false):_resolver_ataque(defensor,atacante,false,{"evento":"Respuesta de Buey","es_respuesta":true,"factor":kit.factor_respuesta_buey,"impacto_asegurado":kit.respuesta_buey_certera})
	if defensor.asesino!=null:defensor.asesino.consumir_proteccion(defensor)
	if defensor.cazador!=null:defensor.cazador.recibir(defensor)
	if defensor.duelista!=null and defensor.duelista.recibir(not impacto,ofensivo):
		ultimo_mensaje="Parry exitoso · Lecturas %d/%d"%[defensor.duelista.lecturas,defensor.duelista.kit.maximo_lecturas]
		historial.back()["parry_exitoso"]=true
		if not terminado() and not efecto.get("es_respuesta",false) and defensor.duelista.responder(atacante.turno):
			_resolver_ataque(defensor,atacante,false,{"evento":"Contrarréplica","es_respuesta":true})
	if defensor.asedio!=null:defensor.asedio.recibir(impacto)
	if defensor.muro != null:
		if magico:defensor.muro.defensa_magica = 0
		defensor.muro.recibir(self,dano,not impacto and ofensivo != 1)


## Porcentaje exacto del primer impacto, sin tirar dados ni consumir estados/CD.
func probabilidad_acierto(casilla := 0, coste_previo := -1) -> float:
	var basico := true
	var extra := {}
	if casilla > 0:
		var opcion := jugador.habilidad(casilla)
		if opcion.is_empty():return -1
		if opcion.get("id")=="camuflaje":return -1
		var tipo: String = opcion.get("actionType","")
		if tipo in ["heal","defend","posture"]:return -1
		basico = tipo == "preparation"
		if basico and not jugador.preparados.has(casilla):extra = opcion.get("nextBasic",{})
		if jugador.duelista!=null:extra={"habilidad_duelista":str(opcion.id)}
		if jugador.cazador!=null:extra={"habilidad_cazador":str(opcion.id)}
	if encuentro!=null:
		if encuentro.inmovilizado:return 100.0
		if encuentro.obstruye(jugador.datos.weapon.get("tipo","")=="magico"):return 0.0
	if casilla == 0 and ataque_es_rastreo():return 100.0
	if basico and jugador.preparado("critical")+int(extra.get("critical",0))>0:return 100.0
	var ajustes := _ajustes_ataque(jugador,rival,basico,extra)
	if jugador.asedio!=null and casilla>0:
		var gasto:=coste_previo if coste_previo>=0 else jugador.asedio.coste(jugador.habilidad(casilla))
		ajustes.ataque-=jugador.asedio.bono_ataque()-ceili(maxi(0,jugador.asedio.cargas-gasto)*.5)
	return _probabilidad_tirada(int(ajustes.ataque),int(ajustes.defensa),int(ajustes.ventaja),int(ajustes.desventaja),rival.ventaja_defensa,rival.desventaja_defensa)*100

## El mismo bono entra en la tirada real y en el pronóstico; nunca se redondea solo la interfaz.
func _configurar_acierto_inicial() -> void:
	var objetivo := clampf(float(rival.datos.get("acierto_base_minimo_jugador",0.0)),0.0,.95)
	if bool(datos.rules.get("ajustar_ritmo",false)):
		objetivo=maxf(objetivo,reglas.ritmo.acierto(int(jugador.datos.level),int(rival.datos.level),bool(rival.datos.get("es_jefe",false))))
	objetivo=clampf(objetivo,0,.95)
	if not is_finite(objetivo) or objetivo<=0:return
	var ataque := jugador.ataque()-int(jugador.datos.get("bonos_companero",{}).get("ataque",0))
	var defensa := rival.defensa()
	if _probabilidad_tirada(ataque,defensa)>=objetivo:return
	var inferior := 0
	var superior := maxi(0,defensa-ataque+20)
	while inferior<superior:
		var medio := floori((inferior+superior)*.5)
		if _probabilidad_tirada(ataque+medio,defensa)+.00000001>=objetivo:superior=medio
		else:inferior=medio+1
	jugador.precision_del_encuentro=inferior

func _probabilidad_tirada(ataque: int, defensa: int, ventaja := 0, desventaja := 0, ventaja_defensa := 0, desventaja_defensa := 0) -> float:
	var probabilidad := 0.0
	for ofensivo in range(1,21):
		var peso_a := _peso_d20(ofensivo,ventaja,desventaja)
		for defensivo in range(1,21):
			var impacto := ofensivo+ataque>defensivo+defensa if reglas.empate_para_defensor else ofensivo+ataque>=defensivo+defensa
			if reglas.veinte_critico and ofensivo == 20:impacto = true
			if reglas.uno_falla and ofensivo == 1:impacto = false
			if impacto:probabilidad += peso_a*_peso_d20(defensivo,ventaja_defensa,desventaja_defensa)
	return probabilidad

func puede_atacar() -> bool:
	return fase == Fase.JUGADOR and (encuentro==null or not encuentro.obstruye(jugador.datos.weapon.get("tipo","")=="magico")) and (jugador.muro == null or jugador.muro.puede_basico(jugador))

func cambiar_guardia_duelo(destino: String) -> bool:
	if fase!=Fase.JUGADOR or jugador.duelista==null or not jugador.duelista.cambiar(destino):return false
	ultimo_mensaje=jugador.duelista.resumen()
	cambiado.emit()
	return true

func cambiar_postura(destino: String) -> bool:
	if fase!=Fase.JUGADOR or jugador.datos.get("class","")!="Guerrero" or jugador.cambio_postura or destino==jugador.postura_actual:return false
	if not EstiloDelGuerrero.POSTURAS.has(destino) or int(jugador.datos.level)<int(EstiloDelGuerrero.POSTURAS[destino].nivel):return false
	jugador.postura_actual=destino
	jugador.postura=destino=="escorpion"
	jugador.turnos_en_postura=1
	jugador.cambio_postura=true
	jugador.buey_base_consumida=false
	jugador.buey_ultimo_turno_rival=-1
	ultimo_mensaje=estados(jugador)
	cambiado.emit()
	return true

func seleccionar_coste(casilla: int, coste: int) -> bool:
	if fase!=Fase.JUGADOR or jugador.asedio==null:return false
	var opcion:=jugador.habilidad(casilla)
	if opcion.is_empty() or coste<int(opcion.coste_minimo) or coste>int(opcion.coste_maximo):return false
	opcion.coste_elegido=coste
	return true

func puede_elegir_coste(casilla: int) -> bool:
	if fase!=Fase.JUGADOR or jugador.asedio==null or jugador.espera(casilla)>0:return false
	var opcion:=jugador.habilidad(casilla)
	if opcion.is_empty():return false
	for coste in range(int(opcion.coste_minimo),int(opcion.coste_maximo)+1):
		var alternativa:=opcion.duplicate()
		alternativa.coste_elegido=coste
		if jugador.asedio.puede(jugador,alternativa):return true
	return false

func _aplicar_dano(atacante: Combatiente, defensor: Combatiente, dano: int, magico: bool, aplicar_ritmo := true, permitir_respuesta := true) -> Dictionary:
	if atacante==jugador and aplicar_ritmo:dano=roundi(dano*factor_de_ritmo())
	if dano>0 and defensor.postura_actual=="buey":
		if defensor.datos.get("variant")=="Bárbaro" and defensor.turnos_en_postura>=2:dano=maxi(0,roundi(dano*(1.0-kit.resistencia_buey)))
		elif defensor.datos.get("variant")=="Especialista":
			if defensor.turnos_en_postura>=2 and defensor.buey_ultimo_turno_rival!=atacante.turno:
				defensor.buey_ultimo_turno_rival=atacante.turno
				dano=maxi(0,dano-kit.mitigacion_maestria)
				defensor.respuesta_buey=permitir_respuesta
			elif defensor.turnos_en_postura<2 and not defensor.buey_base_consumida:
				defensor.buey_base_consumida=true
				dano=maxi(0,dano-kit.mitigacion_buey)
	var absorbido:=defensor.asedio.absorber(dano) if defensor.asedio!=null else 0
	var real:=maxi(0,dano-absorbido)
	var efectivo:=mini(defensor.pv,real)
	defensor.pv=maxi(0,defensor.pv-real)
	if real>0:defensor.ultimo_dano_rival_en=defensor.turno
	_activar_piel(defensor)
	if magico and atacante.asedio!=null:atacante.asedio.robar_vida(atacante,efectivo)
	return {"dano":real,"efectivo":efectivo,"absorbido":absorbido}

func factor_de_ritmo() -> float:
	return reglas.ritmo.factor_dano(int(jugador.datos.level),int(rival.datos.level),bool(rival.datos.get("es_jefe",false))) if bool(datos.rules.get("ajustar_ritmo",false)) else 1.0

func infligir_aura(atacante: Combatiente, defensor: Combatiente, dano: int) -> void:
	if terminado():return
	var antes_j:=jugador.pv
	var antes_r:=rival.pv
	var aplicacion:=_aplicar_dano(atacante,defensor,dano,true,true,false)
	_registrar_pasivo(atacante,defensor,int(aplicacion.dano),int(aplicacion.efectivo),"Aura de Asedio","aura",antes_j,antes_r)

func _diferir_muro(accion: String) -> bool:
	if not _muro_rival_primero:return false
	_accion_diferida = accion
	fase = Fase.RESOLVIENDO
	_siguiente_jugador = false
	ultimo_mensaje = "Acción elegida · El rival actúa primero por Iniciativa"
	cambiado.emit()
	return true

func _ejecutar_muro(casilla: int) -> void:
	var opcion := jugador.habilidad(casilla)
	fase = Fase.RESOLVIENDO
	_siguiente_jugador = false
	if opcion.id != "represalia":jugador.disponibles[casilla] = jugador.turno+int(opcion.cooldownOwnTurns)+1
	jugador.muro.activar(self,opcion)

func _finalizar_respuesta_muro() -> void:
	if jugador.muro == null or terminado():return
	if _muro_rival_primero:
		jugador.guardia = 0
		jugador.muro.respuesta = 0
		if jugador.muro.reduccion_defensa_hasta <= jugador.turno:rival.debilidad_defensa = 0
	if not _accion_diferida.is_empty():
		var accion := _accion_diferida
		_accion_diferida = ""
		if accion == "basico":_resolver_ataque(jugador,rival)
		elif accion == "guardia":
			jugador.guardia = int(datos.rules.guard.defenseBonus)
			ultimo_mensaje = "Defender · Defensa reforzada"
		elif accion=="despejar":
			encuentro.obstaculo=false
			ultimo_mensaje="Paso despejado"
		else:_ejecutar_muro(int(accion))
		_siguiente_jugador = true
		_actuo_jugador=true
	jugador.muro.despues_rival(self)

func _peso_d20(cara: int,ventaja: int,desventaja: int) -> float:
	if (ventaja>0)==(desventaja>0):return .05
	return (2.0*cara-1)/400 if ventaja>0 else (41.0-2*cara)/400

func _activar_piel(actor: Combatiente) -> void:
	if actor.tiene_pasiva("piel_de_guerra") and not actor.piel_activada and actor.pv > 0 and actor.pv < int(actor.datos.hpMax) * actor.pasivas.umbral_piel:
		actor.piel_activada = true
		actor.ventaja_siguiente = true


func _comprobar_final() -> void:
	if terminado():
		return
	if rival.pv <= 0:
		if encuentro!=null:encuentro.resolucion="muerte"
		fase = Fase.VICTORIA
		victoria.emit()
	elif jugador.pv <= 0:
		fase = Fase.DERROTA
		derrota.emit()

## Acciones contextuales: consumen la misma acción principal que atacar o defender.
func puede_despejar() -> bool:
	return encuentro!=null and fase==Fase.JUGADOR and encuentro.obstaculo

func despejar_obstaculo() -> bool:
	if not puede_despejar():return false
	if _diferir_muro("despejar"):return true
	encuentro.obstaculo=false
	fase=Fase.RESOLVIENDO
	_siguiente_jugador=false
	ultimo_mensaje="Paso despejado · Podés volver a alcanzar al rival"
	_cerrar_accion(true)
	cambiado.emit()
	return true

func puede_retirar_anclaje() -> bool:
	return encuentro!=null and fase==Fase.JUGADOR and encuentro.puede_piedad()

func retirar_anclaje() -> bool:
	if not puede_retirar_anclaje():return false
	encuentro.resolucion="piedad"
	fase=Fase.VICTORIA
	ultimo_mensaje="Retiraste el anclaje · El encuentro terminó sin matarla"
	victoria.emit()
	cambiado.emit()
	return true

func _responder_ciclo() -> bool:
	# La ventana del mecanismo termina al ceder la acción: no permite curar indefinidamente con el rival inmóvil.
	if encuentro.inmovilizado:encuentro.consumir_impacto()
	var paso := encuentro.accion_siguiente()
	var periodo := int(encuentro.reglas.periodo)
	if rival.acciones_anuladas>0 and not encuentro.no_interrumpible():
		rival.acciones_anuladas-=1
		ultimo_mensaje="El hostigamiento fue interrumpido"
	elif paso==periodo-1:
		rival.acciones_anuladas=0
		rival.concentrado=true
		ultimo_mensaje="Carga anunciada · Prepará tu defensa; no se puede interrumpir"
	else:
		rival.acciones_anuladas=0
		var factor := float(encuentro.reglas.factor_carga if paso==periodo else encuentro.reglas.factor_hostigamiento)
		_resolver_ataque(rival,jugador,true,{"factor":factor,"evento":"Carga potente" if paso==periodo else "Hostigamiento"})
		rival.concentrado=false
	# Las respuestas automáticas de Muro ocurren antes de ofrecer la elección del anclaje.
	_finalizar_respuesta_muro()
	encuentro.despues_rival()
	_cerrar_accion(false)
	if paso==periodo and not terminado():ultimo_mensaje+=" · El guía acciona el mecanismo: inmovilizada"
	cambiado.emit()
	return true

func _ofensiva(opcion: Dictionary) -> bool:
	return opcion.get("actionType","") not in ["heal","defend","posture","preparation"] or bool(opcion.get("ataque_inmediato",false))
