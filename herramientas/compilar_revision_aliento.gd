extends SceneTree
func _initialize() -> void:call_deferred("correr")
func correr() -> void:
 var s:Script=load("res://herramientas/revision_visual_marcas_aliento.gd")
 if s==null or not s.can_instantiate():quit(1);return
 print("REVISION_ALIENTO_COMPILADA");quit()
