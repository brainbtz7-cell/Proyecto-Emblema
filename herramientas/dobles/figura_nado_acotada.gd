extends Node3D
## Solo rest poses del archivo aprobado; no carga mallas, texturas ni animaciones.
var _inclinacion: Node3D
var _giro: Node3D
var esqueleto: Skeleton3D
var _huesos: Dictionary={}
var _reposos: Dictionary={}
var _nodos: Array
var _padres: Dictionary={}
var _globales: Dictionary={}
func preparar() -> void:
	var archivo:=FileAccess.open("res://personajes/modelos/klaimyr/meshy/guardian.glb",FileAccess.READ)
	archivo.seek(12);var cantidad:=archivo.get_32();archivo.get_32()
	var gltf: Dictionary=JSON.parse_string(archivo.get_buffer(cantidad).get_string_from_utf8());archivo.close()
	_nodos=gltf.nodes
	for i in _nodos.size():
		for hijo: int in _nodos[i].get("children",[]):_padres[hijo]=i
	_inclinacion=Node3D.new();add_child(_inclinacion);_giro=Node3D.new();_inclinacion.add_child(_giro)
	var visual:=Node3D.new();visual.rotation.y=PI;_giro.add_child(visual)
	esqueleto=Skeleton3D.new();visual.add_child(esqueleto)
	var juntas: Array=gltf.skins[0].joints
	var indices: Dictionary={}
	for nodo: int in juntas:
		var nombre: String=_nodos[nodo].name
		esqueleto.add_bone(nombre);indices[nodo]=esqueleto.get_bone_count()-1;_huesos[nombre]=indices[nodo]
	for nodo: int in juntas:
		var i: int=indices[nodo];var padre: int=_padres.get(nodo,-1)
		while padre>=0 and not indices.has(padre):padre=_padres.get(padre,-1)
		var global:=_transformacion(nodo)
		if padre>=0:
			esqueleto.set_bone_parent(i,indices[padre]);esqueleto.set_bone_rest(i,_transformacion(padre).affine_inverse()*global)
		else:esqueleto.set_bone_rest(i,global)
	esqueleto.reset_bone_poses()
	for i in esqueleto.get_bone_count():_reposos[i]=esqueleto.get_bone_global_rest(i)
func _transformacion(i: int) -> Transform3D:
	if _globales.has(i):return _globales[i]
	var nodo: Dictionary=_nodos[i]
	var t: Array=nodo.get("translation",[0,0,0]);var q: Array=nodo.get("rotation",[0,0,0,1]);var escala: Array=nodo.get("scale",[1,1,1])
	var local:=Transform3D(Basis(Quaternion(q[0],q[1],q[2],q[3])).scaled(Vector3(escala[0],escala[1],escala[2])),Vector3(t[0],t[1],t[2]))
	if _padres.has(i):local=_transformacion(_padres[i])*local
	_globales[i]=local;return local
