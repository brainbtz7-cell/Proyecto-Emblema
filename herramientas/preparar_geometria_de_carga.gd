extends RefCounted
## Se ejecuta una vez al revisar la geografía; no instala ni importa paquetes.
const RUTA:="res://mundo/preparados/"
func generar(escena: Node3D,solo_urbano := false) -> void:
	DirAccess.make_dir_recursive_absolute(RUTA)
	for pareja: Array in [["Terreno","continente"],["Junco/Terreno","junco"],["Albor/Terreno","albor"]]:
		if solo_urbano:break
		var terreno: Terreno=escena.get_node(pareja[0])
		var datos:=preload("res://mundo/geometria_terreno_preparada.gd").new()
		datos.registrar(terreno)
		datos.alturas=terreno._alturas.duplicate()
		datos.malla=terreno._malla.mesh.duplicate()
		datos.forma=terreno._colision.shape.duplicate()
		if terreno is TerrenoSalbruma:
			var ruta:="res://mundo/albor/geografia_compartida.gd"
			datos.fuentes[ruta]=datos.huella_fuente(ruta)
			datos.extras["camino"]=terreno._mascara.duplicate()
			var costa:=Image.create(terreno.celdas+1,terreno.celdas+1,false,Image.FORMAT_R8)
			for j in terreno.celdas+1:
				for i in terreno.celdas+1:
					var p:=Vector2(i,j)/float(terreno.celdas)*terreno.tamano-Vector2.ONE*terreno.tamano*.5
					var altura:=terreno.altura_en(p.x+terreno.global_position.x,p.y+terreno.global_position.z)
					costa.set_pixel(i,j,Color(preload("res://mundo/salbruma/trazado_salbruma.gd").peso_costero(p,altura),0,0))
			datos.extras["costa"]=costa.get_data()
		var error:=ResourceSaver.save(datos,RUTA+str(pareja[1])+".res",ResourceSaver.FLAG_COMPRESS)
		if error!=OK:push_error("No se pudo preparar el terreno: "+str(pareja[1]));continue
		print("TERRENO_PREPARADO ",pareja[1])
	var catalogo:=preload("res://mundo/riscabruna_ciudad/catalogo_colisiones_preparadas.gd").new()
	for distrito: Node3D in escena.get_node("Riscabruna").etapas:
		catalogo.puntos_calzada[distrito.identificador]=distrito.puntos_calzada.duplicate()
		catalogo.firmas_calzada[distrito.identificador]=JSON.stringify(distrito.datos).sha256_text()
		for edificio: Node3D in distrito.edificios.values():
			for visual: MeshInstance3D in edificio.modelo.find_children("*","MeshInstance3D",true,false):
				if not str(visual.name).begins_with("OficioYPatio") and not str(visual.name).begins_with("Galeria"):continue
				for colision: CollisionShape3D in visual.find_children("*","CollisionShape3D",true,false):
					if not colision.shape is ConcavePolygonShape3D:continue
					catalogo.formas[str(edificio.ficha.id)+"/"+str(visual.name)]=colision.shape.duplicate()
					catalogo.fuentes[str(edificio.ficha.modelo)]=FileAccess.get_sha256(edificio.ficha.modelo)
	catalogo.generador_calzada=FileAccess.get_file_as_string("res://mundo/riscabruna_ciudad/distrito_urbano.gd").replace("\r\n","\n").sha256_text()
	var error:=ResourceSaver.save(catalogo,RUTA+"colisiones_riscabruna.res",ResourceSaver.FLAG_COMPRESS)
	if error!=OK:push_error("No se pudo preparar el catálogo de colisiones.")
	else:print("COLISIONES_PREPARADAS ",catalogo.formas.size())
