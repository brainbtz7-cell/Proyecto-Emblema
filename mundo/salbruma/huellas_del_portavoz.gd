extends MultiMeshInstance3D
## Un lote visual temporal. Solo se consulta el suelo al imprimir una pisada.

const TRAZADO := preload("res://mundo/salbruma/trazado_salbruma.gd")
const MAX_HUELLAS := 96
## Tiempo antes de que se borre la marca del suelo.
@export_range(3,30,.5) var duracion := 13.0
var jugador: CharacterBody3D
var arenas: Array[Terreno] = []
var tierra: Array[Terreno] = []
var _material: ShaderMaterial
var _anterior := Vector3.ZERO
var _distancia := 0.0
var _reloj := 0.0
var _ultima_marca := 0.0
var _siguiente := 0
var _izquierda := false

func _ready() -> void:
	top_level=true
	global_transform=Transform3D.IDENTITY
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var marca := QuadMesh.new()
	marca.size=Vector2(.38,.61)
	_material=ShaderMaterial.new()
	_material.shader=preload("res://mundo/salbruma/huella_en_suelo.gdshader")
	_material.set_shader_parameter("duracion",duracion)
	marca.material=_material
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data=true
	multimesh.mesh=marca
	multimesh.instance_count=MAX_HUELLAS
	multimesh.visible_instance_count=0
	_anterior=jugador.global_position

func _physics_process(delta: float) -> void:
	_reloj+=delta
	if multimesh.visible_instance_count>0:
		_material.set_shader_parameter("reloj",_reloj)
		if _reloj-_ultima_marca>=duracion:
			multimesh.visible_instance_count=0
			_siguiente=0
	var posicion := jugador.global_position
	var avance := posicion-_anterior
	_anterior=posicion
	if jugador.nadando or not jugador.is_on_floor() or avance.length_squared()>2.25:
		_distancia=0.0
		return
	if Interfaz.ocupada():return
	avance.y=0.0
	var longitud := avance.length()
	if longitud<.003:return
	_distancia+=longitud
	var paso := lerpf(.66,1.01,smoothstep(3.1,7.5,longitud/maxf(delta,.001)))
	if _distancia<paso:return
	_distancia=fmod(_distancia,paso)
	_izquierda=not _izquierda
	var direccion := avance.normalized()
	var lado := direccion.cross(Vector3.UP)
	var punto := posicion+lado*(-.16 if _izquierda else .16)-direccion*.12
	_imprimir(punto,direccion,_izquierda)

func _imprimir(punto: Vector3,direccion: Vector3,izquierda: bool) -> void:
	var impacto := Suelo.apoyo_cercano(self,punto,.44,.52)
	if impacto.is_empty():return
	var suelo := impacto.collider as Terreno
	var superficie := _tono_del_suelo(suelo,impacto.position)
	if superficie<0.0:return
	var normal: Vector3 = impacto.normal
	if normal.y<.74:return
	var frente := direccion.slide(normal).normalized()
	var base := Basis(frente.cross(normal),frente,normal)
	multimesh.set_instance_transform(_siguiente,Transform3D(base,impacto.position+normal*.012))
	multimesh.set_instance_custom_data(_siguiente,Color(_reloj,superficie,1.0 if izquierda else 0.0,1.0))
	_ultima_marca=_reloj
	_material.set_shader_parameter("reloj",_reloj)
	multimesh.visible_instance_count=maxi(multimesh.visible_instance_count,_siguiente+1)
	_siguiente=(_siguiente+1)%MAX_HUELLAS

## -1 significa que la superficie no recibe huellas. 0 es tierra y 1 es arena.
func _tono_del_suelo(suelo: Terreno,punto: Vector3) -> float:
	if suelo==null:return -1.0
	if suelo in tierra:return 0.0
	var agua := suelo.get_parent().get_node_or_null("Agua") as Node3D
	if agua!=null and punto.y<=agua.global_position.y+.035:return -1.0
	if suelo in arenas:return 1.0
	if suelo is TerrenoSalbruma:
		var local := suelo.to_local(punto)
		var arena := TRAZADO.peso_costero(Vector2(local.x,local.z),local.y)
		if arena>.48:return arena
		if suelo.cobertura_de_camino(Vector2(punto.x,punto.z))>.25:return 0.0
	return -1.0
