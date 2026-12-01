@tool
extends Node3D
## Presentación original de prueba; no decide condiciones de apertura ni entrega premios.
## Tamaño exterior en metros.
@export var tamano := Vector3(1.2,.8,.9)
## Paleta de madera húmeda y herrajes costeros.
@export var color_madera := Color("796044")
## Color del cierre, bisagras y bandas metálicas.
@export var color_hierro := Color("626e6b")
## Muestra abierta la tapa para inspeccionar el modelo.
@export var abierto := false:
	set(valor):
		abierto = valor
		_posar()
## Reconstruye las piezas al editar medidas o materiales.
@export_tool_button("Reconstruir cofre", "Reload") var _boton_reconstruir := _construir

var _tapa: Node3D
var _cierre: Node3D
var _animacion: Tween

func _ready() -> void:
	_construir()

func mostrar_abierto(valor: bool, animar := false) -> void:
	abierto = valor
	if animar and not Engine.is_editor_hint() and is_instance_valid(_tapa):
		_tapa.rotation.x = 0.0 if valor else deg_to_rad(-105)
		_animacion = create_tween()
		_animacion.tween_property(_tapa,"rotation:x",deg_to_rad(-105) if valor else 0.0,.35).set_trans(Tween.TRANS_SINE)

func _posar() -> void:
	if _animacion and _animacion.is_valid():_animacion.kill()
	if is_instance_valid(_tapa):_tapa.rotation.x = deg_to_rad(-105) if abierto else 0.0
	if is_instance_valid(_cierre):_cierre.visible = not abierto

func _material(color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/toon.gdshader")
	material.set_shader_parameter("color",color)
	return material

func _bloque(padre: Node3D,nombre: String,p: Vector3,medida: Vector3,material: Material) -> MeshInstance3D:
	var pieza := MeshInstance3D.new()
	pieza.name = nombre
	var malla := BoxMesh.new()
	malla.size = medida
	pieza.mesh = malla
	pieza.material_override = material
	pieza.position = p
	padre.add_child(pieza,true)
	return pieza

func _construir() -> void:
	if not is_inside_tree():return
	if _animacion and _animacion.is_valid():_animacion.kill()
	for hijo in get_children():hijo.free()
	var escala := tamano.clamp(Vector3.ONE*.2,Vector3.ONE*5)
	var madera := _material(color_madera)
	var oscura := _material(color_madera.darkened(.2))
	var clara := _material(color_madera.lightened(.1))
	var hierro := _material(color_hierro)
	var sombra := _material(Color("282e2b"))
	var cuerpo := Node3D.new()
	cuerpo.name = "Cuerpo"
	cuerpo.scale = escala
	add_child(cuerpo)
	_bloque(cuerpo,"Fondo",Vector3(0,.05,0),Vector3(1,.10,1),oscura)
	for x in [-.47,.47]:_bloque(cuerpo,"Costado",Vector3(x,.41,0),Vector3(.06,.72,1),madera)
	for z in [-.47,.47]:
		for i in 3:_bloque(cuerpo,"Tablon",Vector3(0,.19+i*.23,z),Vector3(.88,.21,.06),clara if i%2==0 else madera)
	for x in [-.34,.34]:
		for z in [-.507,.507]:_bloque(cuerpo,"Herraje",Vector3(x,.41,z),Vector3(.075,.74,.025),hierro)
	_tapa = Node3D.new()
	_tapa.name = "TapaArticulada"
	_tapa.position = Vector3(0,.78,-.5)*escala
	_tapa.scale = escala
	add_child(_tapa)
	for i in 5:_bloque(_tapa,"TablaDeTapa",Vector3(-.4+i*.2,.07,.5),Vector3(.19,.14,1),clara if i%2==0 else madera)
	for x in [-.34,.34]:
		_bloque(_tapa,"Banda",Vector3(x,.153,.5),Vector3(.075,.025,1.03),hierro)
		_bloque(cuerpo,"Bisagra",Vector3(x,.74,-.52),Vector3(.09,.14,.045),hierro)
	_cierre = Node3D.new()
	_cierre.name = "CierreVisible"
	_cierre.scale = escala
	add_child(_cierre)
	_bloque(_cierre,"Cerradura",Vector3(0,.62,.535),Vector3(.17,.23,.055),hierro)
	_bloque(_cierre,"OjoDeLlave",Vector3(0,.62,.567),Vector3(.04,.095,.012),sombra)
	_posar()
