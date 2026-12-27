extends SceneTree
func _initialize() -> void:
 var origen: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/CostaReducida_20261227/superficies.json"))
 var recurso:=Resource.new()
 for id: String in origen:
  var datos: Dictionary=origen[id];var p: Array=datos.min;var s: Array=datos.size
  recurso.set_meta(id,{"caja":AABB(Vector3(p[0],p[1],p[2]),Vector3(s[0],s[1],s[2])),"lado":int(datos.lado),"alturas":PackedFloat32Array(datos.alturas)})
 var error:=ResourceSaver.save(recurso,"res://mundo/costa/recibidos/superficies.res",ResourceSaver.FLAG_COMPRESS)
 if error==OK:print("SUPERFICIES_GUARDADAS_FINAL")
 quit(error)
