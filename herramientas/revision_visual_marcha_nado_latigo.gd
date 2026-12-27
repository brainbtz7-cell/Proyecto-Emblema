extends "res://herramientas/revision_visual_apertura_v3.gd"
## Revisión gráfica expresamente autorizada: controles físicos y cámara real; perfil temporal.
var frames:=0
var etiqueta: Label
var modo:="ciudad"
var figura_ensayo: FiguraPortavozMeshy
var arma_ensayo: ArmaDelGuerrero
var tension_ensayo:=0.0
var clip_ensayo: StringName=&""
func _process(delta: float) -> bool:
	if is_instance_valid(figura_ensayo) and is_instance_valid(arma_ensayo):
		figura_ensayo._process(delta)
		var f:=figura_ensayo
		var mano:=f.esqueleto.get_bone_global_pose(f._huesos.ManoDerecho)
		var palma:=f.esqueleto.to_global(mano*f.centro_de_agarre("Derecho"))
		var eje:=(f.esqueleto.global_basis*mano.basis.x).normalized()
		arma_ensayo.global_transform=Transform3D(Basis(Quaternion(Vector3.UP,eje)),palma)
		if f._malla_manos!=null and f._formas_manos.has("Derecho"):f._malla_manos.set_blend_shape_value(f._formas_manos.Derecho,.95)
		arma_ensayo.latigo.tension=tension_ensayo
		arma_ensayo.latigo._process(delta)
	return false
func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--salida="):salida=a.trim_prefix("--salida=")
		if a.begins_with("--modo="):modo=a.trim_prefix("--modo=")
	super._initialize()
func soltar() -> void:
	for a: String in ["mover_derecha","mover_izquierda","mover_adelante","mover_atras","correr"]:Input.action_release(a)
func mover(direccion: Vector3,carrera: bool) -> void:
	var v:=direccion.rotated(Vector3.UP,-jugador.camara.rotation.y)
	Input.action_press("mover_derecha",maxf(0,v.x));Input.action_press("mover_izquierda",maxf(0,-v.x));Input.action_press("mover_atras",maxf(0,v.z));Input.action_press("mover_adelante",maxf(0,-v.z))
	if carrera:Input.action_press("correr")
func frame_video() -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(salida.path_join("frames/%05d.jpg"%frames),.88);frames+=1
func encuadre() -> bool:
	var f: Node3D=jugador.modelo;var s: Skeleton3D=f.esqueleto;var lente: Camera3D=jugador.camara.get_node("Brazo/Lente")
	var rect:=Rect2(Vector2(35,35),Vector2(root.size)-Vector2(70,70))
	for nombre: String in ["Cabeza","Pelvis","PieDerecho","PieIzquierdo","ManoDerecho","ManoIzquierdo"]:
		var p:=s.to_global(s.get_bone_global_pose(s.find_bone(nombre)).origin)
		if lente.is_position_behind(p) or not rect.has_point(lente.unproject_position(p)):return false
	return true
func tramo(nombre: String,giro: float,nado: bool) -> void:
	soltar();jugador.teletransportar(Vector3(-111,.05,-18));jugador.camara.rotation.y=giro;jugador.camara.brazo.rotation.x=deg_to_rad(-22);jugador.camara.centrar();await cuadros(35)
	etiqueta.text=nombre
	mover(Vector3.RIGHT,nado)
	var dentro:=true;var velocidades: Array[float]=[];var pelvis_inicial:=Vector3.ZERO;var pelvis_final:=Vector3.ZERO
	for i in 120:
		await physics_frame
		if i>25:
			dentro=dentro and encuadre();velocidades.append(Vector2(jugador.get_real_velocity().x,jugador.get_real_velocity().z).length())
		if i in [35,70,105]:await foto(nombre+"_"+str(i))
		if i%6==0:await frame_video()
		if i==35:pelvis_inicial=jugador.modelo.esqueleto.get_bone_global_pose(jugador.modelo._huesos.PieDerecho).origin
		if i==105:pelvis_final=jugador.modelo.esqueleto.get_bone_global_pose(jugador.modelo._huesos.PieDerecho).origin
	verificar(dentro,"cabeza, cintura, pies y manos dentro del encuadre durante "+nombre)
	verificar(jugador.nadando==nado,"estado físico correcto durante "+nombre)
	var promedio:=0.0
	for v: float in velocidades:promedio+=v
	promedio/=maxi(1,velocidades.size())
	verificar(absf(promedio-(7.8 if nado else 3.0))<.25,"velocidad efectiva "+nombre+" = "+str(promedio))
	if not nado:verificar(pelvis_inicial.distance_to(pelvis_final)>.03,"pies animados en fases distintas: "+nombre)
	observaciones.append({"tramo":nombre,"velocidad_real":promedio,"encuadre_continuo":dentro,"fps_al_final":Engine.get_frames_per_second()})
	soltar();await cuadros(65)
	verificar(not jugador.nadando and jugador.is_on_floor(),"regresa a pie después de "+nombre)
func correr() -> void:
	if DisplayServer.get_name()=="headless":push_error("Requiere revisión gráfica autorizada");quit(1);return
	DirAccess.make_dir_recursive_absolute(salida);DirAccess.make_dir_recursive_absolute(salida.path_join("frames"));Engine.max_fps=40
	root.mode=Window.MODE_WINDOWED;root.size=Vector2i(1280,720);root.position=Vector2i(25,25);root.content_scale_size=Vector2i.ZERO;root.title="Emblema · revisión de marcha, nado y látigo";root.show();root.grab_focus()
	Sonido.silencio=true;ui=root.get_node("Interfaz")
	var g:=root.get_node("Guardado");g.automatico=false;g.ruta="user://marcha_nado_latigo.json";g.reiniciar_progreso();g.clase_inicial="Explorador";g.subclase_inicial="domador";g.nombre_protagonista="Portavoz";g.primera_vision_completada=true;g.origen_kharzun=true
	var capa:=CanvasLayer.new();capa.layer=160;root.add_child(capa);etiqueta=Label.new();etiqueta.position=Vector2(24,680);etiqueta.add_theme_font_size_override("font_size",20);capa.add_child(etiqueta)
	if modo=="ciudad":
		change_scene_to_file("res://mundo/kharzun/kharzun.tscn");await scene_changed;ciudad=current_scene;jugador=ciudad.jugador
		ciudad.continuacion.automatico=false;ciudad.vida_del_distrito.automatico=false;ui.establecer_en_menu_principal(false);await cuadros(70)
		for i in 3:await tramo("marcha_"+str(i),float(i)*PI*.5,false)
		for i in 4:await tramo("nado_"+str(i),float(i)*PI*.5,true)
		await foto("regreso_a_pie")
	else:await revisar_clips()
	soltar();capa.queue_free();var escena:=current_scene;current_scene=null;ciudad=null;jugador=null
	if is_instance_valid(escena):escena.queue_free()
	await cuadros(20);load("res://interfaz/menu/niebla_de_opcion.gd")._texturas.clear();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var archivo:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"observaciones":observaciones,"frames":frames,"revision_grafica":true,"modo":modo},"\t"));archivo.close()
	print("MARCHA_NADO_LATIGO_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
func revisar_clips() -> void:
	var sala:=Node3D.new();root.add_child(sala);current_scene=sala;ui.establecer_en_menu_principal(true);root.get_node("Pixelado").alto_interno=720;root.msaa_3d=Viewport.MSAA_4X
	var env:=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color("1b2529");env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.environment.ambient_light_energy=.65;sala.add_child(env)
	var luz:=DirectionalLight3D.new();luz.rotation_degrees=Vector3(-45,-145,0);luz.light_energy=1.5;luz.shadow_enabled=true;sala.add_child(luz)
	var relleno:=OmniLight3D.new();relleno.position=Vector3(1,2,-3);relleno.omni_range=12;relleno.light_energy=1.2;sala.add_child(relleno)
	var piso:=MeshInstance3D.new();var plano:=PlaneMesh.new();plano.size=Vector2(24,24);piso.mesh=plano;var mat:=StandardMaterial3D.new();mat.albedo_color=Color("68695c");piso.material_override=mat;sala.add_child(piso)
	var f: FiguraPortavozMeshy=load("res://jugador/modelos/portavoz_meshy.tscn").instantiate();sala.add_child(f)
	if modo=="latigo":
		figura_ensayo=f;f.set_process(false)
		arma_ensayo=ArmaDelGuerrero.new();arma_ensayo.instalar(f,"whip");arma_ensayo.en_manos=false;arma_ensayo.show();arma_ensayo.latigo.set_process(false)
	var lente:=Camera3D.new();lente.fov=38;lente.position=Vector3(2.7,1.75,-4.8);sala.add_child(lente);lente.look_at(Vector3(0,1.0,0));lente.make_current()
	var candidatos: Array[StringName]=[&"Attack",&"Charged_Slash",&"Charged_Upward_Slash",&"Axe_Stance",&"Axe_Breathe_and_Look_Around",&"Cautious_Crouch_Walk_Forward"]
	if modo=="latigo":candidatos=[&"Charged_Slash",&"Charged_Upward_Slash",&"Axe_Breathe_and_Look_Around"]
	for clip: StringName in candidatos:
		etiqueta.text=("Ensayo de látigo, mano izquierda libre: " if modo=="latigo" else "Clip recibido sin adaptar: ")+str(clip);f.esqueleto.reset_bone_poses();f._clip_forzado=clip;f._brazos_del_clip=true;f._reproducir(clip,1.0,0.0);f.animador.seek(0,true)
		var duracion:=f.animador.get_animation(clip).length;var tiempo:=0.0;var fase:=0
		clip_ensayo=clip
		if modo=="latigo":arma_ensayo.latigo.reiniciar()
		while tiempo<minf(duracion,4.0):
			await process_frame;tiempo+=root.get_process_delta_time()
			if modo=="latigo":tension_ensayo=smoothstep(.22,.44,tiempo/duracion)*(1.0-smoothstep(.65,.88,tiempo/duracion)) if clip!=&"Axe_Breathe_and_Look_Around" else 0.0
			if fase<4 and tiempo>=minf(duracion,4.0)*float(fase+1)/5:
				await foto(str(clip)+"_"+str(fase));fase+=1
			if Engine.get_process_frames()%4==0:await frame_video()
		verificar(f.animador.assigned_animation==clip,"se reproduce el clip recibido: "+str(clip))
