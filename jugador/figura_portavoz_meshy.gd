class_name FiguraPortavozMeshy
extends FiguraPortavoz
## Anima el modelo del creador y conserva el contrato de exploración, armas y equipo.
@export var perfil: PerfilAnimacionesMeshy = preload("res://jugador/modelos/animaciones_meshy.tres")
var animador: AnimationPlayer
var _clip: StringName = &""
var _clip_forzado: StringName = &""
var _velocidad_clip := 1.0
var _brazos_del_clip := false
var _en_suelo := true

func _crear_equipo_visible() -> EquipoVisiblePortavoz:
	return preload("res://jugador/equipo_visible_meshy.gd").new()

func _ready() -> void:
	super._ready()
	var encontrados := $Inclinacion/Giro/Visual.find_children("*","AnimationPlayer",true,false)
	if encontrados.is_empty():
		push_error("El modelo Meshy necesita sus animaciones importadas.")
		return
	animador = encontrados[0] as AnimationPlayer
	animador.stop()
	animador.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	# Cada copia de arena/inventario edita su biblioteca sin cambiar la del mundo.
	for nombre in animador.get_animation_library_list():
		var biblioteca := animador.get_animation_library(nombre).duplicate(true) as AnimationLibrary
		animador.remove_animation_library(nombre)
		animador.add_animation_library(nombre,biblioteca)
	for nombre in animador.get_animation_list():
		var animacion := animador.get_animation(nombre)
		animacion.loop_mode = Animation.LOOP_LINEAR if nombre in [perfil.reposo,perfil.caminar,perfil.correr] else Animation.LOOP_NONE
		_normalizar_avance(animacion)
	_crear_reposo_neutro()
	_reproducir(perfil.reposo,1.0,0.0)
	animador.advance(0)

func _normalizar_avance(animacion: Animation) -> void:
	var pelvis := esqueleto.find_bone("Pelvis")
	var reposo := esqueleto.get_bone_global_rest(pelvis).origin
	var padre := esqueleto.get_bone_parent(pelvis)
	var conversion := esqueleto.get_bone_global_rest(padre) if padre >= 0 else Transform3D.IDENTITY
	for pista in animacion.get_track_count():
		var ruta := animacion.track_get_path(pista)
		if ruta.get_subname_count() == 0 or ruta.get_subname(0) != "Pelvis":continue
		var cantidad := animacion.track_get_key_count(pista)
		if cantidad == 0:continue
		if animacion.track_get_type(pista) == Animation.TYPE_ROTATION_3D:
			var primera: Quaternion = animacion.track_get_key_value(pista,0)
			var frente := (conversion.basis*Basis(primera)).z
			frente.y = 0
			var esperado := esqueleto.get_bone_global_rest(pelvis).basis.z
			esperado.y = 0
			var angulo := frente.normalized().signed_angle_to(esperado.normalized(),Vector3.UP)
			var correccion := conversion.basis.inverse()*Basis(Quaternion(Vector3.UP,angulo))*conversion.basis
			for llave in cantidad:
				var giro: Quaternion = animacion.track_get_key_value(pista,llave)
				animacion.track_set_key_value(pista,llave,(correccion*Basis(giro)).get_rotation_quaternion().normalized())
			continue
		if animacion.track_get_type(pista) != Animation.TYPE_POSITION_3D:continue
		var primero: Vector3 = conversion*animacion.track_get_key_value(pista,0)
		var ultimo: Vector3 = conversion*animacion.track_get_key_value(pista,cantidad-1)
		var inicio := animacion.track_get_key_time(pista,0)
		var duracion := maxf(.001,animacion.track_get_key_time(pista,cantidad-1)-inicio)
		for llave in cantidad:
			var t := (animacion.track_get_key_time(pista,llave)-inicio)/duracion
			var valor: Vector3 = conversion*animacion.track_get_key_value(pista,llave)
			valor.x -= lerpf(primero.x,ultimo.x,t)-reposo.x
			valor.z -= lerpf(primero.z,ultimo.z,t)-reposo.z
			animacion.track_set_key_value(pista,llave,conversion.affine_inverse()*valor)

func _crear_reposo_neutro() -> void:
	if animador.has_animation(perfil.reposo) or not animador.has_animation(perfil.caminar):return
	var fuente := animador.get_animation(perfil.caminar)
	var reposo := fuente.duplicate(true) as Animation
	reposo.length = perfil.periodo_respiracion
	reposo.loop_mode = Animation.LOOP_LINEAR
	for pista in reposo.get_track_count():
		var valor: Variant
		var tipo := reposo.track_get_type(pista)
		var ruta := reposo.track_get_path(pista)
		var indice := esqueleto.find_bone(ruta.get_subname(0)) if ruta.get_subname_count() > 0 else -1
		if indice < 0:continue
		var base := esqueleto.get_bone_rest(indice)
		if tipo == Animation.TYPE_POSITION_3D:valor = base.origin
		elif tipo == Animation.TYPE_ROTATION_3D:valor = base.basis.get_rotation_quaternion()
		elif tipo == Animation.TYPE_SCALE_3D:valor = base.basis.get_scale()
		else:continue
		for llave in range(reposo.track_get_key_count(pista)-1,-1,-1):reposo.track_remove_key(pista,llave)
		reposo.track_insert_key(pista,0,valor)
		if tipo == Animation.TYPE_ROTATION_3D and str(reposo.track_get_path(pista)).ends_with(":Columna"):
			var giro: Quaternion = valor
			reposo.track_insert_key(pista,perfil.periodo_respiracion*.5,giro*Quaternion(Vector3.RIGHT,perfil.amplitud_respiracion))
			reposo.track_insert_key(pista,perfil.periodo_respiracion,valor)
	animador.get_animation_library(&"").add_animation(perfil.reposo,reposo)

func animar(delta: float,velocidad: Vector3,velocidad_maxima: float,en_el_suelo: bool,direccion: Vector3,carrera := 0.0) -> void:
	_en_suelo = en_el_suelo
	super.animar(delta,velocidad,velocidad_maxima,en_el_suelo,direccion,carrera)

func _reproducir(nombre: StringName,ritmo: float,mezcla := -1.0) -> void:
	if animador == null or not animador.has_animation(nombre):return
	if _clip != nombre:
		animador.play(nombre,perfil.mezcla if mezcla < 0 else mezcla)
		_clip = nombre
	_velocidad_clip = ritmo

func _process(delta: float) -> void:
	if animador == null or esqueleto == null:return
	_tiempo += delta
	_ritmo += delta*(.8+_esfuerzo*3)
	scale = scale.lerp(Vector3.ONE,_hacia(11,delta))
	_inclinacion.rotation.x = lerpf(_inclinacion.rotation.x,-.70 if nadando else 0.0,_hacia(8,delta))
	_inclinacion.position.y = 0
	if _avance_de_la_vuelta < 1:
		_avance_de_la_vuelta = minf(1,_avance_de_la_vuelta+delta/duracion_de_la_vuelta)
		_giro.rotation.y = TAU*ease(_avance_de_la_vuelta,.4)
	else:_giro.rotation.y = 0
	if _clip_forzado.is_empty():
		if nadando or not _en_suelo:
			_reproducir(perfil.caminar,0.0)
			animador.seek(0.0,true)
		elif _rapidez_visual > perfil.umbral_de_marcha:
			var correr := _carrera > .2
			var referencia := perfil.velocidad_de_carrera if correr else perfil.velocidad_de_marcha
			_reproducir(perfil.correr if correr else perfil.caminar,clampf(_rapidez_visual/maxf(.1,referencia),.2,1.8))
		else:_reproducir(perfil.reposo,1.0)
	animador.advance(delta*_velocidad_clip)
	if nadando or not _en_suelo:
		for sufijo: String in ["Derecho","Izquierdo"]:
			var lado := 1.0 if sufijo == "Derecho" else -1.0
			_rotar("Muslo"+sufijo,Vector3.RIGHT,sin(_ritmo+lado)*.25 if nadando else -.18)
			_rotar("Pierna"+sufijo,Vector3.RIGHT,.35)
	for i in 6:
		_rotar("Cola%d"%i,Vector3.UP,sin(_ritmo-i*.55)*perfil.amplitud_cola*(.3+_esfuerzo))
	var arma := _arma_actual()
	if arma != null:arma.visible = not nadando
	if _brazos_del_clip:
		if arma != null:arma_desde_animacion(arma)
	else:
		for sufijo: String in ["Derecho","Izquierdo"]:
			var brazo: Node3D = _brazo_derecho if sufijo == "Derecho" else _brazo_izquierdo
			if arma == null or nadando:
				var lado := 1.0 if sufijo == "Derecho" else -1.0
				brazo.scale = Vector3.ONE
				brazo.rotation = Vector3(sin(_ritmo+lado)*.35 if nadando else golpe_de_combate+guardia_de_combate,0,lado*(.45 if nadando else .06))
			var objetivo := (brazo.get_node("Mano") as Node3D).global_position
			if arma != null and not nadando:_resolver_agarre(sufijo,objetivo,arma)
			else:_resolver_brazo(sufijo,objetivo)

func _arma_actual() -> ArmaDelGuerrero:
	for hijo in _torso.get_children():
		if hijo is ArmaDelGuerrero:return hijo
	return null

## Durante un corte importado el arma sigue las manos; el IK no sobrescribe sus pistas.
func arma_desde_animacion(arma: ArmaDelGuerrero) -> bool:
	if not _brazos_del_clip or esqueleto == null:return false
	var derecha := punto_de_agarre("Derecho")
	var mano := esqueleto.get_bone_global_pose(_huesos["ManoDerecho"])
	var eje_mundo := (esqueleto.global_basis*mano.basis.x).normalized()
	var izquierda := derecha+eje_mundo*perfil.separacion_manos_corte
	var eje := _torso.global_basis.orthonormalized().inverse()*eje_mundo
	if eje.length_squared() < .1:return false
	arma.position = _torso.to_local(derecha)
	arma.quaternion = Quaternion(Vector3.UP,eje.normalized())
	(_brazo_derecho.get_node("Mano") as Node3D).global_position = derecha
	(_brazo_izquierdo.get_node("Mano") as Node3D).global_position = izquierda
	_resolver_agarre("Izquierdo",izquierda,arma)
	return true

func puede_animar_corte(id_arma: String) -> bool:
	if animador == null or id_arma not in ["war_axe","greatsword"]:return false
	return animador.has_animation(perfil.corte_hacha if id_arma == "war_axe" else perfil.corte_mandoble)

func ejecutar_corte_animado(arma: ArmaDelGuerrero,blanco: Node3D,intenso: bool,al_impactar: Callable) -> void:
	var origen := position
	var hacia := blanco.position-origen
	hacia.y = 0
	var marca := origen+hacia.normalized()*maxf(0,hacia.length()-arma.alcance())
	var nombre := perfil.corte_hacha if arma.id == "war_axe" else perfil.corte_mandoble
	var duracion := perfil.duracion_corte*(1.08 if intenso else 1.0)
	var contacto := perfil.contacto_hacha if arma.id == "war_axe" else perfil.contacto_mandoble
	_clip_forzado = nombre
	_brazos_del_clip = true
	_reproducir(nombre,animador.get_animation(nombre).length/duracion,.10)
	animador.seek(0,true)
	var carga := create_tween()
	carga.tween_property(self,"position",marca,duracion*contacto).set_trans(Tween.TRANS_SINE)
	await carga.finished
	al_impactar.call()
	await get_tree().create_timer(duracion*(1-contacto)).timeout
	_brazos_del_clip = false
	_clip_forzado = &""
	arma.colocar(arma.reposo(),perfil.regreso)
	var regreso := create_tween()
	regreso.tween_property(self,"position",origen,perfil.regreso)
	await regreso.finished

func animar_caida(segundos: float) -> void:
	if animador == null or not animador.has_animation(perfil.muerte):return
	_clip_forzado = perfil.muerte
	_brazos_del_clip = true
	_reproducir(perfil.muerte,animador.get_animation(perfil.muerte).length/maxf(segundos,.30),.06)
	await get_tree().create_timer(maxf(segundos,.30)).timeout

func al_saltar() -> void:
	_en_suelo = false

func al_doble_salto() -> void:
	_en_suelo = false
	_avance_de_la_vuelta = 0

func al_aterrizar() -> void:
	_en_suelo = true
	Sonido.efecto(&"aterrizaje")
