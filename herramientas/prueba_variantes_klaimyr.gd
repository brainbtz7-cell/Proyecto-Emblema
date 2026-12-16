extends SceneTree
## Poses de las diez variantes y reparto estable en el recorrido real, con guardado aislado.
var total := 0
var fallos := 0
var salida := "../VariantesKlaimyr"
var modelo: Node3D
var jugador: CharacterBody3D
var interfaz: Node
var guardado: Node
var camara: Camera3D

func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("VARIANTES: ",texto," = ",valor)
func cuadros(n := 6) -> void:
	for i in n:await process_frame
func fisica(n := 10) -> void:
	for i in n:await physics_frame
func foto(nombre: String) -> void:
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
func pose(nombre: String) -> Transform3D:
	return modelo.esqueleto.get_bone_global_pose(modelo.esqueleto.find_bone(nombre))
func finitos() -> bool:
	for i in modelo.esqueleto.get_bone_count():
		if not modelo.esqueleto.get_bone_global_pose(i).is_finite():return false
	return true
func error_agarre(sufijo := "Derecho") -> float:
	var esperado: Transform3D = modelo.global_transform.affine_inverse()*modelo.esqueleto.global_transform*pose("Arma")
	if sufijo=="Derecho":esperado *= modelo._agarre_derecho
	else:esperado.origin += esperado.basis.y.normalized()*modelo.separacion_manos*modelo._medida*(1 if modelo.agarre_secundario_delante else -1)
	var actual: Vector3 = modelo.to_local(modelo.esqueleto.to_global(pose("Mano"+sufijo).origin))
	return esperado.origin.distance_to(actual)

func probar_figura(dato: Dictionary) -> void:
	var ident: String = dato.id
	modelo = load("res://personajes/modelos/klaimyr/variantes_jugables/%s.tscn"%ident).instantiate()
	current_scene.add_child(modelo)
	modelo.rotation.y = PI
	await cuadros()
	verificar(modelo.esqueleto.get_bone_count()==25,ident+" · 25 huesos")
	verificar(modelo.find_children("*","CollisionObject3D",true,false).is_empty(),ident+" · sin colisiones nuevas")
	var piel: MeshInstance3D = modelo.find_child("Cuerpo_organico",true,false)
	var material := piel.get_active_material(0) as StandardMaterial3D
	verificar(piel.skin!=null and material.vertex_color_use_as_albedo,ident+" · piel y pigmentos originales")
	var espada: bool = modelo.arma_visual==FiguraKlaimyrArmado.ArmaVisual.ESPADA
	var perfil: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dato.perfil))
	verificar(espada==(perfil.arma=="espada"),ident+" · gesto según arma del diseño")
	var alto: float = modelo.to_local(modelo.esqueleto.to_global(pose("Cabeza").origin)).y
	camara.position = Vector3(3,alto+1,6)
	camara.look_at(Vector3(0,alto*.55,0))
	await foto(ident+"_01_reposo")
	verificar(error_agarre()<.025 and finitos(),ident+" · agarre de reposo")
	modelo.poner_guardia(true)
	await cuadros()
	print("AGARRE_GUARDIA ",ident," ",error_agarre()," izquierda ",error_agarre("Izquierdo") if not espada else 0)
	verificar(error_agarre()<.025 and (espada or error_agarre("Izquierdo")<.025) and finitos(),ident+" · guardia sin separar las manos del arma")
	await foto(ident+"_02_guardia")
	modelo.poner_guardia(false)
	modelo._golpe = -.35
	await cuadros()
	var anticipacion := pose("Arma")
	await foto(ident+"_03_anticipacion")
	modelo._golpe = 1.0
	await cuadros()
	var final := pose("Arma")
	var cambio: float = anticipacion.basis.get_rotation_quaternion().angle_to(final.basis.get_rotation_quaternion())
	var avance: Vector3 = modelo.to_local(modelo.esqueleto.to_global(final.origin))-modelo.to_local(modelo.esqueleto.to_global(anticipacion.origin))
	verificar(cambio>1 if espada else avance.z<-.15,ident+" · corte diagonal" if espada else ident+" · estocada")
	print("AGARRE_CONTACTO ",ident," ",error_agarre()," izquierda ",error_agarre("Izquierdo") if not espada else 0)
	verificar(error_agarre()<.025 and (espada or error_agarre("Izquierdo")<.025) and finitos(),ident+" · agarre en el contacto")
	await foto(ident+"_04_ataque")
	modelo.restaurar_pose()
	modelo.animar_movimiento(0,Vector3(0,0,-1),1,true)
	var inicio := pose("PiernaDerecho").basis.get_rotation_quaternion()
	var flexion := 0.0
	for i in 28:
		await process_frame
		flexion = maxf(flexion,inicio.angle_to(pose("PiernaDerecho").basis.get_rotation_quaternion()))
	verificar(flexion>.01 and finitos(),ident+" · marcha articulada")
	await foto(ident+"_05_marcha")
	modelo.animar_movimiento(0,Vector3.ZERO,1,true)
	modelo.recibir_impacto(3,false)
	await cuadros(2)
	verificar(modelo._impacto>0 and finitos(),ident+" · reacción al daño")
	await modelo.animar_caida(.15)
	await cuadros()
	verificar(modelo._caida==1 and finitos(),ident+" · derrota articulada")
	await foto(ident+"_06_derrota")
	modelo.restaurar_pose()
	await cuadros()
	verificar(modelo._golpe==0 and modelo._caida==0 and error_agarre()<.025,ident+" · recuperación de pose")
	var copia := modelo.duplicate() as Node3D
	current_scene.add_child(copia)
	verificar(copia.esqueleto!=modelo.esqueleto,ident+" · copia independiente")
	copia.free()
	# Se aplica en _ready, antes del primer dibujo: reproduce el caso de registro tardío de piel.
	var anomalo: CharacterBody3D = load("res://personajes/asaltante_klaimyr.tscn").instantiate()
	anomalo.alternar_disenos = false
	anomalo.modelo_visual = load("res://personajes/modelos/klaimyr/variantes_jugables/%s.tscn"%ident)
	anomalo.anomala = true
	anomalo.position = Vector3(20,0,0)
	current_scene.add_child(anomalo)
	anomalo.set_physics_process(false)
	verificar(anomalo.get_node("Modelo").has_node("RasgoAnomalo") and piel.material_override==null,ident+" · adorno al aparecer sin alterar la copia normal")
	anomalo.free()
	modelo.free()
	await cuadros(2)

func reparto() -> Dictionary:
	var resultado := {}
	for criatura: Node in current_scene.get_node("Asaltantes").get_children():
		if criatura is CharacterBody3D and not criatura.is_queued_for_deletion():
			resultado[criatura.clave_de_experiencia] = criatura.modelo_visual.resource_path
	return resultado

func victoria(rival: CharacterBody3D,nombre: String) -> void:
	rival.set_physics_process(false)
	jugador.teletransportar(rival.global_position+Vector3(1.5,.1,0))
	await fisica()
	rival.get_node("Interactuable").usado.emit(jugador)
	await cuadros(20)
	var panel: Control = interfaz.combate
	verificar(panel.visible and not panel._usando_legado,"E inicia encuentro v2: "+nombre)
	var limite := Time.get_ticks_msec()+10000
	while panel._ocupado and Time.get_ticks_msec()<limite:await process_frame
	await foto("caleta_"+nombre+"_combate")
	# Un turno rival real y un cierre acelerado para comprobar baja/recompensa/retorno.
	panel._accion("guardia")
	await cuadros(3)
	limite = Time.get_ticks_msec()+10000
	while panel._ocupado and Time.get_ticks_msec()<limite:await process_frame
	var referencia: WeakRef = weakref(rival)
	panel.motor.rival.pv = 1
	panel.motor.tirar = func(caras: int) -> int:return caras
	panel._accion("atacar")
	limite = Time.get_ticks_msec()+10000
	while interfaz.ocupada() and Time.get_ticks_msec()<limite:await process_frame
	await cuadros()
	verificar(not interfaz.ocupada() and not is_instance_valid(referencia.get_ref()),"victoria retira y retorna sin confirmación: "+nombre)

func probar_mundo() -> void:
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(35)
	jugador = current_scene.get_node("Jugador")
	var grupo: Node3D = current_scene.get_node("Asaltantes")
	var robusto_anomalo: CharacterBody3D = load("res://personajes/asaltante_klaimyr.tscn").instantiate()
	robusto_anomalo.clave_de_experiencia = "/Prueba:0"
	robusto_anomalo.anomala = true
	robusto_anomalo.position = Vector3(-180,30,-180)
	current_scene.add_child(robusto_anomalo)
	robusto_anomalo.set_physics_process(false)
	verificar(robusto_anomalo.get_node("Modelo").has_node("RasgoAnomalo"),"robusto conserva su adorno sin depender del primer dibujo")
	robusto_anomalo.free()
	var inicial := reparto()
	var disenos := {}
	verificar(inicial.size()==8,"ocho apariciones originales")
	for criatura: CharacterBody3D in grupo.get_children():
		disenos[criatura.modelo_visual.resource_path] = true
		verificar(criatura.ficha_de_combate.salud==24 and criatura.ficha_de_combate.fuerza==12 and criatura.ficha_de_combate.agilidad==8 and criatura.nivel_hostil==2,"ficha provisional reforzada: "+criatura.clave_de_experiencia)
		verificar(is_equal_approx((criatura.get_node("Colision").shape as CapsuleShape3D).height,1.8),"cápsula original")
		criatura.set_physics_process(false)
	verificar(disenos.size()==7,"siete diseños de asaltantes; jefes y élite reservados")
	var catalogo: Resource = load("res://personajes/modelos/klaimyr/asaltantes_variados.tres")
	seed(2911)
	var esperado := randi()
	seed(2911)
	catalogo.visual_para("/Prueba:5")
	verificar(randi()==esperado,"selección visual no consume azar de apariciones/Anómalos")
	var capitan: CharacterBody3D = load("res://personajes/capitan_klaimyr.tscn").instantiate()
	current_scene.add_child(capitan)
	capitan.set_physics_process(false)
	verificar(not capitan.alternar_disenos and capitan.get_node("Modelo") is FiguraCapitanOcre,"capitán conserva su diseño exclusivo")
	capitan.free()
	var encargos: Node = root.get_node("Encargos")
	var mermar: Resource = load("res://encargos/puerto_junco_guardia_asaltantes.tres")
	encargos.aceptar(mermar)
	var tridente: CharacterBody3D
	var espada: CharacterBody3D
	for criatura: CharacterBody3D in grupo.get_children():
		if criatura.clave_de_experiencia.ends_with(":1"):tridente = criatura
		if criatura.clave_de_experiencia.ends_with(":2"):espada = criatura
	await victoria(tridente,"tridente")
	await victoria(espada,"espada")
	verificar(encargos.avance_de(mermar)==2 and reparto().size()==6,"dos bajas cuentan una vez y conservan sus puntos")
	verificar(guardado.guardar() and guardado.cargar(),"guardar/continuar con bajas en archivo temporal")
	await scene_changed
	await fisica(30)
	jugador = current_scene.get_node("Jugador")
	grupo = current_scene.get_node("Asaltantes")
	var cargado := reparto()
	verificar(cargado.size()==6,"continuar conserva las dos bajas")
	verificar(cargado.keys().all(func(clave: String) -> bool:return cargado[clave]==inicial[clave]),"cada punto conserva su diseño al continuar")
	# Misma operación de reposición que llama la taberna; su flujo E se prueba en las regresiones.
	grupo._physics_process(180.0)
	await fisica(10)
	verificar(reparto()==inicial,"reposiciones conservan los ocho diseños sin duplicados")
	verificar(encargos.avance_de(mermar)==2,"descanso no duplica avance")
	jugador.teletransportar(Vector3(94,Suelo.altura_en(jugador,94,-40)+.1,-40))
	jugador.camara.rotation.y = 0
	jugador.camara.distancia = 8
	await fisica(20)
	await foto("caleta_variada")

func tecla(codigo: Key) -> void:
	for presionado in [true,false]:
		var evento := InputEventKey.new()
		evento.keycode = codigo
		evento.physical_keycode = codigo
		evento.pressed = presionado
		Input.parse_input_event(evento)
		await cuadros(3)

func probar_galeria() -> void:
	change_scene_to_file("res://herramientas/catalogo_klaimyr_animados.tscn")
	await scene_changed
	await cuadros(10)
	var visor: Node3D = current_scene
	verificar(visor.catalogo.size()==12,"galería con doce bandidos animados")
	for i in visor.catalogo.size():
		visor.seleccionar(i)
		await cuadros(3)
		var caja: AABB = visor.caja_visual()
		verificar(visor.figura.has_method("preparar_golpe") and caja.is_finite() and caja.size.y>1.6 and is_equal_approx(visor.figura.rotation.y,PI),"galería abre de frente y encuadra: "+str(visor.catalogo[i].id))
	visor.seleccionar(1)
	await cuadros()
	await tecla(KEY_W)
	verificar(visor._marcha_de_muestra and visor.figura._marcha>0,"W muestra la marcha")
	await tecla(KEY_G)
	verificar(visor.figura._guardia==1,"G muestra guardia")
	await tecla(KEY_J)
	await create_timer(.12).timeout
	verificar(not is_zero_approx(visor.figura._golpe),"J inicia el ataque animado")
	await tecla(KEY_R)
	verificar(not visor._marcha_de_muestra and visor.figura._guardia==0 and visor.figura._golpe==0,"R restaura la figura y detiene gestos")
	await tecla(KEY_L)
	await create_timer(.5).timeout
	verificar(visor.figura._caida==1,"L muestra derrota")
	await tecla(KEY_R)
	await foto("galeria_animada")

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	var ruta := "res://.godot/variantes_klaimyr_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():salida = args[0]
	DirAccess.make_dir_recursive_absolute(salida)
	if "--solo-galeria" in args:
		await probar_galeria()
		current_scene.queue_free()
		await cuadros()
		print("GALERIA_KLAIMYR_FINAL: ",total," comprobaciones, ",fallos," fallos")
		quit(0 if fallos==0 else 1)
		return
	interfaz.establecer_en_menu_principal(true)
	var alto_anterior: int = root.get_node("Pixelado").alto_interno
	root.get_node("Pixelado").alto_interno = 900
	root.size = Vector2i(1400,900)
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var entorno := WorldEnvironment.new()
	entorno.environment = Environment.new()
	entorno.environment.background_mode = Environment.BG_COLOR
	entorno.environment.background_color = Color("394744")
	entorno.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.environment.ambient_light_color = Color("d1d9cc")
	entorno.environment.ambient_light_energy = .60
	mundo.add_child(entorno)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45,-30,0)
	mundo.add_child(luz)
	camara = Camera3D.new()
	mundo.add_child(camara)
	camara.current = true
	camara.fov = 36
	var catalogo: Array = JSON.parse_string(FileAccess.get_file_as_string("res://personajes/modelos/klaimyr/catalogo/catalogo.json"))
	for dato: Dictionary in catalogo:
		if dato.id in ["bandido_robusto","jefe_ocre","portavoz_klaimyr"]:continue
		await probar_figura(dato)
	root.get_node("Pixelado").alto_interno = alto_anterior
	interfaz.establecer_en_menu_principal(false)
	await probar_mundo()
	await probar_galeria()
	guardado.automatico = false
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	current_scene.queue_free()
	await cuadros()
	Sonido._cache.clear()
	print("VARIANTES_KLAIMYR_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
