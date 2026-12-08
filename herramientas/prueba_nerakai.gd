extends SceneTree
## Comprueba importación, anatomía y clips del visor sin cargar la aventura.
var fallos := 0
var comprobaciones := 0

func _initialize() -> void:call_deferred("correr")

func verificar(valor: bool, texto: String) -> void:
	comprobaciones += 1
	if not valor:fallos += 1
	print("NERAKAI: ",texto," = ",valor)

func correr() -> void:
	change_scene_to_file("res://herramientas/muestra_nerakai.tscn")
	await scene_changed
	for i in 8:await process_frame
	var visor: Node3D = current_scene
	var modelo: Node3D = visor.modelo
	var rigs := modelo.find_children("*","Skeleton3D",true,false)
	verificar(rigs.size()==1,"un esqueleto propio importado")
	if rigs.is_empty():quit(1);return
	var rig: Skeleton3D = rigs[0]
	var cola := 0
	var piernas := 0
	for i in rig.get_bone_count():
		var nombre := rig.get_bone_name(i)
		if nombre.begins_with("Cola"):cola+=1
		if nombre.begins_with("Muslo") or nombre.begins_with("Pierna") or nombre.begins_with("Pie"):piernas+=1
	verificar(cola==11 and piernas==0,"once segmentos de cola y ninguna pierna oculta")
	verificar(rig.find_bone("ManoDerecho")>=0 and rig.find_bone("ManoIzquierdo")>=0,"manos preparadas para futuros agarres")
	var mallas := modelo.find_children("*","MeshInstance3D",true,false)
	var validas := not mallas.is_empty()
	for pieza: MeshInstance3D in mallas:
		validas=validas and pieza.mesh!=null and pieza.skin!=null and pieza.get_node_or_null(pieza.skeleton)==rig
		for superficie in pieza.mesh.get_surface_count():
			validas=validas and pieza.mesh.surface_get_material(superficie)!=null
	verificar(validas,"mallas, materiales y piel ligados al esqueleto propio")
	var animador: AnimationPlayer = visor.animador
	verificar(animador!=null,"animador exportado")
	if animador!=null:
		for clip in ["Reposo","Deslizamiento","Nado"]:
			visor.reproducir(clip)
			verificar(str(animador.current_animation).ends_with(clip),"clip disponible: "+clip)
			animador.play(animador.current_animation,0)
			animador.seek(0,true)
			animador.advance(0)
			var antes := rig.get_bone_pose_rotation(rig.find_bone("Cola4"))
			animador.seek(.5,true)
			animador.advance(0)
			var despues := rig.get_bone_pose_rotation(rig.find_bone("Cola4"))
			verificar(not antes.is_equal_approx(despues),"la cola se deforma en "+clip)
	var copia := modelo.duplicate() as Node3D
	root.add_child(copia)
	var rig_copia := copia.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
	var indice := rig.find_bone("Cola4")
	var original := rig.get_bone_pose_rotation(indice)
	rig_copia.set_bone_pose_rotation(indice,Quaternion(Vector3.UP,.8))
	verificar(original.is_equal_approx(rig.get_bone_pose_rotation(indice)),"la copia no altera el esqueleto original")
	verificar(get_first_node_in_group("jugador")==null and modelo.find_children("*","CollisionObject3D",true,false).is_empty(),"el visor no crea jugador ni colisiones de aventura")
	copia.queue_free()
	print("NERAKAI_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
