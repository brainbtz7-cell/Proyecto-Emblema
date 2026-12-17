extends SceneTree
## Actualiza solo derivados de Albor en la copia de trabajo; no toca continente ni partidas.
func _initialize() -> void:correr.call_deferred()
func propietario(nodo: Node,raiz: Node) -> void:
	for hijo: Node in nodo.get_children():
		hijo.owner=raiz;propietario(hijo,raiz)
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn");await scene_changed
	var albor: Node3D=current_scene.get_node("Albor")
	while not albor.preparada:await process_frame
	var datos:=preload("res://mundo/geometria_terreno_preparada.gd").new()
	datos.registrar(albor.terreno)
	datos.fuentes["res://mundo/albor/perfil_del_suelo.gd"]=datos.huella_fuente("res://mundo/albor/perfil_del_suelo.gd")
	datos.alturas=albor.terreno._alturas.duplicate();datos.malla=albor.terreno._malla.mesh.duplicate();datos.forma=albor.terreno._colision.shape.duplicate()
	if ResourceSaver.save(datos,"res://mundo/preparados/albor.res",ResourceSaver.FLAG_COMPRESS)!=OK:quit(1);return
	var catalogo:=preload("res://mundo/albor/modelos/catalogo_meshy.gd")
	var cuenta:=0
	for casa: Node3D in current_scene.get_node("Elementos").get_children():
		var interior:=casa.get_node_or_null("InteriorHabitable")
		if interior==null:continue
		var modelo: Node3D=interior.modelo.duplicate()
		# Las cinco geometrías comparten el PBR original; no se incrustan cinco copias de las texturas.
		for pieza: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
			pieza.mesh=pieza.mesh.duplicate();pieza.material_override=null
			for i in pieza.mesh.get_surface_count():
				pieza.mesh.surface_set_material(i,null);pieza.set_surface_override_material(i,null)
		propietario(modelo,modelo)
		var preparado:=preload("res://mundo/albor/modelos/vivienda_preparada.gd").new()
		preparado.firma=catalogo.firma_habitable(interior.planta)
		preparado.escena=PackedScene.new()
		if preparado.escena.pack(modelo)!=OK:quit(1);return
		if ResourceSaver.save(preparado,catalogo.ruta_habitable(interior.planta),ResourceSaver.FLAG_COMPRESS)!=OK:quit(1);return
		modelo.free();cuenta+=1
	print("ALBOR_ACCESOS_PREPARADOS_FINAL viviendas=",cuenta," fallos=",0 if cuenta==5 else 1)
	quit(0 if cuenta==5 else 1)
