extends SceneTree
func _initialize() -> void:correr.call_deferred()
func correr() -> void:
 var documento:=GLTFDocument.new();var datos:=GLTFState.new()
 if documento.append_from_file("res://mundo/kharzun/acabado/bloque_biselado.glb",datos)!=OK:push_error("Bisel ausente");quit(1);return
 var modelo:=documento.generate_scene(datos)
 var piezas:=modelo.find_children("*","MeshInstance3D",true,false)
 if piezas.size()!=1:push_error("Bisel inválido");modelo.free();quit(1);return
 var error:=ResourceSaver.save(piezas[0].mesh,"res://mundo/kharzun/acabado/bloque_biselado.res",ResourceSaver.FLAG_COMPRESS)
 modelo.free()
 if error!=OK:push_error("No se pudo preparar el bisel");quit(1);return
 print("BISEL_PREPARADO_FINAL");quit()
