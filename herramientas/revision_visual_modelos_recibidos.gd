extends "res://herramientas/revision_visual_apertura_v3.gd"
## Inspección autorizada de las copias nativas, sin cargar la capital.
var modelos: Array[Node3D]=[]
var lente: Camera3D
func _initialize() -> void:
	salida="C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/AnticoMarcado/visual_modelos"
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--salida="):salida=a.trim_prefix("--salida=")
	super._initialize()
func encuadrar(desde: Vector3,hacia: Vector3) -> void:
	lente.global_position=desde;lente.look_at(hacia);await cuadros(18)
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida);Engine.max_fps=40
	root.mode=Window.MODE_WINDOWED;root.size=Vector2i(1280,900);root.position=Vector2i(30,30);root.content_scale_size=Vector2i.ZERO
	root.title="Emblema · revisión de Antico y El Marcado recibidos";root.show();root.grab_focus()
	root.get_node("Pixelado").alto_interno=900;root.msaa_3d=Viewport.MSAA_4X
	Sonido.silencio=true;root.get_node("Guardado").automatico=false;ui=root.get_node("Interfaz");ui.establecer_en_menu_principal(true)
	var sala:=Node3D.new();sala.name="SalaDeRevision";root.add_child(sala);current_scene=sala
	var mundo:=WorldEnvironment.new();mundo.environment=Environment.new();mundo.environment.background_mode=Environment.BG_COLOR;mundo.environment.background_color=Color("151a20")
	mundo.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;mundo.environment.ambient_light_color=Color("c5cbd1");mundo.environment.ambient_light_energy=.6;sala.add_child(mundo)
	var sol:=DirectionalLight3D.new();sol.rotation_degrees=Vector3(-35,-145,0);sol.light_energy=1.6;sol.shadow_enabled=true;sala.add_child(sol)
	var relleno:=OmniLight3D.new();relleno.position=Vector3(-3,2,-4);relleno.omni_range=12;relleno.light_energy=1.2;sala.add_child(relleno)
	var suelo:=MeshInstance3D.new();var plano:=PlaneMesh.new();plano.size=Vector2(18,18);suelo.mesh=plano
	var material:=StandardMaterial3D.new();material.albedo_color=Color("686d70");material.roughness=.9;suelo.material_override=material;sala.add_child(suelo)
	lente=Camera3D.new();lente.fov=38;sala.add_child(lente);lente.current=true
	for id: String in ["antico","marcado"]:
		var modelo: Node3D=load("res://personajes/modelos/kharzun_recibidos/"+id+".tscn").instantiate();modelo.ajustar_relieve=false
		modelo.position=Vector3(-1.15 if id=="antico" else 1.15,0,0);sala.add_child(modelo);modelo.set_physics_process(false);modelos.append(modelo)
		verificar(modelo.animador!=null and modelo.esqueleto.get_bone_count()==56,"rig y reproductor recibidos: "+id)
		verificar(modelo.animador.has_animation("Reposo") and modelo.animador.has_animation("Caminar") and modelo.animador.has_animation("Correr"),"clips base disponibles: "+id)
	await encuadrar(Vector3(0,1.65,-7.5),Vector3(0,1.1,0));await foto("01_ambos_reposo")
	await encuadrar(Vector3(-1.2,1.65,-2.25),Vector3(-1.15,1.45,0));await foto("02_antico_rostro")
	await encuadrar(Vector3(1.15,1.6,-2.45),Vector3(1.15,1.45,0));await foto("03_marcado_pecho_y_cara")
	await encuadrar(Vector3(0,1.65,-7.5),Vector3(0,1.1,0))
	for clip: String in ["Caminar","Correr"]:
		for modelo in modelos:modelo.set_process(false);modelo.animador.play(clip,0);modelo.animador.advance(0)
		for fraccion: float in [.2,.6]:
			for modelo in modelos:modelo.animador.seek(modelo.animador.get_animation(clip).length*fraccion,true);modelo.esqueleto.force_update_all_bone_transforms()
			await foto(clip.to_lower()+"_"+str(int(fraccion*100)))
		for modelo in modelos:
			var antes: Transform3D=modelo.esqueleto.get_bone_global_pose(modelo.esqueleto.find_bone("PieDerecho"))
			modelo.animador.seek(modelo.animador.get_animation(clip).length*.1,true);modelo.esqueleto.force_update_all_bone_transforms()
			verificar(not antes.is_equal_approx(modelo.esqueleto.get_bone_global_pose(modelo.esqueleto.find_bone("PieDerecho"))),"movimiento propio de piernas: "+clip)
	var marcado: Node3D=modelos[1];await encuadrar(Vector3(2.9,1.9,-3.3),Vector3(1.15,1.1,0))
	marcado.animador.play("Ataque",0);marcado.animador.advance(0)
	for fraccion: float in [.2,.5,.8]:
		marcado.animador.seek(marcado.animador.get_animation("Ataque").length*fraccion,true);marcado.esqueleto.force_update_all_bone_transforms();await foto("marcado_ataque_"+str(int(fraccion*100)))
	marcado.restaurar_pose();marcado.set_process(true)
	for i in 45:await process_frame
	await foto("04_marcado_reposo_restaurado")
	var archivo:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"revision_grafica":true},"\t"));archivo.close()
	current_scene=null;modelos.clear();sala.queue_free();await cuadros(35)
	print("MODELOS_KHARZUN_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
