class_name LatigoDelDomador
extends Node3D
## Correa visual de longitud constante; no resuelve impactos ni colisiones jugables.
## Metros de correa, independientes de la orientación y el tamaño del mango.
@export var longitud := 1.80
## Punto superior del mango Meshy y del mango temporal.
@export var anclaje := Vector3(0,.16,0)
## Aceleración hacia abajo de la parte flexible.
@export var gravedad := 16.0
## Pérdida de oscilación por segundo.
@export var amortiguacion := 6.0
## Rapidez con que el latigazo guía la correa hacia delante.
@export var respuesta_ataque := 38.0
## Separación visual de la correa respecto del suelo.
@export var margen_suelo := .025
var segmentos: Array[MeshInstance3D] = []
var tension := 0.0:
	set(valor):tension = clampf(valor,0,1)
var puntos := PackedVector3Array()
var _anteriores := PackedVector3Array()
var _pisos := PackedFloat32Array()
var _figura: Node3D
var _ultima_ancla := Vector3.ZERO
var _fase := 0.0

func _ready() -> void:
	process_priority = 20
	var padre: Node = get_parent()
	while padre != null:
		if padre is FiguraKlaimyr:
			_figura = padre
			break
		padre = padre.get_parent()
	var mango := MeshInstance3D.new()
	mango.name = "MangoTemporal"
	var forma := CylinderMesh.new()
	forma.height = .28
	forma.top_radius = .025
	forma.bottom_radius = .032
	forma.radial_segments = 10
	mango.mesh = forma
	mango.material_override = _material(Color("64442e"))
	add_child(mango)
	var cuero := _material(Color("70452b"))
	for i in 16:
		var pieza := MeshInstance3D.new()
		pieza.name = "Correa%02d"%i
		var seccion := CylinderMesh.new()
		seccion.height = 1
		seccion.top_radius = lerpf(.016,.006,float(i)/16)
		seccion.bottom_radius = seccion.top_radius
		seccion.radial_segments = 6
		pieza.mesh = seccion
		pieza.material_override = cuero
		add_child(pieza)
		segmentos.append(pieza)
	reiniciar()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .95
	return material

func reiniciar() -> void:
	var origen := to_global(anclaje)
	var piso := _figura.global_position.y if is_instance_valid(_figura) else origen.y-longitud
	var lateral := _figura.global_basis.x.normalized() if is_instance_valid(_figura) else Vector3.RIGHT
	puntos.resize(segmentos.size()+1)
	_anteriores.resize(puntos.size())
	_pisos.resize(puntos.size())
	for i in puntos.size():
		var distancia := longitud*float(i)/segmentos.size()
		var caida := minf(distancia,maxf(0,origen.y-piso-margen_suelo))
		puntos[i] = origen+Vector3.DOWN*caida+lateral*(distancia-caida)
		_anteriores[i] = puntos[i]
		_pisos[i] = piso+margen_suelo
	_ultima_ancla = origen
	_actualizar()

func _process(delta: float) -> void:
	if segmentos.is_empty() or not is_visible_in_tree():return
	var origen := to_global(anclaje)
	if puntos.size()!=segmentos.size()+1 or origen.distance_to(_ultima_ancla)>2.0:reiniciar()
	_ultima_ancla = origen
	# La física permanece en espacio mundial: girar el mango no gira la gravedad.
	var piso_base := _figura.global_position.y if is_instance_valid(_figura) else origen.y-longitud
	var excluir: Array[RID] = []
	if is_instance_valid(_figura) and _figura.get_parent() is CollisionObject3D:excluir.append((_figura.get_parent() as CollisionObject3D).get_rid())
	for cuerpo: Node in get_tree().get_nodes_in_group("sin_superficie_de_apoyo"):
		if cuerpo is CollisionObject3D:excluir.append((cuerpo as CollisionObject3D).get_rid())
	for i in puntos.size():
		# Buscar debajo de la mano evita tomar el techo de una casa como suelo.
		var desde := Vector3(puntos[i].x,origen.y+.1,puntos[i].z)
		var consulta := PhysicsRayQueryParameters3D.create(desde,Vector3(desde.x,piso_base-5.0,desde.z),Suelo.CAPA_DEL_MUNDO)
		consulta.exclude = excluir
		var apoyo := get_world_3d().direct_space_state.intersect_ray(consulta)
		var altura: float = NAN if apoyo.is_empty() else float(apoyo.position.y)
		_pisos[i] = (piso_base if is_nan(altura) else altura)+margen_suelo
	var pasos := maxi(1,int(ceil(minf(delta,.05)*120)))
	var dt := minf(delta,.05)/pasos
	for paso in pasos:_integrar(dt,origen)
	_actualizar()

func _integrar(delta: float,origen: Vector3) -> void:
	_fase += delta*18.0
	var adelante := -_figura.global_basis.z.normalized() if is_instance_valid(_figura) else -global_basis.z.normalized()
	var lado := adelante.cross(Vector3.UP).normalized()
	for i in range(1,puntos.size()):
		var actual := puntos[i]
		var velocidad := (actual-_anteriores[i])*exp(-amortiguacion*delta)
		puntos[i] += velocidad+Vector3.DOWN*gravedad*delta*delta
		_anteriores[i] = actual
		if tension>.001:
			var t := float(i)/segmentos.size()
			var objetivo := origen+adelante*(longitud*t*.95)+lado*sin(t*TAU-_fase)*.12*t
			objetivo.y -= .10*t*t
			puntos[i] = puntos[i].lerp(objetivo,1.0-exp(-respuesta_ataque*tension*delta))
	var largo := longitud/segmentos.size()
	for repeticion in 16:
		puntos[0] = origen
		for i in segmentos.size():
			var diferencia := puntos[i+1]-puntos[i]
			var correccion := diferencia*(1.0-largo/maxf(.00001,diferencia.length()))
			if i==0:puntos[i+1] -= correccion
			else:
				puntos[i] += correccion*.5
				puntos[i+1] -= correccion*.5
		for i in range(1,puntos.size()):
			puntos[i].y = maxf(puntos[i].y,_pisos[i])
			if is_instance_valid(_figura) and i>1:
				var relativo := puntos[i]-_figura.global_position
				if relativo.y>.12 and relativo.y<1.5:
					var horizontal := Vector3(relativo.x,0,relativo.z)
					if horizontal.length_squared()<.32*.32 and horizontal.length_squared()>.00001:
						puntos[i] += horizontal.normalized()*(.32-horizontal.length())
	puntos[0] = origen

func _punto(t: float) -> Vector3:
	if puntos.is_empty():return anclaje
	var indice := clampf(t,0,1)*segmentos.size()
	var i := mini(int(indice),segmentos.size()-1)
	return to_local(puntos[i].lerp(puntos[i+1],indice-i))

func _actualizar() -> void:
	for i in segmentos.size():
		var inicio := to_local(puntos[i])
		var fin := to_local(puntos[i+1])
		segmentos[i].position = (inicio+fin)*.5
		if inicio.distance_squared_to(fin)>.0000001:segmentos[i].quaternion = Quaternion(Vector3.UP,inicio.direction_to(fin))
		segmentos[i].scale.y = maxf(.00001,inicio.distance_to(fin))
