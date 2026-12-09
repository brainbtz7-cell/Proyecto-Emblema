extends SceneTree
## Abre la aventura real junto al sicario con progreso temporal, sin usar la partida habitual.
const SALBRUMA := "res://mundo/salbruma/salbruma.tscn"
const TESTIGO := preload("res://encargos/puerto_albor_testigo_silenciado.tres")

func _initialize() -> void:iniciar.call_deferred()

func iniciar() -> void:
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "user://ensayo_sicario.json"
	guardado.reiniciar_progreso()
	change_scene_to_file(SALBRUMA)
	await scene_changed
	for i in 35:await physics_frame
	var registros: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var encargo: Encargo = load("res://encargos/%s.tres"%id)
		registros.append({"id":str(id),"estado":3,"avance":encargo.cantidad})
	for id: String in ["puerto_albor_gruta_olvidada","puerto_albor_arena","puerto_albor_caparazones","puerto_albor_dudas_razonables"]:
		var encargo: Encargo = load("res://encargos/%s.tres"%id)
		registros.append({"id":id,"estado":3,"avance":encargo.cantidad})
	registros.append({"id":"la_voz_desenmascara_al_impostor","estado":1,"avance":0})
	registros.append({"id":str(TESTIGO.id),"estado":1,"avance":1,"elementos":["cuerpo"]})
	root.get_node("Encargos").desde_diccionario({"encargos":registros})
	var jugador := current_scene.get_node("Jugador") as CharacterBody3D
	jugador._recuperar_recompensas_de_encargos()
	var sicario := current_scene.get_node("IntrigaAlbor/Sicario") as CharacterBody3D
	jugador.teletransportar(sicario.global_position+Vector3(0,.15,1.1))
	jugador.encarar(sicario.global_position)
	sicario.get_node("Modelo").look_at(Vector3(jugador.global_position.x,sicario.global_position.y,jugador.global_position.z))
	jugador.camara.rotation.y = .25
	jugador.camara.centrar()
	DisplayServer.window_set_title("Proyecto Emblema · Sicario buitre · Prueba aparte")
	root.get_node("Interfaz").mostrar_aviso_contextual("Prueba del sicario","Acercate al sicario y pulsá E para enfrentarlo. Esta prueba usa una partida aparte.")
	if "--verificar" not in OS.get_cmdline_user_args():return
	for i in 20:await physics_frame
	var figura := sicario.get_node("Modelo") as Node3D
	var zona := sicario.get_node("Interactuable") as Area3D
	var valido: bool = current_scene.scene_file_path==SALBRUMA and jugador.is_on_floor()
	valido = valido and figura.get("esqueleto")!=null and figura.get("esqueleto").get_bone_count()==21
	valido = valido and current_scene.get_node("IntrigaAlbor").figura_del_sicario.resource_path=="res://personajes/modelos/sicario/sicario_buitre.tscn"
	valido = valido and zona.disponible and jugador.get_node("Alcance")._a_mano==zona
	valido = valido and current_scene.get_node("Krabchios")._vivos()==7
	valido = valido and current_scene.has_node("Albor/Ayuntamiento") and current_scene.has_node("Riscabruna/CargaYOficios")
	valido = valido and current_scene.get_node("ManadaOeste").demora_reaparicion==180
	valido = valido and current_scene.get_node("RamaKlaimyr").recinto.get_node("Puestos").get_child_count()==3
	valido = valido and not guardado.automatico and guardado.ruta!="user://partida.json"
	print("ENSAYO_SICARIO_ARRANQUE: ",valido)
	quit(0 if valido else 1)
