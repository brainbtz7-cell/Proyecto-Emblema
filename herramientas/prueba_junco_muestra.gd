extends SceneTree
## Recorrido físico, escalera, corte de techo y aislamiento de la muestra.
var total := 0
var fallos := 0
var escena: Node3D
var jugador: CharacterBody3D

func _initialize() -> void: correr.call_deferred()
func verificar(bien: bool,texto: String) -> void:
	total += 1
	if not bien:fallos += 1
	print("JUNCO_MUESTRA: ",texto," = ",bien)
func fisica(n := 12) -> void:
	for i in n:await physics_frame
func colocar(p: Vector3) -> void:
	jugador.teletransportar(p)
	jugador.camara.rotation.y = 0
	await fisica(12)
func andar(accion: StringName,n: int) -> void:
	Input.action_press(accion)
	await fisica(n)
	Input.action_release(accion)
	await fisica(8)
func correr() -> void:
	Sonido.silencio = true
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/qa_junco_%d.json"%OS.get_process_id()
	var ruta: String = guardado.ruta
	var pixelado := root.get_node("Pixelado")
	var perfil: int = pixelado.alto_interno
	var escala := root.scaling_3d_mode
	var msaa := root.msaa_3d
	var encargos: Dictionary = root.get_node("Encargos").a_diccionario().duplicate(true)
	change_scene_to_file("res://mundo/junco_muestra/Junco_Etapa1_Muestra.tscn")
	await scene_changed
	escena = current_scene
	jugador = escena.get_node("Jugador")
	await fisica(25)
	verificar(jugador.is_on_floor(),"protagonista apoyado al iniciar")
	verificar(jugador.get_script().resource_path=="res://jugador/jugador.gd","controlador existente sin reemplazar")
	verificar(jugador.camara.get_script().resource_path=="res://jugador/camara_orbital.gd","cámara existente conservada")
	verificar(is_equal_approx(rad_to_deg(jugador.camara.get_node("Brazo").rotation.x),-55),"inclinación inicial semivertical")
	verificar(root.scaling_3d_scale==1.0,"muestra sin reducción gruesa")
	verificar(root.msaa_3d==Viewport.MSAA_4X,"suavizado local activado")
	verificar(not guardado.automatico and guardado.ruta!=guardado.RUTA,"partida habitual aislada")
	verificar(escena.get_node("Arquitectura").get_child_count()==3,"tres casas de referencia")
	verificar(escena.get_node("Vegetacion").get_child_count()>200,"macizos de borde poblados")
	for i in 19:
		var p := Vector2(-27+i*3,8+sin((-27+i*3)*.12)*1.2)
		verificar(not escena.admite_vegetacion(p),"paso principal reservado %d"%i)
	await colocar(Vector3(-25,.6,8))
	await andar("mover_derecha",550)
	verificar(jugador.position.x>24,"cruce completo en X caminando sin obstáculos")
	await colocar(Vector3(0,.6,3.6))
	await andar("mover_adelante",33)
	print("JUNCO_ESCALERA_POSICION: ",jugador.position)
	verificar(jugador.position.y>.95 and jugador.position.z<1.2,"escalera transitable sin salto")
	var casa := escena.get_node("Arquitectura/CasaPrincipal")
	verificar(not casa._techo.visible and not casa._cubierta.visible,"cubiertas retiradas en la galería")
	verificar(jugador.camara._edificio==casa,"encuadre interior reutiliza cámara existente")
	await andar("mover_atras",36)
	verificar(casa._techo.visible and casa._cubierta.visible,"cubiertas restauradas al salir")
	verificar(jugador.camara._edificio==null,"encuadre exterior restaurado")
	await colocar(Vector3(5,.6,8))
	await andar("mover_atras",32)
	verificar(jugador.position.z>10.2,"profundidad Z accesible")
	var punto := jugador.position
	escena.alternar_conjunto()
	await fisica(10)
	verificar(not jugador.is_physics_processing() and jugador.position.distance_to(punto)<.01,"vista de conjunto detiene el movimiento")
	escena.alternar_conjunto()
	verificar(jugador.is_physics_processing() and jugador.camara.get_node("Brazo/Lente").current,"regreso a cámara jugable")
	escena.reiniciar()
	await fisica(12)
	verificar(jugador.position.x< -9.9 and jugador.is_on_floor(),"reinicio seguro en entrada")
	verificar(encargos==root.get_node("Encargos").a_diccionario(),"sin cambios a encargos")
	verificar(not FileAccess.file_exists(guardado.ruta),"sin escritura de partida durante la muestra")
	current_scene.queue_free()
	await process_frame
	await process_frame
	verificar(pixelado.alto_interno==perfil and root.msaa_3d==msaa and root.scaling_3d_mode==escala,"perfil gráfico anterior restaurado")
	verificar(guardado.ruta==ruta and not guardado.automatico,"ruta y modo de guardado restaurados")
	print("JUNCO_MUESTRA_TOTAL: ",total," FALLOS: ",fallos)
	quit(1 if fallos else 0)
