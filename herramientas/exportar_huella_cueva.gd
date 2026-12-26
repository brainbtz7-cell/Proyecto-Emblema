extends SceneTree
func _initialize() -> void:correr.call_deferred()
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	var recinto: Node3D=load("res://mundo/kharzun/cueva/recinto.gd").new();recinto.ajustes=load("res://mundo/kharzun/cueva/ajustes_cueva.gd").new();root.add_child(recinto)
	var puntos: Array=[]
	for p: Vector2 in recinto.contorno:puntos.append([p.x,p.y])
	var datos:={"contorno":puntos,"plano":recinto.plano,"inicio_muestra_x":8.5,"altura_techo":10.0,"centro":[24,2],"espacio_combate":{"centro":[22,3],"propio":[19.4,5.2],"rival":[24.6,.8]},"recorrido":recinto.plano.ruta_tentativa_metros}
	var f:=FileAccess.open("res://arte_fuente/cueva_muestra_blender/huella.json",FileAccess.WRITE);f.store_string(JSON.stringify(datos,"\t"));f.close()
	recinto.queue_free();await process_frame;await process_frame
	print("HUELLA_CUEVA_FINAL puntos=",puntos.size());quit.call_deferred()
