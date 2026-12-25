extends Node3D
## Acabado original de Blender; el piso y el recorrido conservan la física aprobada.
const MODELO="res://mundo/kharzun/cueva/muestra_blender/camara_final.scn"
var recinto: Node3D
var modelo: Node3D
var instalada:=false
func _ready() -> void:
	name="MuestraCamaraFinal"
	var escena:=load(MODELO) as PackedScene
	if escena==null:push_error("No se pudo cargar la muestra de Blender.");return
	modelo=escena.instantiate();add_child(modelo)
	for p: NodePath in [NodePath("Terreno/LechoDeArena"),NodePath("BovedaDeRoca"),NodePath("ParedesRocosas")]:
		var original: MeshInstance3D=recinto.get_node(p)
		original.material_override.set_shader_parameter("corte_muestra_x",recinto.global_position.x+8.5)
	for hijo in recinto.get_children():
		if hijo is MeshInstance3D and hijo.mesh is PrismMesh and hijo.position.x>8.5:hijo.hide()
	var focos: Array=[]
	for hijo in recinto.get_children():
		if hijo is OmniLight3D:focos.append(hijo)
	if focos.size()>=3:
		focos[2].position=Vector3(26,7,2);focos[2].light_color=Color("e4dfcf");focos[2].light_energy=1.7;focos[2].omni_range=23
	for hoja: MeshInstance3D in modelo.find_children("Alga*","MeshInstance3D",true,false):
		var mat:=ShaderMaterial.new();mat.shader=preload("res://mundo/kharzun/cueva/muestra_blender/alga.gdshader");mat.set_shader_parameter("nivel_del_suelo",recinto.global_position.y);hoja.material_override=mat
	_burbujas();instalada=true
func _burbujas() -> void:
	var mat:=StandardMaterial3D.new();mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;mat.albedo_color=Color(.8,.78,.67,.18)
	var esfera:=SphereMesh.new();esfera.radius=.016;esfera.height=.032;esfera.radial_segments=6;esfera.rings=3;esfera.material=mat
	for p: Vector3 in [Vector3(35,.25,7),Vector3(17,.25,-10)]:
		var burbujas:=CPUParticles3D.new();burbujas.name="BurbujasDeFisura";burbujas.amount=7;burbujas.lifetime=10;burbujas.preprocess=3;burbujas.position=p
		burbujas.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX;burbujas.emission_box_extents=Vector3(.15,.05,.15);burbujas.direction=Vector3.UP;burbujas.gravity=Vector3.ZERO;burbujas.initial_velocity_min=.22;burbujas.initial_velocity_max=.42;burbujas.mesh=esfera;add_child(burbujas)
