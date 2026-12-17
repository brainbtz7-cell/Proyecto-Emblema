extends "res://interfaz/retrato_de_equipo.gd"
## Retrato estático de la figura real: no añade una segunda animación continua al HUD.
@export var encuadre := .58
func _ready() -> void:
	super._ready()
	custom_minimum_size=Vector2(72,72)
	stretch_shrink=1
	var mascara:=ShaderMaterial.new()
	mascara.shader=preload("res://interfaz/retrato_circular.gdshader")
	material=mascara
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
func actualizar(jugador: Node3D) -> void:
	if is_instance_valid(modelo) and _origen==jugador.modelo:return
	super.actualizar(jugador)
	_refrescar_al_preparar.call_deferred()
func _encuadrar() -> void:
	if not is_instance_valid(modelo):return
	var rig:=modelo.get("esqueleto") as Skeleton3D
	var hueso:=rig.find_bone("Cabeza") if rig!=null else -1
	if hueso<0:
		super._encuadrar()
	else:
		var centro: Vector3=rig.to_global(rig.get_bone_global_pose(hueso).origin)-Vector3.UP*.03
		camara.position=centro+Vector3(1,.18,-2).normalized()*3
		camara.look_at(centro)
		camara.size=encuadre
	vista.render_target_update_mode=SubViewport.UPDATE_ONCE
func _al_cambiar_visibilidad() -> void:
	vista.render_target_update_mode=SubViewport.UPDATE_ONCE if is_visible_in_tree() else SubViewport.UPDATE_DISABLED

func _refrescar_al_preparar() -> void:
	# La primera textura puede preceder al reparto de tamaños del contenedor.
	for i in 3:await get_tree().process_frame
	if not is_instance_valid(modelo):return
	_encuadrar()
	vista.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	for i in 3:await get_tree().process_frame
	if is_instance_valid(modelo):vista.render_target_update_mode=SubViewport.UPDATE_DISABLED
