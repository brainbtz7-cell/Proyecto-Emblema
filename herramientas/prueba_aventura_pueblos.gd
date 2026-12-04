extends SceneTree
## Menú normal, primera misión y Continuar en ambos pueblos, con un archivo de prueba propio.
const SALBRUMA := "res://mundo/salbruma/salbruma.tscn"
const JUNCO := preload("res://encargos/cadenas/puerto_junco.tres")
const ALBOR := preload("res://encargos/cadenas/puerto_albor.tres")
const LOMOS := preload("res://encargos/puerto_junco_pescador_lomos.tres")
var guardado: Node
var encargos: Node
var jugador: CharacterBody3D
var total := 0
var fallos := 0

func _initialize() -> void:correr.call_deferred()
func verificar(bien: bool,texto: String) -> void:
	total += 1
	if not bien:fallos += 1
	print("AVENTURA_PUEBLOS: ",texto," = ",bien)
func fisica(n := 15) -> void:
	for i in n:await physics_frame
func abrir_menu() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	await fisica(5)
func esperar_mundo() -> void:
	await scene_changed
	await fisica(40)
	jugador = current_scene.get_node("Jugador")
	verificar(current_scene.scene_file_path==SALBRUMA,"el menú abre la aventura, sin escena de ensayo")
	verificar(current_scene.get_node("Junco").preparada and current_scene.get_node("Albor").preparada,"ambos pueblos nuevos cargados en la aventura habitual")

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	guardado.ruta = "res://.godot/aventura_pueblos_%d.json"%OS.get_process_id()
	guardado.automatico = true
	encargos = root.get_node("Encargos")
	await abrir_menu()
	verificar(current_scene.get_node("Inicio/Columna/Acciones/Continuar").disabled,"partida de prueba vacía: Continuar deshabilitado")
	current_scene.get_node("Inicio/Columna/Acciones/Nueva").pressed.emit()
	await esperar_mundo()
	verificar(encargos.historial().is_empty(),"Nueva no inyecta entregas ni misiones de los accesos Probar")
	verificar(JUNCO.encargos.size()==7 and ALBOR.encargos.size()==7,"catálogos originales de siete encargos por pueblo")
	verificar(encargos.puede_aceptar(LOMOS) and not current_scene.get_node("AccesoAlbor").abierto,"primer encargo disponible y Albor bloqueado")
	for id: StringName in ALBOR.encargos:
		verificar(encargos.estado_de(load("res://encargos/%s.tres"%id))==-1,"encargo de Albor espera su progreso: "+str(id))
	var junco := current_scene.get_node("Junco")
	jugador.teletransportar(junco.acceso.global_position)
	await fisica(110)
	verificar(junco.etapas[0].contiene(jugador.global_position),"entrada desde Bajíos transporta al Junco nuevo")
	var pescador := current_scene.get_node("Pescador") as Node3D
	jugador.teletransportar(pescador.global_position+Vector3(-1.1,.15,.6))
	await fisica()
	pescador._al_hablar(jugador)
	await process_frame
	var dialogo := root.get_node("Interfaz").get("dialogo") as Control
	dialogo._terminar_de_escribir()
	await process_frame
	dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
	await fisica(20)
	verificar(encargos.estado_de(LOMOS)==1,"pescador del Junco nuevo ofrece la misión original")
	encargos.contar(LOMOS.clave_de_conteo)
	encargos.contar(LOMOS.clave_de_conteo)
	jugador.pv_actuales = jugador.salud_maxima()-3
	var vida: int = jugador.pv_actuales
	var xp: float = jugador.progreso.porcentaje
	verificar(guardado.guardar(),"guardar avance parcial en la aventura normal")
	guardado.automatico = false
	# Simula un guardado del Junco anterior; nunca abre el archivo personal.
	var datos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(guardado.ruta))
	datos.escenarios[SALBRUMA].Geografia.revision = 3
	datos.escenarios[SALBRUMA].Jugador.posicion = [60,2,30]
	var archivo := FileAccess.open(guardado.ruta,FileAccess.WRITE)
	archivo.store_string(JSON.stringify(datos))
	archivo.close()
	guardado.automatico = true
	await abrir_menu()
	current_scene.get_node("Inicio/Columna/Acciones/Continuar").pressed.emit()
	await esperar_mundo()
	verificar(current_scene.get_node("Junco").etapas[0].contiene(jugador.global_position),"Continuar migra la posición antigua al Junco nuevo")
	verificar(encargos.avance_de(LOMOS)==2 and jugador.pv_actuales==vida and is_equal_approx(jugador.progreso.porcentaje,xp),"Continuar conserva misión parcial, vida y experiencia")
	verificar(not current_scene.get_node("AccesoAlbor").abierto,"Continuar no salta los encargos de Junco")
	# Una partida avanzada ya posee estas entregas; no cambia el desbloqueo real.
	var entregas: Array[Dictionary] = []
	for id: StringName in JUNCO.encargos:
		var encargo: Resource = load("res://encargos/%s.tres"%id)
		entregas.append({"id":str(id),"estado":3,"avance":encargo.cantidad})
	entregas.append({"id":"la_voz_desenmascara_al_impostor","estado":1,"avance":0})
	encargos.desde_diccionario({"encargos":entregas})
	# La preparación debe incluir también los premios de esas entregas, como una partida real.
	jugador._recuperar_recompensas_de_encargos()
	await fisica()
	verificar(current_scene.get_node("AccesoAlbor").abierto,"las siete entregas conservan el acceso a Albor")
	for nombre in ["HabitanteDeAlbor","Barquero","Pescadora"]:
		verificar(current_scene.get_node(nombre+"/Interactuable").disponible,"oferta inicial de Albor integrada: "+nombre)
	var taberna := current_scene.get_node("DescansoAlbor") as Node3D
	jugador.teletransportar(taberna.punto_de_atencion())
	await fisica(30)
	verificar(taberna.en_interior and jugador.is_on_floor(),"interior de Albor accesible en la aventura completa")
	var sitio: Vector3 = jugador.global_position
	var equipo: Dictionary = jugador.equipo.a_diccionario().duplicate(true)
	verificar(guardado.guardar(),"guardar dentro de Albor")
	guardado.automatico = false
	var anterior_albor: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(guardado.ruta))
	anterior_albor.escenarios[SALBRUMA].Geografia.revision = 4
	anterior_albor.escenarios[SALBRUMA].Jugador.posicion[2] -= current_scene.get_node("Albor").desplazamiento.z
	var archivo_albor := FileAccess.open(guardado.ruta,FileAccess.WRITE)
	archivo_albor.store_string(JSON.stringify(anterior_albor))
	archivo_albor.close()
	guardado.automatico = true
	await abrir_menu()
	current_scene.get_node("Inicio/Columna/Acciones/Nueva").pressed.emit()
	await process_frame
	verificar(current_scene.get_node("Inicio/Columna/Confirmacion").visible and encargos.cadena_completa(JUNCO),"Nueva con partida pide confirmación y conserva las entregas")
	current_scene.get_node("Inicio/Columna/Confirmacion/Cancelar").pressed.emit()
	current_scene.get_node("Inicio/Columna/Acciones/Continuar").pressed.emit()
	await esperar_mundo()
	verificar(jugador.global_position.distance_to(sitio)<.5 and current_scene.get_node("DescansoAlbor").en_interior,"Continuar migra un interior antiguo de Albor al recinto nuevo")
	verificar(jugador.pv_actuales==vida and jugador.equipo.a_diccionario()==equipo,"equipo y vida conservados entre ambos pueblos")
	verificar(encargos.cadena_completa(JUNCO) and encargos.en_curso().size()==1,"entregas conservadas sin aceptar todos los encargos de Albor")
	guardado.automatico = false
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(guardado.ruta+sufijo):DirAccess.remove_absolute(guardado.ruta+sufijo)
	print("AVENTURA_PUEBLOS_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
