extends SceneTree
## Cortes físicos de los modelos preparados, sin render ni carga de escenarios jugables.
func _initialize() -> void:correr.call_deferred()
func correr() -> void:
	root.get_node("Guardado").automatico=false
	var datos: Dictionary={}
	for id: String in ["portico_coliseo","fachada_capital","gradas_coliseo"]:
		var mundo:=Node3D.new();root.add_child(mundo)
		var modelo: Node3D=load("res://mundo/kharzun/modulos/preparados/"+id+".scn").instantiate();mundo.add_child(modelo)
		for m: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):m.create_trimesh_collision()
		await physics_frame;await physics_frame
		var espacio:=mundo.get_world_3d().direct_space_state;var perfil: Dictionary={}
		if id=="gradas_coliseo":
			var apoyos: Array=[]
			for z: float in [-1.5,-1.0,-.5,0.0,.5,1.0,1.5]:
				var golpe:=espacio.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0,6,z),Vector3(0,-1,z),1))
				apoyos.append({"z":z,"altura":golpe.position.y if not golpe.is_empty() else null})
			perfil["apoyos"]=apoyos
		else:
			var vanos: Array=[]
			for y: float in [.1,.25,.5,1.0,2.0,3.0,4.5]:
				var linea:=""
				for i in range(41):
					var x: float=-2.0+i*.1
					var golpe:=espacio.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x,y,4),Vector3(x,y,-4),1))
					linea+="." if golpe.is_empty() else "#"
				vanos.append({"altura":y,"x_inicial":-2,"paso":.1,"ocupacion":linea})
			perfil["vanos"]=vanos
		datos[id]=perfil;print("VANO_MODULO ",id," ",JSON.stringify(perfil))
		mundo.queue_free();await process_frame;await process_frame
	var f:=FileAccess.open("res://mundo/kharzun/modulos/geometria.json",FileAccess.WRITE);f.store_string(JSON.stringify(datos,"\t"));f.close()
	print("VANOS_MODULOS_FINAL 3");quit()
