extends SceneTree
## Matriz de tandas, interfaz real, nueva partida y continuación sin usar la partida del jugador.
const JUNCO := ["pescador_lomos","guardia_asaltantes","jefe_defensas","pescador_cuero","guardia_emboscada","tablon_rescate","ultima_marea"]
const ALBOR := ["gruta_olvidada","arena","caparazones","dudas_razonables","testigo_silenciado","echa_luz","rostro_del_engano"]
const SALBRUMA := "res://mundo/salbruma/salbruma.tscn"
var catalogo: Dictionary[String,Resource] = {}
var encargos: Node
var interfaz: Node
var guardado: Node
var jugador: CharacterBody3D
var fallos := 0
var comprobaciones := 0
var salida := ""

func _initialize() -> void:
	call_deferred("_correr")

func verificar(valor: bool, texto: String) -> void:
	comprobaciones += 1
	if not valor:
		fallos += 1
	print("MISIONES: ",texto," = ",valor)

func cuadros(n := 6) -> void:
	for i in n:
		await process_frame

func fisica(n := 16) -> void:
	for i in n:
		await physics_frame

func tecla(codigo: Key) -> void:
	for presionado in [true,false]:
		var evento := InputEventKey.new()
		evento.keycode = codigo
		evento.physical_keycode = codigo
		evento.pressed = presionado
		Input.parse_input_event(evento)
		await cuadros(3)

func foto(nombre: String) -> void:
	if salida.is_empty() or DisplayServer.get_name() == "headless":
		return
	await create_timer(.2).timeout
	for i in 3:
		RenderingServer.force_draw()
		await process_frame
	root.get_texture().get_image().save_png(salida.path_join(nombre + ".png"))

func ids(pueblo: String, nombres: Array) -> Array[String]:
	var resultado: Array[String] = []
	for nombre: String in nombres:
		resultado.append(pueblo + "_" + nombre)
	return resultado

func registros(completados: Array[String]) -> Dictionary:
	var filas: Array[Dictionary] = []
	for id: String in completados:
		filas.append({"id":id,"estado":3,"avance":catalogo[id].cantidad,"elementos":[]})
	return {"encargos":filas}

func matriz(etapa: String, completados: Array[String], ofertas: Array[String]) -> void:
	encargos.desde_diccionario(registros(completados))
	for id: String in catalogo:
		var encargo: Resource = catalogo[id]
		if encargo.de_la_voz:
			continue
		var esperado: int = 3 if id in completados else 0 if id in ofertas else -1
		verificar(encargos.estado_de(encargo) == esperado and encargos.puede_aceptar(encargo) == (id in ofertas), etapa + " · " + id)
		if esperado == -1:
			encargos.aceptar(encargo)
			encargos.contar(encargo.clave_de_conteo)
			verificar(encargos.estado_de(encargo) == -1 and encargos.avance_de(encargo) == 0, "bloqueada rechaza aceptar/contar")
	verificar(encargos.a_diccionario().encargos.size() == completados.size(), "bloqueadas no se guardan como iniciadas")

func colocar(punto: Vector3) -> void:
	if Rect2(-38,-161,72,38).has_point(Vector2(punto.x,punto.z)):punto = current_scene.get_node("Albor").convertir(punto)
	elif Rect2(53,9,60,46).has_point(Vector2(punto.x,punto.z)):punto = current_scene.get_node("Junco").etapas[0].to_global(Vector3(-22,1.4,8))
	var region := Suelo.region_en(jugador,punto)
	var terreno: Node3D = region.get_node("Terreno")
	punto.y = terreno.altura_en(punto.x,punto.z) + .12
	jugador.teletransportar(punto)

func pulsar_npc(nombre: String) -> void:
	var npc: Node3D = current_scene.get_node(nombre)
	colocar(npc.global_position + Vector3(-1.15,0,-.8))
	await fisica()
	await tecla(KEY_E)
	verificar(interfaz.dialogo.abierto, "diálogo real: " + nombre)

func aceptar_npc(nombre: String) -> void:
	await pulsar_npc(nombre)
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
	await create_timer(.28).timeout

func entregar_npc(nombre: String) -> void:
	await pulsar_npc(nombre)
	interfaz.dialogo._terminar_de_escribir()
	await tecla(KEY_E)
	await create_timer(.28).timeout

func enlazar() -> void:
	jugador = current_scene.get_node("Jugador")

func _correr() -> void:
	seed(74216)
	encargos = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	guardado = root.get_node("Guardado")
	guardado.ruta = ProjectSettings.globalize_path("res://.godot/misiones_%d.json" % OS.get_process_id())
	for archivo in DirAccess.get_files_at("res://encargos"):
		if archivo.ends_with(".tres"):
			var encargo: Resource = load("res://encargos/" + archivo)
			catalogo[String(encargo.id)] = encargo
	var j := ids("puerto_junco",JUNCO)
	var a := ids("puerto_albor",ALBOR)
	var impostor: Resource = catalogo.la_voz_desenmascara_al_impostor
	var montana: Resource = catalogo.la_voz_misterios_de_la_montana
	matriz("Nueva", [], [j[0]])
	matriz("Solo alimento", [j[0]], [j[2],j[3]])
	matriz("Reconocimiento", [j[0],j[2],j[3]], [j[1]])
	matriz("Segunda tanda", j.slice(0,2), [j[2],j[3]])
	matriz("Solo defensas", j.slice(0,3), [j[3]])
	matriz("Investigación", j.slice(0,4), [j[4]])
	matriz("Rescate", j.slice(0,5), [j[5]])
	matriz("Capitán", j.slice(0,6), [j[6]])
	matriz("Albor simultáneo", j, a.slice(0,3))
	verificar(encargos.puede_aceptar(impostor), "dorada de Junco exige siete entregas")
	matriz("Dudas", j + a.slice(0,3), [a[3]])
	matriz("Testigo", j + a.slice(0,4), [a[4]])
	matriz("Echa luz", j + a.slice(0,5), [a[5]])
	matriz("Rostro", j + a.slice(0,6), [a[6]])
	matriz("Albor completo", j + a, ["riscabruna_mandamas"])
	verificar(encargos.puede_aceptar(montana), "dorada de Albor exige siete entregas")
	matriz("Última marea aislada", [j[6]], [j[0]])
	verificar(not encargos.puede_aceptar(impostor), "último encargo aislado no saltea seis anteriores")
	matriz("Rostro aislado", [a[6]], [j[0]])
	verificar(not encargos.puede_aceptar(montana), "rostro aislado no desbloquea montaña")
	var pendientes := registros([j[0],j[2],j[3]])
	pendientes.encargos.append({"id":j[1],"estado":2,"avance":7})
	encargos.desde_diccionario(pendientes)
	verificar(encargos.estado_de(catalogo[j[4]]) == -1, "objetivo cumplido no reemplaza la entrega")
	var legado := {"encargos":[{"id":a[5],"estado":1,"avance":1,"elementos":["jefe"]}]}
	encargos.desde_diccionario(legado)
	verificar(encargos.estado_de(catalogo[a[5]]) == 1 and encargos.avance_de(catalogo[a[5]]) == 1, "aceptada histórica conserva avance aunque falten antecedentes")
	var invalida: Resource = catalogo[j[2]].duplicate()
	invalida.cadena_previa = CadenaDeEncargos.new()
	verificar(not encargos.requisitos_cumplidos(invalida), "cadena vacía no concede acceso")
	# Reproduce Nueva partida sin archivo con memoria y estado de escena anteriores.
	encargos.desde_diccionario(registros(j + a))
	guardado._datos = {"escenarios":{SALBRUMA:{"Jugador":{"nivel":8}}}}
	guardado.automatico = true
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		salida = args[0]
		DirAccess.make_dir_recursive_absolute(salida)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,720)
	change_scene_to_file("res://interfaz/menu_principal.tscn")
	await scene_changed
	verificar(not guardado.hay_partida(), "archivo de prueba nuevo y aislado")
	current_scene._nueva.pressed.emit()
	await scene_changed
	await fisica(30)
	guardado.automatico = false
	enlazar()
	verificar(encargos.historial().is_empty() and jugador.nivel_de_prueba == 2 and guardado._datos.is_empty(), "Nueva sin archivo limpia memoria y no hereda escena anterior")
	# El saludo ambiental tiene su propia prueba; aquí se verifica el diálogo de los dadores.
	current_scene.get_node("Bardo/Apariciones").desde_diccionario({"saludo_junco":true})
	for nombre in ["Tablon","HabitanteDeAlbor","Barquero","Pescadora"]:
		var npc: Node = current_scene.get_node(nombre)
		verificar(not npc.get_node("Interactuable").disponible and not npc.get_node("Globo").visible, "sin oferta ni globo prematuro: " + nombre)
	for nombre in ["Pescador"]:
		verificar(current_scene.get_node(nombre + "/Globo").visible, "primera tanda: " + nombre)
	verificar(not current_scene.get_node("Guardia/Globo").visible,"reconocimiento espera las defensas y el equipo")
	verificar(current_scene.get_node("BloqueoGruta").visible and not current_scene.get_node("BoteAlCayo/Interactuable").disponible, "gruta y bote bloqueados antes de aceptar")
	current_scene.get_node("JefePesquero")._al_hablar(jugador)
	verificar(interfaz.dialogo.abierto and current_scene.get_node("JefePesquero")._encargo_actual()==null and not encargos.puede_aceptar(catalogo[j[2]]), "jefe saluda sin ofrecer defensas antes de tiempo")
	interfaz.dialogo.cerrar()
	colocar(Vector3(64,0,30))
	await fisica()
	await foto("01_primera_tanda")
	await aceptar_npc("Pescador")
	verificar(encargos.estado_de(catalogo[j[0]]) == 1 and not current_scene.get_node("Pescador/Globo").visible, "aceptar oculta exclamación y deja recordatorio")
	for i in 7:
		encargos.contar(catalogo[j[0]].clave_de_conteo)
	verificar(current_scene.get_node("Pescador/Globo").texture.resource_path.ends_with("globo_de_entrega.svg"), "objetivo cumplido muestra marca de entrega")
	verificar(current_scene.get_node("Pescador/Interactuable").accion.begins_with("Entregar"), "acción anuncia entrega, no una misión nueva")
	colocar(current_scene.get_node("Pescador").global_position + Vector3(-2,0,1.8))
	await fisica()
	await foto("02_por_entregar")
	interfaz._abrir_pausa(0) # Diario.
	await cuadros()
	verificar(interfaz._pausa._lista.get_node_or_null(j[0]) != null, "diario muestra el encargo realmente aceptado")
	verificar(interfaz._pausa._lista.get_node_or_null(j[2]) == null and interfaz._pausa._lista.get_node_or_null(a[0]) == null, "diario no presenta misiones futuras como disponibles")
	await foto("02b_diario")
	interfaz._cerrar_pausa()
	await create_timer(.28).timeout
	await entregar_npc("Pescador")
	await aceptar_npc("JefePesquero")
	for i in 3: encargos.contar(catalogo[j[2]].clave_de_conteo)
	await entregar_npc("JefePesquero")
	await aceptar_npc("Pescador")
	for i in 7: encargos.contar(catalogo[j[3]].clave_de_conteo)
	await entregar_npc("Pescador")
	await aceptar_npc("Guardia")
	for i in 7:
		encargos.contar(catalogo[j[1]].clave_de_conteo)
	await entregar_npc("Guardia")
	verificar(current_scene.get_node("Guardia/Globo").visible and not current_scene.get_node("Tablon/Globo").visible, "reconocimiento entregado abre investigación, sin rescate prematuro")
	var xp: float = jugador.progreso.porcentaje
	verificar(is_equal_approx(xp,24), "cuatro entregas siguen otorgando experiencia una sola vez")
	if DisplayServer.get_name() != "headless":
		await create_timer(3.6).timeout
	await foto("03_segunda_tanda")
	verificar(guardado.guardar(), "guardar fase real de la cadena")
	var anterior := FileAccess.get_file_as_string(guardado.ruta)
	guardado.automatico = true
	change_scene_to_file("res://interfaz/menu_principal.tscn")
	await scene_changed
	current_scene._nueva.pressed.emit()
	await cuadros()
	verificar(current_scene._confirmacion.visible and encargos.estado_de(catalogo[j[0]]) == 3, "Nueva con archivo espera confirmación sin borrar progreso")
	current_scene._cancelar.pressed.emit()
	verificar(FileAccess.get_file_as_string(guardado.ruta) == anterior, "cancelar no modifica el archivo guardado")
	current_scene._continuar.pressed.emit()
	await scene_changed
	await fisica(30)
	guardado.automatico = false
	enlazar()
	verificar(encargos.estado_de(catalogo[j[4]]) == 0 and encargos.estado_de(catalogo[a[0]]) == -1 and is_equal_approx(jugador.progreso.porcentaje,xp), "Continuar restaura tandas y EXP sin adelantos")
	# Una oferta de otra cadena no queda oculta por una anterior bloqueada del mismo tablón.
	encargos.desde_diccionario(legado)
	await cuadros()
	verificar(current_scene.get_node("Tablon")._encargo_actual() == catalogo[a[5]], "encargo histórico iniciado sigue accesible en el tablón")
	# Comprueba Albor y permisos ligados a aceptación, sin saltar al siguiente encargo.
	var albor := registros(j)
	albor.encargos.append({"id":String(impostor.id),"estado":1,"avance":0})
	encargos.desde_diccionario(albor)
	await cuadros()
	for nombre in ["HabitanteDeAlbor","Barquero","Pescadora"]:
		verificar(current_scene.get_node(nombre + "/Globo").visible, "Albor abre su primera tanda: " + nombre)
	verificar(not current_scene.get_node("IntrigaAlbor/HabitanteDesconfiado").visible, "Dudas espera las tres entregas")
	encargos.aceptar(catalogo[a[0]])
	encargos.aceptar(catalogo[a[1]])
	await fisica(3)
	verificar(not current_scene.get_node("BloqueoGruta").visible and current_scene.get_node("BoteAlCayo/Interactuable").disponible, "aceptación abre gruta y viaje; desbloquear solo no basta")
	colocar(Vector3(-2,0,-142))
	await fisica()
	await foto("04_albor_primera_tanda")
	# Una partida antigua con el último encargo entregado todavía exige cerrar la cadena.
	var incompleta := j.duplicate()
	incompleta.erase(j[3])
	encargos.desde_diccionario(registros(incompleta))
	verificar(encargos.estado_de(impostor) == -1, "dorada bloqueada con una entrega regional pendiente")
	encargos.aceptar(catalogo[j[3]])
	for i in 7:
		encargos.contar(catalogo[j[3]].clave_de_conteo)
	encargos.entregar(catalogo[j[3]])
	await cuadros(8)
	verificar(interfaz.dialogo.abierto, "La Voz se anuncia al cerrar la cadena aunque no sea la última marea")
	interfaz.dialogo._terminar_de_escribir()
	await tecla(KEY_E)
	await create_timer(.28).timeout
	verificar(encargos.estado_de(impostor) == 1, "aceptación única de la dorada tras recuperar una cadena antigua")
	verificar(guardado.guardar() and guardado.cargar(), "guardar dorada anunciada")
	await scene_changed
	await fisica(30)
	enlazar()
	verificar(encargos.estado_de(impostor) == 1 and not interfaz.dialogo.abierto, "continuar no repite la visión ni la aceptación")
	print("DESBLOQUEOS_FINAL: ",comprobaciones," comprobaciones, ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
