class_name FiguraPortavozMeshy
extends FiguraPortavoz
## Anima el modelo del creador y conserva el contrato de exploración, armas y equipo.
@export var perfil: PerfilAnimacionesMeshy = preload("res://jugador/modelos/animaciones_meshy.tres")
## Solo Kharzun activa esta pose; el nado de superficie conserva su comportamiento.
@export var nado_horizontal := false
var _pose_nado: Resource=preload("res://jugador/nado_horizontal.gd").new()
func activar_nado_horizontal() -> void:nado_horizontal=true
## Sigue la cintura real al inclinarse; la misma mezcla de la pose evita saltos al emerger.
func punto_de_mira_nado(mira_de_pie: Vector3) -> Vector3:
	if not nado_horizontal or not is_instance_valid(esqueleto) or not _huesos.has("Pelvis"):return mira_de_pie
	var peso:=clampf(absf(_inclinacion.rotation.x)/deg_to_rad(_pose_nado.inclinacion),0.0,1.0)
	var cintura:=esqueleto.to_global(esqueleto.get_bone_global_pose(_huesos.Pelvis).origin)
	return mira_de_pie.lerp(cintura,peso)
var animador: AnimationPlayer
var _guardia_equipo:=false
var _poses_equipo: Resource=preload("res://jugador/poses_equipo_meshy.gd").new()
var _serie_accion_equipo:=0
var _guardia_latigo:=false
var _pose_latigo: Resource=preload("res://jugador/pose_latigo_meshy.gd").new()
var _clip: StringName = &""
var _clip_forzado: StringName = &""
var _velocidad_clip := 1.0
var _brazos_del_clip := false
var _en_suelo := true
var _salto_visual:=preload("res://jugador/salto_visual_meshy.gd").new()
var _salto_del_clip:=false
var _velocidad_vertical:=0.0
var _portado := 0.0
var _bases_portado: Dictionary[String,Basis] = {}
var _polos_portado: Dictionary[String,Vector3] = {}
var _reposo_pesado := 0.0
var _arma_de_portado: ArmaDelGuerrero
var _poses_de_reposo: Dictionary[int,Transform3D] = {}
var _malla_manos: MeshInstance3D
var _formas_manos: Dictionary[String,int] = {}
var _cierres_manos: Dictionary[String,float] = {"Derecho":0.0,"Izquierdo":0.0}
var _mano_del_clip := Transform3D.IDENTITY
var _corte_hacha_en_curso := false
var _direccion_remate_hacha := Vector3.FORWARD
var _rumbo_hacha := Vector3.ZERO
var _arma_extremos_hacha: ArmaDelGuerrero
var _extremos_hacha: Array[Vector3] = []
var _proteccion_equipo := preload("res://jugador/proteccion_visual_armas.gd").new()
var _estado_locomocion := "reposo"
var _ritmo_locomocion := 1.0
var _reloj_locomocion := false
var _mezcla_locomocion_restante := 0.0
var _escucha_kharzun := false
var _peso_escucha := 0.0
var _tiempo_escucha := 0.0
var _reposo_kharzun := false

func gesto_de_escucha(activo: bool) -> void:
	_reposo_kharzun=true
	if activo and not _escucha_kharzun:_tiempo_escucha=0
	_escucha_kharzun=activo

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
	if perfil.biblioteca_salto!=null:
		for nombre in perfil.biblioteca_salto.get_animation_list():
			animador.get_animation_library(&"").add_animation(nombre,perfil.biblioteca_salto.get_animation(nombre).duplicate(true))
	for nombre in animador.get_animation_list():
		var animacion := animador.get_animation(nombre)
		animacion.loop_mode = Animation.LOOP_LINEAR if nombre in [perfil.reposo,perfil.caminar,perfil.correr] else Animation.LOOP_NONE
		_normalizar_avance(animacion)
	if animador.has_animation(perfil.salto):_salto_visual.quitar_altura_del_clip(animador.get_animation(perfil.salto),esqueleto)
	_crear_reposo_neutro()
	_reproducir(perfil.reposo,1.0,0.0)
	animador.advance(0)
	_malla_manos = $Inclinacion/Giro/Visual.find_child("KlaimyrMeshy",true,false) as MeshInstance3D
	if _malla_manos != null:
		preload("res://efectos/marcas/marca_aliento.gd").instalar_portavoz(_malla_manos)
		for sufijo: String in ["Derecho","Izquierdo"]:
			_formas_manos[sufijo] = _malla_manos.find_blend_shape_by_name("Agarre"+sufijo)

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
	var relajadas := _rotaciones_de_reposo()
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
		elif tipo == Animation.TYPE_ROTATION_3D:valor = relajadas[indice]
		elif tipo == Animation.TYPE_SCALE_3D:valor = base.basis.get_scale()
		else:continue
		for llave in range(reposo.track_get_key_count(pista)-1,-1,-1):reposo.track_remove_key(pista,llave)
		reposo.track_insert_key(pista,0,valor)
		if tipo == Animation.TYPE_ROTATION_3D and str(reposo.track_get_path(pista)).ends_with(":Columna"):
			var giro: Quaternion = valor
			reposo.track_insert_key(pista,perfil.periodo_respiracion*.5,giro*Quaternion(Vector3.RIGHT,perfil.amplitud_respiracion))
			reposo.track_insert_key(pista,perfil.periodo_respiracion,valor)
	animador.get_animation_library(&"").add_animation(perfil.reposo,reposo)

func _rotaciones_de_reposo() -> Dictionary[int,Quaternion]:
	var resultado: Dictionary[int,Quaternion] = {}
	var globales: Dictionary[int,Transform3D] = {}
	var conversion := esqueleto.global_basis.orthonormalized().inverse()*_giro.global_basis.orthonormalized()
	for indice in esqueleto.get_bone_count():
		var padre := esqueleto.get_bone_parent(indice)
		var base_padre: Transform3D = globales[padre] if padre>=0 else Transform3D.IDENTITY
		var pose := base_padre*esqueleto.get_bone_rest(indice)
		var nombre := str(esqueleto.get_bone_name(indice))
		var lado := 1.0 if nombre.ends_with("Derecho") else -1.0
		if nombre.begins_with("Clavicula"):
			var brazo: int = _huesos["BrazoDerecho" if lado>0 else "BrazoIzquierdo"]
			var direccion := (_reposos[brazo].origin-_reposos[indice].origin).normalized()
			var eje := direccion.cross(conversion*Vector3.DOWN).normalized()
			pose.basis = Basis(Quaternion(eje,deg_to_rad(perfil.descenso_hombros_reposo)))*pose.basis
		elif nombre.begins_with("Brazo") or nombre.begins_with("Antebrazo"):
			var direccion := perfil.direccion_brazo_reposo if nombre.begins_with("Brazo") else perfil.direccion_antebrazo_reposo
			direccion.x *= lado
			var objetivo := (conversion*direccion).normalized()
			pose.basis = Basis(Quaternion(pose.basis.y.normalized(),objetivo))*pose.basis
		globales[indice] = pose
		resultado[indice] = (base_padre.basis.inverse()*pose.basis).get_rotation_quaternion().normalized()
	_poses_de_reposo = globales
	return resultado

func animar(delta: float,velocidad: Vector3,velocidad_maxima: float,en_el_suelo: bool,direccion: Vector3,carrera := 0.0) -> void:
	_en_suelo = en_el_suelo
	_velocidad_vertical=velocidad.y
	super.animar(delta,velocidad,velocidad_maxima,en_el_suelo,direccion,carrera)

func _reproducir(nombre: StringName,ritmo: float,mezcla := -1.0) -> void:
	if animador == null or not animador.has_animation(nombre):return
	if _clip != nombre or _reloj_locomocion:
		animador.play(nombre,perfil.mezcla if mezcla < 0 else mezcla,1.0)
		_clip = nombre
	_reloj_locomocion = false
	_mezcla_locomocion_restante = 0.0
	_velocidad_clip = ritmo

func _locomocion_sin_arma(delta: float) -> void:
	var inicio := maxf(perfil.inicio_marcha_libre,perfil.fin_marcha_libre+.01)
	var parado := _rapidez_visual < (inicio if _estado_locomocion=="reposo" else perfil.fin_marcha_libre)
	var correr := _carrera > (perfil.fin_carrera_libre if _estado_locomocion=="carrera" else maxf(perfil.inicio_carrera_libre,perfil.fin_carrera_libre+.01))
	var nuevo := "reposo" if parado else "carrera" if correr else "marcha"
	var nombre := perfil.reposo if parado else perfil.correr if correr else perfil.caminar
	if not animador.has_animation(nombre):return
	var referencia := perfil.velocidad_de_carrera if correr else perfil.velocidad_de_marcha
	var destino := 1.0 if parado else clampf(_rapidez_visual/maxf(.1,referencia),.2,1.8)
	_ritmo_locomocion = destino if is_zero_approx(delta) else lerpf(_ritmo_locomocion,destino,1.0-exp(-delta/maxf(.01,perfil.respuesta_ritmo_libre)))
	var mezcla := perfil.mezcla_freno_libre if parado else perfil.mezcla_marcha_libre
	_mezcla_locomocion_restante = maxf(0.0,_mezcla_locomocion_restante-delta)
	if _clip!=nombre:
		var fase := -1.0
		if _clip in [perfil.caminar,perfil.correr] and nombre in [perfil.caminar,perfil.correr]:
			fase = animador.current_animation_position/maxf(.001,animador.current_animation_length)
			fase += perfil.desfase_carrera_libre if nombre==perfil.correr else -perfil.desfase_carrera_libre
			fase = fposmod(fase,1.0)
		animador.play(nombre,mezcla,_ritmo_locomocion)
		if fase>=0.0:animador.seek(fposmod(fase,1.0)*animador.get_animation(nombre).length,false)
		_clip = nombre
		_mezcla_locomocion_restante = mezcla
	elif _mezcla_locomocion_restante<=0.0 and not is_equal_approx(animador.get_playing_speed(),_ritmo_locomocion):
		# No repetir play durante la mezcla: cancela las poses que aún están saliendo.
		animador.play(nombre,-1.0,_ritmo_locomocion)
	_estado_locomocion = nuevo
	_reloj_locomocion = true
	_velocidad_clip = 1.0

func _process(delta: float) -> void:
	if animador == null or esqueleto == null:return
	_tiempo += delta
	_ritmo += delta*(.8+_esfuerzo*3)
	scale = scale.lerp(Vector3.ONE,_hacia(11,delta))
	var inclinacion_objetivo: float=deg_to_rad(-_pose_nado.inclinacion) if nado_horizontal else -.70
	_inclinacion.rotation.x = lerpf(_inclinacion.rotation.x,inclinacion_objetivo if nadando else 0.0,_hacia(8,delta))
	_inclinacion.position.y = 0
	if _avance_de_la_vuelta < 1:
		_avance_de_la_vuelta = minf(1,_avance_de_la_vuelta+delta/duracion_de_la_vuelta)
		_giro.rotation.y = TAU*ease(_avance_de_la_vuelta,.4)
	else:_giro.rotation.y = 0
	_salto_del_clip=false
	if _clip_forzado.is_empty():
		if animador.has_animation(perfil.salto):_salto_del_clip=_salto_visual.actualizar(delta,_velocidad_vertical,_en_suelo,nadando,perfil)
		if _salto_del_clip:
			_estado_locomocion="reposo"
			# El reloj lo gobierna la física: una mezcla con tiempo detenido no termina nunca.
			_reproducir(perfil.salto,0.0,0.0)
			animador.seek(_salto_visual.fase*animador.get_animation(perfil.salto).length,true)
		elif nadando or not _en_suelo:
			_estado_locomocion = "reposo"
			_reproducir(perfil.caminar,0.0)
			animador.seek(0.0,true)
		elif _arma_actual()==null:
			_locomocion_sin_arma(delta)
		elif _rapidez_visual > perfil.umbral_de_marcha:
			var correr := _carrera > .2
			var referencia := perfil.velocidad_de_carrera if correr else perfil.velocidad_de_marcha
			_reproducir(perfil.correr if correr else perfil.caminar,clampf(_rapidez_visual/maxf(.1,referencia),.2,1.8))
		elif _guardia_latigo and _pose_latigo.preparada and _arma_actual()!=null and _arma_actual().id=="whip":_reproducir(_pose_latigo.GUARDIA,1.0)
		elif _guardia_equipo and _arma_actual()!=null and _poses_equipo.preparada.has(_arma_actual().id):_reproducir(_poses_equipo.nombre(_arma_actual().id,true),1.0)
		else:_reproducir(perfil.reposo,1.0)
	animador.advance(delta*_velocidad_clip)
	var escucha := _escucha_kharzun and _en_suelo and not nadando and _rapidez_visual<perfil.umbral_de_marcha and _clip_forzado.is_empty() and _arma_actual()==null
	_peso_escucha=move_toward(_peso_escucha,1.0 if escucha else 0.0,delta*4.2)
	if escucha:_tiempo_escucha+=delta
	if _en_suelo and not nadando and _rapidez_visual<perfil.umbral_de_marcha and not _salto_del_clip and _clip_forzado.is_empty():
		var peso := perfil.balanceo_reposo*sin(_tiempo*TAU/maxf(.3,perfil.periodo_respiracion))
		if _reposo_kharzun and _arma_actual()==null:
			peso+=.026*sin(_tiempo*.92)+.012*_peso_escucha
		_rotar("Columna",Vector3.FORWARD,peso)
		if _peso_escucha>.001 and _arma_actual()==null:
			var asentir := smoothstep(.15,.48,_tiempo_escucha)*(1.0-smoothstep(.56,1.04,_tiempo_escucha))
			_rotar("Cabeza",Vector3.RIGHT,-(.09*asentir+.018)*_peso_escucha)
	if _brazos_del_clip:
		_capturar_mano_del_clip()
		if _corte_hacha_en_curso:_actualizar_rumbo_hacha((esqueleto.global_basis*_mano_del_clip.basis.x).normalized(),delta)
	if (nadando or not _en_suelo) and not _salto_del_clip:
		for sufijo: String in ["Derecho","Izquierdo"]:
			var lado := 1.0 if sufijo == "Derecho" else -1.0
			_rotar("Muslo"+sufijo,Vector3.RIGHT,sin(_ritmo+lado)*.25 if nadando else -.18)
			_rotar("Pierna"+sufijo,Vector3.RIGHT,.35)
	for i in 6:
		_rotar("Cola%d"%i,Vector3.UP,sin(_ritmo-i*.55)*perfil.amplitud_cola*(.3+_esfuerzo))
	var arma := _arma_actual()
	if arma != null:arma.visible = not nadando
	_cerrar_dedos(arma,delta)
	if _guardia_latigo and _pose_latigo.preparada and arma!=null and arma.id=="whip" and not nadando and _en_suelo and (_clip==_pose_latigo.GUARDIA or _clip_forzado==_pose_latigo.CORTE):
		_portado=0;_reposo_pesado=0
		_pose_latigo.montar(self,arma)
		return
	var baja := arma != null and arma.id in ["greatsword","war_axe"] and arma.pose_actual == ArmaDelGuerrero.Postura.PESADA and not _brazos_del_clip and not nadando and _en_suelo
	# El retrato se posa con delta cero y después se congela: necesita la pose final.
	_reposo_pesado = (1.0 if baja else 0.0) if is_zero_approx(delta) else move_toward(_reposo_pesado,1.0 if baja else 0.0,delta/maxf(.1,perfil.mezcla_de_portado))
	var portado_permitido := arma!=null and arma.pose_actual==arma.reposo() and _clip_forzado.is_empty() and not _guardia_equipo
	var reposo_bajo := perfil.portar_equipo_bajo_en_reposo and portado_permitido and not baja
	var relajado := perfil.portar_equipo_relajado and ((_rapidez_visual > perfil.umbral_de_marcha and portado_permitido) or reposo_bajo) and _en_suelo and not nadando and not _brazos_del_clip
	_portado = (1.0 if relajado else 0.0) if is_zero_approx(delta) or arma!=_arma_de_portado else move_toward(_portado,1.0 if relajado else 0.0,delta/maxf(.1,perfil.mezcla_de_portado))
	_arma_de_portado = arma
	_bases_portado.clear()
	_polos_portado.clear()
	if arma != null and _portado > .001 and not nadando and not _brazos_del_clip:
		_portar_en_marcha(arma)
	elif arma != null and not nadando and not _brazos_del_clip:
		arma._aplicar()
	if arma != null and not nadando and not _brazos_del_clip:
		_aproximar_agarres(arma)
		if _corte_hacha_en_curso:
			_actualizar_rumbo_hacha(arma.global_basis.y.normalized(),delta)
			_proteger_hacha_del_suelo(arma)
		ajustar_recorrido_equipo(arma)
	if _brazos_del_clip:
		if arma != null:arma_desde_animacion(arma)
	else:
		for sufijo: String in ["Derecho","Izquierdo"]:
			if _salto_del_clip or (nadando and nado_horizontal) or (arma == null and not nadando and _en_suelo):continue
			var brazo: Node3D = _brazo_derecho if sufijo == "Derecho" else _brazo_izquierdo
			if arma == null or nadando:
				var lado := 1.0 if sufijo == "Derecho" else -1.0
				brazo.scale = Vector3.ONE
				brazo.rotation = Vector3(sin(_ritmo+lado)*.35 if nadando else golpe_de_combate+guardia_de_combate,0,lado*(.45 if nadando else .06))
			var objetivo := (brazo.get_node("Mano") as Node3D).global_position
			if arma != null and not nadando:_resolver_agarre(sufijo,objetivo,arma)
			else:_resolver_brazo(sufijo,objetivo)

	if nado_horizontal and (nadando or absf(_inclinacion.rotation.x)>.01):_pose_nado.aplicar(self,delta)

func _arma_actual() -> ArmaDelGuerrero:
	for hijo in _torso.get_children():
		if hijo is ArmaDelGuerrero and hijo.en_manos:return hijo
	return null

func liberar_portado_para_accion(arma: ArmaDelGuerrero) -> bool:
	if arma!=_arma_de_portado or _portado<=.001 or _brazos_del_clip:return false
	_portado = 0.0
	_bases_portado.clear()
	_polos_portado.clear()
	return true

func ajustar_recorrido_equipo(arma: ArmaDelGuerrero) -> void:
	if not perfil.proteger_cuerpo_equipo:return
	for paso in 3:
		_proteccion_equipo.ajustar(self,arma)
		_aproximar_agarres(arma)
	_proteccion_equipo.separar_corte(self,arma)
	# Abrir un corte para librar el pecho puede bajar el filo: se verifica el apoyo al final.
	if _corte_hacha_en_curso:
		_proteger_hacha_del_suelo(arma,true)
		_proteccion_equipo.ajustar(self,arma)
		_aproximar_agarres(arma)

func _base_de_agarre(sufijo: String,arma: Node3D) -> Basis:
	if _bases_portado.has(sufijo):return _bases_portado[sufijo]
	var base := super._base_de_agarre(sufijo,arma)
	# Las manos tienen geometría reflejada: el cierre hacia X opuesto ya enfrenta las palmas.
	# En este rig Z recorre el ancho de la palma y X su grosor: el mango cruza Z, no X.
	return Basis(-base.z,base.y,base.x)

func centro_de_agarre(sufijo: String) -> Vector3:
	var centro := perfil.centro_mano_cerrada
	if sufijo == "Derecho":centro.x = -centro.x
	return centro

func _resolver_agarre(sufijo: String,objetivo: Vector3,arma: Node3D) -> void:
	super._resolver_agarre(sufijo,objetivo,arma)
	var mano := _huesos["Mano"+sufijo]
	var reposo := esqueleto.get_bone_rest(mano).basis.get_rotation_quaternion()
	var cambio := reposo.inverse()*esqueleto.get_bone_pose_rotation(mano)
	var torsion := wrapf(2*atan2(cambio.y,cambio.w),-PI,PI)
	var exceso := absf(torsion)-deg_to_rad(perfil.limite_torsion_muneca)
	if exceso <= 0:return
	var global_mano := esqueleto.get_bone_global_pose(mano)
	var antebrazo := esqueleto.get_bone_parent(mano)
	var giro := esqueleto.get_bone_pose_rotation(antebrazo)*Quaternion(Vector3.UP,signf(torsion)*exceso)
	esqueleto.set_bone_pose_rotation(antebrazo,giro.normalized())
	var padre := esqueleto.get_bone_global_pose(antebrazo)
	# Mantiene posición y orientación final de la palma al repartir el giro en el antebrazo.
	esqueleto.set_bone_pose_position(mano,padre.affine_inverse()*global_mano.origin)
	esqueleto.set_bone_pose_rotation(mano,(padre.basis.orthonormalized().inverse()*global_mano.basis.orthonormalized()).get_rotation_quaternion())

func _cerrar_dedos(arma: ArmaDelGuerrero,delta: float) -> void:
	if _malla_manos == null:return
	for sufijo: String in ["Derecho","Izquierdo"]:
		var tomar := arma != null and not nadando
		if tomar and sufijo == "Izquierdo" and arma.id == "whip":tomar = false
		if tomar and sufijo == "Derecho" and arma.id == "bow":
			tomar = arma.pose_actual in [ArmaDelGuerrero.Postura.CARGA,ArmaDelGuerrero.Postura.ESTOCADA]
		var relajada := arma==null and _en_suelo and not nadando and _clip_forzado.is_empty() and _estado_locomocion=="carrera"
		var destino := 1.0 if tomar else perfil.dedos_relajados_carrera if relajada else 0.0
		var libre := arma==null and not _brazos_del_clip
		var paso := maxf(.01,perfil.dedos_relajados_carrera)/maxf(.05,perfil.mezcla_dedos_libres) if libre else 1.0/maxf(.05,perfil.mezcla_dedos)
		_cierres_manos[sufijo] = destino if is_zero_approx(delta) else move_toward(_cierres_manos[sufijo],destino,delta*paso)
		var indice: int = _formas_manos.get(sufijo,-1)
		if indice >= 0:_malla_manos.set_blend_shape_value(indice,_cierres_manos[sufijo])

func agarres_pesados_en_reposo(id_arma: String) -> Array[Vector3]:
	var separacion := perfil.separacion_reposo_hacha if id_arma == "war_axe" else perfil.separacion_reposo_mandoble
	return [perfil.mano_pesada_reposo,perfil.mano_pesada_reposo+perfil.eje_pesada_reposo.normalized()*separacion]

func _portar_en_marcha(arma: ArmaDelGuerrero) -> void:
	arma._aplicar()
	var originales: Array[Transform3D] = []
	var destino: Array[Transform3D] = []
	for sufijo: String in ["Derecho","Izquierdo"]:
		var brazo := _torso.get_node("Brazo"+sufijo) as Node3D
		var base := Transform3D(_base_de_agarre(sufijo,arma),(brazo.get_node("Mano") as Node3D).global_position)
		var mano := esqueleto.global_transform*esqueleto.get_bone_global_pose(_huesos["Mano"+sufijo])
		mano.origin = mano*centro_de_agarre(sufijo)
		if _rapidez_visual>perfil.umbral_de_marcha:
			var baja := esqueleto.to_global(_poses_de_reposo[_huesos["Mano"+sufijo]]*centro_de_agarre(sufijo))
			mano.origin = mano.origin.lerp(baja,perfil.relajacion_brazos_marcha)
		if sufijo=="Derecho" and arma.id in ["war_spear","trident","greatsword","war_axe"]:
			var delante := _torso.to_local(mano.origin)
			delante.z = minf(delante.z,-perfil.avance_portado_largo)
			mano.origin = _torso.to_global(delante)
		originales.append(base)
		destino.append(base.interpolate_with(mano,_portado))
		var hombro := esqueleto.to_global(esqueleto.get_bone_global_pose(_huesos["Brazo"+sufijo]).origin)
		var codo := esqueleto.to_global(esqueleto.get_bone_global_pose(_huesos["Antebrazo"+sufijo]).origin)
		_polos_portado[sufijo] = hombro.direction_to(codo)
		if _rapidez_visual>perfil.umbral_de_marcha:_polos_portado[sufijo] = _polos_portado[sufijo].lerp(Vector3.DOWN,perfil.relajacion_brazos_marcha).normalized()
	var direccion := perfil.eje_de_portado_largo if arma.id in ["greatsword","war_axe"] else perfil.eje_de_portado_asta
	var eje := _torso.global_basis.orthonormalized()*direccion
	var separacion := perfil.separacion_portado_pesada if arma.pesada() else perfil.separacion_portado_asta
	var base := _torso.global_basis.orthonormalized()
	var elevacion := perfil.elevacion_portado_pesada if arma.id in ["greatsword","war_axe"] else perfil.elevacion_portado_largo
	var colocadas := arma.portar(destino[0],destino[1],originales[0],originales[1],eje,separacion,elevacion,_portado,base*perfil.eje_de_portado_corto,base*perfil.eje_de_portado_hoja)
	_bases_portado["Derecho"] = colocadas[0].basis.orthonormalized()
	_bases_portado["Izquierdo"] = colocadas[1].basis.orthonormalized()

## Traslada el conjunto rígido, conservando ambas empuñaduras y la orientación del objeto.
func _aproximar_agarres(arma: ArmaDelGuerrero) -> void:
	var palmas: Array[Node3D] = []
	var centros: Array[Vector3] = []
	var radios: Array[float] = []
	for sufijo: String in ["Derecho","Izquierdo"]:
		var palma := _torso.get_node("Brazo"+sufijo+"/Mano") as Node3D
		palmas.append(palma)
		var brazo := _huesos["Brazo"+sufijo]
		var codo := _huesos["Antebrazo"+sufijo]
		var mano := _huesos["Mano"+sufijo]
		var hombro := esqueleto.to_global(esqueleto.get_bone_global_pose(brazo).origin)
		var base_local := esqueleto.global_basis.orthonormalized().inverse()*_base_de_agarre(sufijo,arma)
		var centro := esqueleto.global_basis*(base_local*centro_de_agarre(sufijo))
		centros.append(hombro+centro-palma.global_position)
		var largo := esqueleto.to_global(_reposos[brazo].origin).distance_to(esqueleto.to_global(_reposos[codo].origin))
		largo += esqueleto.to_global(_reposos[codo].origin).distance_to(esqueleto.to_global(_reposos[mano].origin))
		radios.append(largo*perfil.extension_de_agarres-.01)
	# Proyección sobre los dos alcances: acerca el arma sin deformar su mango ni soltar una mano.
	var traslado := Vector3.ZERO
	var correcciones: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO]
	for paso in 12:
		for i in 2:
			var propuesta := traslado+correcciones[i]
			var dentro := centros[i]+(propuesta-centros[i]).limit_length(radios[i])
			correcciones[i] = propuesta-dentro
			traslado = dentro
	arma.global_position += traslado
	for palma in palmas:palma.global_position += traslado

func _resolver_brazo(sufijo: String,objetivo: Vector3) -> void:
	if _brazos_del_clip:
		var hombro := esqueleto.get_bone_global_pose(_huesos["Brazo"+sufijo]).origin
		var codo := esqueleto.get_bone_global_pose(_huesos["Antebrazo"+sufijo]).origin
		var polo_nativo := (esqueleto.global_basis*(codo-hombro)).normalized()
		_resolver_cadena(_huesos["Brazo"+sufijo],_huesos["Antebrazo"+sufijo],_huesos["Mano"+sufijo],objetivo,polo_nativo,estiramiento_maximo)
		return
	if not _polos_portado.has(sufijo) and is_zero_approx(_reposo_pesado):
		super._resolver_brazo(sufijo,objetivo)
		return
	var lado := 1.0 if sufijo == "Derecho" else -1.0
	var polo := _giro.global_basis.orthonormalized()*Vector3(lado*apertura_codo,-.30,avance_codo)
	var bajo := _giro.global_basis.orthonormalized()*Vector3(lado*perfil.polo_pesada_reposo.x,perfil.polo_pesada_reposo.y,perfil.polo_pesada_reposo.z)
	polo = polo.normalized().lerp(bajo.normalized(),_reposo_pesado)
	if _polos_portado.has(sufijo):polo = polo.normalized().lerp(_polos_portado[sufijo],_portado)
	_resolver_cadena(_huesos["Brazo"+sufijo],_huesos["Antebrazo"+sufijo],_huesos["Mano"+sufijo],objetivo,polo,estiramiento_maximo)

func _capturar_mano_del_clip() -> void:
	_mano_del_clip = esqueleto.get_bone_global_pose(_huesos["ManoDerecho"])

func _altura_extremos_hacha(base: Basis,pivote: Vector3) -> float:
	var altura := INF
	for punto in _extremos_hacha:altura = minf(altura,(pivote+base*punto).y)
	return altura

func _actualizar_rumbo_hacha(eje: Vector3,delta: float) -> void:
	var horizontal := eje.slide(Vector3.UP)
	if _rumbo_hacha.is_zero_approx():
		_rumbo_hacha = horizontal.normalized() if horizontal.length() > perfil.umbral_vertical_hacha else _direccion_remate_hacha.normalized()
	if horizontal.length() <= perfil.umbral_vertical_hacha:return
	var giro := _rumbo_hacha.signed_angle_to(horizontal.normalized(),Vector3.UP)
	var paso := deg_to_rad(perfil.velocidad_rumbo_hacha)*delta
	_rumbo_hacha = _rumbo_hacha.rotated(Vector3.UP,clampf(giro,-paso,paso)).normalized()

func _base_remate_hacha(original: Basis,eje: Vector3,horizontal: Vector3,inclinacion: float,giro: float) -> Basis:
	var candidato := (horizontal*cos(inclinacion+giro)+Vector3.UP*sin(inclinacion+giro)).normalized()
	return Basis(Quaternion(eje,candidato))*original

## Corrige el arco alrededor de la empuñadura, midiendo toda la geometría rígida del arma.
func _proteger_hacha_del_suelo(arma: ArmaDelGuerrero,conservar_direccion := false) -> void:
	if arma.id == "war_axe" and not perfil.proteger_recorrido_hacha:return
	if arma.id == "greatsword" and not perfil.proteger_recorrido_mandoble:return
	if arma.id not in ["war_axe","greatsword"]:return
	if not is_instance_valid(_arma_extremos_hacha) or _arma_extremos_hacha != arma:
		_arma_extremos_hacha = arma
		_extremos_hacha.clear()
		for malla: MeshInstance3D in arma.find_children("*","MeshInstance3D",true,false):
			if malla.mesh == null or not malla.is_visible_in_tree():continue
			var local := arma.global_transform.affine_inverse()*malla.global_transform
			for i in 8:_extremos_hacha.append(local*malla.get_aabb().get_endpoint(i))
	if _extremos_hacha.is_empty():return
	var original := arma.global_basis
	var pivote := arma.global_position
	var suelo := global_position.y+perfil.margen_suelo_hacha
	if conservar_direccion:
		# El rumbo ya libra el cuerpo: no volver a girarlo hacia el pecho al revisar el suelo.
		var subida := maxf(0.0,suelo-_altura_extremos_hacha(original,pivote))
		arma.global_position.y += subida
		(_brazo_derecho.get_node("Mano") as Node3D).global_position.y += subida
		(_brazo_izquierdo.get_node("Mano") as Node3D).global_position.y += subida
		return
	var eje := original.y.normalized()
	var horizontal := _rumbo_hacha if not _rumbo_hacha.is_zero_approx() else _direccion_remate_hacha.normalized()
	var inclinacion := asin(clampf(eje.y,-1.0,1.0))
	var segura := _base_remate_hacha(original,eje,horizontal,inclinacion,0.0)
	if _altura_extremos_hacha(segura,pivote) < suelo:
		var inicio := 0.0
		var fin := PI*.5-inclinacion
		segura = _base_remate_hacha(original,eje,horizontal,inclinacion,fin)
		# Si incluso el pomo vertical queda bajo el apoyo, sube ambas manos lo imprescindible.
		pivote.y += maxf(0.0,suelo-_altura_extremos_hacha(segura,pivote))
		for paso in 12:
			var medio := (inicio+fin)*.5
			var candidata := _base_remate_hacha(original,eje,horizontal,inclinacion,medio)
			if _altura_extremos_hacha(candidata,pivote) >= suelo:
				fin = medio
				segura = candidata
			else:inicio = medio
	var posterior := _brazo_derecho.get_node("Mano") as Node3D
	var delantero := _brazo_izquierdo.get_node("Mano") as Node3D
	var apoyo := delantero.global_position-posterior.global_position
	var giro := segura*original.inverse()
	arma.global_transform = Transform3D(segura,pivote)
	posterior.global_position = pivote
	delantero.global_position = pivote+giro*apoyo
	_aproximar_agarres(arma)
	var elevar := maxf(0.0,suelo-_altura_extremos_hacha(arma.global_basis,arma.global_position))
	arma.global_position.y += elevar
	posterior.global_position.y += elevar
	delantero.global_position.y += elevar

## Sigue el clip del cuerpo; adapta ambas palmas y acota el remate del hacha cuando hace falta.
func arma_desde_animacion(arma: ArmaDelGuerrero) -> bool:
	if not _brazos_del_clip or esqueleto == null:return false
	if arma.id=="whip" and _pose_latigo.preparada:
		_pose_latigo.montar(self,arma);return true
	var derecha := esqueleto.to_global(_mano_del_clip*centro_de_agarre("Derecho"))
	var eje_mundo := (esqueleto.global_basis*_mano_del_clip.basis.x).normalized()
	var izquierda := derecha+eje_mundo*perfil.separacion_manos_corte
	var eje := _torso.global_basis.orthonormalized().inverse()*eje_mundo
	if eje.length_squared() < .1:return false
	arma.position = _torso.to_local(derecha)
	arma.quaternion = Quaternion(Vector3.UP,eje.normalized())
	(_brazo_derecho.get_node("Mano") as Node3D).global_position = derecha
	(_brazo_izquierdo.get_node("Mano") as Node3D).global_position = izquierda
	if _corte_hacha_en_curso:_proteger_hacha_del_suelo(arma)
	ajustar_recorrido_equipo(arma)
	derecha = (_brazo_derecho.get_node("Mano") as Node3D).global_position
	izquierda = (_brazo_izquierdo.get_node("Mano") as Node3D).global_position
	_resolver_agarre("Derecho",derecha,arma)
	_resolver_agarre("Izquierdo",izquierda,arma)
	return true

func puede_animar_corte(id_arma: String) -> bool:
	if animador == null or id_arma not in ["war_axe","greatsword"]:return false
	return animador.has_animation(perfil.corte_hacha if id_arma == "war_axe" else perfil.corte_mandoble)

func ejecutar_corte_animado(arma: ArmaDelGuerrero,blanco: Node3D,intenso: bool,al_impactar: Callable) -> void:
	var origen := position
	var hacia := blanco.position-origen
	hacia.y = 0
	var marca := GestosDeCombate.posicion_de_contacto(self,blanco,arma.alcance())
	var nombre := perfil.corte_hacha if arma.id == "war_axe" else perfil.corte_mandoble
	if _guardia_equipo and _poses_equipo.preparar(self,arma.id):nombre=_poses_equipo.nombre(arma.id,false)
	var duracion := perfil.duracion_corte*(1.08 if intenso else 1.0)
	var contacto := perfil.contacto_hacha if arma.id == "war_axe" else perfil.contacto_mandoble
	_corte_hacha_en_curso = arma.id in ["war_axe","greatsword"]
	_rumbo_hacha = Vector3.ZERO
	_direccion_remate_hacha = global_position.direction_to(blanco.global_position).slide(Vector3.UP).normalized()
	if _direccion_remate_hacha.is_zero_approx():_direccion_remate_hacha = -global_basis.z.normalized()
	_clip_forzado = nombre
	_brazos_del_clip = true
	_reproducir(nombre,animador.get_animation(nombre).length/duracion,.10)
	animador.seek(0,true)
	_capturar_mano_del_clip()
	var carga := create_tween()
	carga.tween_property(self,"position",marca,duracion*contacto).set_trans(Tween.TRANS_SINE)
	await carga.finished
	al_impactar.call()
	await get_tree().create_timer(duracion*(1-contacto)).timeout
	# Primero mezcla el cuerpo conservando el montaje nativo; después recupera las empuñaduras.
	# Resolver ambos cambios en un solo cuadro desplaza las manos al cambiar los hombros de pose.
	_clip_forzado=_poses_equipo.nombre(arma.id,true) if _guardia_equipo else perfil.reposo
	_reproducir(_clip_forzado,1.0,perfil.regreso)
	await get_tree().create_timer(perfil.regreso).timeout
	_brazos_del_clip = false
	_clip_forzado = &""
	if _corte_hacha_en_curso:arma.recuperar_desde_pose_actual(perfil.regreso)
	else:arma.colocar(arma.reposo(),perfil.regreso)
	var regreso := create_tween()
	regreso.tween_property(self,"position",origen,perfil.regreso)
	await regreso.finished
	_corte_hacha_en_curso = false

func animar_caida(segundos: float) -> void:
	if animador == null or not animador.has_animation(perfil.muerte):return
	_clip_forzado = perfil.muerte
	_brazos_del_clip = true
	_reproducir(perfil.muerte,animador.get_animation(perfil.muerte).length/maxf(segundos,.30),.06)
	_capturar_mano_del_clip()
	await get_tree().create_timer(maxf(segundos,.30)).timeout

func al_saltar() -> void:
	_en_suelo = false
	var actor:=get_parent() as CharacterBody3D
	var inicial: float=actor.velocity.y if actor!=null else perfil.velocidades_salto_sin_controlador.x
	var caida: float=2*actor.get("altura_de_salto")/maxf(.01,actor.get("tiempo_de_caida")) if actor!=null else perfil.velocidades_salto_sin_controlador.y
	_salto_visual.iniciar(inicial,caida,perfil)

func al_doble_salto() -> void:
	al_saltar()
	_avance_de_la_vuelta = 0

func al_aterrizar() -> void:
	_en_suelo = true
	_salto_visual.aterrizar(perfil)
	Sonido.efecto(&"aterrizaje")

## La arena activa esta representación; el equipo sigue oculto durante la exploración.
func activar_guardia_latigo(activa: bool) -> void:
	_guardia_latigo=activa
	if activa:_pose_latigo.preparar(self)
func volumen_torso_para_latigo() -> Dictionary:
	return _pose_latigo.volumen(self) if _guardia_latigo and _pose_latigo.preparada else {}
func puede_animar_latigo() -> bool:
	_pose_latigo.preparar(self)
	return _pose_latigo.preparada
func ejecutar_latigazo(arma: ArmaDelGuerrero,blanco: Node3D,al_impactar: Callable) -> void:
	activar_guardia_latigo(true)
	var origen:=position
	var marca:=GestosDeCombate.posicion_de_contacto(self,blanco,arma.alcance())
	_clip_forzado=_pose_latigo.CORTE
	_reproducir(_clip_forzado,1.0,.14);animador.seek(0,true);_process(0)
	arma.latigo.reiniciar()
	var carga:=create_tween();carga.tween_property(self,"position",marca,perfil.duracion_latigazo*perfil.contacto_latigazo).set_trans(Tween.TRANS_SINE)
	await carga.finished
	al_impactar.call()
	await get_tree().create_timer(perfil.duracion_latigazo*(1.0-perfil.contacto_latigazo)).timeout
	_clip_forzado=&""
	var regreso:=create_tween();regreso.tween_property(self,"position",origen,perfil.regreso).set_trans(Tween.TRANS_SINE)
	await regreso.finished

## Activado exclusivamente por la copia de combate; la exploración mantiene las armas ocultas.
func activar_guardia_equipo(id: String) -> void:
	_guardia_equipo=_poses_equipo.preparar(self,id)
func animar_accion_equipo(id: String,segundos: float) -> void:
	if not _guardia_equipo or not _poses_equipo.preparar(self,id):return
	_serie_accion_equipo+=1;var serie:=_serie_accion_equipo
	_clip_forzado=_poses_equipo.nombre(id,false)
	_reproducir(_clip_forzado,1.0/maxf(.1,segundos),.10);animador.seek(0,true)
	await get_tree().create_timer(maxf(.1,segundos)).timeout
	if serie==_serie_accion_equipo and is_inside_tree():_clip_forzado=&""

func minimo_contacto_visual() -> float:return perfil.separacion_cuerpos_combate
