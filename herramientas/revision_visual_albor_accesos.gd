extends "res://herramientas/revision_visual_albor_y_compania.gd"
## Revisión autorizada del recinto real con perfil independiente y cámara de inspección.
func correr() -> void:
	salida="res://arte_fuente/albor_accesos_20261217"
	DirAccess.make_dir_recursive_absolute(salida)
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(-20000,-20000);root.size=Vector2i(1280,720)
	guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://albor_accesos_visual.json"
	gestor=root.get_node("Encargos");interfaz=root.get_node("Interfaz")
	interfaz.establecer_en_menu_principal(false);Sonido.silencio=true
	gestor.desde_diccionario({"encargos":registros_previos()})
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn");await scene_changed
	mundo=current_scene;jugador=mundo.get_node("Jugador");albor=mundo.get_node("Albor")
	while not albor.preparada:await process_frame
	jugador.get_node("AvistamientoDeFauna").set_physics_process(false)
	await cuadros(15)
	verificar(albor.terreno.preparado_en_uso,"Albor conserva el terreno preparado")
	jugador.camara.rotation.y=0
	var paso: Node3D=albor.get_node("SalidaAlSendero")
	jugador.teletransportar(paso.global_position+Vector3(2,.2,0));await cuadros(3)
	for i in 70:mover(Vector3.LEFT);await physics_frame
	mover(Vector3.ZERO)
	for i in 90:await physics_frame
	print("PASO_SALIDA posicion=",jugador.global_position," limite=",paso.global_position," disponible=",paso._zona.disponible)
	verificar(not albor.contiene(jugador.global_position) and jugador.global_position.z<1000,"salida central devuelve al Sendero continental")
	jugador.teletransportar(albor.acceso.global_position+Vector3(-2,.2,0));await cuadros(3)
	for i in 70:mover(Vector3.RIGHT);await physics_frame
	mover(Vector3.ZERO)
	for i in 90:await physics_frame
	print("PASO_RETORNO posicion=",jugador.global_position," limite=",albor.acceso.global_position," disponible=",albor.acceso._zona.disponible)
	verificar(albor.contiene(jugador.global_position),"regreso central entra a Albor por su acceso")
	camara=Camera3D.new();camara.fov=45;camara.environment=albor.ambiente;mundo.add_child(camara)
	jugador.teletransportar(sitio(Vector2(-16,-140)));await cuadros(30)
	inspeccion(sitio(Vector2(24,-109))+Vector3.UP*35,sitio(Vector2(-10,-141))+Vector3.UP*2)
	await foto("01_conjunto_escala")
	inspeccion(sitio(Vector2(-25,-124))+Vector3.UP*8,sitio(Vector2(-40,-135))+Vector3.UP)
	await foto("02_acceso_cerco")
	jugador.teletransportar(sitio(Vector2(-11,-161)));await cuadros(15)
	inspeccion(sitio(Vector2(-3,-151))+Vector3.UP*12,sitio(Vector2(-11,-179))+Vector3.UP*2)
	await foto("03_transicion_montana")
	if "solo_montana" in OS.get_cmdline_user_args():
		print("ALBOR_MONTANA_VISUAL_FINAL controles=",total," fallos=",fallos);quit(fallos);return
	jugador.teletransportar(sitio(Vector2(-10,-150)));await cuadros(15)
	inspeccion(sitio(Vector2(-6,-140))+Vector3.UP*9,sitio(Vector2(-23,-154))+Vector3.UP*2)
	await foto("04_civico_exterior")
	var civico: Node3D=albor.get_node("Ayuntamiento")
	jugador.teletransportar(sitio(Vector2(-24,-154))+Vector3.UP*.4);await cuadros(30)
	verificar(civico.interior.sala.visible and not civico.techo.visible,"sala cívica nueva activa")
	lente=jugador.get_node("Camara/Brazo/Lente");lente.make_current()
	await foto("05_civico_interior_jugable")
	inspeccion(civico.global_position+Vector3(6,9,8),civico.global_position+Vector3.UP)
	await foto("06_civico_interior_inspeccion")
	var casas: Array[Node3D]=[]
	for casa: Node3D in mundo.get_node("Elementos").get_children():
		if casa.has_node("InteriorHabitable"):casas.append(casa)
	var casa:=casas[0]
	var interior: Node3D=casa.get_node("InteriorHabitable")
	verificar(interior.modelo.get_meta("fachada_habitable_preparada",false),"fachada recortada cargada, sin recalcularla al iniciar")
	var textura_valida:=false
	for pieza: MeshInstance3D in interior.modelo.find_children("*","MeshInstance3D",true,false):
		var material:=pieza.get_active_material(0) as BaseMaterial3D
		textura_valida=textura_valida or (material!=null and material.albedo_texture!=null and material.albedo_texture.get_width()==2048)
	verificar(textura_valida,"vivienda preparada conserva el PBR original compartido")
	jugador.teletransportar(casa.to_global(Vector3(0,.5,interior.planta.y*.5+6)));await cuadros(20)
	inspeccion(casa.to_global(Vector3(8,7,11)),casa.global_position+Vector3.UP*2)
	await foto("07_vivienda_puerta")
	jugador.teletransportar(casa.to_global(Vector3(0,.5,0)));await cuadros(30)
	verificar(interior.dentro,"interior de vivienda nuevo activo")
	lente.make_current();await foto("08_vivienda_interior_jugable")
	var registros:=registros_previos();registros.append({"id":"animales_raros","estado":1})
	gestor.desde_diccionario({"encargos":registros})
	var leyendas: Node3D=mundo.get_node("MaestroYLeyendas");leyendas._sincronizar();await cuadros(12)
	var animal: Node3D=leyendas.ejemplar
	animal.set("_pausa",100)
	var p:=animal.global_position
	jugador.teletransportar(p+Vector3(4,.2,3));await cuadros(15)
	camara.environment=preload("res://mundo/junco/ambiente_junco.tres")
	inspeccion(p+Vector3(-10,7,11),p+Vector3.UP)
	await foto("09_uscita_colina_occidental")
	print("ALBOR_ACCESOS_VISUAL_FINAL controles=",total," fallos=",fallos)
	quit(fallos)
