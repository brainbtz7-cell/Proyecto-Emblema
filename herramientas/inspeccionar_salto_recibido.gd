extends SceneTree
func _initialize() -> void:revisar.call_deferred()
func revisar() -> void:
	var modelo: Node3D=load("res://personajes/modelos/klaimyr/meshy/guardian.glb").instantiate();root.add_child(modelo)
	var animador: AnimationPlayer=modelo.find_children("*","AnimationPlayer",true,false)[0]
	animador.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var clip: Animation=load("res://jugador/modelos/salto_recibido.res").get_animation(&"Salto_meshy")
	animador.get_animation_library(&"").add_animation(&"Salto_inspeccion",clip)
	var esqueleto: Skeleton3D=modelo.find_children("*","Skeleton3D",true,false)[0]
	animador.play(&"Salto_inspeccion")
	for i in 21:
		var t: float=clip.length*i/20
		animador.seek(t,true);animador.advance(0)
		var pelvis:=esqueleto.get_bone_global_pose(esqueleto.find_bone("Pelvis")).origin.y
		var pies:=minf(esqueleto.get_bone_global_pose(esqueleto.find_bone("PuntaPieDerecho")).origin.y,esqueleto.get_bone_global_pose(esqueleto.find_bone("PuntaPieIzquierdo")).origin.y)
		print("SALTO_MUESTRA ",snappedf(t,.001)," fase=",i/20.0," pelvis=",snappedf(pelvis,.001)," pies=",snappedf(pies,.001))
	modelo.free();quit()
