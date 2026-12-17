extends RefCounted
## Recorta solo el volumen de paso; conserva las UV y materiales de la fachada recibida.
static func abrir(modelo: Node3D,caja: AABB) -> void:
	for pieza: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if not pieza.get_aabb().intersects(caja):continue
		var nueva:=ArrayMesh.new()
		for s in pieza.mesh.get_surface_count():
			var datos:=pieza.mesh.surface_get_arrays(s)
			var vertices: PackedVector3Array=datos[Mesh.ARRAY_VERTEX]
			var normales: PackedVector3Array=datos[Mesh.ARRAY_NORMAL]
			var uv: PackedVector2Array=datos[Mesh.ARRAY_TEX_UV]
			var indices: PackedInt32Array=datos[Mesh.ARRAY_INDEX]
			var superficie:=SurfaceTool.new();superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
			var cuenta:=indices.size() if not indices.is_empty() else vertices.size()
			var agregados:=0
			for j in range(0,cuenta,3):
				var poligono: Array[Dictionary]=[]
				var limites:=AABB()
				for k in 3:
					var i:=indices[j+k] if not indices.is_empty() else j+k
					poligono.append({"p":vertices[i],"n":normales[i],"uv":uv[i] if not uv.is_empty() else Vector2.ZERO})
					limites=AABB(vertices[i],Vector3.ZERO) if k==0 else limites.expand(vertices[i])
				var partes: Array=[]
				if limites.intersects(caja):
					for eje in 3:
						for signo in [-1,1]:
							if poligono.size()<3:break
							var corte: float=caja.position[eje] if signo<0 else caja.end[eje]
							var fuera:=_cortar(poligono,eje,corte,signo,true)
							if fuera.size()>=3:partes.append(fuera)
							poligono=_cortar(poligono,eje,corte,signo,false)
				else:partes.append(poligono)
				for parte: Array in partes:
					for k in range(1,parte.size()-1):
						for v: Dictionary in [parte[0],parte[k],parte[k+1]]:
							superficie.set_normal(v.n);superficie.set_uv(v.uv);superficie.add_vertex(v.p);agregados+=1
			if agregados==0:continue
			superficie.generate_tangents();superficie.index()
			var resultado:=superficie.commit()
			nueva.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,resultado.surface_get_arrays(0))
			nueva.surface_set_material(nueva.get_surface_count()-1,pieza.mesh.surface_get_material(s))
		pieza.mesh=nueva
static func _cortar(poligono: Array[Dictionary],eje: int,corte: float,signo: int,fuera: bool) -> Array[Dictionary]:
	var salida: Array[Dictionary]=[]
	for i in poligono.size():
		var a: Dictionary=poligono[i];var b: Dictionary=poligono[(i+1)%poligono.size()]
		var da: float=(a.p[eje]-corte)*signo;var db: float=(b.p[eje]-corte)*signo
		var dentro_a: bool=da>=0 if fuera else da<=0
		var dentro_b: bool=db>=0 if fuera else db<=0
		if dentro_a:salida.append(a)
		if dentro_a!=dentro_b:
			var t:=da/(da-db)
			salida.append({"p":a.p.lerp(b.p,t),"n":a.n.lerp(b.n,t).normalized(),"uv":a.uv.lerp(b.uv,t)})
	return salida
