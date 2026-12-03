extends Node3D
## Coordina detección, rescate y regreso. Reutiliza criaturas, encuentro final y bote existentes.
const RESCATE := preload("res://encargos/puerto_junco_tablon_rescate.tres")
const MAREA := preload("res://encargos/puerto_junco_ultima_marea.tres")
const INDICADOR := preload("res://interfaz/indicador_de_sigilo.gd")
@export var jugador: CharacterBody3D
@export var escenario: Node3D
@export var rescate: Node3D
@export var encuentro_final: Area3D
@export var regreso: BoteDeViaje
## Margen para recolocarse tras vencer una patrulla; no concede inmunidad en combate.
@export_range(0,3,.1) var gracia_tras_combate := 1.25
var bajas: Array[StringName] = []
var centinelas: Array[CentinelaDeSigilo] = []
var _patrullas_guardadas: Dictionary = {}
var _listo := false
var _combatiendo := false
var _resolviendo := false
var _final_pendiente := false
var _regresando := false
var _retorno_realizado := false
var _gracia := 0.0
var _indicador: CanvasLayer

func _ready() -> void:
	add_to_group("persistentes")
	_indicador = INDICADOR.new() as CanvasLayer
	add_child(_indicador)
	Encargos.cambiado.connect(_actualizar)
	_recuperar.call_deferred()

func _recuperar() -> void:
	if not is_inside_tree(): return
	var arbol := get_tree()
	for i in 3:
		await arbol.physics_frame
		if not is_inside_tree(): return
	# Las dos antiguas bajas obligatorias se conservan como bajas de patrulla, sin premios nuevos.
	for id: StringName in encuentro_final._vencidos:
		if id in [&"Soldado01",&"Soldado02"] and id not in bajas: bajas.append(id)
	_listo = true
	_gracia = gracia_tras_combate
	if Encargos.estado_de(MAREA)>=Encargos.Estado.CUMPLIDO and not escenario.contiene(jugador.global_position): _retorno_realizado = true
	_actualizar()
	if Encargos.contado(RESCATE,&"liberar") and Encargos.estado_de(RESCATE)==Encargos.Estado.ACTIVO and not puede_regresar():
		if Encargos.puede_aceptar(MAREA): Encargos.aceptar(MAREA)
		if escenario.contiene(jugador.global_position):
			_final_pendiente = true
			Interfaz.en_secuencia = true
			jugador.teletransportar(rescate.to_global(Vector3(0,.15,1)))
			resolver_rescate.call_deferred()
	elif _final_pendiente and not puede_regresar() and escenario.contiene(jugador.global_position): resolver_rescate.call_deferred()

func _actualizar() -> void:
	if not _listo: return
	var activa := (Encargos.estado_de(RESCATE)==Encargos.Estado.ACTIVO or Encargos.estado_de(MAREA)==Encargos.Estado.ACTIVO) and not puede_regresar()
	if activa and centinelas.is_empty(): _desplegar()
	if not activa:
		for centinela in centinelas:
			if is_instance_valid(centinela): centinela.queue_free()
		centinelas.clear()
	if puede_regresar() and not _retorno_realizado and not _regresando and escenario.contiene(jugador.global_position): _regresar.call_deferred()

func _desplegar() -> void:
	for puesto: Marker3D in escenario.get_node("Puestos").get_children():
		if puesto.name in bajas: continue
		var guardia := puesto.get("escena").instantiate() as CentinelaDeSigilo
		guardia.name = puesto.name
		guardia.ruta_de_patrulla.assign(puesto.get("ruta"))
		guardia.transform = puesto.transform
		guardia.clave_de_derrota_unica = puesto.name
		guardia.clave_de_experiencia = "mision:%s:%s"%[MAREA.id,puesto.name]
		guardia.descubierto.connect(_al_descubrir)
		add_child(guardia)
		var estado: Dictionary = _patrullas_guardadas.get(String(puesto.name),{})
		var p: Variant = estado.get("posicion",[])
		if p is Array and p.size()==3 and p.all(func(v: Variant) -> bool:return (v is int or v is float) and is_finite(float(v))):
			var local := Vector3(p[0],p[1],p[2])
			if absf(local.x)<24 and absf(local.z)<14: guardia.position = local
		guardia._punto = clampi(int(estado.get("punto",guardia._punto)),0,maxi(0,guardia.ruta_de_patrulla.size()-1))
		guardia._sentido = -1 if int(estado.get("sentido",1))<0 else 1
		var giro: Variant = estado.get("giro",guardia._modelo.rotation.y)
		if (giro is int or giro is float) and is_finite(float(giro)): guardia._modelo.rotation.y = float(giro)
		centinelas.append(guardia)

func _physics_process(delta: float) -> void:
	if not _listo: return
	_gracia = maxf(0,_gracia-delta)
	var dentro: bool = escenario.contiene(jugador.global_position)
	var activa := dentro and not puede_regresar() and (Encargos.estado_de(RESCATE)==Encargos.Estado.ACTIVO or Encargos.estado_de(MAREA)==Encargos.Estado.ACTIVO)
	var maxima := 0.0
	for guardia in centinelas:
		if not is_instance_valid(guardia) or guardia.is_queued_for_deletion(): continue
		guardia.activo = activa and _gracia<=0 and not _resolviendo and not _regresando
		maxima = maxf(maxima,guardia.sospecha)
	_indicador.mostrar_estado(activa and not Interfaz.ocupada() and not _combatiendo and not _resolviendo,maxima)
	if dentro and not _resolviendo and not _combatiendo and Encargos.estado_de(RESCATE)==Encargos.Estado.COMPLETADO and Encargos.estado_de(MAREA)==Encargos.Estado.ACTIVO and encuentro_final.overlaps_body(jugador) and not Interfaz.ocupada(true):
		_final_pendiente = true
		resolver_rescate.call_deferred()
	# Las partidas anteriores con rescate ya entregado pueden llegar al Capitán sin repetirlo.
	if dentro and puede_regresar() and not _retorno_realizado and not _regresando: _regresar.call_deferred()

func _al_descubrir(guardia: Node3D) -> void:
	if not is_instance_valid(guardia): return
	if _combatiendo or _resolviendo or Interfaz.ocupada() or not escenario.contiene(jugador.global_position):
		guardia.restablecer_sospecha()
		return
	_combatiendo = true
	var clave: StringName = guardia.clave_de_derrota_unica
	Interfaz.mostrar_aviso_contextual("Te descubrieron","Un vigía Klaimyr te interceptó.")
	var victoria: bool = await guardia.entrar_en_combate(jugador)
	if not is_inside_tree(): return
	if victoria and clave not in bajas: bajas.append(clave)
	centinelas = centinelas.filter(func(c: CentinelaDeSigilo) -> bool:return is_instance_valid(c) and not c.is_queued_for_deletion())
	for otro in centinelas: otro.restablecer_sospecha()
	_combatiendo = false
	_gracia = gracia_tras_combate
	Guardado.solicitar_guardado()

func puede_regresar() -> bool:
	return Encargos.estado_de(MAREA)>=Encargos.Estado.CUMPLIDO

func resolver_rescate() -> void:
	if _resolviendo or _combatiendo or puede_regresar() or not escenario.contiene(jugador.global_position): return
	if Interfaz.ocupada() and not _final_pendiente: return
	_resolviendo = true
	_final_pendiente = true
	Interfaz.en_secuencia = true
	jugador.velocity = Vector3.ZERO
	if Encargos.estado_de(RESCATE)!=Encargos.Estado.COMPLETADO and not Encargos.contado(RESCATE,&"liberar"):
		Encargos.contar(RESCATE.clave_de_conteo,&"liberar")
		await Interfaz.dialogo.decir("Jefe pesquero","El Capitán nos cierra el paso. Enfrentémoslo aquí; después podremos volver a Junco.")
		if not is_inside_tree(): return
		Interfaz.dialogo.cerrar()
	if Encargos.puede_aceptar(MAREA): Encargos.aceptar(MAREA)
	if Encargos.estado_de(MAREA)!=Encargos.Estado.ACTIVO:
		_resolviendo = false
		Interfaz.en_secuencia = false
		return
	# Mismo encuentro final, ahora con un solo marcador habilitado. Sin otro motor de combate.
	encuentro_final._revelado = true
	encuentro_final._controla_secuencia = true
	Guardado.solicitar_guardado()
	await encuentro_final._presentar(jugador)
	if not is_inside_tree(): return
	_resolviendo = false
	_final_pendiente = false
	Interfaz.en_secuencia = false
	if puede_regresar(): _regresar.call_deferred()

func _regresar() -> void:
	if _regresando or _retorno_realizado or not is_inside_tree(): return
	_regresando = true
	var arbol := get_tree()
	while is_inside_tree() and (Interfaz.ocupada() or _resolviendo): await arbol.process_frame
	if not is_inside_tree(): return
	if not escenario.contiene(jugador.global_position):
		_regresando = false
		return
	await regreso._al_usar(jugador)
	if not is_inside_tree(): return
	for i in 3:
		await arbol.physics_frame
		if not is_inside_tree(): return
	_retorno_realizado = true
	_regresando = false
	Guardado.solicitar_guardado()

func a_diccionario() -> Dictionary:
	var patrullas: Dictionary = {}
	for guardia in centinelas:
		if not is_instance_valid(guardia) or guardia.is_queued_for_deletion(): continue
		patrullas[String(guardia.name)] = {"posicion":[guardia.position.x,guardia.position.y,guardia.position.z],"punto":guardia._punto,"sentido":guardia._sentido,"giro":guardia._modelo.rotation.y}
	return {"bajas":bajas.duplicate(),"patrullas":patrullas,"final_pendiente":_final_pendiente,"retorno_realizado":_retorno_realizado}

func desde_diccionario(datos: Dictionary) -> void:
	bajas.clear()
	var ids: Variant = datos.get("bajas",[])
	if ids is Array:
		for id: Variant in ids:
			if (id is String or id is StringName) and StringName(id) in [&"Soldado01",&"Soldado02"] and StringName(id) not in bajas: bajas.append(StringName(id))
	var patrullas: Variant = datos.get("patrullas",{})
	_patrullas_guardadas = patrullas if patrullas is Dictionary else {}
	_final_pendiente = datos.get("final_pendiente",false) is bool and datos.get("final_pendiente",false)
	_retorno_realizado = datos.get("retorno_realizado",false) is bool and datos.get("retorno_realizado",false)

func _exit_tree() -> void:
	if (_resolviendo or _final_pendiente) and is_instance_valid(Interfaz): Interfaz.en_secuencia = false
