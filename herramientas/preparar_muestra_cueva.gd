extends SceneTree
var materiales: Dictionary={}
const BASE="res://mundo/kharzun/cueva/muestra_blender/"
func _initialize() -> void:correr.call_deferred()
func textura(nombre: String) -> ImageTexture:
	var imagen:=Image.new();var error:=imagen.load(BASE+"texturas/"+nombre+".png")
	if error!=OK:push_error("Textura ausente: "+nombre);return null
	imagen.generate_mipmaps();return ImageTexture.create_from_image(imagen)
func material(id: String) -> StandardMaterial3D:
	if materiales.has(id):return materiales[id]
	var mat:=StandardMaterial3D.new();mat.resource_name=id+"_PBR";mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.metallic=0;mat.roughness=.9;mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if id=="Alga":mat.albedo_color=Color(.19,.27,.12)
	else:
		mat.albedo_texture=textura(id+"_color");mat.normal_enabled=true;mat.normal_texture=textura(id+"_normal");mat.normal_scale=.42 if id=="Roca" else .24
		mat.roughness_texture=textura(id+"_orm");mat.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		mat.uv1_triplanar=true;mat.uv1_scale=Vector3.ONE*.28;mat.uv1_triplanar_sharpness=4.0
	materiales[id]=mat;return mat
func propietarios(nodo: Node,raiz: Node) -> void:
	for hijo in nodo.get_children():hijo.owner=raiz;propietarios(hijo,raiz)
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	var documento:=GLTFDocument.new();var datos:=GLTFState.new();var error:=documento.append_from_file(BASE+"camara_final.glb",datos)
	if error!=OK:push_error("No se pudo leer la muestra de Blender.");quit(1);return
	var modelo:=documento.generate_scene(datos)
	if modelo==null:push_error("Modelo de muestra vacío.");quit(1);return
	modelo.name="CamaraFinalBlender"
	var triangulos:=0;var colisiones:=0;var superficies:=0
	for pieza: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if String(pieza.name).begins_with("Colision"):
			pieza.visible=false
			var cuerpo:=StaticBody3D.new();cuerpo.name="ColisionSimplificada";cuerpo.collision_layer=129
			var forma:=CollisionShape3D.new();forma.shape=pieza.mesh.create_trimesh_shape();forma.shape.backface_collision=true;cuerpo.add_child(forma);pieza.add_child(cuerpo);colisiones+=1
		else:
			var id: String="Arena" if String(pieza.name).begins_with("Arena") else "Alga" if String(pieza.name).begins_with("Alga") else "Roca"
			pieza.material_override=material(id);pieza.set_meta("conservar_en_combate",true);superficies+=1
			for s in pieza.mesh.get_surface_count():triangulos+=pieza.mesh.surface_get_array_index_len(s)/3
	propietarios(modelo,modelo)
	var empaquetado:=PackedScene.new();error=empaquetado.pack(modelo)
	if error==OK:error=ResourceSaver.save(empaquetado,BASE+"camara_final.scn",ResourceSaver.FLAG_COMPRESS)
	modelo.free()
	if error!=OK:push_error("No se pudo guardar la escena nativa.");quit(1);return
	print("MUESTRA_PREPARADA_FINAL superficies=",superficies," triangulos=",triangulos," colisiones=",colisiones);quit()
