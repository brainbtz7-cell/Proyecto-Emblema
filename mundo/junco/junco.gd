extends Node3D
## Adapta Junco conservando los nodos, claves de guardado y servicios de la aventura.
const PASO := preload("res://mundo/paso_con_fundido.gd")
const PERFIL := preload("res://mundo/junco/ambiente_junco.tres")
## Posición de acceso en el sendero que ya llega desde Bajíos.
@export var acceso_exterior := Vector2(50,34)
## Retorno separado del límite para evitar rebotes de transición.
@export var retorno_exterior := Vector2(44,34)
## Cada fila contiene etapa y coordenada local. No cambia la identidad de los NPC/encargos.
@export var ubicaciones: Dictionary = {
	"Pescador":[0,Vector3(-21,1.3,5)],"InstructorJunco":[0,Vector3(-10,1.3,12)],
	"JefePesquero":[1,Vector3(13,2.07,-13)],"Tablon":[1,Vector3(-4,1.3,8)],
	"DescansoJunco":[1,Vector3(-14,1.25,-12)],"HerreriaJunco":[1,Vector3(16,1.25,12)],
	"HerreroJunco":[1,Vector3(16,1.53,12.75)],"Guardia":[2,Vector3(16,1.3,4)],
	"Defensas/Entrada":[0,Vector3(-26,1.25,15)],"Defensas/Ribera":[2,Vector3(10,1.25,-13)],
	"Defensas/Muelle":[2,Vector3(16,1.25,13)]}
var etapas: Array[Node3D] = []
var pasos: Array[BoteDeViaje] = []
var acceso: BoteDeViaje
var preparada := false
var _jugador: CharacterBody3D
var _perfil_activo := false
var _alto_anterior := 360
var _msaa_anterior := Viewport.MSAA_DISABLED
var _escala_anterior := Viewport.SCALING_3D_MODE_NEAREST
var _atajos_anteriores := true
var _ambiente_anterior: Environment
var _lejos_anterior := 4000.0
var _reloj := 0.0
func _ready() -> void:
	for nombre: String in ["Llegada","Plaza","Muelle"]:etapas.append(get_node(nombre))
	_jugador = get_parent().get_node("Jugador") as CharacterBody3D
	preparar.call_deferred()
func preparar() -> void:
	var mundo := get_parent()
	for i in 3:await get_tree().physics_frame
	for ruta: String in ubicaciones:
		var nodo := mundo.get_node(ruta) as Node3D
		var fila: Array = ubicaciones[ruta]
		nodo.global_position = etapas[int(fila[0])].to_global(fila[1])
	# Los inmuebles atendidos conservan sus scripts, interior, NPC, precio y reposición.
	var descanso := mundo.get_node("DescansoJunco") as TabernaCostera
	descanso.global_rotation.y = PI
	descanso.terreno_local = etapas[1].terreno
	descanso.identidad = descanso.identidad.duplicate()
	descanso.identidad.inclinacion_camara = -35.0
	mundo.get_node("HerreriaJunco").set("inclinacion_camara",-35.0)
	_adaptar_servicio(descanso,"CasaTaberna",Vector2(12,8))
	_adaptar_servicio(mundo.get_node("HerreriaJunco"),"CasaHerreria",Vector2(6.3,5.1))
	var llegada_o: Array[Marker3D] = []
	var llegada_e: Array[Marker3D] = []
	for i in 3:
		var z := 8.0 if i==0 else 0.0
		llegada_o.append(_entrada(etapas[i],"EntradaOeste",Vector3(-26,1.5,z)))
		llegada_e.append(_entrada(etapas[i],"EntradaEste",Vector3(26,1.5,z)))
	var terreno := mundo.get_node("Terreno") as Terreno
	var regreso := _entrada(self,"RegresoABajios",Vector3(retorno_exterior.x,terreno.altura_en(retorno_exterior.x,retorno_exterior.y)+.15,retorno_exterior.y))
	acceso = _paso(self,"EntradaDesdeBajios",Vector3(acceso_exterior.x,terreno.altura_en(acceso_exterior.x,acceso_exterior.y),acceso_exterior.y),PI/2,llegada_o[0],"Puerto Junco",true)
	_paso(etapas[0],"RegresoABajios",Vector3(-32,1.25,8),PI/2,regreso,"Bajíos de Salbruma",true)
	for i in 2:
		_paso(etapas[i],"SalidaEste",Vector3(32,1.25,8 if i==0 else 0),-PI/2,llegada_o[i+1])
		_paso(etapas[i+1],"SalidaOeste",Vector3(-32,1.25,0),PI/2,llegada_e[i])
	# El embarque y ambos retornos del Bastión ahora apuntan al muelle físico nuevo.
	var rama := mundo.get_node("RamaKlaimyr")
	rama.acceso_bastion.global_position = etapas[2].to_global(Vector3(26,1.4,6))
	rama.get_node("RegresoAlMuelle").global_position = etapas[2].to_global(Vector3(23,1.5,6))
	rama.get_node("RegresoConElJefe").global_position = etapas[2].to_global(Vector3(16,1.5,0))
	rama.embarque = rama.acceso_bastion.global_position
	rama.retorno = rama.get_node("RegresoAlMuelle").global_position
	rama.retorno_del_rescate = rama.get_node("RegresoConElJefe").global_position
	var poblado := mundo.get_node("Poblado") as Area3D
	poblado.global_position = etapas[2].to_global(Vector3(0,2,0))
	var volumen := BoxShape3D.new()
	volumen.size = Vector3(70,8,50)
	poblado.get_node("Forma").shape = volumen
	var reconocimiento := mundo.get_node("Asaltantes")
	reconocimiento.terreno = etapas[2].terreno
	var puntos: Array[Vector3] = [Vector3(-25,1.3,-6),Vector3(-25,1.3,9),Vector3(-10,1.3,4),Vector3(-2,1.3,11),Vector3(12,1.3,14),Vector3(13,1.3,-15),Vector3(18,1.3,-4)]
	for i in 7:reconocimiento.get_node("Puntos").get_child(i).global_position = etapas[2].to_global(puntos[i])
	for rival: Node in reconocimiento.get_children():
		if rival is CharacterBody3D:rival.queue_free()
	reconocimiento.call_deferred("_actualizar")
	var emboscada := mundo.get_node("Emboscada") as Area3D
	emboscada.global_position = etapas[2].to_global(Vector3(-8,1.25,-4))
	emboscada.terreno = etapas[2].terreno
	preparada = true
func _entrada(padre: Node3D,nombre: String,p: Vector3) -> Marker3D:
	var marcador := Marker3D.new()
	marcador.name = nombre
	marcador.position = p
	padre.add_child(marcador)
	return marcador
func _paso(padre: Node3D,nombre: String,p: Vector3,giro: float,destino: Node3D,texto := "",rotulo := false) -> BoteDeViaje:
	var paso := PASO.new() as BoteDeViaje
	paso.name = nombre
	paso.position = p
	paso.rotation.y = giro
	paso.destino = destino
	paso.set("nombre_destino",texto)
	paso.set("mostrar_rotulo",rotulo)
	paso.efecto_de_travesia = &"paso_arena"
	var zona := Interactuable.new()
	zona.name = "Interactuable"
	paso.add_child(zona)
	padre.add_child(paso)
	pasos.append(paso)
	return paso
func _adaptar_servicio(servicio: Node3D,modelo: String,planta_modelo: Vector2) -> void:
	var exterior: Node3D = servicio.get("_exterior")
	for hijo in exterior.get_children():hijo.queue_free()
	var visual := (load("res://mundo/junco_muestra/modelos/%s.glb"%modelo) as PackedScene).instantiate() as Node3D
	var planta: Vector2 = servicio.get("planta")
	var alto: float = servicio.get("altura")
	visual.scale = Vector3(planta.x/planta_modelo.x,alto/2.85,planta.y/planta_modelo.y)
	visual.rotation.y = PI
	visual.position.y = .23-.82*visual.scale.y
	exterior.add_child(visual)
	var corte := preload("res://mundo/junco/corte_de_galeria.gd").new()
	corte.set("servicio",servicio)
	corte.set("modelo",visual)
	servicio.add_child(corte)
	# Plataforma de galería y acceso alineados al suelo del interior conservado (.23 m).
	var fisica := Node3D.new()
	fisica.name = "GaleriaDeJunco"
	servicio.add_child(fisica)
	etapas[1]._caja(fisica,Vector3(0,.15,-planta.y/2-1),Vector3(planta.x+.8,.16,2.6))
	var cuerpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var rampa := ConvexPolygonShape3D.new()
	var puntos := PackedVector3Array()
	for x in [-1.4,1.4]:
		puntos.append(Vector3(x,0,-planta.y/2-3.8))
		puntos.append(Vector3(x,.24,-planta.y/2-2.5))
		puntos.append(Vector3(x,.24,-planta.y/2-.4))
		puntos.append(Vector3(x,0,-planta.y/2-.4))
	rampa.points = puntos
	forma.shape = rampa
	fisica.add_child(cuerpo)
	cuerpo.add_child(forma)
func _physics_process(delta: float) -> void:
	if not preparada:return
	_reloj -= delta
	if _reloj>0:return
	_reloj = .10
	var actual := -1
	for i in etapas.size():
		if etapas[i].contiene(_jugador.global_position):actual = i
		etapas[i].visible = etapas[i].contiene(_jugador.global_position)
	var activo := actual>=0
	if activo!=_perfil_activo:_cambiar_perfil(activo)
func _cambiar_perfil(activo: bool) -> void:
	var camara := _jugador.get_node("Camara/Brazo/Lente") as Camera3D
	var ventana := get_window()
	_perfil_activo = activo
	if activo:
		_alto_anterior = Pixelado.alto_interno
		_msaa_anterior = ventana.msaa_3d
		_escala_anterior = ventana.scaling_3d_mode
		_atajos_anteriores = Pixelado.is_processing_unhandled_key_input()
		_ambiente_anterior = camara.environment
		_lejos_anterior = camara.far
		Pixelado.alto_interno = 8640
		Pixelado.set_process_unhandled_key_input(false)
		ventana.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		ventana.msaa_3d = Viewport.MSAA_4X
		camara.environment = PERFIL
		camara.far = 170
	else:
		Pixelado.alto_interno = _alto_anterior
		Pixelado.set_process_unhandled_key_input(_atajos_anteriores)
		ventana.msaa_3d = _msaa_anterior
		ventana.scaling_3d_mode = _escala_anterior
		camara.environment = _ambiente_anterior
		camara.far = _lejos_anterior
func _exit_tree() -> void:
	if _perfil_activo and is_instance_valid(_jugador):_cambiar_perfil(false)
