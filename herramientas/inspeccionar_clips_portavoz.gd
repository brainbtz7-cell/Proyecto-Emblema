extends SceneTree
func _initialize() -> void:correr.call_deferred()
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	var mundo:=Node3D.new();root.add_child(mundo);current_scene=mundo
	var f: FiguraPortavozMeshy=load("res://jugador/modelos/portavoz_meshy.tscn").instantiate();mundo.add_child(f);f.set_process(false)
	var lista: Array[Dictionary]=[]
	for nombre: StringName in f.animador.get_animation_list():
		var a:=f.animador.get_animation(nombre)
		lista.append({"nombre":nombre,"duracion":a.length,"pistas":a.get_track_count(),"bucle":a.loop_mode})
	var archivo:=FileAccess.open("C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/MarchaNadoLatigo/clips.json",FileAccess.WRITE);archivo.store_string(JSON.stringify(lista,"\t"));archivo.close()
	print("CLIPS ",JSON.stringify(lista))
	mundo.queue_free();for i in 5:await process_frame
	print("INVENTARIO_CLIPS_FINAL");quit.call_deferred()
