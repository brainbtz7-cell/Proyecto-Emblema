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
## Tramo reforzado que sale tangente al mango y forma un arco antes de caer.
@export_range(2,6,1) var tramos_de_curva := 4
@export_range(90,180,5) var angulo_de_curva := 170.0
var segmentos: Array[MeshInstance3D] = []
var tension := 0.0:
	set(valor):tension = clampf(valor,0,1)
var puntos := PackedVector3Array()
var _anteriores := PackedVector3Array()
var _pisos := PackedFloat32Array()
var _figura: Node3D
var _ultima_ancla := Vector3.ZERO
var _fase := 0.0
var _volumen_torso: Dictionary = {}
var _correa_continua: MeshInstance3D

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
		pieza.visible = false
		add_child(pieza)
		segmentos.append(pieza)
	_correa_continua = MeshInstance3D.new()
	_correa_continua.name = "CorreaContinua"
	_correa_continua.material_override = cuero
	add_child(_correa_continua)
	reiniciar()

func _curva_de_salida(origen: Vector3) -> PackedVector3Array:
	var curva := PackedVector3Array()
	var adelante := -_figura.global_basis.z.normalized() if is_instance_valid(_figura) else -global_basis.z.normalized()
	var tangente := global_basis.y.normalized()
	var exterior := _figura.global_basis.x.normalized() if is_instance_valid(_figura) else global_basis.x.normalized()
	if not _volumen_torso.is_empty():exterior=origen-_eje_cercano(origen)
	exterior = exterior.slide(tangente).normalized()
	if exterior.length_squared()<.01:exterior = Vector3.FORWARD.slide(tangente).normalized()
	var objetivo := adelante.slide(tangente).normalized()
	if objetivo.length_squared()>.01 and _volumen_torso.is_empty():exterior = exterior.slerp(objetivo,tension).normalized()
	var paso := deg_to_rad(angulo_de_curva)*(1.0-tension*.5)/tramos_de_curva
	var radio := (longitud/segmentos.size())/(2.0*sin(paso*.5))
	for i in tramos_de_curva+1:
		var angulo := paso*i
		curva.append(origen+tangente*sin(angulo)*radio+exterior*(1.0-cos(angulo))*radio)
	return curva

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .95
	return material

func reiniciar() -> void:
	_actualizar_volumen()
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
	var curva := _curva_de_salida(origen)
	for i in curva.size():
		puntos[i] = curva[i]
		_anteriores[i] = curva[i]
	for i in range(curva.size(),puntos.size()):
		var distancia := longitud*float(i-tramos_de_curva)/segmentos.size()
		var caida := minf(distancia,maxf(0,curva[-1].y-piso-margen_suelo))
		puntos[i] = curva[-1]+Vector3.DOWN*caida+lateral*(distancia-caida)
		_anteriores[i] = puntos[i]
	_actualizar()

func _process(delta: float) -> void:
	if segmentos.is_empty() or not is_visible_in_tree():return
	_actualizar_volumen()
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
	var curva := _curva_de_salida(origen)
	for repeticion in 16:
		for i in curva.size():puntos[i] = curva[i]
		for i in range(tramos_de_curva,segmentos.size()):
			var diferencia := puntos[i+1]-puntos[i]
			var correccion := diferencia*(1.0-largo/maxf(.00001,diferencia.length()))
			if i==tramos_de_curva:puntos[i+1] -= correccion
			else:
				puntos[i] += correccion*.5
				puntos[i+1] -= correccion*.5
		if not _volumen_torso.is_empty():
			for i in range(tramos_de_curva,segmentos.size()):_separar_tramo(i)
		for i in range(tramos_de_curva+1,puntos.size()):
			puntos[i].y = maxf(puntos[i].y,_pisos[i])
			if not _volumen_torso.is_empty():puntos[i]=_fuera_del_torso(puntos[i])
			if is_instance_valid(_figura) and i>1:
				var relativo := puntos[i]-_figura.global_position
				if relativo.y>.12 and relativo.y<1.5:
					var horizontal := Vector3(relativo.x,0,relativo.z)
					if horizontal.length_squared()<.32*.32 and horizontal.length_squared()>.00001:
						puntos[i] += horizontal.normalized()*(.32-horizontal.length())
	for i in curva.size():
		puntos[i] = curva[i]
		_anteriores[i] = curva[i]
	if not _volumen_torso.is_empty():_reproyectar_longitud(curva.size(),largo)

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
	if _correa_continua!=null:_dibujar_tubo()

func _dibujar_tubo() -> void:
	var centros := PackedVector3Array()
	var muestras := segmentos.size()*4
	for i in muestras+1:
		var t := float(i)/muestras*segmentos.size()
		var indice := mini(int(t),segmentos.size()-1)
		var f := t-indice
		var a := to_local(puntos[indice])
		var b := to_local(puntos[indice+1])
		var antes := to_local(puntos[maxi(0,indice-1)])
		var despues := to_local(puntos[mini(puntos.size()-1,indice+2)])
		var entrada := (b-antes)*.5 if indice>0 else Vector3.UP*a.distance_to(b)
		var salida := (despues-a)*.5
		var centro := a*(2*f*f*f-3*f*f+1)+entrada*(f*f*f-2*f*f+f)+b*(-2*f*f*f+3*f*f)+salida*(f*f*f-f*f)
		if not _volumen_torso.is_empty() and i>0:centro=to_local(_fuera_del_torso(to_global(centro)))
		centros.append(centro)
	var vertices := PackedVector3Array()
	var normales := PackedVector3Array()
	var indices := PackedInt32Array()
	var normal := Vector3.RIGHT
	for i in centros.size():
		var direccion := centros[maxi(0,i-1)].direction_to(centros[mini(centros.size()-1,i+1)])
		normal = normal.slide(direccion).normalized()
		if normal.length_squared()<.01:normal = Vector3.FORWARD.slide(direccion).normalized()
		var otra := direccion.cross(normal).normalized()
		for j in 8:
			var radial := normal*cos(TAU*j/8.0)+otra*sin(TAU*j/8.0)
			vertices.append(centros[i]+radial*lerpf(.016,.006,float(i)/(centros.size()-1)))
			normales.append(radial)
			if i<muestras:
				var a := i*8+j
				var b := i*8+(j+1)%8
				indices.append_array(PackedInt32Array([a,a+8,b,b,a+8,b+8]))
	var datos: Array = []
	datos.resize(Mesh.ARRAY_MAX)
	datos[Mesh.ARRAY_VERTEX] = vertices
	datos[Mesh.ARRAY_NORMAL] = normales
	datos[Mesh.ARRAY_INDEX] = indices
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,datos)
	_correa_continua.mesh = malla

func _actualizar_volumen() -> void:
	_volumen_torso=_figura.volumen_torso_para_latigo() if is_instance_valid(_figura) and _figura.has_method("volumen_torso_para_latigo") else {}
func _eje_cercano(p: Vector3) -> Vector3:
	var a: Vector3=_volumen_torso.a;var b: Vector3=_volumen_torso.b
	var ab:=b-a
	return a+ab*clampf((p-a).dot(ab)/maxf(.00001,ab.length_squared()),0,1)
func _fuera_del_torso(p: Vector3) -> Vector3:
	if _volumen_torso.is_empty():return p
	var eje:=_eje_cercano(p);var diferencia:=p-eje
	var radio: float=_volumen_torso.radio+.026
	if diferencia.length_squared()>=radio*radio:return p
	var normal:=diferencia.normalized() if diferencia.length_squared()>.000001 else _figura.global_basis.x.normalized()
	return eje+normal*radio
func _separar_tramo(i: int) -> void:
	# Protege también el espacio entre partículas: dos extremos exteriores pueden cortar el pecho.
	for t: float in [.25,.5,.75]:
		var punto:=puntos[i].lerp(puntos[i+1],t)
		var correccion:=_fuera_del_torso(punto)-punto
		if correccion.length_squared()<.00000001:continue
		if i<=tramos_de_curva:puntos[i+1]+=correccion/maxf(.25,t)
		else:
			puntos[i]+=correccion*(1-t)
			puntos[i+1]+=correccion*t

func _posicion_segura(p: Vector3,piso: float) -> bool:
	return p.y>=piso-.00001 and p.distance_squared_to(_fuera_del_torso(p))<.000000001
func _reproyectar_longitud(inicio: int,largo: float) -> void:
	# La exclusión del torso no puede estirar la correa: cada tramo vuelve a su esfera de longitud.
	for i in range(inicio,puntos.size()):
		var previo:=puntos[i-1];var anterior:=puntos[i]
		var direccion:=previo.direction_to(anterior)
		if direccion.is_zero_approx():direccion=Vector3.DOWN
		var destino:=previo+direccion*largo
		if not _posicion_segura(destino,_pisos[i]):
			var normal:=(previo-_eje_cercano(previo)).normalized()
			var salida:=(normal+Vector3.UP*.35).normalized()
			if not _posicion_segura(previo+salida*largo,_pisos[i]):salida=Vector3.UP
			var bajo:=0.0;var alto:=1.0
			for j in 16:
				var medio:=(bajo+alto)*.5
				var candidato:=previo+direccion.slerp(salida,medio).normalized()*largo
				if _posicion_segura(candidato,_pisos[i]):alto=medio
				else:bajo=medio
			destino=previo+direccion.slerp(salida,alto).normalized()*largo
		puntos[i]=destino
		_anteriores[i]+=(destino-anterior)*.8
