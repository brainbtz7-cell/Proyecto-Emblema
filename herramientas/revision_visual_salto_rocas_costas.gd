extends "res://herramientas/prueba_tablones_y_accesos.gd"
## Revisión autorizada del mundo real; perfil temporal y partida habitual intacta.
var salida:="res://arte_fuente/salto_rocas_costas_20261219"
var camara: Camera3D
var albor: Node3D
var seguir_camara:=false
var retiro:=Vector3(4,1.8,-4)
var mediciones: Array[Dictionary]=[]
func _process(_delta: float) -> bool:
	if seguir_camara and is_instance_valid(jugador) and is_instance_valid(camara):
		camara.global_position=jugador.global_position+retiro
		camara.look_at(jugador.global_position+Vector3.UP*1.0)
	return false
func foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	var error:=root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	verificar(error==OK,"captura "+nombre)
func vista(desde: Vector3,hacia: Vector3) -> void:
	seguir_camara=false;camara.global_position=desde;camara.look_at(hacia);camara.make_current()
func sitio(nativo: Vector2,interior:=true) -> Vector3:
	var piso: Terreno=albor.get("_terreno")
	return albor.convertir(Vector3(nativo.x,piso.altura_en(nativo.x,nativo.y)+.12,nativo.y)) if interior else albor.distribuir(Vector3(nativo.x,piso.altura_en(nativo.x,nativo.y)+.12,nativo.y))
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida.path_join("movimiento"))
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720)
	root.content_scale_size=Vector2i.ZERO;root.msaa_3d=Viewport.MSAA_2X;root.get_node("Pixelado").alto_interno=10000
	guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://salto_rocas_visual.json";guardado.reiniciar_progreso()
	gestor=root.get_node("Encargos");interfaz=root.get_node("Interfaz");Sonido.silencio=true
	interfaz.establecer_en_menu_principal(false);gestor.desde_diccionario({"encargos":registros_previos()})
	var carga:=Time.get_ticks_msec();change_scene_to_file("res://mundo/salbruma/salbruma.tscn");await scene_changed
	mundo=current_scene;jugador=mundo.get_node("Jugador");albor=mundo.get_node("Albor")
	while not albor.preparada:await process_frame
	await cuadros(45);print("REVISION_MUNDO_CARGADO ms=",Time.get_ticks_msec()-carga)
	jugador.get_node("AvistamientoDeFauna").set_physics_process(false)
	camara=Camera3D.new();camara.fov=48;camara.environment=albor.ambiente;mundo.add_child(camara);camara.make_current();jugador.camara.set_process(false)
	var terreno: Terreno=mundo.get_node("Terreno")
	jugador.teletransportar(Vector3(-24,terreno.altura_en(-24,25)+.12,25));await cuadros(25)
	verificar(get_nodes_in_group("rocas_costeras_recibidas").size()>=10,"rocas recibidas presentes en las costas y bordes de Albor")
	vista(Vector3(-37,terreno.altura_en(-37,22)+6,13),Vector3(-31,terreno.altura_en(-31,23)+1,24));await cuadros(8);await foto("01_rocas_llegada_costera")
	vista(Vector3(2,terreno.altura_en(2,20)+6,32),Vector3(13,terreno.altura_en(13,24)+.5,24));await cuadros(8);await foto("02_bajios_sendero_despejado")
	jugador.teletransportar(Vector3(-24,terreno.altura_en(-24,25)+.12,25));await cuadros(35)
	seguir_camara=true;retiro=Vector3(-3.2,1.7,3.8);camara.fov=38
	await cuadros(15);await foto("03_portavoz_reposo")
	Input.action_press("mover_derecha");await cuadros(25);await foto("04_marcha_manos_libres");Input.action_release("mover_derecha");await cuadros(35)
	Engine.time_scale=.4;Input.action_press("saltar")
	var subio:=false;var bajo:=false;var apice:=false;var indice:=0
	var brazo_inicial: Quaternion=jugador.modelo.esqueleto.get_bone_pose_rotation(jugador.modelo.esqueleto.find_bone("BrazoDerecho"))
	var maximo_brazo:=0.0
	for i in 125:
		await physics_frame
		if jugador.velocity.y>1 and jugador.modelo._salto_del_clip and not subio:subio=true;await foto("05_salto_subida")
		if jugador.modelo._salto_del_clip:
			maximo_brazo=maxf(maximo_brazo,brazo_inicial.angle_to(jugador.modelo.esqueleto.get_bone_pose_rotation(jugador.modelo.esqueleto.find_bone("BrazoDerecho"))))
		if absf(jugador.velocity.y)<1 and jugador.modelo._salto_del_clip and not jugador.is_on_floor() and not apice:apice=true;await foto("05b_salto_apice_brazos_y_rodillas")
		if jugador.velocity.y< -1 and jugador.modelo._salto_del_clip and not bajo:bajo=true;await foto("06_salto_caida")
		if i%6==0:
			await foto("movimiento/%03d"%indice);indice+=1
			mediciones.append({"fotograma":indice,"altura":jugador.global_position.y,"velocidad_y":jugador.velocity.y,"fase":jugador.modelo._salto_visual.fase,"en_suelo":jugador.is_on_floor(),"clip":str(jugador.modelo._clip)})
	Input.action_release("saltar");Engine.time_scale=1;await cuadros(35);await foto("07_apoyo_tras_aterrizaje")
	verificar(maximo_brazo>.15,"brazos se mueven realmente en el salto dentro del mundo")
	verificar(subio and bajo and jugador.is_on_floor(),"salto real completo observado con manos libres")
	camara.fov=48;seguir_camara=false
	var intriga: Node3D=mundo.get_node("IntrigaAlbor")
	var testigo: Encargo=load("res://encargos/puerto_albor_testigo_silenciado.tres")
	var registros:=registros_previos()
	for registro: Dictionary in registros:
		if registro.id==str(testigo.id):registro.estado=1;registro.avance=0;registro.elementos=[]
	gestor.desde_diccionario({"encargos":registros})
	var cuerpo: Node3D=intriga._cuerpo;jugador.teletransportar(cuerpo.global_position+Vector3(-2,.2,0));await cuadros(20)
	intriga._investigar_cuerpo(jugador);interfaz.dialogo._terminar_de_escribir();interfaz.dialogo._seguir_dialogo();await cuadros(20)
	var sicario: CharacterBody3D=intriga._sicario
	verificar(is_instance_valid(sicario) and sicario.visible and sicario.is_on_floor(),"sicario real aparece y permanece apoyado tras examinar el cuerpo")
	verificar(absf(sicario.global_position.y-terreno.altura_en(sicario.global_position.x,sicario.global_position.z))<.2,"cota real del sicario coincide con el cayo")
	vista(sicario.global_position+Vector3(4,3,-5),sicario.global_position+Vector3.UP*.9);await cuadros(10);await foto("08_sicario_junto_al_cuerpo")
	vista(Vector3(35,terreno.altura_en(35,-96)+5,-90),Vector3(23,1,-100));await cuadros(8);await foto("09_rocas_del_cayo")
	gestor.desde_diccionario({"encargos":registros_previos()});await cuadros(15)
	jugador.teletransportar(sitio(Vector2(-11,-173),false));await cuadros(15);jugador.camara.rotation.y=0
	Input.action_press("mover_atras");await cuadros(85);Input.action_release("mover_atras");await cuadros(10)
	var q: Vector3=albor.distribucion.invertir(jugador.global_position)
	verificar(q.z< -169.1 and jugador.global_position.z<1000,"cerco exterior impide entrar a la maqueta por el hueco norte")
	vista(jugador.global_position+Vector3(8,7,-9),sitio(Vector2(-11,-169),false));await cuadros(8);await foto("10_cierre_exterior_norte")
	jugador.teletransportar(sitio(Vector2(-37,-135)));await cuadros(15);jugador.camara.rotation.y=0
	Input.action_press("mover_izquierda");await cuadros(80);Input.action_release("mover_izquierda");await cuadros(95)
	verificar(jugador.global_position.z<1000,"salida real de Albor al Sendero conserva el fundido")
	var entrada: Node3D=mundo.get_node("EntradaAPuertoAlbor")
	jugador.teletransportar(entrada.global_position+Vector3(-2,.2,0));await cuadros(10)
	Input.action_press("mover_derecha");await cuadros(75);Input.action_release("mover_derecha");await cuadros(95)
	verificar(albor.contiene(jugador.global_position),"retorno por la entrada real del pueblo")
	vista(sitio(Vector2(-35,-128))+Vector3.UP*5,sitio(Vector2(-27,-142))+Vector3.UP);await cuadros(8);await foto("11_albor_borde_y_paso")
	jugador.teletransportar(sitio(Vector2(-11,-184)));await cuadros(15)
	Input.action_press("mover_adelante");await cuadros(75);Input.action_release("mover_adelante");await cuadros(95)
	verificar(jugador.global_position.z<1000,"paso norte completo lleva a Praderas")
	vista(jugador.global_position+Vector3(7,5,-7),jugador.global_position+Vector3.UP);await cuadros(8);await foto("12_praderas_salida_valida")
	var archivo:=FileAccess.open(salida.path_join("movimiento_mediciones.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify(mediciones,"	"));archivo.close()
	print("COSTA_SALTO_VISUAL_FINAL controles=",total," fallos=",fallos);quit(fallos)
