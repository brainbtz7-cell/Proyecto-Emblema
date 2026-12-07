extends Node3D
## Rocas bajas y bloqueo técnico de salto; solo queda abierto el paso señalado.
@export var terreno: Terreno
## Huella exterior, en coordenadas del continente; no cambia el tamaño del pueblo jugable.
@export var recinto := Rect2(50,9,63,46)
@export var centro_del_paso := 34.0
@export var ancho_del_paso := 5.0
## Altura visible sobre tierra o agua. El bloqueo de salto se configura aparte.
@export var altura_minima := .75
@export var separacion := 1.55
## Bloqueo autorizado por el creador: la cámara lo ignora y no sirve como suelo.
@export var altura_bloqueo := 5.0
## Espacio libre entre la huella de cada roca y el centro de los troncos.
@export var margen_arboles := 2.0
@export var semilla := 412210
## El cierre continental también retira partidas antiguas del interior de su vista decorativa.
@export var interior_es_vista := true
## Vanos de la ribera expresados como inicio y fin en Z. Permiten alcanzar los muelles físicos.
@export var pasos_ribera: Array[Vector2] = []
## Árboles de otros recintos que también deben quedar libres de rocas.
@export var arboles_adicionales: Array[Vector2] = []
var _puntos_base := PackedVector3Array()
var _modelo: PackedScene = preload("res://mundo/junco_muestra/modelos/Roca.glb")
var _azar := RandomNumberGenerator.new()
var _arboles: Array[Vector2] = []
var _huellas: Array[Rect2] = []
var _tramos_bloqueados: Array[PackedVector2Array] = []
func necesita_recolocar(punto: Vector3) -> bool:
	var p := Vector2(punto.x,punto.z)
	var paso := Rect2(recinto.position.x-5,centro_del_paso-ancho_del_paso*.5,10,ancho_del_paso)
	if paso.has_point(p):return false
	if interior_es_vista and recinto.has_point(p):return true
	for huella in _huellas:
		if huella.grow(.35).has_point(p):return true
	for tramo in _tramos_bloqueados:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,tramo[0],tramo[1]))<.6:return true
	return false
func _ready() -> void:
	_azar.seed = semilla
	for arbol: Node3D in get_parent().get_parent().get_node("Arboleda").get_children():
		_arboles.append(Vector2(arbol.global_position.x,arbol.global_position.z))
	_arboles.append_array(arboles_adicionales)
	var original := _modelo.instantiate() as Node3D
	_reunir_vertices(original,Transform3D.IDENTITY)
	original.free()
	var x := recinto.position.x
	var z := recinto.position.y
	_tramo("FrenteNorte",Vector2(x,z),Vector2(x,centro_del_paso-ancho_del_paso*.5))
	_tramo("FrenteSur",Vector2(x,centro_del_paso+ancho_del_paso*.5),Vector2(x,recinto.end.y))
	_tramo("LateralNorte",Vector2(x,z),Vector2(recinto.end.x,z))
	_tramo("LateralSur",Vector2(x,recinto.end.y),recinto.end)
	var comienzo := z
	for vano in pasos_ribera:
		_tramo("Ribera",Vector2(recinto.end.x,comienzo),Vector2(recinto.end.x,vano.x))
		comienzo = vano.y
	_tramo("Ribera",Vector2(recinto.end.x,comienzo),recinto.end)
func _reunir_vertices(nodo: Node3D,anterior: Transform3D) -> void:
	var transformacion := anterior*nodo.transform
	if nodo is MeshInstance3D:
		var malla := (nodo as MeshInstance3D).mesh
		for superficie in malla.get_surface_count():
			var vertices: PackedVector3Array = malla.surface_get_arrays(superficie)[Mesh.ARRAY_VERTEX]
			for v in vertices:_puntos_base.append(transformacion*v)
	for hijo in nodo.get_children():
		if hijo is Node3D:_reunir_vertices(hijo,transformacion)
func _tramo(nombre: String,desde: Vector2,hasta: Vector2) -> void:
	var grupo := Node3D.new()
	grupo.name = nombre
	add_child(grupo)
	var largo := desde.distance_to(hasta)
	var huella := minf(3.1,largo)
	var eje := desde.direction_to(hasta)
	var cantidad := maxi(1,ceili((largo-huella)/separacion))
	var anterior := desde
	for i in cantidad+1:
		var centro := desde+eje*(huella*.5+(largo-huella)*float(i)/cantidad)
		var longitud := huella
		if i>0 and i<cantidad:
			var normal := eje.orthogonal()
			var curva := sin(float(i)/cantidad*PI)*2.0
			if nombre=="LateralNorte":centro.y -= curva
			elif nombre=="LateralSur":centro.y += curva
			elif nombre=="Ribera":centro.x += curva
			centro += normal*_azar.randf_range(-.7,.7)
			longitud = _azar.randf_range(2.7,3.4)
		var tamano := Vector2(longitud,_azar.randf_range(2.0,2.5)) if absf(eje.x)>.5 else Vector2(_azar.randf_range(2.0,2.5),longitud)
		_crear_bloqueo(grupo,anterior,centro)
		anterior = centro
		var libre := true
		for arbol in _arboles:
			var distancia := ((arbol-centro).abs()-tamano*.5).max(Vector2.ZERO).length()
			if distancia<margen_arboles:libre = false; break
		if libre:_roca(grupo,centro,tamano)
	_crear_bloqueo(grupo,anterior,hasta)
func _crear_bloqueo(grupo: Node3D,a: Vector2,b: Vector2) -> void:
	if a.distance_to(b)<.01:return
	_tramos_bloqueados.append(PackedVector2Array([a,b]))
	var minimo := INF
	var maximo := 0.0
	for i in 5:
		var p := a.lerp(b,i/4.0)
		var h := terreno.altura_en(p.x,p.y)
		minimo = minf(minimo,h)
		maximo = maxf(maximo,h)
	var fondo := minimo-1.0
	var techo := maximo+altura_bloqueo
	var centro := (a+b)*.5
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "BloqueoDeSalto_%03d"%grupo.get_child_count()
	cuerpo.collision_layer = 16
	cuerpo.collision_mask = 0
	cuerpo.add_to_group("sin_superficie_de_apoyo")
	cuerpo.position = to_local(Vector3(centro.x,(fondo+techo)*.5,centro.y))
	cuerpo.rotation.y = -atan2(b.y-a.y,b.x-a.x)
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = Vector3(a.distance_to(b)+.12,techo-fondo,.45)
	forma.shape = caja
	cuerpo.add_child(forma)
	grupo.add_child(cuerpo)
func _roca(grupo: Node3D,p: Vector2,tamano: Vector2) -> void:
	var minimo := INF
	var maximo := -INF
	for x in [-.5,0,.5]:
		for z in [-.5,0,.5]:
			var h := terreno.altura_en(p.x+tamano.x*x,p.y+tamano.y*z)
			minimo = minf(minimo,h)
			maximo = maxf(maximo,h)
	var base := minimo-.35
	var altura := maxf(0,maximo)+altura_minima+_azar.randf_range(0,.45)-base
	var giro := Basis(Vector3.UP,_azar.randf()*TAU)
	var rotados := PackedVector3Array()
	for v in _puntos_base:rotados.append(giro*v)
	var limites := AABB(rotados[0],Vector3.ZERO)
	for v in rotados:limites = limites.expand(v)
	var escala := Vector3(tamano.x/limites.size.x,altura/limites.size.y,tamano.y/limites.size.z)
	var ajuste := Transform3D(Basis.from_scale(escala)*giro,-limites.position*escala-Vector3(tamano.x*.5,0,tamano.y*.5))
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "Roca_%03d"%grupo.get_child_count()
	cuerpo.position = to_local(Vector3(p.x,base,p.y))
	grupo.add_child(cuerpo)
	var huella := Rect2(p-tamano*.5,tamano)
	cuerpo.set_meta("huella_roca",huella)
	_huellas.append(huella)
	var visual := _modelo.instantiate() as Node3D
	visual.transform = ajuste*visual.transform
	cuerpo.add_child(visual)
	# Colisión de la roca visible; el bloqueo superior de salto es independiente.
	var puntos := PackedVector3Array()
	for v in _puntos_base:puntos.append(ajuste*v)
	var colision := CollisionShape3D.new()
	var casco := ConvexPolygonShape3D.new()
	casco.points = puntos
	colision.shape = casco
	cuerpo.add_child(colision)
