extends SceneTree
func _initialize() -> void:call_deferred("correr")
func correr() -> void:
	for ruta: String in ["res://mundo/kharzun/kharzun.gd","res://mundo/kharzun/vida/distrito.gd","res://mundo/kharzun/vida/viaje.gd","res://mundo/kharzun/vida/experiencia.gd","res://mundo/salbruma/rescate_whiskerwolf.gd","res://mundo/salbruma/salbruma.gd"]:
		var recurso: Script=load(ruta)
		if recurso==null or not recurso.can_instantiate():push_error("No compila "+ruta);quit(1);return
	print("COMPILACION_PROLOGO_OK");quit()
