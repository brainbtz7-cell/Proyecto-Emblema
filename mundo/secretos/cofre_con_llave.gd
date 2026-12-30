@tool
extends "res://mundo/secretos/hallazgo_oculto.gd"
## Llave poseída por el jugador; sin configuración el cofre permanece cerrado.
@export var llave_requerida: Llave
## Un cofre de camino puede abrirse sin llave y usar la recompensa consumible heredada.
@export var requiere_llave := true
## Pieza que se entrega sin equiparla automáticamente.
@export var pieza: PiezaArmadura
## Escala de referencia del modelo original.
@export var tamano_cofre := Vector3(1.2,.8,.9)
## Altura mínima del soporte de madera, ajustada a la pendiente sin modificar terreno.
@export_range(.1,1,.05) var altura_soporte := .35
## Evita acumular el mismo aviso al pulsar repetidamente sobre un cierre bloqueado.
@export_range(.5,5,.1) var pausa_entre_avisos := 2.0

var _figura: Node3D
var _ultimo_aviso := -100000

func _ready() -> void:
	super._ready()
	if Engine.is_editor_hint():return
	if is_instance_valid(_jugador):
		_jugador.llaves.cambiado.connect(_actualizar)
		_jugador.equipo.cambiado.connect(_actualizar)

func _tiene_llave(jugador: Node3D) -> bool:
	return is_instance_valid(jugador) and (not requiere_llave or (llave_requerida!=null and jugador.llaves.tiene(llave_requerida.id)))

func _interactuar(jugador: Node3D) -> void:
	if not _puede_interactuar(jugador):return
	if not _tiene_llave(jugador):
		if Time.get_ticks_msec()-_ultimo_aviso>=pausa_entre_avisos*1000:
			_ultimo_aviso = Time.get_ticks_msec()
			Interfaz.mostrar_aviso_contextual("Cofre cerrado","La cerradura no cede.")
		return
	var antes := revelado
	super._interactuar(jugador)
	if not antes and revelado:_figura.mostrar_abierto(true,true)

func _actualizar() -> void:
	super._actualizar()
	if not revelado:_zona.accion = "Abrir cofre" if _tiene_llave(_jugador) else "Examinar cofre cerrado"

func _posar_cubierta() -> void:
	_figura.mostrar_abierto(revelado)

func _recogido(jugador: Node3D) -> bool:
	return is_instance_valid(jugador) and jugador.equipo.recogido(clave) if pieza else super._recogido(jugador)

func _entregar(jugador: Node3D) -> bool:
	if not _tiene_llave(jugador): return false
	return jugador.equipo.recibir(pieza.id,cantidad,clave) if pieza else super._entregar(jugador)

func _tiene_recompensa() -> bool:
	return pieza!=null or super._tiene_recompensa()

func _nombre_recompensa() -> String:
	return pieza.nombre if pieza else super._nombre_recompensa()

func _destino_recompensa() -> String:
	return "Equipo" if pieza else super._destino_recompensa()

func _generar_visual() -> void:
	var visual: Node3D = $Visual
	for hijo in visual.get_children():hijo.free()
	var barro := _material("736650")
	var metal := _material("8b9590")
	_crear_desvio(visual,barro)
	var planta := Vector2(tamano_cofre.x+.3,tamano_cofre.z+.35)
	var alto := altura_soporte
	for x in [-planta.x*.5,planta.x*.5]:
		for z in [-planta.y*.5,planta.y*.5]:alto = maxf(alto,_apoyado(Vector3(x,0,z)).y+.14)
	var madera := _material("63513e")
	var soporte := BoxMesh.new()
	soporte.size = Vector3(planta.x,.1,planta.y)
	_malla(visual,"PlataformaDeCarga",soporte,madera,Vector3(0,alto-.05,0))
	for x in [-planta.x*.4,planta.x*.4]:
		for z in [-planta.y*.4,planta.y*.4]:
			var pie := _apoyado(Vector3(x,-.03,z))
			var altura := maxf(.02,alto-.1-pie.y)
			var poste := BoxMesh.new()
			poste.size = Vector3(.10,altura,.10)
			_malla(visual,"Apoyo",poste,madera,Vector3(x,pie.y+altura*.5,z))
	_figura = preload("res://mundo/secretos/figura_cofre.tscn").instantiate() as Node3D
	_figura.name = "CofreDeMadera"
	_figura.tamano = tamano_cofre
	_figura.position.y = alto
	visual.add_child(_figura)
	var interior := BoxMesh.new()
	interior.size = Vector3(.85,.02,.7)*tamano_cofre
	_hueco = _malla(visual,"InteriorAbierto",interior,_material("3a3930"),Vector3(0,alto+tamano_cofre.y*.10,0))
	_hueco.visible = false
	_premio = Node3D.new()
	_premio.name = "BrazalesOcultos" if pieza else "CurativoOculto"
	_premio.position.y = alto+tamano_cofre.y*.32
	visual.add_child(_premio)
	for x in ([-.2,.2] if pieza else []):
		var brazal := TorusMesh.new()
		brazal.inner_radius = .08
		brazal.outer_radius = .13
		brazal.rings = 12
		brazal.ring_segments = 6
		var vista := _malla(_premio,"Brazal",brazal,metal,Vector3(x,0,0))
		vista.scale.y = 2.2
		vista.rotation.x = PI*.5
	if not pieza:
		var frasco := SphereMesh.new()
		frasco.radius = .13
		frasco.height = .3
		var recursos := preload("res://mundo/kharzun/recursos_recibidos.gd")
		if recursos.colocar("pocion", _premio, "PocionDeCuracion", Vector3(0,-.12,0), Vector3(.25,.37,.25)) == null:
			_malla(_premio,"Curativo",frasco,_material("ba8860"),Vector3.ZERO)
	_premio.visible = false
	var forma_cuerpo: CollisionShape3D = $CuerpoDelCofre/Forma
	var cuerpo := BoxShape3D.new()
	cuerpo.size = tamano_cofre*Vector3(.88,.75,.88)
	forma_cuerpo.shape = cuerpo
	forma_cuerpo.position.y = alto+cuerpo.size.y*.5
	var forma_soporte: CollisionShape3D = $CuerpoDelCofre/Soporte
	var piso := BoxShape3D.new()
	piso.size = soporte.size
	forma_soporte.shape = piso
	forma_soporte.position.y = alto-.05
	$Interactuable.position.y = alto+tamano_cofre.y*.5
