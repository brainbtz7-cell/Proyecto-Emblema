extends Node3D
## Plano de la salvación. El doble conserva el rig y las armaduras de la partida.
const ALIENTO := preload("res://efectos/marcas/marca_aliento.gd")
## Altura e inclinación iniciales alineadas con la silueta de la última viñeta.
const PROGRESO_DEL_EMPALME := .32
const INCLINACION_DEL_EMPALME := 72.5
var figura: FiguraPortavoz
var camara: Camera3D
var _camara_previa: Camera3D
var _modelo_original: Node3D
var _modelo_era_visible := true
var _inicio_figura: Vector3
var _luz_de_la_marca: OmniLight3D
var _halo: MeshInstance3D
var _material_del_halo: ShaderMaterial

func preparar(original: FiguraPortavoz,centro: Vector3,ambiente: Environment) -> void:
	_modelo_original=original
	_modelo_era_visible=original.visible
	_camara_previa=get_viewport().get_camera_3d()
	figura=original.duplicate() as FiguraPortavoz
	figura.name="PortavozSuspendido"
	for arma: Node in figura.find_children("*","Node3D",true,false):
		if is_instance_valid(arma) and arma is ArmaDelGuerrero:arma.free()
	add_child(figura)
	figura.set_process(false)
	figura.set_physics_process(false)
	figura.show()
	if figura is FiguraPortavozMeshy:
		figura.animador.advance(0.0)
		figura.animador.stop(true)
	figura.get_node("Inclinacion").transform=Transform3D.IDENTITY
	figura.get_node("Inclinacion/Giro").rotation=Vector3.ZERO
	figura.global_basis=Basis(Vector3.UP,-PI*.5)*Basis(Vector3.RIGHT,deg_to_rad(INCLINACION_DEL_EMPALME))
	figura.global_position=centro
	figura.global_position+=centro-posicion_hueso("Pelvis")
	_reposar_extremidades()
	_inicio_figura=figura.global_position
	original.hide()
	camara=Camera3D.new()
	camara.name="CamaraDeLaSalvacion"
	camara.fov=37
	camara.far=50
	if ambiente!=null:
		var penumbra:=ambiente.duplicate() as Environment
		penumbra.fog_light_color=ambiente.fog_light_color.darkened(.40)
		penumbra.ambient_light_energy=ambiente.ambient_light_energy*.72
		camara.environment=penumbra
	add_child(camara)
	camara.global_position=centro+Vector3(.78,1.85,5.9)
	camara.look_at(centro+Vector3.UP*.16)
	camara.make_current()
	_luz_de_la_marca=OmniLight3D.new()
	_luz_de_la_marca.light_color=Color("ffc88a")
	_luz_de_la_marca.light_energy=0
	_luz_de_la_marca.omni_range=3.2
	_luz_de_la_marca.omni_attenuation=1.2
	figura.add_child(_luz_de_la_marca)
	_luz_de_la_marca.global_position=posicion_hueso("Torax")+Vector3(.16,.65,.64)
	_crear_halo()
	progresar(PROGRESO_DEL_EMPALME)

func _crear_halo() -> void:
	_halo=MeshInstance3D.new()
	_halo.name="ResplandorDeAliento"
	_halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var malla:=QuadMesh.new()
	malla.size=Vector2(4.55,3.40)
	_halo.mesh=malla
	_material_del_halo=ShaderMaterial.new()
	_material_del_halo.shader=preload("res://mundo/kharzun/cueva/halo_salvacion.gdshader")
	_halo.material_override=_material_del_halo
	add_child(_halo)

func posicion_hueso(nombre: String) -> Vector3:
	return figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(figura._huesos[nombre]).origin)

func _reposar_extremidades() -> void:
	var hacia_la_cabeza:=figura.global_basis.y.normalized()
	var frente:=-figura.global_basis.z.normalized()
	var lateral:=figura.global_basis.x.normalized()
	for lado: String in ["Derecho","Izquierdo"]:
		var signo:=1.0 if lado=="Derecho" else -1.0
		_colgar_brazo(lado,hacia_la_cabeza,lateral*signo,signo)
		_colgar("Muslo"+lado,"Pierna"+lado,"Pie"+lado,
			(-hacia_la_cabeza*(.63+.06*signo)+Vector3.DOWN*.64+lateral*.12*signo),frente)
		_orientar_extremo("Pie"+lado,"DedosPie"+lado,
			(Vector3.DOWN*.94-hacia_la_cabeza*.34+lateral*.05*signo).normalized(),.92)

func _colgar_brazo(lado: String,hacia_la_cabeza: Vector3,afuera: Vector3,signo: float) -> void:
	var antebrazo:="Antebrazo"+lado
	var mano:="Mano"+lado
	# Los codos quedan flojos y las manos caen a alturas distintas, por fuera del torso.
	var caida:=(Vector3.DOWN*.92-hacia_la_cabeza*(.34+.12*signo)+afuera*.32).normalized()
	_colgar("Brazo"+lado,antebrazo,mano,caida*(.977+.006*signo),(afuera-hacia_la_cabeza*.23).normalized())
	var eje_del_antebrazo:=posicion_hueso(antebrazo).direction_to(posicion_hueso(mano))
	var palma:=(eje_del_antebrazo+Vector3.DOWN*.12+afuera*.06).normalized()
	_orientar_extremo(mano,"PuntaMano"+lado,palma,1.35)

func _colgar(inicio: String,union: String,fin: String,direccion: Vector3,polo: Vector3) -> void:
	var largo:=posicion_hueso(inicio).distance_to(posicion_hueso(union))+posicion_hueso(union).distance_to(posicion_hueso(fin))
	var destino:=posicion_hueso(inicio)+direccion*largo
	figura._resolver_cadena(figura._huesos[inicio],figura._huesos[union],figura._huesos[fin],destino,polo,1.0)

func _orientar_extremo(hueso: String,extremo: String,direccion: Vector3,angulo_maximo: float) -> void:
	var esqueleto:=figura.esqueleto
	var indice: int=figura._huesos[hueso]
	var origen:=posicion_hueso(hueso)
	var punta:=posicion_hueso(extremo)
	var base_global:=esqueleto.global_basis.orthonormalized()
	var desde:=base_global.inverse()*(punta-origen).normalized()
	var hasta:=base_global.inverse()*direccion
	var giro:=Quaternion(desde,hasta)
	var ajuste:=Basis(Quaternion.IDENTITY.slerp(giro,minf(1,angulo_maximo/maxf(.01,giro.get_angle()))))
	var padre:=esqueleto.get_bone_global_pose(esqueleto.get_bone_parent(indice)).basis.orthonormalized()
	var orientacion:=esqueleto.get_bone_global_pose(indice).basis.orthonormalized()
	esqueleto.set_bone_pose_rotation(indice,(padre.inverse()*ajuste*orientacion).get_rotation_quaternion())

func progresar(fraccion: float) -> void:
	figura.global_position=_inicio_figura+Vector3.UP*(.46*fraccion)
	var brillo:=lerpf(.72,1.0,smoothstep(0.0,.35,fraccion))
	ALIENTO.establecer_resplandor(figura,brillo*ALIENTO.PERFIL.intensidad_salvacion*.8)
	_luz_de_la_marca.light_energy=brillo*1.65
	var frente_a_camara:=camara.global_basis.orthonormalized()
	var centro_del_halo:=posicion_hueso("Torax")+frente_a_camara*Vector3(.39,.34,-.78)
	_halo.global_transform=Transform3D(frente_a_camara,centro_del_halo)
	_material_del_halo.set_shader_parameter("intensidad",brillo)
	_material_del_halo.set_shader_parameter("progreso",fraccion)

func restaurar() -> void:
	if is_instance_valid(_modelo_original):_modelo_original.visible=_modelo_era_visible
	if is_instance_valid(_camara_previa) and _camara_previa.is_inside_tree():_camara_previa.make_current()
