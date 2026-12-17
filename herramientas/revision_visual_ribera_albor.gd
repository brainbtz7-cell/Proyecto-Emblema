extends "res://herramientas/revision_visual_albor_y_compania.gd"
func correr() -> void:
	salida="res://arte_fuente/albor_ribera_20261217";DirAccess.make_dir_recursive_absolute(salida)
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(-20000,-20000);root.size=Vector2i(1280,720)
	guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://ribera_visual.json"
	gestor=root.get_node("Encargos");interfaz=root.get_node("Interfaz");Sonido.silencio=true
	interfaz.establecer_en_menu_principal(false);gestor.desde_diccionario({"encargos":registros_previos()})
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn");await scene_changed
	mundo=current_scene;jugador=mundo.get_node("Jugador");albor=mundo.get_node("Albor")
	while not albor.preparada:await process_frame
	jugador.get_node("AvistamientoDeFauna").set_physics_process(false);await cuadros(20)
	camara=Camera3D.new();camara.fov=48;camara.environment=albor.ambiente;mundo.add_child(camara)
	var continental: Terreno=mundo.get_node("Terreno")
	jugador.teletransportar(Vector3(-57,continental.altura_en(-57,-133)+.2,-133));await cuadros(20)
	inspeccion(Vector3(-62,9,-128),Vector3(-28,3,-139));await foto("01_sendero_y_suelo_exterior")
	inspeccion(Vector3(2,5,-108),Vector3(4,3,-129));await foto("02_casas_desde_ribera")
	inspeccion(Vector3(53,37,-78),Vector3(0,1,-136));await foto("03_rio_cayo_y_perimetro")
	jugador.teletransportar(sitio(Vector2(-34,-137)));await cuadros(20)
	inspeccion(sitio(Vector2(-38,-129))+Vector3.UP*5,sitio(Vector2(-20,-140))+Vector3.UP);await foto("04_acceso_desde_dentro")
	inspeccion(sitio(Vector2(15,-126))+Vector3.UP*8,sitio(Vector2(2,-131))+Vector3.UP*2);await foto("05_ribera_desde_dentro")
	inspeccion(sitio(Vector2(-5,-150))+Vector3.UP*10,sitio(Vector2(-11,-176))+Vector3.UP);await foto("06_ladera_y_praderas")
	print("RIBERA_ALBOR_VISUAL_FINAL controles=",total," fallos=",fallos);quit(fallos)
