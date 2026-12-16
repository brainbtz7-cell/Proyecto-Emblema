extends RefCounted
## Caché pequeña de piel de las plantas; no recorre toda la malla en cada cuadro.
var grupos: Array = []
func preparar(modelo: Node3D,esqueleto: Skeleton3D,pies: Array[String],altura_region: float) -> void:
	grupos.clear()
	for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if malla.mesh==null:continue
		var piel: Skin = malla.skin if malla.skin!=null else esqueleto.create_skin_from_rest()
		var enlaces: Array[Transform3D] = []
		var indices: Array[int] = []
		var plantas: Array[int] = []
		var reposos: Array[Transform3D] = []
		for i in piel.get_bind_count():
			var b: int = piel.get_bind_bone(i)
			if b<0:b = esqueleto.find_bone(piel.get_bind_name(i))
			indices.append(b)
			enlaces.append(piel.get_bind_pose(i))
			reposos.append(esqueleto.global_transform*esqueleto.get_bone_global_rest(b)*enlaces[i])
			var antecesor := b
			while antecesor>=0:
				if str(esqueleto.get_bone_name(antecesor)) in pies:
					plantas.append(i)
					break
				antecesor = esqueleto.get_bone_parent(antecesor)
		var puntos: Array = []
		for s in malla.mesh.get_surface_count():
			var a := malla.mesh.surface_get_arrays(s)
			var vertices: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var huesos: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var pesos: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			if huesos.is_empty():continue
			var cantidad := int(pesos.size()/vertices.size())
			var elegidos := 0
			for v in vertices.size():
				var peso_pie := 0.0
				for j in cantidad:
					if huesos[v*cantidad+j] in plantas:peso_pie += pesos[v*cantidad+j]
				if peso_pie<.55:continue
				var p := Vector3.ZERO
				var total := 0.0
				for j in cantidad:
					var peso := pesos[v*cantidad+j]
					if peso<=0:continue
					p += (reposos[huesos[v*cantidad+j]]*vertices[v])*peso
					total += peso
				if total<=0 or p.y/total>modelo.get_parent().global_position.y+altura_region:continue
				elegidos += 1
				if elegidos%4!=0:continue
				puntos.append({"punto":vertices[v],"huesos":huesos.slice(v*cantidad,(v+1)*cantidad),"pesos":pesos.slice(v*cantidad,(v+1)*cantidad)})
		if not puntos.is_empty():grupos.append({"esqueleto":esqueleto,"enlaces":enlaces,"indices":indices,"puntos":puntos})
func punto_mas_bajo() -> Vector3:
	var minimo := Vector3(0,INF,0)
	for g: Dictionary in grupos:
		var e: Skeleton3D = g.esqueleto
		var bases: Array[Transform3D] = []
		for i in g.indices.size():bases.append(e.global_transform*e.get_bone_global_pose(g.indices[i])*g.enlaces[i])
		for m: Dictionary in g.puntos:
			var p := Vector3.ZERO
			var total := 0.0
			for i in m.pesos.size():
				var peso: float = m.pesos[i]
				if peso<=0:continue
				p += (bases[m.huesos[i]]*m.punto)*peso
				total += peso
			if total>0 and (p/total).y<minimo.y:minimo = p/total
	return minimo
