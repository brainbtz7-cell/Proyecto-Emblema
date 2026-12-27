extends RefCounted
## Instrumentación temporal; no forma parte del juego ni de sus recursos.
static var activo:=false
static var mediciones: Array[Dictionary]=[]
static func registrar(etiqueta: String,inicio: int,objeto: Object) -> void:
 if not activo:return
 var lugar:=str(objeto.get_path()) if objeto is Node and objeto.is_inside_tree() else objeto.get_class()
 mediciones.append({"funcion":etiqueta,"ms":(Time.get_ticks_usec()-inicio)/1000.0,"nodo":lugar})
