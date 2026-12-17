extends "res://herramientas/revision_visual_albor_y_compania.gd"
## Revisión visual acotada autorizada, con aventura real y perfil independiente.
func correr() -> void:
	salida="res://arte_fuente/hud_laud_pasos_20261217"
	DirAccess.make_dir_recursive_absolute(salida)
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(-20000,-20000);root.size=Vector2i(1280,720)
	guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://hud_laud_aislado.json"
	guardado.clase_inicial="Guerrero";guardado.subclase_inicial="especialista"
	gestor=root.get_node("Encargos");interfaz=root.get_node("Interfaz")
	interfaz.establecer_en_menu_principal(false);Sonido.silencio=true
	var registros:=registros_previos()
	registros.append({"id":"puerto_albor_caparazones","estado":1,"avance":1})
	gestor.desde_diccionario({"encargos":registros})
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn");await scene_changed
	mundo=current_scene;jugador=mundo.get_node("Jugador");albor=mundo.get_node("Albor")
	while not albor.preparada:await process_frame
	jugador.get_node("AvistamientoDeFauna").set_physics_process(false)
	bardo=mundo.get_node("Bardo");bardo.unido=true;bardo._actualizar()
	obra=mundo.get_node("Riscabruna/Reconstruccion");obra.unido=true
	jugador.teletransportar(sitio(Vector2(-16,-140)))
	jugador.pv_actuales=maxi(1,jugador.salud_maxima()-7);jugador.progreso.porcentaje=42.4
	await cuadros(50)
	interfaz._notificacion.hide();interfaz._tiempo_del_aviso=0;interfaz._avisos_pendientes.clear()
	lente=jugador.get_node("Camara/Brazo/Lente");lente.make_current();jugador.camara.rotation.y=0
	await foto("01_hud_en_albor")
	var guardado_datos: Dictionary=gestor.a_diccionario()
	var varios: Dictionary=guardado_datos.duplicate(true)
	for encargo: Dictionary in varios.encargos:
		if encargo.id in ["puerto_albor_caparazones","puerto_albor_arena"]:encargo.estado=1;encargo.avance=1
	gestor.desde_diccionario(varios)
	await cuadros(10);interfaz._notificacion.hide();interfaz._avisos_pendientes.clear()
	await foto("02_hud_varios_encargos")
	gestor.desde_diccionario(guardado_datos)
	camara=Camera3D.new();camara.fov=35;camara.environment=albor.ambiente;mundo.add_child(camara)
	interfaz.hide()
	# Un cuerpo del Bardo tal como lo usa la aventura; planos trasero y lateral.
	var figura: Node3D=bardo.get_node("Modelo")
	bardo.set_physics_process(false);bardo.set_process(false);bardo.show();jugador.set_physics_process(false)
	figura.set_physics_process(false);figura.set_process(false)
	for clip: StringName in [&"Reposo",&"Caminar",&"Correr"]:
		figura._rapidez=1.5 if clip==&"Caminar" else 5.0 if clip==&"Correr" else 0.0
		figura._rapidez_objetivo=figura._rapidez;figura._process(0)
		figura.animador.seek(.3,true)
		await cuadros(3)
		verificar(figura.is_visible_in_tree(),"Bardo visible en la inspección: "+str(clip))
		var base:=figura.global_basis.orthonormalized()
		var centro:=figura.global_position+Vector3.UP*1.35
		inspeccion(centro+base*Vector3(.7,.15,2.8),centro)
		await foto("03_laud_"+str(clip).to_lower())
	var centro:=figura.global_position+Vector3.UP*1.35
	inspeccion(centro+figura.global_basis.orthonormalized()*Vector3(2.8,.1,.15),centro)
	await foto("04_laud_perfil")
	print("HUD_VISUAL_FINAL controles=",total," fallos=",fallos)
	quit(fallos)
