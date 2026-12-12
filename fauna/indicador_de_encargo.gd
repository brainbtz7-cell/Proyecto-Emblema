extends Label3D
## Marca la criatura mientras una misión activa necesita su objeto o su derrota pendiente.
## Margen sobre la colisión para no incrustar el signo en cabezas o caparazones.
@export var margen_sobre_cabeza := .4
var criatura: Node3D
var _necesaria := false

func _ready() -> void:
	criatura = get_parent() as Node3D
	text = "!"
	billboard = BaseMaterial3D.BILLBOARD_ENABLED
	font_size = 64
	pixel_size = .008
	modulate = Color("ffd447")
	outline_modulate = Color("382b16")
	outline_size = 12
	no_depth_test = false
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cima := 1.4
	for forma: CollisionShape3D in criatura.find_children("*","CollisionShape3D",false,false):
		if forma.shape:
			var caja := forma.shape.get_debug_mesh().get_aabb()
			cima = maxf(cima,forma.position.y+caja.end.y)
	for malla: MeshInstance3D in criatura.get_node("Modelo").find_children("*","MeshInstance3D",true,false):
		if malla.mesh:
			var caja: AABB = (criatura.global_transform.affine_inverse()*malla.global_transform)*malla.get_aabb()
			cima = maxf(cima,caja.end.y)
	position.y = cima+margen_sobre_cabeza
	Encargos.cambiado.connect(_actualizar)
	_actualizar()

func _actualizar() -> void:
	_necesaria = Encargos.hace_falta(criatura.objeto_de_encargo)
	for encargo: Encargo in Encargos.historial():
		if Encargos.estado_de(encargo)!=Encargos.Estado.ACTIVO or encargo.clave_de_conteo!=criatura.derrota_que_cuenta:continue
		if criatura.clave_de_derrota_unica==&"" or not Encargos.contado(encargo,criatura.clave_de_derrota_unica):_necesaria = true
	visible = _necesaria

func _process(_delta: float) -> void:
	# No revela animales escondidos por una misión ni aparece en la presentación del combate.
	var caceria := false
	if criatura.caceria_de_clase!=&"":
		var jugador := get_tree().get_first_node_in_group("protagonista") as Node3D
		if jugador!=null and jugador.estilo_de_pelea is EstiloDelExplorador:
			var c: CaceriasDelExplorador=jugador.estilo_de_pelea.cacerias
			caceria=c.disponible(jugador.nivel_de_prueba) and not c.vinculo and criatura.caceria_de_clase==c.kit.clave_primera_caceria
	visible = not criatura._en_combate and not Interfaz.combate.visible and (_necesaria or caceria)
