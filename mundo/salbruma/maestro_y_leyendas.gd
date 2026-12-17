extends Node3D
## El encargo y los recibos existentes reconstruyen NPC, leyenda y desbloqueo al continuar.
const RAROS := preload("res://encargos/animales_raros.tres")
## Posición respecto del tablón: cerca de la plaza, fuera del paso principal.
@export var retiro_maestro := Vector3(4,0,-3)
## Colina occidental existente, al oeste de Marismas del Caparazón; no amplía el mapa.
@export var colina := Vector2(-150,-25)
## Modelo provisional aprobado de albatros; reemplazable cuando exista lámina propia.
@export var figura_maestro: PackedScene=preload("res://personajes/modelos/habitantes/animados/instructor_albatros.tscn")
var maestro: Node3D
var ejemplar: Node3D
var _lista:=false
var _espera:=0.0

func _ready() -> void:
	Encargos.hito.connect(_al_hito)
	_preparar.call_deferred()

func _preparar() -> void:
	var mundo:=get_parent()
	while not mundo.get_node("Junco").preparada:await get_tree().process_frame
	var base: Node3D=load("res://personajes/aldeano.tscn").instantiate()
	base.set_script(preload("res://personajes/maestro_de_cacerias.gd"))
	base.name="MaestroDeCacerias"
	base.nombre="Maestro de cacerías"
	base.modelo_visual=figura_maestro
	base.encargos.assign([RAROS])
	add_child(base)
	maestro=base
	var sitio: Vector3=mundo.get_node("Tablon").global_position+retiro_maestro
	sitio.y=mundo.get_node("Junco").terreno.altura_en(sitio.x,sitio.z)+.05
	maestro.global_position=sitio
	var tablon:=mundo.get_node("Tablon")
	if not RAROS in tablon.encargos:tablon.encargos.append(RAROS)
	tablon._actualizar()
	# Un claro acotado mantiene legible el encuentro de la cima, sin talar el bosque del recorrido.
	for arbol: Node3D in mundo.get_node("Arboleda").get_children():
		if Vector2(arbol.global_position.x,arbol.global_position.z).distance_to(colina)<9:
			arbol.get_parent().remove_child(arbol);arbol.queue_free()
	_lista=true
	_sincronizar()

func _al_hito(encargo: Encargo,estado: int) -> void:
	if encargo==RAROS and estado==Encargos.Estado.COMPLETADO:FaunaAnomala.habilitar_apariciones()
	if estado==Encargos.Estado.COMPLETADO and encargo.id==&"puerto_junco_ultima_marea":
		Interfaz.mostrar_aviso_contextual("El Maestro de cacerías te busca","Tiene un relato sobre un Uscita azul. Buscalo junto al tablón de Junco.")
	if _lista:_sincronizar()

func _process(delta: float) -> void:
	if not _lista:return
	_espera-=delta
	if _espera>0:return
	_espera=.5
	_sincronizar()

func _sincronizar() -> void:
	if Encargos.entregado(RAROS.id):FaunaAnomala.habilitar_apariciones()
	if is_instance_valid(maestro):maestro._actualizar()
	get_parent().get_node("Tablon")._actualizar()
	if Encargos.estado_de(RAROS)!=Encargos.Estado.ACTIVO:
		if is_instance_valid(ejemplar) and not ejemplar._en_combate:ejemplar.queue_free()
		return
	if is_instance_valid(ejemplar):return
	var mundo:=get_parent()
	var terreno: Terreno=mundo.get_node("Terreno")
	var animal: Node3D=load("res://fauna/uscita.tscn").instantiate()
	animal.name="UscitaDeLaLeyenda"
	animal.anomala=true
	animal.encuentro_unico=true
	animal.ficha_de_combate=preload("res://nucleo/combate/uscita_leyenda_prueba.tres")
	animal.derrota_que_cuenta=RAROS.clave_de_conteo
	animal.clave_de_derrota_unica=&"primera_leyenda"
	animal.objeto_de_encargo=&""
	animal.clave_de_experiencia="leyenda:uscita_azul"
	animal.radio_de_paseo=1.5
	animal.position=to_local(Vector3(colina.x,terreno.altura_en(colina.x,colina.y)+.1,colina.y))
	add_child(animal)
	ejemplar=animal
