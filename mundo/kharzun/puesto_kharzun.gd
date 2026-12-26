extends Node3D
signal usado(jugador: Jugador)
@export var titulo := "Instructor"
@export var accion := "Hablar"
## Opcional: conserva el figurante actual si no hay un diseño específico aprobado.
@export var modelo: PackedScene
var velocidad_narrativa := Vector3.ZERO
var zona: Interactuable
var rotulo: Label3D
var figura: Node3D
func _ready() -> void:
	add_to_group("personajes_con_nombre")
	var recurso: PackedScene=modelo if modelo!=null else load("res://personajes/modelos/klaimyr/bandido_robusto_jugable.tscn")
	figura=recurso.instantiate()
	figura.name="Modelo";figura.rotation.y=PI;add_child(figura)
	zona=Interactuable.new();zona.name="Interactuable";zona.accion=accion
	var forma:=CollisionShape3D.new();var esfera:=SphereShape3D.new();esfera.radius=1.4;forma.shape=esfera;forma.position.y=.8;zona.add_child(forma);add_child(zona)
	zona.usado.connect(func(jugador: Jugador) -> void:usado.emit(jugador))
	rotulo=Label3D.new();rotulo.text=titulo;rotulo.position.y=2.5;rotulo.font=preload("res://interfaz/fuentes/cormorant_garamond.ttf");rotulo.font_size=40;rotulo.pixel_size=.008;rotulo.billboard=BaseMaterial3D.BILLBOARD_ENABLED;add_child(rotulo)
func _process(delta: float) -> void:
	if figura.has_method("animar"):figura.animar(delta,velocidad_narrativa,5.5,true,velocidad_narrativa.normalized() if velocidad_narrativa.length_squared()>.001 else Vector3.BACK)
func habilitar(valor: bool) -> void:
	zona.disponible=valor;rotulo.text=("! " if valor else "")+titulo

func mirar_hacia(destino: Vector3) -> void:
	var punto:=Vector3(destino.x,figura.global_position.y,destino.z)
	if figura.global_position.distance_squared_to(punto)>.001:figura.look_at(punto)
