extends "res://herramientas/revision_visual_apertura_v3.gd"
var figura: FiguraPortavozMeshy
var arma: ArmaDelGuerrero
var lente: Camera3D
var rival: Node3D
var atacando:=false
var gestos_inspeccion: GestosDeCombate
var cuadros_video:=0
var minimo_cuerpo:=INF
var fallos_agarre:=0
var maximo_longitud:=0.0
var tomar_medidas:=false
func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--salida="):salida=a.trim_prefix("--salida=")
	super._initialize()
func medir() -> void:
	var v: Dictionary=figura.volumen_torso_para_latigo()
	if v.is_empty():return
	var a: Vector3=v.a;var ab: Vector3=v.b-a
	var arrays: Array=arma.latigo._correa_continua.mesh.surface_get_arrays(0)
	for p: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		p=arma.latigo.to_global(p)
		var eje:=a+ab*clampf((p-a).dot(ab)/maxf(.00001,ab.length_squared()),0,1)
		minimo_cuerpo=minf(minimo_cuerpo,p.distance_to(eje)-float(v.radio))
	if arma.global_position.distance_to(figura.punto_de_agarre("Derecho"))>.006:fallos_agarre+=1
	var largo:=0.0
	for i in range(1,arma.latigo.puntos.size()):largo+=arma.latigo.puntos[i-1].distance_to(arma.latigo.puntos[i])
	maximo_longitud=maxf(maximo_longitud,absf(largo-arma.latigo.longitud))
func secuencia(nombre: String,segundos: float) -> void:
	var comienzo:=Time.get_ticks_msec();var ultimo:=0
	while Time.get_ticks_msec()-comienzo<segundos*1000:
		await RenderingServer.frame_post_draw
		if tomar_medidas:medir()
		if Time.get_ticks_msec()-ultimo>=100:
			root.get_texture().get_image().save_jpg(salida.path_join("frames/%05d.jpg"%cuadros_video),.88);cuadros_video+=1;ultimo=Time.get_ticks_msec()
	observaciones.append({"secuencia":nombre,"cuadros":cuadros_video})
func ataque(g: Node) -> void:
	atacando=true
	await g.atacar(arma,figura,rival,1,gestos_inspeccion)
	atacando=false
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida);DirAccess.make_dir_recursive_absolute(salida.path_join("frames"));Engine.max_fps=40
	root.mode=Window.MODE_WINDOWED;root.size=Vector2i(1280,720);root.position=Vector2i(30,30);root.content_scale_size=Vector2i.ZERO;root.title="Emblema · látigo adaptado, guardia y golpe";root.show();root.grab_focus()
	Sonido.silencio=true;ui=root.get_node("Interfaz");ui.establecer_en_menu_principal(true);root.get_node("Guardado").automatico=false;root.get_node("Pixelado").alto_interno=720;root.msaa_3d=Viewport.MSAA_4X
	var sala:=Node3D.new();root.add_child(sala);current_scene=sala
	var env:=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color("182328");env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.environment.ambient_light_energy=.65;sala.add_child(env)
	var sol:=DirectionalLight3D.new();sol.rotation_degrees=Vector3(-45,-145,0);sol.light_energy=1.4;sol.shadow_enabled=true;sala.add_child(sol)
	var luz:=OmniLight3D.new();luz.position=Vector3(1,2,-3);luz.omni_range=12;luz.light_energy=1;sala.add_child(luz)
	var suelo:=StaticBody3D.new();var col:=CollisionShape3D.new();var caja:=BoxShape3D.new();caja.size=Vector3(24,.2,24);col.shape=caja;col.position.y=-.1;suelo.add_child(col);sala.add_child(suelo)
	var piso:=MeshInstance3D.new();var plano:=PlaneMesh.new();plano.size=Vector2(24,24);piso.mesh=plano;var mat:=StandardMaterial3D.new();mat.albedo_color=Color("736c59");piso.material_override=mat;sala.add_child(piso)
	figura=load("res://jugador/modelos/portavoz_meshy.tscn").instantiate();sala.add_child(figura)
	var equipo:=EquipoJugador.new();figura.mostrar_equipo(equipo)
	arma=ArmaDelGuerrero.new();arma.instalar(figura,"whip");figura.activar_guardia_latigo(true)
	rival=load("res://personajes/modelos/kharzun_recibidos/antico.tscn").instantiate();rival.position=Vector3(0,0,-2.5);sala.add_child(rival);rival.ajustar_relieve=false;rival.rotation.y=PI
	lente=Camera3D.new();lente.fov=46;sala.add_child(lente);lente.make_current()
	var g:=GestosDomador.new();sala.add_child(g);var gestos:=GestosDeCombate.new();gestos.name="GestosInspeccion";root.add_child(gestos);gestos_inspeccion=gestos
	for i in 3:
		lente.position=[Vector3(3.7,2.0,-6.2),Vector3(6.0,2.0,.1),Vector3(3.9,2.2,5.2)][i];lente.look_at(Vector3(0,1.3,-.6));await cuadros(35)
		tomar_medidas=true;await foto("guardia_"+str(i));await secuencia("guardia_"+str(i),1.0)
		ataque(g);await registrar_golpe(str(i));await foto("regreso_"+str(i))
		if not await esperar(func() -> bool:return not atacando,5):verificar(false,"termina el latigazo")
		await secuencia("reposo_"+str(i),.5);verificar(figura._clip==&"Latigo_guardia","recupera guardia vista "+str(i))
	# Misma fábrica de copias y mismo gesto que utiliza el combate principal.
	var arena:=ArenaDeCombate.new();arena.tamano_pixel=1;root.add_child(arena);arena.size=Vector2(root.size)
	figura.set_meta("whiskerwolf_reclutado",false)
	arena.presentar(figura,rival,"whip")
	figura=arena.modelo_propio as FiguraPortavozMeshy;arma=arena.arma_propia;rival=arena.modelo_rival
	gestos.reparent(arena.escenario)
	await cuadros(35)
	verificar(figura._guardia_latigo and figura._clip==&"Latigo_guardia","arena real activa la guardia adaptada en su copia")
	await foto("arena_guardia");ataque(g);await registrar_golpe("arena");await foto("arena_recuperacion")
	verificar(figura._clip==&"Latigo_guardia","arena real recupera guardia después del mismo gesto del HUD")
	var izquierda_libre:=figura._cierres_manos.Izquierdo<.01
	arena.limpiar();arena.queue_free();tomar_medidas=false;await cuadros(8)
	verificar(minimo_cuerpo>=-.002,"correa renderizada no penetra el torso; margen="+str(minimo_cuerpo))
	verificar(fallos_agarre==0,"mango coincide con palma durante toda la revisión")
	verificar(maximo_longitud<.1,"longitud constante durante gesto y recuperación")
	verificar(izquierda_libre,"la mano izquierda permanece libre")
	tomar_medidas=false;var escena:=current_scene;current_scene=null;figura=null;arma=null;rival=null;escena.queue_free();await cuadros(15)
	var archivo:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"observaciones":observaciones,"frames":cuadros_video,"minimo_torso":minimo_cuerpo,"errores_agarre":fallos_agarre,"desvio_longitud":maximo_longitud,"revision_grafica":true},"\t"));archivo.close();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	print("LATIGO_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)

func registrar_golpe(nombre: String) -> void:
	var fotos:=0;var ultimo:=0;var inicio:=Time.get_ticks_msec()
	while atacando and Time.get_ticks_msec()-inicio<6000:
		await RenderingServer.frame_post_draw
		if tomar_medidas:medir()
		var fase: float=figura.animador.current_animation_position/maxf(.01,figura.animador.current_animation_length)
		if figura._clip_forzado==&"Latigo_corte" and fotos<3 and fase>=[.18,.57,.87][fotos]:
			var nombre_foto: String=["carga_","contacto_","remate_"][fotos]+nombre+".png"
			verificar(root.get_texture().get_image().save_png(salida.path_join(nombre_foto))==OK,"captura "+nombre_foto);capturas.append(nombre_foto);fotos+=1
		if Time.get_ticks_msec()-ultimo>=85:
			root.get_texture().get_image().save_jpg(salida.path_join("frames/%05d.jpg"%cuadros_video),.88);cuadros_video+=1;ultimo=Time.get_ticks_msec()
	verificar(not atacando,"latigazo completo en "+nombre)
