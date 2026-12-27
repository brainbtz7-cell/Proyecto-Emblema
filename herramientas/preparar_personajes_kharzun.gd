extends SceneTree
## Conversión acotada: GLB preparados a escenas nativas, conservando las texturas 4K.
const BASE="C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/AnticoMarcado/preparados/"
const SALIDA="res://personajes/modelos/kharzun_recibidos/"
func _initialize() -> void:correr.call_deferred()
func propietarios(nodo: Node,raiz: Node) -> void:
	for hijo in nodo.get_children():hijo.owner=raiz;propietarios(hijo,raiz)
func correr() -> void:
	root.get_node("Guardado").automatico=false
	DirAccess.make_dir_recursive_absolute(SALIDA)
	for id: String in ["antico","marcado"]:
		var documento:=GLTFDocument.new();var estado:=GLTFState.new()
		if documento.append_from_file(BASE+id+".glb",estado)!=OK:push_error("No se pudo leer "+id);quit(1);return
		var escena:=documento.generate_scene(estado,30,false,false)
		if escena==null:push_error("Escena vacía "+id);quit(1);return
		var texturas: Dictionary={};var triangulos:=0
		for malla: MeshInstance3D in escena.find_children("*","MeshInstance3D",true,false):
			for i in malla.mesh.get_surface_count():
				triangulos+=malla.mesh.surface_get_array_index_len(i)/3
				var material:=malla.mesh.surface_get_material(i) as StandardMaterial3D
				if material==null:continue
				for propiedad: String in ["albedo_texture","normal_texture","roughness_texture","metallic_texture","emission_texture"]:
					var textura: Texture2D=material.get(propiedad)
					if textura==null:continue
					var clave:=str(textura.get_instance_id())+str(propiedad=="normal_texture")+str(propiedad=="albedo_texture")
					if texturas.has(clave):material.set(propiedad,texturas[clave]);continue
					var imagen:=textura.get_image()
					if imagen.is_compressed():imagen.decompress()
					imagen.convert(Image.FORMAT_RGBA8);imagen.generate_mipmaps()
					var origen:=Image.COMPRESS_SOURCE_NORMAL if propiedad=="normal_texture" else Image.COMPRESS_SOURCE_SRGB if propiedad in ["albedo_texture","emission_texture"] else Image.COMPRESS_SOURCE_GENERIC
					if imagen.compress(Image.COMPRESS_S3TC,origen)!=OK:push_error("No se pudo comprimir "+propiedad);quit(1);return
					var nativa:=ImageTexture.create_from_image(imagen);texturas[clave]=nativa;material.set(propiedad,nativa)
				material.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		var animadores:=escena.find_children("*","AnimationPlayer",true,false)
		if animadores.is_empty():push_error("Faltan animaciones de "+id);quit(1);return
		var animador:=animadores[0] as AnimationPlayer
		for nombre: StringName in animador.get_animation_list():
			animador.get_animation(nombre).loop_mode=Animation.LOOP_LINEAR if nombre in [&"Reposo",&"Caminar",&"Correr",&"Guardia",&"PasoCombate"] else Animation.LOOP_NONE
		propietarios(escena,escena);var recurso:=PackedScene.new();var error:=recurso.pack(escena)
		if error==OK:error=ResourceSaver.save(recurso,SALIDA+id+"_rig.scn",ResourceSaver.FLAG_COMPRESS)
		var clips: PackedStringArray=animador.get_animation_list();escena.free()
		if error!=OK:push_error("No se pudo guardar "+id);quit(1);return
		print("KHARZUN_MODELO_NATIVO ",id," triangulos=",triangulos," clips=",clips)
	print("KHARZUN_MODELOS_PREPARADOS_FINAL modelos=2");quit()
