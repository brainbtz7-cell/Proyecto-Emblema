extends SceneTree
func _initialize() -> void:ver.call_deferred()
func ver() -> void:
	var mundo:=Node3D.new()
	root.add_child(mundo)
	for id: String in ["escarion","escarion_especial","escarion_anomalo"]:
		for clip: StringName in [&"Caminar",&"Correr"]:
			var modelo: Node3D=load("res://fauna/modelos/lote_meshy_20261216/%s.tscn"%id).instantiate()
			mundo.add_child(modelo);modelo.set_process(false)
			modelo.animador.play(clip,0);modelo.animador.advance(0)
			var pie: int=modelo.esqueleto.find_bone(modelo.plantas[0])
			for t: float in [.1,.2,.3]:
				modelo.animador.seek(t,true);modelo.esqueleto.force_update_all_bone_transforms()
				var a: Vector3=modelo.esqueleto.to_global(modelo.esqueleto.get_bone_global_pose(pie).origin)
				modelo.animador.seek(t+.05,true);modelo.esqueleto.force_update_all_bone_transforms()
				var b: Vector3=modelo.esqueleto.to_global(modelo.esqueleto.get_bone_global_pose(pie).origin)
				print("CADENCIA ",id," ",clip," ",t," = ",Vector2(a.x-b.x,a.z-b.z).length()/.05)
			modelo.free()
	quit()
