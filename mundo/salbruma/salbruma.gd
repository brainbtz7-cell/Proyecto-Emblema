extends "res://mundo/nivel_de_prueba.gd"
## La revisión local adapta las posiciones históricas sin alterar inventario o encargos.
const T := preload("res://mundo/salbruma/trazado_salbruma.gd")
const REVISION := 10
const CAMINO_A_JUNCO := preload("res://encargos/la_voz_camino_a_junco.tres")
const PASTO_DE_BAJIOS := preload("res://mundo/salbruma/pasto_de_bajios.gd")
const PAISAJE_DE_BAJIOS := preload("res://mundo/salbruma/paisaje_de_bajios.gd")
const PRIMER_ENCARGO_JUNCO := preload("res://encargos/puerto_junco_pescador_lomos.tres")
var _comprobar_llegada_a_junco := false
const FAROS_ORIGINAL: Array[Vector2] = [Vector2(-33,-123),Vector2(-20,-127),Vector2(-4,-126),Vector2(11,-129),Vector2(24,-135),Vector2(36,-140),Vector2(49,-147),Vector2(62,-155),Vector2(84,-161),Vector2(95,-161)]
const FAROS_REVISION_1: Array[Vector2] = [Vector2(-33,-123),Vector2(-48,-126),Vector2(-62,-137),Vector2(-63,-149),Vector2(-54,-154),Vector2(-44,-153),Vector2(-32,-150),Vector2(-20,-154),Vector2(-10,-160),Vector2(0,-161),Vector2(9,-161)]

class RevisionGeografica extends Node:
	var actual := 9
	func _ready() -> void: add_to_group("persistentes")
	func a_diccionario() -> Dictionary: return {"revision":actual}
	func desde_diccionario(_datos: Dictionary) -> void: pass

func _ready() -> void:
	var revision := RevisionGeografica.new()
	revision.name = "Geografia"
	revision.actual = REVISION
	add_child(revision)
	var h := terreno.altura_en(T.GRUTA.x,T.GRUTA.y)
	$BloqueoGruta.position.y = h
	$FondoGruta.position.y = h+1.48
	$Bardo.position.y = terreno.altura_en(T.BARDO.x,T.BARDO.y)+.1
	var apariciones := preload("res://personajes/apariciones_del_bardo.tscn").instantiate()
	apariciones.name = "Apariciones"
	$Bardo.apariciones = apariciones
	$Bardo.add_child(apariciones)
	super._ready()
	$Jugador.doble_salto=false
	var huellas := preload("res://mundo/salbruma/huellas_del_portavoz.gd").new()
	huellas.name="HuellasDelPortavoz"
	huellas.jugador=jugador
	huellas.arenas.assign([$Junco.terreno,$Albor.terreno])
	for sector: String in ["BordesClausurados","TerrazasRotas","FrenteProfundo"]:
		huellas.tierra.append($Riscabruna.get_node(sector).get_node("Terreno"))
	add_child(huellas)
	var reacciones := preload("res://mundo/salbruma/reacciones_de_los_pueblos.gd").new()
	reacciones.name = "ReaccionesDeLosPueblos"
	add_child(reacciones)
	var caceria: Node3D=load("res://mundo/salbruma/caceria_de_clase.gd").new()
	caceria.name="CaceriaDeClase"
	add_child(caceria)
	var maestro:=preload("res://mundo/salbruma/maestro_y_leyendas.gd").new()
	maestro.name="MaestroYLeyendas"
	add_child(maestro)
	var rescate:=preload("res://mundo/salbruma/rescate_whiskerwolf.gd").new();rescate.name="RescateWhiskerwolf";add_child(rescate)
	var reforzar_pasto := func() -> void:PASTO_DE_BAJIOS.aplicar($Pasto)
	terreno.generado.connect(reforzar_pasto)
	reforzar_pasto.call_deferred()
	var reforzar_arboleda := func() -> void:PAISAJE_DE_BAJIOS.reforzar_arboleda($Arboleda,terreno)
	terreno.generado.connect(reforzar_arboleda)
	reforzar_arboleda.call_deferred()
	_iniciar_camino_a_junco.call_deferred()

func _iniciar_camino_a_junco() -> void:
	if not Guardado.completo_la_huida_de_kharzun() or Encargos.entregado(CAMINO_A_JUNCO.id):
		return
	if Encargos.puede_aceptar(CAMINO_A_JUNCO):
		Encargos.aceptar(CAMINO_A_JUNCO)
		Guardado.solicitar_guardado()
	_comprobar_llegada_a_junco = true


func _physics_process(_delta: float) -> void:
	if not _comprobar_llegada_a_junco:
		return
	if not ($Junco.contiene(jugador.global_position) or Encargos.iniciada(PRIMER_ENCARGO_JUNCO)):
		return
	_comprobar_llegada_a_junco = false
	Encargos.contar(CAMINO_A_JUNCO.clave_de_conteo)
	Encargos.entregar(CAMINO_A_JUNCO)
	Guardado.solicitar_guardado()


func adaptar_guardado(nodos: Dictionary) -> Dictionary:
	var version := int(nodos.get("Geografia",{}).get("revision",0))
	if nodos.is_empty() or version>=REVISION: return nodos
	var nuevos := nodos.duplicate(true)
	var datos: Dictionary = nuevos.get("Jugador",{})
	var valores: Variant = datos.get("posicion",[])
	if valores is Array and valores.size()==3 and valores.all(func(v: Variant) -> bool:return (v is int or v is float) and is_finite(float(v))):
		var original := Vector2(valores[0],valores[2])
		var p := original
		if version==0: p = _a_revision_1(p)
		if version<2: p = _a_revision_2(p)
		if version<3:
			for i in T.NOMBRES_ETAPAS_ANTERIORES.size():
				if p.distance_to(T.RECORTE_RENEGADOS+Vector2(360*i,0))<65:
					p = T.RECORTE_RENEGADOS+Vector2(-22,8)
					break
		if version<4 and Rect2(48,10,70,45).has_point(p):
			var etapa := 2 if p.x>94 else 0 if p.x<64 else 1
			p = Vector2(500*etapa-20,908 if etapa==0 else 904)
		if version<5:
			for i in 3:
				if absf(p.y-900)<80 and absf(p.x-500*i)<80:
					p.x = p.x-500*i+42*i
					break
			if Rect2(-38,-161,72,38).has_point(p):p += Vector2(0,1500)
		var migra_ciudad := false
		if version<6:
			var destino: Vector2 = $Riscabruna.adaptar_posicion_anterior(p)
			migra_ciudad = destino!=p
			p = destino
		if version<7:
			var destino_albor: Vector2 = $Albor.adaptar_posicion_anterior(p)
			migra_ciudad = migra_ciudad or destino_albor!=p
			p = destino_albor
		if version<8 and $Albor.contiene(Vector3(p.x,1.25,p.y)):
			var entrada: Vector3 = $Albor.convertir(Vector3(-26,0,-136))
			p = Vector2(entrada.x,entrada.z)
			migra_ciudad = true
		if version<9 and $Albor.contiene(Vector3(p.x,1.25,p.y)):
			var entrada: Vector3 = $Albor.convertir(Vector3(-29,0,-140))
			p=Vector2(entrada.x,entrada.z)
			migra_ciudad=true
			var huida: Dictionary=nuevos.get("IntrigaAlbor/AcusacionYHuida",{})
			if int(huida.get("fase",0))==2:
				huida["punto"]=5
				nuevos["IntrigaAlbor/AcusacionYHuida"]=huida
		if version<10 and preload("res://mundo/albor/limites_de_albor.tres").dentro_de_vista_cerrada(p,$Albor.distribucion):
			# Recupera solamente guardados dentro de la maqueta exterior, nunca casas del recinto.
			var salida: Vector3=$Albor.distribuir(Vector3(-40,0,-135))+Vector3.LEFT*4
			p=Vector2(salida.x,salida.z)
		if p!=original:
			var region := Suelo.region_en($Jugador,Vector3(p.x,1.25,p.y))
			var piso := region.get_node_or_null("Terreno") as Terreno if region else terreno
			datos["posicion"] = [p.x,piso.altura_en(p.x,p.y)+.2,p.y]
			_apoyar_guardado.call_deferred(p,migra_ciudad)
	nuevos["Geografia"] = {"revision":REVISION}
	return nuevos

## Espera a los colliders: un guardado sobre una pasarela debe apoyarse en la madera.
func _apoyar_guardado(p: Vector2,reunir := false) -> void:
	if not is_inside_tree(): return
	var arbol := get_tree()
	for i in 2:
		await arbol.physics_frame
		if not is_inside_tree(): return
	var actor := $Jugador as CharacterBody3D
	if Vector2(actor.position.x,actor.position.z).distance_to(p)>1: return
	var region := Suelo.region_en(actor,Vector3(p.x,actor.global_position.y,p.y))
	var piso := region.get_node_or_null("Terreno") as Terreno if region else terreno
	var h := piso.altura_en(p.x,p.y)
	var consulta := PhysicsRayQueryParameters3D.create(Vector3(p.x,h+3,p.y),Vector3(p.x,h-2,p.y),1)
	var excluidos: Array[RID] = [actor.get_rid()]
	for cuerpo: Node in get_tree().get_nodes_in_group("sin_superficie_de_apoyo"):
		if cuerpo is CollisionObject3D: excluidos.append(cuerpo.get_rid())
	consulta.exclude = excluidos
	var golpe := actor.get_world_3d().direct_space_state.intersect_ray(consulta)
	if not golpe.is_empty(): actor.teletransportar(golpe.position+Vector3.UP*.12)
	if reunir:arbol.call_group("acompanantes","reunir_tras_viaje",actor)

func _a_revision_1(p: Vector2) -> Vector2:
	if Rect2(96,-201,35,28).has_point(p): return Vector2(p.x-78,-306-p.y)
	if Rect2(45,-183,88,43).has_point(p): return p+Vector2(-84,0)
	if Rect2(20,-162,9,20).has_point(p): return p+Vector2(-78,-16)
	if p.y < -120 and T.distancia_a_tramo(p,FAROS_ORIGINAL)<18: return _proyectar(p,FAROS_ORIGINAL,FAROS_REVISION_1)
	return p

func _a_revision_2(p: Vector2) -> Vector2:
	if Rect2(15,-136,38,32).has_point(p): return p+T.CAYO-Vector2(34,-120)
	if Rect2(-43,-183,77,44).has_point(p): return p+T.PUERTO_ALBOR-Vector2(0,-161)
	if Rect2(-59,-179,11,23).has_point(p): return p+T.GRUTA-Vector2(-54,-163)
	if p.y < -115 and T.distancia_a_tramo(p,FAROS_REVISION_1)<22: return _proyectar(p,FAROS_REVISION_1,T.HACIA_ALBOR)
	if Rect2(-105,-116,85,65).has_point(p): return p+T.MARISMAS-Vector2(-58,-88)
	if p.x<48 and p.y>10 and p.y<55: return Vector2(lerpf(-35,54,clampf(inverse_lerp(-137,54,p.x),0,1)),p.y+8*(1-clampf(inverse_lerp(-137,54,p.x),0,1)))
	if p.distance_to(Vector2(95,-57))<22: return Vector2(108,27)
	return p

func _proyectar(p: Vector2,antes: Array[Vector2],despues: Array[Vector2]) -> Vector2:
	var avance := T.distancia_y_avance(p,antes).y/_longitud(antes)*_longitud(despues)
	for i in range(1,despues.size()):
		var largo := despues[i-1].distance_to(despues[i])
		if avance<=largo: return despues[i-1].lerp(despues[i],avance/largo)
		avance -= largo
	return despues[-1]

func _longitud(tramo: Array[Vector2]) -> float:
	var largo := 0.0
	for i in range(1,tramo.size()): largo += tramo[i-1].distance_to(tramo[i])
	return largo
