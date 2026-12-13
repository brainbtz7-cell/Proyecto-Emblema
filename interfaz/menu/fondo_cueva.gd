extends TextureRect
## Diorama frontal independiente: no instancia Salbruma, personajes, física o guardados.
## Ajustes visuales editables desde el recurso asociado.
@export var ajustes: Resource=preload("res://interfaz/menu/ajustes_cueva.tres")
var vista: SubViewport
var camara: Camera3D
var luz_interior: OmniLight3D
var halo: ShaderMaterial
var material_roca: ShaderMaterial
var sedimento: MultiMeshInstance3D
var tiempo := 0.0
var pulso := 0.0
var _proximo_pulso := 0.0
var _inicio_pulso := -100.0
var _acumulado := 0.0
var _raton := Vector2.ZERO
var _raton_objetivo := Vector2.ZERO
var _azar := RandomNumberGenerator.new()
var _posiciones: Array[Vector3]=[]
var _centro := Vector3(3.1,1.4,-1.5)
var _posicion_camara := Vector3(0,1.8,11)

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode=TextureRect.STRETCH_SCALE
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	_azar.seed=ajustes.semilla
	vista=SubViewport.new()
	vista.name="VistaDeLaCueva"
	vista.own_world_3d=true
	vista.gui_disable_input=true
	vista.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(vista)
	texture=vista.get_texture()
	_construir()
	_proximo_pulso=_azar.randf_range(ajustes.intervalo_pulsos.x,ajustes.intervalo_pulsos.y)
	resized.connect(_dimensionar)
	_dimensionar()

func _dimensionar() -> void:
	if vista==null:return
	var medida:=size.max(Vector2(1,1))
	var factor:=minf(1.0,float(ajustes.alto_maximo)/medida.y)
	vista.size=Vector2i(maxi(1,roundi(medida.x*factor)),maxi(1,roundi(medida.y*factor)))
	vista.render_target_update_mode=SubViewport.UPDATE_ONCE

func _process(delta: float) -> void:
	if not is_visible_in_tree() or not ajustes.animado or not get_window().has_focus():return
	_acumulado+=delta
	if _acumulado<1.0/maxf(1,ajustes.cuadros_por_segundo):return
	var paso:=_acumulado
	_acumulado=0
	avanzar_animacion(paso)
	vista.render_target_update_mode=SubViewport.UPDATE_ONCE

func _input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion:
		_raton_objetivo=(evento.position/size.max(Vector2.ONE)-Vector2(.5,.5)).clamp(Vector2(-.5,-.5),Vector2(.5,.5))*2.0
	elif evento is InputEventMouse and not get_global_rect().has_point(evento.position):_raton_objetivo=Vector2.ZERO

func avanzar_animacion(delta: float) -> void:
	tiempo+=maxf(0,delta)
	if tiempo>=_proximo_pulso:
		_inicio_pulso=tiempo
		_proximo_pulso=tiempo+maxf(ajustes.duracion_pulso+1.0,_azar.randf_range(ajustes.intervalo_pulsos.x,ajustes.intervalo_pulsos.y))
	var edad:=tiempo-_inicio_pulso
	var t:=clampf(edad/maxf(.1,ajustes.duracion_pulso),0,1)
	var envolvente:=pow(sin(t*PI),2.0) if edad>=0 and edad<ajustes.duracion_pulso else 0.0
	pulso=envolvente*(.65+.35*pow(sin(t*PI*2.5),2.0))
	luz_interior.light_energy=ajustes.luz_base+ajustes.luz_destello*pulso
	halo.set_shader_parameter("intensidad",.055+pulso*.17)
	material_roca.set_shader_parameter("tiempo",tiempo)
	_raton=_raton.lerp(_raton_objetivo,1.0-exp(-maxf(0,delta)*2.0))
	camara.position=_posicion_camara+Vector3(_raton.x*ajustes.paralaje+sin(tiempo*.13)*ajustes.deriva,-_raton.y*ajustes.paralaje*.45+sin(tiempo*.17)*ajustes.deriva,0)
	camara.look_at(Vector3(.25,1.25,-3))
	for i in _posiciones.size():
		var base:=_posiciones[i]
		var p:=base+Vector3(sin(tiempo*.15+i)*.09,fposmod(tiempo*.025+i*.113,1.4)-.7,0)
		sedimento.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))

func _construir() -> void:
	var mundo:=Node3D.new();mundo.name="ExteriorSumergido";vista.add_child(mundo)
	var entorno:=WorldEnvironment.new()
	var ambiente:=Environment.new()
	ambiente.background_mode=Environment.BG_COLOR
	ambiente.background_color=ajustes.agua
	ambiente.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color=Color("4b6974")
	ambiente.ambient_light_energy=.65
	ambiente.fog_enabled=true
	ambiente.fog_light_color=ajustes.agua
	ambiente.fog_light_energy=.45
	ambiente.fog_density=.035
	entorno.environment=ambiente;mundo.add_child(entorno)
	var luz:=DirectionalLight3D.new()
	luz.rotation_degrees=Vector3(-48,-28,0);luz.light_color=Color("799da7");luz.light_energy=.65;luz.shadow_enabled=false
	mundo.add_child(luz)
	material_roca=ShaderMaterial.new();material_roca.shader=preload("res://interfaz/menu/cueva_menu.gdshader")
	material_roca.set_shader_parameter("roca",ajustes.roca)
	var suelo:=PlaneMesh.new();suelo.size=Vector2(65,65)
	_malla(mundo,"FondoRocoso",suelo,Vector3(0,-1.4,-7),material_roca)
	_anillo(mundo,"MacizoExterior",true)
	_anillo(mundo,"TunelOscuro",false)
	var piedra:=SphereMesh.new();piedra.radius=1.0;piedra.height=2.0;piedra.radial_segments=12;piedra.rings=6
	for i in 24:
		var a:=TAU*i/24.0
		var posicion:=_centro+Vector3(cos(a)*4.1,sin(a)*3.05,.25+_azar.randf_range(-.3,.4))
		var roca:=_malla(mundo,"RocaDeBoca%d"%i,piedra,posicion,material_roca)
		roca.scale=Vector3(_azar.randf_range(.8,1.6),_azar.randf_range(.55,1.15),_azar.randf_range(.5,1.2))
		roca.rotation=Vector3(_azar.randf(),_azar.randf(),_azar.randf())*TAU
	for i in 9:
		var roca:=_malla(mundo,"PiedraDeFondo%d"%i,piedra,Vector3(_azar.randf_range(-6,9),-1.45,_azar.randf_range(0,7)),material_roca)
		roca.scale=Vector3(_azar.randf_range(.5,1.8),_azar.randf_range(.25,.65),_azar.randf_range(.5,1.2))
	luz_interior=OmniLight3D.new();luz_interior.name="PresenciaDeLaVoz"
	luz_interior.position=_centro+Vector3(-.2,-.25,-7.5)
	luz_interior.light_color=ajustes.presencia;luz_interior.light_energy=ajustes.luz_base
	luz_interior.omni_range=11;luz_interior.omni_attenuation=.8;luz_interior.shadow_enabled=false
	mundo.add_child(luz_interior)
	halo=ShaderMaterial.new();halo.shader=preload("res://interfaz/menu/resplandor_menu.gdshader")
	halo.set_shader_parameter("color_luz",ajustes.presencia)
	var pantalla:=QuadMesh.new();pantalla.size=Vector2(4.5,3.8)
	_malla(mundo,"ResplandorInterior",pantalla,_centro+Vector3(0,0,-10),halo)
	var oscuridad:=StandardMaterial3D.new();oscuridad.albedo_color=Color("02090e");oscuridad.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var fondo:=QuadMesh.new();fondo.size=Vector2(10,9)
	_malla(mundo,"Profundidad",fondo,_centro+Vector3(0,0,-14),oscuridad)
	_particulas(mundo)
	camara=Camera3D.new();camara.name="VistaFrontalExterior";camara.fov=42;camara.near=.2;camara.far=70
	camara.position=_posicion_camara;mundo.add_child(camara);camara.look_at(Vector3(.25,1.25,-3));camara.make_current()

func _anillo(padre: Node3D,nombre: String,exterior: bool) -> void:
	var malla:=SurfaceTool.new();malla.begin(Mesh.PRIMITIVE_TRIANGLES)
	var aros:=2 if exterior else 6
	var segmentos:=48
	for r in aros-1:
		for i in segmentos:
			var puntos: Array[Vector3]=[]
			for indice: Vector2i in [Vector2i(r,i),Vector2i(r+1,i),Vector2i(r+1,i+1),Vector2i(r,i+1)]:
				var angulo:=TAU*indice.y/segmentos
				var capa:=float(indice.x)
				var radio:=1.0+sin(angulo*5+.7)*.045+sin(angulo*9)*.028
				var ancho: float=(3.6 if capa==0 else 24.0) if exterior else 3.6-capa*.24
				var alto: float=(2.65 if capa==0 else 18.0) if exterior else 2.65-capa*.14
				puntos.append(_centro+Vector3(cos(angulo)*ancho*radio,sin(angulo)*alto*radio,(0 if exterior else -capa*2.45)+sin(angulo*7+indice.x)*.16))
			var indices: Array=[0,1,2,0,2,3] if exterior else [0,2,1,0,3,2]
			for j: int in indices:malla.add_vertex(puntos[j])
	malla.generate_normals()
	_malla(padre,nombre,malla.commit(),Vector3.ZERO,material_roca)

func _particulas(padre: Node3D) -> void:
	sedimento=MultiMeshInstance3D.new();sedimento.name="SedimentoSuspendido"
	var multimesh:=MultiMesh.new();multimesh.transform_format=MultiMesh.TRANSFORM_3D
	var punto:=SphereMesh.new();punto.radius=.012;punto.height=.024;punto.radial_segments=4;punto.rings=2
	multimesh.mesh=punto;multimesh.instance_count=ajustes.particulas
	var material:=StandardMaterial3D.new();material.albedo_color=Color(.3,.46,.50,.23);material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	sedimento.multimesh=multimesh;sedimento.material_override=material
	sedimento.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(sedimento)
	for i in ajustes.particulas:
		var posicion:=Vector3(_azar.randf_range(-4,9),_azar.randf_range(-1,6),_azar.randf_range(1,7))
		_posiciones.append(posicion);multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,posicion))

func _malla(padre: Node3D,nombre: String,forma: Mesh,punto: Vector3,material: Material) -> MeshInstance3D:
	var malla:=MeshInstance3D.new();malla.name=nombre;malla.mesh=forma;malla.position=punto;malla.material_override=material
	malla.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(malla)
	return malla
