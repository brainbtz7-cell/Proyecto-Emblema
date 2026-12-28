extends SceneTree
func _initialize() -> void:call_deferred("correr")
func correr() -> void:
	for ruta: String in ["res://mundo/kharzun/kharzun.gd","res://mundo/kharzun/vida/distrito.gd","res://mundo/kharzun/vida/viaje.gd","res://mundo/kharzun/vida/experiencia.gd","res://mundo/salbruma/rescate_whiskerwolf.gd","res://mundo/salbruma/salbruma.gd"]:
		var recurso: Script=load(ruta)
		if recurso==null or not recurso.can_instantiate():push_error("No compila "+ruta);quit(1);return
	var ciudad: Node3D=load("res://mundo/kharzun/kharzun.gd").new()
	var modelos: Array[String]=[]
	for oficio: String in ["Vecino de la posada","Trabajador del taller","Guardia del distrito","Primer aspirante","Segundo aspirante"]:
		var puesto: Node3D=ciudad._puesto(oficio,Vector3.ZERO,"Conversar")
		var escena: PackedScene=puesto.modelo
		if escena==null or escena.resource_path in modelos:
			push_error("Figura no diferenciada: "+oficio);ciudad.free();quit(1);return
		modelos.append(escena.resource_path)
	ciudad.free()
	print("COMPILACION_PROLOGO_OK modelos_distintos=",modelos.size());quit()
