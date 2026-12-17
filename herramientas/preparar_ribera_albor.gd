extends SceneTree
## Actualiza los tres terrenos relacionados, sin tocar modelos, NPC ni guardados habituales.
func _initialize() -> void:correr.call_deferred()
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn");await scene_changed
	var albor: Node3D=current_scene.get_node("Albor")
	while not albor.preparada:await process_frame
	for pareja: Array in [["Terreno","continente"],["Junco/Terreno","junco"],["Albor/Terreno","albor"]]:
		var terreno: Terreno=current_scene.get_node(pareja[0])
		var datos:=preload("res://mundo/geometria_terreno_preparada.gd").new()
		datos.registrar(terreno)
		datos.alturas=terreno._alturas.duplicate();datos.malla=terreno._malla.mesh.duplicate();datos.forma=terreno._colision.shape.duplicate()
		if terreno is TerrenoSalbruma:
			var ruta:="res://mundo/albor/geografia_compartida.gd"
			datos.fuentes[ruta]=datos.huella_fuente(ruta)
			datos.extras["camino"]=terreno._mascara.duplicate()
			var costa:=Image.create(terreno.celdas+1,terreno.celdas+1,false,Image.FORMAT_R8)
			for j in terreno.celdas+1:
				for i in terreno.celdas+1:
					var punto:=Vector2(i,j)/float(terreno.celdas)*terreno.tamano-Vector2.ONE*terreno.tamano*.5
					costa.set_pixel(i,j,Color(preload("res://mundo/salbruma/trazado_salbruma.gd").peso_costero(punto,terreno.altura_en(punto.x,punto.y)),0,0))
			datos.extras["costa"]=costa.get_data()
		if pareja[1]=="albor":
			var ruta:="res://mundo/albor/perfil_del_suelo.gd"
			datos.fuentes[ruta]=datos.huella_fuente(ruta)
		if ResourceSaver.save(datos,"res://mundo/preparados/"+str(pareja[1])+".res",ResourceSaver.FLAG_COMPRESS)!=OK:quit(1);return
		print("RIBERA_PREPARADA ",pareja[1])
	print("RIBERA_ALBOR_PREPARADA_FINAL");quit()
