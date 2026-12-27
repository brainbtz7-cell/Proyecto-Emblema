extends "res://herramientas/revision_visual_prologo_ampliado.gd"
## Modelos recibidos en conversaciones, arena de tres rondas y salvación reales.
var golpe_visto:=false
func _initialize() -> void:
	super._initialize()
func observar_golpe() -> void:
	var limite:=Time.get_ticks_msec()+40000
	while ui.combate.visible and Time.get_ticks_msec()<limite and not golpe_visto:
		var figura: Node3D=ui.combate.arena.modelo_rival
		if is_instance_valid(figura) and figura.get("_clip_accion")==&"Ataque":
			golpe_visto=true;await create_timer(.2).timeout;await foto("05_marcado_animacion_golpe");return
		await process_frame
func correr() -> void:
	seed(4821);DirAccess.make_dir_recursive_absolute(salida);Engine.max_fps=40
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,900);root.content_scale_size=Vector2i.ZERO
	root.title="Emblema · Antico y El Marcado en Kharzun";root.show();root.grab_focus()
	Sonido.silencio=true;ui=root.get_node("Interfaz");guardado=root.get_node("Guardado")
	guardado.automatico=false;guardado.ruta="user://antico_marcado_visual.json";guardado.reiniciar_progreso()
	guardado.nombre_protagonista="Portavoz";guardado.primera_vision_completada=true;guardado.origen_kharzun=true
	guardado.clase_inicial="Guerrero";guardado.subclase_inicial="especialista"
	var hitos: Dictionary={}
	for h: String in ["veterano_intro","encargo_forja","ayuda_taller","equipo_preparado","duelo_0","duelo_1","arma_forjada","coliseo","reconocimiento","segunda_vision"]:hitos[h]=true
	guardado._datos={"escenarios":{"res://mundo/kharzun/kharzun.tscn":{
		"ProgresoDelOrigen":{"version":1,"iniciado":true,"paso":"mision_antico","hitos":hitos},
		"Jugador":{"posicion":[33,.05,-6.7],"nivel":1,"progreso":{"nivel":1,"porcentaje":80},"whiskerwolf_reclutado":false}
	}}}
	ui.establecer_en_menu_principal(false)
	if not await cargar_real("res://mundo/kharzun/kharzun.tscn"):verificar(false,"capital real disponible");finalizar();return
	ciudad.continuacion.automatico=true;ciudad.vida_del_distrito.automatico=false
	verificar(ciudad.encuentro_antico.puesto.figura.get_meta("modelo_recibido","")=="Antico","Antico usa el modelo recibido en su puesto existente")
	await poner(Vector3(33,.05,-6.8),0,-22);await interactuar()
	if not await esperar_estado(func()->bool:return ui.dialogo.abierto,10):verificar(false,"E abre el diálogo de Antico");finalizar();return
	ui.dialogo._terminar_de_escribir();await cuadros(8);await foto("01_antico_en_su_puesto")
	await siguiente();await siguiente();await siguiente();await cuadros(8)
	if not await elegir(0):finalizar();return
	verificar(ciudad.estado.origen.paso=="cueva" and ciudad.estado.origen.hitos.has("marca_reconocida"),"oferta y guardado de Antico conservados con el nuevo modelo")
	var cueva_actual: Node=ciudad.cueva
	verificar(cueva_actual.figura.get_meta("modelo_recibido","")=="El Marcado" and cueva_actual.figura.find_children("MarcaAliento","MeshInstance3D",true,false).is_empty(),"El Marcado usa su figura recibida, sin la marca antigua del cuello")
	await poner(cueva_actual.recinto.to_global(Vector3(25,.05,-1.5)),-30,-25)
	await foto("02_marcado_en_la_cueva")
	var lente_revision:=Camera3D.new();lente_revision.fov=38;ciudad.add_child(lente_revision)
	var figura: Node3D=cueva_actual.figura;var frente: Vector3=-figura.global_basis.z.normalized()
	lente_revision.global_position=figura.global_position+frente*3.3+Vector3.UP*1.6
	lente_revision.look_at(figura.global_position+Vector3.UP*1.4);lente_revision.current=true;await cuadros(20);await foto("03_marca_pecho_en_atmosfera_parda")
	lente_revision.queue_free();jugador.camara.get_node("Brazo/Lente").current=true;await cuadros(5)
	cueva_actual.zona.usado.emit(jugador);await cuadros(8);ui.dialogo._terminar_de_escribir();await foto("04_desconocido_dialogo")
	if not await terminar_dialogo(func()->bool:return ui.combate.visible,8):verificar(false,"diálogo abre el combate habitual");finalizar();return
	verificar(ui.combate.arena.modelo_rival.get_meta("modelo_recibido","")=="El Marcado","la arena copia el nuevo rig del Marcado")
	observar_golpe()
	if not await resolver_batalla("05_encuentro_marcado"):finalizar();return
	verificar(golpe_visto,"el ataque reproduce el clip recibido durante la pelea")
	verificar(ui.combate.motor.ronda==4,"el combate narrativo resuelve tres rondas completas")
	if not await esperar_estado(func()->bool:return ciudad.estado.origen.paso=="posada" and ui.dialogo.abierto,20):verificar(false,"salvación y despertar después de tres rondas");finalizar();return
	ui.dialogo._terminar_de_escribir();await cuadros(12);await foto("06_despertar_tras_salvacion")
	verificar(ciudad.en_habitacion(jugador.global_position) and jugador.progreso.nivel==1 and is_equal_approx(jugador.progreso.porcentaje,80),"salvación conserva nivel, EXP y llegada a la posada")
	verificar(not guardado.voz_reconocida,"los modelos no adelantan la identidad de la Voz")
	finalizar()
func finalizar() -> void:
	for a: String in ["mover_derecha","mover_izquierda","mover_adelante","mover_atras","correr"]:Input.action_release(a)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var archivo:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE)
	archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"revision_grafica":true,"checkpoint_preparado":true,"dados_controlados_para_revision":true},"\t"));archivo.close()
	var anterior:=current_scene;current_scene=null;ciudad=null;jugador=null;lector=null;vision_actual=null
	if is_instance_valid(anterior):anterior.queue_free()
	await cuadros(40);load("res://interfaz/menu/niebla_de_opcion.gd")._texturas.clear()
	print("ANTICO_MARCADO_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
