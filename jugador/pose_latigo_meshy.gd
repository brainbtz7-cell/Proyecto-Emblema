extends Resource
## Deriva movimientos del rig recibido; cada figura mantiene su biblioteca y su montaje.
const CORTE:=&"Latigo_corte"
const GUARDIA:=&"Latigo_guardia"
var preparada:=false
func preparar(f: Node3D) -> void:
	if preparada:return
	var p: Resource=f.perfil
	if not f.animador.has_animation(p.corte_base_latigo) or not f.animador.has_animation(p.guardia_base_latigo):return
	_crear(f,CORTE,p.corte_base_latigo,false)
	_crear(f,GUARDIA,p.guardia_base_latigo,true)
	preparada=true
func _crear(f: Node3D,nombre: StringName,base: StringName,guardia: bool) -> void:
	var fuente: Animation=f.animador.get_animation(base)
	var a:=Animation.new();a.length=f.perfil.periodo_guardia_latigo if guardia else f.perfil.duracion_latigazo
	a.loop_mode=Animation.LOOP_LINEAR if guardia else Animation.LOOP_NONE
	var n:=ceili(a.length*30)
	for pista in fuente.get_track_count():
		var tipo:=fuente.track_get_type(pista)
		if not tipo in [Animation.TYPE_POSITION_3D,Animation.TYPE_ROTATION_3D,Animation.TYPE_SCALE_3D]:continue
		var id:=a.add_track(tipo);a.track_set_path(id,fuente.track_get_path(pista))
		var ruta:=fuente.track_get_path(pista);var hueso: String=ruta.get_subname(0) if ruta.get_subname_count()>0 else ""
		var i: int=f.esqueleto.find_bone(hueso)
		for k in n+1:
			var t:=a.length*float(k)/n
			var momento: float=f.perfil.instante_guardia_latigo+sin(TAU*t/a.length)*.035 if guardia else fuente.length*lerpf(f.perfil.recorte_latigazo.x,f.perfil.recorte_latigazo.y,t/a.length)
			var valor: Variant=fuente.position_track_interpolate(pista,momento) if tipo==Animation.TYPE_POSITION_3D else fuente.rotation_track_interpolate(pista,momento) if tipo==Animation.TYPE_ROTATION_3D else fuente.scale_track_interpolate(pista,momento)
			if i>=0 and tipo==Animation.TYPE_ROTATION_3D:
				var reposo: Quaternion=f.esqueleto.get_bone_rest(i).basis.get_rotation_quaternion()
				if hueso in ["Cuello","Cabeza"]:valor=reposo
				elif hueso in ["Columna","ColumnaAlta","Torax"]:valor=reposo.slerp(valor,f.perfil.peso_torso_latigo).normalized()
				elif hueso=="Pelvis":valor=_acotar_giro(f,i,valor)
			a.track_insert_key(id,t,valor)
	var biblioteca: AnimationLibrary=f.animador.get_animation_library(&"")
	if biblioteca.has_animation(nombre):biblioteca.remove_animation(nombre)
	biblioteca.add_animation(nombre,a)
func _acotar_giro(f: Node3D,i: int,giro: Quaternion) -> Quaternion:
	var s: Skeleton3D=f.esqueleto;var padre:=s.get_bone_parent(i)
	var conversion:=s.get_bone_global_rest(padre).basis if padre>=0 else Basis.IDENTITY
	var frente: Vector3=(conversion*Basis(giro)).z;frente.y=0
	var esperado:=s.get_bone_global_rest(i).basis.z;esperado.y=0
	if frente.length_squared()<.001 or esperado.length_squared()<.001:return giro
	var angulo:=esperado.normalized().signed_angle_to(frente.normalized(),Vector3.UP)
	var limitado:=clampf(angulo*.22,-deg_to_rad(f.perfil.giro_maximo_latigo),deg_to_rad(f.perfil.giro_maximo_latigo))
	return (conversion.inverse()*Basis(Vector3.UP,limitado-angulo)*conversion*Basis(giro)).get_rotation_quaternion().normalized()
func montar(f: Node3D,arma: ArmaDelGuerrero) -> void:
	var s: Skeleton3D=f.esqueleto
	var mano:=s.get_bone_global_pose(f._huesos.ManoDerecho)
	var palma:=s.to_global(mano*f.centro_de_agarre("Derecho"))
	var eje: Vector3=(s.global_basis*mano.basis.x).normalized()
	arma.global_transform=Transform3D(Basis(Quaternion(Vector3.UP,eje)),palma)
	(f._brazo_derecho.get_node("Mano") as Node3D).global_position=palma
	(f._brazo_izquierdo.get_node("Mano") as Node3D).global_position=s.to_global(s.get_bone_global_pose(f._huesos.ManoIzquierdo)*f.centro_de_agarre("Izquierdo"))
	arma.latigo.process_priority=30
	var fase: float=f.animador.current_animation_position/maxf(.01,f.animador.current_animation_length)
	arma.latigo.tension=smoothstep(.12,.57,fase)*(1.0-smoothstep(.65,.94,fase)) if f._clip_forzado==CORTE else move_toward(arma.latigo.tension,0,.08)
func volumen(f: Node3D) -> Dictionary:
	var s: Skeleton3D=f.esqueleto
	var a:=s.to_global(s.get_bone_global_pose(f._huesos.Pelvis).origin)
	var b:=s.to_global(s.get_bone_global_pose(f._huesos.ColumnaAlta).origin)
	return {"a":a,"b":b,"radio":f.perfil.radio_torso_latigo}
