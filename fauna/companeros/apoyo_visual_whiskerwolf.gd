extends RefCounted
## Muestras de piel de las cuatro plantas. Se preparan una vez, no se recorre la malla por cuadro.
var grupos: Array = []
const PIES := ["frontLeg.R_04","other.R_01","frontLeg.L_04","other.L_01","rearFoot.R_01","rearFoot.L_01"]

func preparar(modelo: Node3D,esqueleto: Skeleton3D) -> void:
	grupos.clear()
	for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if malla.mesh==null:continue
		var piel: Skin = malla.skin if malla.skin!=null else esqueleto.create_skin_from_rest()
		var enlaces: Array[Transform3D] = []
		var indices: Array[int] = []
		var pies: Array[int] = []
		for i in piel.get_bind_count():
			var indice: int = piel.get_bind_bone(i)
			if indice<0:indice = esqueleto.find_bone(piel.get_bind_name(i))
			indices.append(indice)
			enlaces.append(piel.get_bind_pose(i))
			if indice>=0 and esqueleto.get_bone_name(indice) in PIES:pies.append(i)
		var puntos: Array = []
		for s in malla.mesh.get_surface_count():
			var datos := malla.mesh.surface_get_arrays(s)
			var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
			var huesos: PackedInt32Array = datos[Mesh.ARRAY_BONES]
			var pesos: PackedFloat32Array = datos[Mesh.ARRAY_WEIGHTS]
			if huesos.is_empty():continue
			var cantidad := int(pesos.size()/vertices.size())
			var elegidos := 0
			for v in vertices.size():
				if vertices[v].y>.145:continue
				var peso_pies := 0.0
				for j in cantidad:
					if huesos[v*cantidad+j] in pies:peso_pies += pesos[v*cantidad+j]
				if peso_pies<.55:continue
				elegidos += 1
				if elegidos%8!=0:continue
				puntos.append({"punto":vertices[v],"huesos":huesos.slice(v*cantidad,(v+1)*cantidad),"pesos":pesos.slice(v*cantidad,(v+1)*cantidad)})
		if not puntos.is_empty():grupos.append({"esqueleto":esqueleto,"enlaces":enlaces,"indices":indices,"puntos":puntos})

func punto_mas_bajo() -> Vector3:
	var minimo := Vector3(0,INF,0)
	for grupo: Dictionary in grupos:
		var esqueleto: Skeleton3D = grupo.esqueleto
		var bases: Array[Transform3D] = []
		for i in grupo.indices.size():bases.append(esqueleto.global_transform*esqueleto.get_bone_global_pose(grupo.indices[i])*grupo.enlaces[i])
		for muestra: Dictionary in grupo.puntos:
			var punto := Vector3.ZERO
			var total := 0.0
			for i in muestra.pesos.size():
				var peso: float = muestra.pesos[i]
				if peso<=0:continue
				punto += (bases[muestra.huesos[i]]*muestra.punto)*peso
				total += peso
			if total>0:
				punto /= total
				if punto.y<minimo.y:minimo = punto
	return minimo
