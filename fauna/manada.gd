class_name Manada
extends Node3D
## Reparte animales por una zona y repone los que falten.
##
## Cada baja conserva su propia cuenta de reaparición, también al guardar y continuar.

## Escena del animal que aparece.
@export var animal: PackedScene
## Cuántos animales mantiene en la zona.
@export var cantidad := 4
## Radio de la zona, en metros.
@export var radio := 9.0
## Distancia mínima al resto del grupo al aparecer.
@export var separacion := 0.0
## Espacio libre de roca, troncos y límites al aparecer; no cambia la colisión del animal.
@export var radio_libre_al_aparecer := .45
## Solo aparecen donde el suelo esté entre estas dos alturas, en metros.
@export var altura_minima := -0.25
@export var altura_maxima := 2.0
## Margen libre medido desde los senderos de Salbruma. Cero permite cruzarlos.
@export var margen_del_sendero := 0.0
## Claro reservado a una escena o encuentro cercano.
@export var centro_excluido := Vector2.ZERO
@export var radio_excluido := 0.0


## Segundos de juego desde cada derrota. La pausa detiene las cuentas; cerrar el juego las conserva.
@export_range(1,3600,1) var demora_reaparicion := 180.0
## Intentos de colocación por individuo; si no hay sitio se vuelve a intentar, sin perder el punto.
@export_range(60,600,10) var intentos_de_aparicion := 240

var _bajas: Dictionary[int,bool] = {}
var _reapariciones: Dictionary[int,float] = {}
var _reintento := 0.0

func _ready() -> void:
	add_to_group("manadas")
	add_to_group("persistentes")
	# El suelo tarda un par de pasos de física en poder consultarse.
	await get_tree().physics_frame
	await get_tree().physics_frame
	reponer()


## Hace aparecer los animales que falten hasta llegar a la cantidad.
func reponer() -> void:
	if animal == null:
		return
	for n in cantidad:
		if _bajas.has(n):
			continue
		var clave := _clave(n)
		var ocupado := false
		for vivo in get_children():
			if vivo is CriaturaDePrueba and not vivo.is_queued_for_deletion() and vivo.clave_de_experiencia == clave:
				ocupado = true
		if not ocupado:
			_crear_uno(clave)


func _vivos() -> int:
	var total := 0
	for hijo in get_children():
		if hijo is CriaturaDePrueba and not hijo.is_queued_for_deletion():
			total += 1
	return total


func _crear_uno(clave: String) -> void:
	# Prueba lugares al azar hasta dar con uno que tenga suelo a buena altura.
	for intento in intentos_de_aparicion:
		var angulo := randf() * TAU
		var distancia := sqrt(randf()) * radio
		var x := global_position.x + cos(angulo) * distancia
		var z := global_position.z + sin(angulo) * distancia
		if not _permite_punto(Vector3(x,0,z)):
			continue
		var altura := Suelo.altura_en(self, x, z)
		if is_nan(altura) or altura < altura_minima or altura > altura_maxima:
			continue
		var sitio := Vector3(x, altura + 0.05, z)
		if separacion > 0.0 and not _hay_espacio(sitio):
			continue
		if radio_libre_al_aparecer>0 and not _libre_de_obstaculos(sitio):continue
		var nuevo := animal.instantiate() as Node3D
		# Cada animal que aparece tira por su cuenta para ser Anómalo.
		if nuevo is CriaturaDePrueba:
			nuevo.clave_de_experiencia = clave
			if margen_del_sendero>0.0 or radio_excluido>0.0:
				nuevo.filtro_de_paseo = _permite_punto
			if FaunaAnomala.tirar():
				nuevo.anomala = true
		nuevo.position = to_local(sitio)
		nuevo.rotation.y = randf() * TAU
		add_child(nuevo)
		return

func _permite_punto(punto: Vector3) -> bool:
	var plano := Vector2(punto.x,punto.z)
	if radio_excluido>0.0 and plano.distance_squared_to(centro_excluido)<radio_excluido*radio_excluido:
		return false
	return margen_del_sendero<=0.0 or TrazadoSalbruma.distancia_a_camino(plano)>=margen_del_sendero

func _libre_de_obstaculos(sitio: Vector3) -> bool:
	var esfera:=SphereShape3D.new()
	esfera.radius=radio_libre_al_aparecer
	var consulta:=PhysicsShapeQueryParameters3D.new()
	consulta.shape=esfera
	consulta.transform=Transform3D(Basis.IDENTITY,sitio+Vector3.UP*(radio_libre_al_aparecer+.2))
	consulta.collision_mask=1|16
	return get_world_3d().direct_space_state.intersect_shape(consulta,1).is_empty()


func _hay_espacio(sitio: Vector3) -> bool:
	for criatura in get_children():
		if criatura is CriaturaDePrueba and not criatura.is_queued_for_deletion():
			var distancia := Vector2(criatura.global_position.x - sitio.x, criatura.global_position.z - sitio.z)
			if distancia.length_squared() < separacion * separacion:
				return false
	return true

func _clave(indice: int) -> String:
	return str(get_path()) + ":" + str(indice)

## Conserva el punto vacío aunque se vuelva al pueblo o se continúe la partida.
func registrar_derrota(clave: String) -> void:
	for indice in cantidad:
		if _clave(indice) == clave:
			if not _bajas.has(indice):
				_bajas[indice] = true
				_reapariciones[indice] = demora_reaparicion
			return

## Conservado para herramientas antiguas; descansar ya no elimina ni adelanta las cuentas.
func reponer_tras_descanso() -> void:
	pass

func _physics_process(delta: float) -> void:
	var cambio := false
	for indice: int in _reapariciones.keys():
		_reapariciones[indice] = maxf(0,_reapariciones[indice]-delta)
		if _reapariciones[indice]<=0:
			_reapariciones.erase(indice)
			_bajas.erase(indice)
			cambio = true
	_reintento -= delta
	if cambio or _reintento<=0:
		_reintento = 1.0
		reponer()
	if cambio:get_node("/root/Guardado").solicitar_guardado()

func segundos_restantes(clave: String) -> float:
	for indice: int in _reapariciones:
		if _clave(indice)==clave:return _reapariciones[indice]
	return 0.0

func a_diccionario() -> Dictionary:
	var cuentas: Array[Dictionary] = []
	for indice: int in _reapariciones:
		cuentas.append({"indice":indice,"restante":_reapariciones[indice]})
	return {"bajas":_bajas.keys(),"reapariciones":cuentas}

func desde_diccionario(datos: Dictionary) -> void:
	_bajas.clear()
	_reapariciones.clear()
	var bajas: Variant = datos.get("bajas",[])
	if bajas is Array:
		for indice: Variant in bajas:
			if (indice is int or indice is float) and is_finite(float(indice)) and indice==int(indice) and indice>=0 and indice<cantidad:
				_bajas[int(indice)] = true
				# Las partidas sin temporizadores empiezan una cuenta, sin bajas permanentes.
				_reapariciones[int(indice)] = demora_reaparicion
	var cuentas: Variant = datos.get("reapariciones",[])
	if cuentas is Array:
		for cuenta: Variant in cuentas:
			if not cuenta is Dictionary:continue
			var indice: Variant = cuenta.get("indice")
			var restante: Variant = cuenta.get("restante")
			if not (indice is int or indice is float) or not is_finite(float(indice)) or indice!=int(indice):continue
			if not _bajas.has(int(indice)) or not (restante is int or restante is float) or not is_finite(float(restante)):continue
			_reapariciones[int(indice)] = clampf(float(restante),0,demora_reaparicion)
	for criatura in get_children():
		if criatura is CriaturaDePrueba:
			for indice: int in _bajas:
				if criatura.clave_de_experiencia==_clave(indice):
					criatura.hide()
					criatura.queue_free()
