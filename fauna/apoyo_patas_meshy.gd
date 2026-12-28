extends RefCounted
## Extremos de cada planta: evita deformar miles de vértices por animal y cuadro.
var grupos: Array = []
static var _plantillas: Dictionary = {}
func preparar(modelo: Node3D,esqueleto: Skeleton3D,pies: Array[String],altura_region: float,reducir := true) -> void:
	grupos.clear()
	for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if malla.mesh==null:continue
		# Los rasgos rígidos de cacería no son piel ni sirven para medir las plantas.
		if malla.skin==null:continue
		var piel: Skin = malla.skin
		var clave := "%s/%s/%s/%s/%s/%s"%[malla.mesh.get_rid(),piel.get_rid(),pies,altura_region,esqueleto.global_basis.y.length(),reducir]
		if _plantillas.has(clave):
			var guardada: Dictionary = _plantillas[clave]
			grupos.append({"esqueleto":esqueleto,"enlaces":guardada.enlaces,"indices":guardada.indices,"puntos":guardada.puntos})
			continue
		var enlaces: Array[Transform3D] = []
		var indices: Array[int] = []
		var plantas: Array[int] = []
		var duenos: Dictionary[int,int] = {}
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
					duenos[i]=pies.find(str(esqueleto.get_bone_name(antecesor)))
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
				var mayor_peso := 0.0
				var planta := -1
				for j in cantidad:
					if huesos[v*cantidad+j] in plantas:
						peso_pie += pesos[v*cantidad+j]
						if pesos[v*cantidad+j]>mayor_peso:
							mayor_peso = pesos[v*cantidad+j]
							planta = duenos[huesos[v*cantidad+j]]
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
				puntos.append({"punto":vertices[v],"huesos":huesos.slice(v*cantidad,(v+1)*cantidad),"pesos":pesos.slice(v*cantidad,(v+1)*cantidad),"planta":planta,"reposo":modelo.get_parent().to_local(p/total)})
		if reducir:puntos = _extremos(puntos)
		if not puntos.is_empty():
			var plantilla := {"enlaces":enlaces,"indices":indices,"puntos":puntos}
			if _plantillas.size()>=32:_plantillas.clear()
			_plantillas[clave] = plantilla
			grupos.append({"esqueleto":esqueleto,"enlaces":enlaces,"indices":indices,"puntos":puntos})

func _extremos(puntos: Array) -> Array:
	var direcciones: Array[Vector3] = []
	for x in range(-1,2):
		for y in range(-1,2):
			for z in range(-1,2):
				if x!=0 or y!=0 or z!=0:direcciones.append(Vector3(x,y,z))
	# Normales intermedias conservan el borde redondeado de las pezuñas inclinadas.
	for i in 64:
		var y := 1.0-2.0*(i+.5)/64.0
		var radio := sqrt(1.0-y*y)
		direcciones.append(Vector3(cos(i*2.39996323)*radio,y,sin(i*2.39996323)*radio))
	var por_planta := {}
	for p: Dictionary in puntos:
		if not por_planta.has(p.planta):por_planta[p.planta] = []
		por_planta[p.planta].append(p)
	var resultado: Array = []
	for planta: Array in por_planta.values():
		var elegidos := {}
		for direccion: Vector3 in direcciones:
			var extremo := 0
			var maximo := -INF
			for i in planta.size():
				var valor: float = planta[i].reposo.dot(direccion)
				if valor>maximo:maximo=valor;extremo=i
			elegidos[extremo]=true
		for i: int in elegidos:resultado.append(planta[i])
	return resultado
func punto_mas_bajo() -> Vector3:
	return _medir_puntos(1)[0]

func puntos_de_apoyo(cantidad: int) -> PackedVector3Array:
	return _medir_puntos(maxi(cantidad,1))

func _medir_puntos(cantidad: int) -> PackedVector3Array:
	var puntos := PackedVector3Array()
	puntos.resize(cantidad)
	puntos.fill(Vector3(0,INF,0))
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
			var planta := mini(cantidad-1,int(m.planta)) if cantidad>1 else 0
			if total>0 and planta>=0 and (p/total).y<puntos[planta].y:puntos[planta]=p/total
	return puntos
