extends SceneTree
## Prepara las escenas nativas del lote sin importar ni sobrescribir las fuentes recibidas.
func _initialize() -> void:correr.call_deferred()
func propietarios(nodo: Node,raiz: Node) -> void:
	for hijo in nodo.get_children():hijo.owner=raiz;propietarios(hijo,raiz)
func correr() -> void:
	root.get_node("Guardado").automatico=false
	var destinos:={"bardo":"personajes/modelos/meshy_20261217/bardo_rig.scn","profeta":"personajes/modelos/meshy_20261217/profeta_rig.scn","laud":"personajes/modelos/meshy_20261217/laud.scn","krabchio":"fauna/modelos/krabchio_meshy_20261217/krabchio_rig.scn","krabchio_especial":"fauna/modelos/krabchio_meshy_20261217/krabchio_especial_rig.scn","krabchio_anomalo":"fauna/modelos/krabchio_meshy_20261217/krabchio_anomalo_rig.scn"}
	for id: String in destinos:
		var doc:=GLTFDocument.new()
		var estado:=GLTFState.new()
		var error:=doc.append_from_file("res://arte_fuente/bardo_profeta_krabchio_20261217/exportaciones/"+id+".glb",estado)
		if error!=OK:push_error("No se pudo leer "+id);quit(1);return
		# Mantener también los canales constantes restaura brazos y patas al cambiar de clip.
		var escena:=doc.generate_scene(estado,30,false,false)
		if escena==null:push_error("Escena vacía: "+id);quit(1);return
		propietarios(escena,escena)
		var recurso:=PackedScene.new()
		error=recurso.pack(escena)
		DirAccess.make_dir_recursive_absolute("res://"+str(destinos[id]).get_base_dir())
		if error==OK:error=ResourceSaver.save(recurso,"res://"+destinos[id],ResourceSaver.FLAG_COMPRESS)
		escena.free()
		if error!=OK:push_error("No se pudo guardar "+id);quit(1);return
		print("BPK_ESCENA_PREPARADA ",id)
	for id: String in ["krabchio","krabchio_especial","krabchio_anomalo"]:envolver_crustaceo(id)
	print("BPK_PREPARACION_FINAL 6")
	quit()

func envolver_crustaceo(id: String) -> void:
	var datos: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://arte_fuente/bardo_profeta_krabchio_20261217/informes_fauna/"+id+".json"))
	var texto:='[gd_scene format=3]\n[ext_resource type="Script" path="res://fauna/figura_fauna_lote.gd" id="figura"]\n'
	texto+='[ext_resource type="PackedScene" path="res://fauna/modelos/krabchio_meshy_20261217/'+id+'_rig.scn" id="visual"]\n'
	texto+='[node name="Modelo" type="Node3D"]\nscript = ExtResource("figura")\nespecie = 2\n'
	texto+='articulaciones = '+JSON.stringify(datos.articulaciones)+'\nplantas = Array[String]('+JSON.stringify(datos.plantas)+')\nregion_plantas = 0.14\n'
	texto+='velocidad_marcha = '+str(datos.velocidad_marcha_referencia)+'\nvelocidad_carrera = '+str(datos.velocidad_carrera_referencia)+'\nmaximo_ritmo = '+str(datos.maximo_ritmo)+'\n'
	texto+='metadata/modelo_recibido = "'+id+'"\n'
	if id=="krabchio_anomalo":texto+='metadata/aspecto_anomalo_propio = true\n'
	texto+='[node name="Visual" parent="." instance=ExtResource("visual")]\nrotation = Vector3(0,3.14159265,0)\n'
	var escala:="%.12f"%float(datos.escala_juego)
	texto+='scale = Vector3('+escala+','+escala+','+escala+')\n'
	var archivo:=FileAccess.open("res://fauna/modelos/krabchio_meshy_20261217/"+id+".tscn",FileAccess.WRITE)
	archivo.store_string(texto)
