extends SceneTree
func _initialize() -> void:preparar.call_deferred()
func preparar() -> void:
	var perfil: Resource=load("res://mundo/costa/perfil_rocas_recibidas.gd").new()
	for i in [1,2]:
		var escena: PackedScene=load("res://mundo/costa/modelos/roca_costera_%d.glb"%i)
		var modelo:=escena.instantiate() as Node3D;root.add_child(modelo)
		var puntos:=PackedVector3Array()
		for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
			var transformacion:=modelo.global_transform.affine_inverse()*malla.global_transform
			for superficie in malla.mesh.get_surface_count():
				for v: Vector3 in malla.mesh.surface_get_arrays(superficie)[Mesh.ARRAY_VERTEX]:puntos.append(transformacion*v)
		var caja:=AABB(puntos[0],Vector3.ZERO)
		for punto in puntos:caja=caja.expand(punto)
		var casco:=PackedVector3Array()
		for x in [-1,0,1]:
			for y in [-1,0,1]:
				for z in [-1,0,1]:
					var direccion:=Vector3(x,y,z)
					if direccion.is_zero_approx():continue
					var mejor:=-INF;var extremo:=Vector3.ZERO
					for punto in puntos:
						var distancia:=direccion.dot(punto)
						if distancia>mejor:mejor=distancia;extremo=punto
					if not casco.has(extremo):casco.append(extremo)
		var forma:=ConvexPolygonShape3D.new();forma.points=casco
		perfil.modelos.append(escena);perfil.cajas.append(caja);perfil.formas.append(forma)
		print("ROCA_CASCO ",i," puntos=",casco.size()," caja=",caja)
		modelo.free()
	var error:=ResourceSaver.save(perfil,"res://mundo/costa/rocas_recibidas.tres")
	print("ROCAS_CASCOS_FINAL error=",error);quit(error)
