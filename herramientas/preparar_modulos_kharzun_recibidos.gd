extends SceneTree
## Preparación nativa acotada: no inicia el mundo ni una importación global.
const TRABAJO="C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/ModulosKharzunRecibidos/optimizados/"
const SALIDA="res://mundo/kharzun/modulos/preparados/"
func _initialize() -> void:correr.call_deferred()
func propietarios(nodo: Node,raiz: Node) -> void:
	for hijo in nodo.get_children():hijo.owner=raiz;propietarios(hijo,raiz)
func correr() -> void:
	root.get_node("Guardado").automatico=false;DirAccess.make_dir_recursive_absolute(SALIDA)
	var informes: Array=[]
	for id: String in ["pared_cueva","boveda_cueva","fachada_capital","portico_coliseo","gradas_coliseo"]:
		var documento:=GLTFDocument.new();var datos:=GLTFState.new();var error:=documento.append_from_file(TRABAJO+id+".glb",datos)
		if error!=OK:push_error("No se pudo leer "+id);quit(1);return
		var escena:=documento.generate_scene(datos)
		if escena==null:push_error("Módulo vacío "+id);quit(1);return
		escena.name=id.to_pascal_case();var triangulos:=0;var medidas:=AABB();var primera:=true
		for pieza: MeshInstance3D in escena.find_children("*","MeshInstance3D",true,false):
			var matriz:=pieza.transform;var padre:=pieza.get_parent()
			while padre!=escena and padre is Node3D:matriz=padre.transform*matriz;padre=padre.get_parent()
			var caja: AABB=matriz*pieza.mesh.get_aabb();medidas=caja if primera else medidas.merge(caja);primera=false
			for i in pieza.mesh.get_surface_count():
				triangulos+=triangulos_de_superficie(pieza.mesh,i)
				var material:=pieza.mesh.surface_get_material(i) as StandardMaterial3D
				if material==null:continue
				for propiedad: String in ["albedo_texture","normal_texture","roughness_texture","metallic_texture"]:
					var textura: Texture2D=material.get(propiedad)
					if textura==null:continue
					var imagen:=textura.get_image()
					if imagen.is_compressed():imagen.decompress()
					imagen.convert(Image.FORMAT_RGB8)
					if max(imagen.get_width(),imagen.get_height())>2048:push_error("Textura fuera del presupuesto");quit(1);return
					imagen.generate_mipmaps()
					var origen:=Image.COMPRESS_SOURCE_NORMAL if propiedad=="normal_texture" else Image.COMPRESS_SOURCE_SRGB if propiedad=="albedo_texture" else Image.COMPRESS_SOURCE_GENERIC
					if imagen.compress(Image.COMPRESS_S3TC,origen)!=OK:push_error("No se pudo comprimir la textura");quit(1);return
					material.set(propiedad,ImageTexture.create_from_image(imagen))
		for pieza: MeshInstance3D in escena.find_children("*","MeshInstance3D",true,false):
			var cuerpo:=StaticBody3D.new();cuerpo.name="ApoyoFisico";cuerpo.collision_layer=1 if id=="gradas_coliseo" else 129;pieza.add_child(cuerpo)
			var forma:=CollisionShape3D.new();forma.shape=pieza.mesh.create_trimesh_shape();forma.shape.backface_collision=true;cuerpo.add_child(forma)
		propietarios(escena,escena);var recurso:=PackedScene.new();error=recurso.pack(escena)
		if error==OK:error=ResourceSaver.save(recurso,SALIDA+id+".scn",ResourceSaver.FLAG_COMPRESS)
		escena.free()
		if error!=OK:push_error("No se pudo guardar "+id);quit(1);return
		var informe: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(TRABAJO+id+".json"))
		informe["escena"]="res://mundo/kharzun/modulos/preparados/"+id+".scn";informe["triangulos_nativos"]=triangulos;informe["caja"]=[medidas.position.x,medidas.position.y,medidas.position.z,medidas.size.x,medidas.size.y,medidas.size.z]
		informes.append(informe);print("MODULO_NATIVO ",id," tri=",triangulos," caja=",medidas)
	var f:=FileAccess.open("res://mundo/kharzun/modulos/catalogo.json",FileAccess.WRITE);f.store_string(JSON.stringify(informes,"\t"));f.close()
	print("MODULOS_KHARZUN_PREPARADOS_FINAL modulos=",informes.size());quit()
func triangulos_de_superficie(malla: Mesh,superficie: int) -> int:
	return malla.surface_get_array_index_len(superficie)/3 if malla.surface_get_array_index_len(superficie)>0 else malla.surface_get_array_len(superficie)/3
