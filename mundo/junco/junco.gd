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
## Grupos de composición, conectados físicamente: ya no son etapas de juego.
var etapas: Array[Node3D] = []
@onready var terreno: Terreno = $Terreno
var pasos: Array[BoteDeViaje] = []
var acceso: BoteDeViaje
var preparada := false
var _jugador: CharacterBody3D
func _ready() -> void:
	for nombre: String in ["Llegada","Plaza","Muelle"]:etapas.append(get_node(nombre))
	_jugador = get_parent().get_node("Jugador") as CharacterBody3D
	add_to_group("regiones_de_ambiente")
	set_meta("nombre_escenario","Puerto Junco")
	set_meta("pueblo_unificado",true)
	set_meta("plano_rect",Rect2(-42,-30,163,60))
	set_meta("origen_plano",Vector3(0,0,900))
	set_meta("ambiente",PERFIL)
	set_meta("puntos_del_plano",[{"posicion":Vector2(-32,8),"nombre":"Salida a Bajíos"},{"posicion":Vector2(110,6),"nombre":"Barca al Bastión"}])
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://mundo/junco/suelo_del_pueblo.gdshader")
	mat.set_shader_parameter("color_suelo",preload("res://mundo/junco_muestra/texturas/suelo_color.png"))
	mat.set_shader_parameter("normal_suelo",preload("res://mundo/junco_muestra/texturas/suelo_normal.png"))
	mat.set_shader_parameter("camino_bajios",get_parent().get_node("Terreno").material.get_shader_parameter("mascara_camino"))
	terreno.material = mat
	preload("res://mundo/costa/agua_de_recinto.gd").crear(self,terreno,_jugador,Rect2(-218,640,520,520))
	preparar.call_deferred()
func preparar() -> void:
	var mundo := get_parent()
	for i in 3:await get_tree().physics_frame
	for ruta: String in ubicaciones:
		var nodo := mundo.get_node(ruta) as Node3D
		var fila: Array = ubicaciones[ruta]
		nodo.global_position = etapas[int(fila[0])].to_global(fila[1])
	var pescador := mundo.get_node("Pescador") as DadorDeEncargos
	FiguraHabitante.asignar_oficio(pescador,&"pescador",pescador.nombre)
	pescador.orientacion_al_tablon = "¡Llegaste justo para que me tome un respiro! Soy pescador de Junco. Si querés darnos una mano, seguí hasta la plaza. Dejé mis pedidos en el tablón. Ahí mismo los podés aceptar y entregar lo que consigas."
	pescador._actualizar()
	mundo.get_node("HerreroJunco").conversacion = "Entrá. Si el yunque está callado es porque justo me agarraste tomando aire. ¿Ves esas tenazas con el mango torcido? Son las primeras que hice. Todavía son las que mejor me calzan."
	# Los inmuebles atendidos conservan sus scripts, interior, NPC, precio y reposición.
	var descanso := mundo.get_node("DescansoJunco") as TabernaCostera
	descanso.global_rotation.y = PI
	descanso.terreno_local = etapas[1].terreno
	descanso.identidad = descanso.identidad.duplicate()
	descanso.identidad.inclinacion_camara = -35.0
	mundo.get_node("HerreriaJunco").set("inclinacion_camara",-35.0)
	_adaptar_servicio(descanso,"CasaTaberna",Vector2(12,8))
	_adaptar_servicio(mundo.get_node("HerreriaJunco"),"CasaHerreria",Vector2(6.3,5.1))
	var apoyo := _entrada(etapas[0],"EntradaOeste",Vector3(-26,1.5,8))
	var continental := mundo.get_node("Terreno") as Terreno
	var regreso := _entrada(self,"RegresoABajios",Vector3(retorno_exterior.x,continental.altura_en(retorno_exterior.x,retorno_exterior.y)+.15,retorno_exterior.y))
	acceso = _paso(self,"EntradaDesdeBajios",Vector3(acceso_exterior.x,continental.altura_en(acceso_exterior.x,acceso_exterior.y),acceso_exterior.y),-PI/2,apoyo,"Puerto Junco",false)
	var limite := preload("res://mundo/pueblos/limite_punteado.gd").new()
	limite.name = "LineaPunteada"
	limite.terreno = continental
	acceso.add_child(limite)
	var cierre := preload("res://mundo/junco/cierre_rocoso_del_acceso.gd").new()
	cierre.name = "CierreRocosoExterior"
	cierre.terreno = continental
	add_child(cierre)
	# Una partida anterior puede haber quedado sobre el terreno que ahora ocupa el cierre.
	# Se comprueba solo al cargar, sin restaurar la antigua entrada automática por los lados.
	if cierre.necesita_recolocar(_jugador.global_position):_jugador.teletransportar(regreso.global_position)
	var interior := preload("res://mundo/junco/cierre_rocoso_del_acceso.gd").new()
	interior.name = "CierreRocosoInterior"
	interior.terreno = terreno
	interior.recinto = Rect2(-38,872,143,56)
	interior.centro_del_paso = 908.0
	interior.ancho_del_paso = 7.0
	interior.interior_es_vista = false
	interior.pasos_ribera = [Vector2(889.5,894.5),Vector2(903.5,908.5)]
	for barrio in etapas:
		for arbol: Node3D in barrio.get_node("Vegetacion").get_children():
			if arbol.is_in_group("palmeras_de_playa"):
				interior.arboles_adicionales.append(Vector2(arbol.global_position.x,arbol.global_position.z))
	add_child(interior)
	if interior.necesita_recolocar(_jugador.global_position):_jugador.teletransportar(apoyo.global_position)
	_despejar_viviendas_del_muelle(_jugador)
	_paso(etapas[0],"RegresoABajios",Vector3(-32,1.25,8),PI/2,regreso,"Bajíos de Salbruma",true)
	preload("res://mundo/pueblos/presentacion_de_pueblo.gd").vista(self,[etapas[0].arquitectura],Vector3(77,.7,-862))
	# El embarque y ambos retornos del Bastión ahora apuntan al muelle físico nuevo.
	var rama := mundo.get_node("RamaKlaimyr")
	rama.configurar_barcas(etapas[2].barcas)
	rama.get_node("RegresoAlMuelle").global_position = etapas[2].to_global(Vector3(23,1.5,6))
	rama.get_node("RegresoConElJefe").global_position = etapas[2].to_global(Vector3(16,1.5,0))
	rama.embarque = rama.acceso_bastion.global_position
	rama.retorno = rama.get_node("RegresoAlMuelle").global_position
	rama.retorno_del_rescate = rama.get_node("RegresoConElJefe").global_position
	var poblado := mundo.get_node("Poblado") as Area3D
	poblado.global_position = Vector3(42,2,900)
	var volumen := BoxShape3D.new()
	volumen.size = Vector3(160,8,50)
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
	preload("res://mundo/perfil_visual_regional.gd").registrar(self,contiene,PERFIL,320)
	var casas: Array[Dictionary] = []
	for barrio in etapas:
		for solar: Node3D in barrio.solares:
			var planta: Vector2 = solar.get_meta("planta") if solar.has_meta("planta") else solar.get("planta")
			casas.append({"posicion":Vector2(solar.global_position.x,solar.global_position.z-900),"planta":planta,"giro":solar.global_rotation.y})
	set_meta("casas_del_plano",casas)
	preload("res://mundo/pueblos/paisaje_del_pueblo.gd").ambientar_junco(self,terreno)
	preparada = true

## Los guardados previos pueden haber quedado dentro de la nueva huella de una casa cerrada.
func _despejar_viviendas_del_muelle(actor: CharacterBody3D) -> void:
	for casa: Node3D in etapas[2].solares:
		var local := casa.to_local(actor.global_position)
		var mitad: Vector2 = casa.get("planta")*.5
		if absf(local.x)<mitad.x+.35 and absf(local.z)<mitad.y+.35 and absf(local.y)<2.2:
			var despeje: Vector3 = etapas[2].to_global(Vector3(-10,1.5,0))
			actor.teletransportar(despeje)
			return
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
	preload("res://mundo/edificios/fachada_de_junco.gd").adaptar_servicio(servicio,modelo,planta_modelo)
func contiene(p: Vector3) -> bool:
	return Rect2(-48,855,180,90).has_point(Vector2(p.x,p.z))
