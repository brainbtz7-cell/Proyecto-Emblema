extends "res://herramientas/prueba_ciclo_combate_descanso.gd"
## Fauna en la aventura: marcas, victoria real, relojes individuales, descanso y carga antigua.
const CAPARAZONES := preload("res://encargos/puerto_albor_caparazones.tres")
const LOMOS := preload("res://encargos/puerto_junco_pescador_lomos.tres")

func _correr() -> void:
	guardado = root.get_node("Guardado")
	interfaz = root.get_node("Interfaz")
	panel = interfaz.combate
	guardado.automatico = false
	guardado.reiniciar_progreso()
	ruta = "res://.godot/correcciones_costa_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	change_scene_to_file(SALBRUMA)
	await scene_changed
	await fisica(35)
	jugador = current_scene.get_node("Jugador")
	var gestor: Node = root.get_node("Encargos")
	var krabchios: Node3D = current_scene.get_node("Krabchios")
	verificar(krabchios._vivos()==7 and krabchios.cantidad==7,"siete Krabchio físicos, sin aumentar el objetivo del encargo")
	verificar(TrazadoSalbruma.EXTENSION_CAYO.x>11 and TrazadoSalbruma.EXTENSION_CAYO.y>7.5,"isla ampliada en ambos ejes")
	for animal: Node3D in krabchios.get_children():
		verificar(animal.global_position.y>.3,"Krabchio sobre tierra firme")
		verificar(not animal.get_node("IndicadorDeEncargo").visible,"sin marca antes de aceptar misión")
	gestor.desde_diccionario({"encargos":[{"id":str(CAPARAZONES.id),"estado":1,"avance":0}]})
	await fisica(2)
	for animal: Node3D in krabchios.get_children():verificar(animal.get_node("IndicadorDeEncargo").visible,"marca amarilla al activar caparazones")
	for i in 7:gestor.contar(CAPARAZONES.clave_de_conteo)
	await fisica(2)
	verificar(krabchios.get_children().all(func(n: Node) -> bool:return not n.get_node("IndicadorDeEncargo").visible),"marca desaparece al alcanzar siete, sin esperar la entrega")
	gestor.desde_diccionario({"encargos":[{"id":str(LOMOS.id),"estado":1,"avance":0}]})
	var grupo: Node3D = current_scene.get_node("ManadaOeste")
	verificar(grupo.demora_reaparicion==180,"valor predeterminado de tres minutos")
	var clave := await cazar(grupo)
	verificar(grupo.segundos_restantes(clave)>175 and contar_clave(grupo,clave)==0,"victoria real inicia una sola cuenta y retira al animal")
	var cuenta: float = grupo.segundos_restantes(clave)
	jugador.pv_actuales = 8
	await descansar("DescansoJunco")
	verificar(jugador.pv_actuales==jugador.salud_maxima(),"taberna conserva curación")
	verificar(contar_clave(grupo,clave)==0 and grupo.segundos_restantes(clave)<=cuenta,"descansar no repone fauna ni reinicia su cuenta")
	var indice := int(clave.get_slice(":",1))
	var segundo: int = (indice+1)%int(grupo.cantidad)
	grupo.desde_diccionario({"bajas":[indice,segundo],"reapariciones":[{"indice":indice,"restante":.25},{"indice":segundo,"restante":1.0}]})
	await create_timer(.45).timeout
	verificar(contar_clave(grupo,clave)==1 and grupo._bajas.has(segundo),"cada individuo reaparece al vencer su cuenta, sin adelantar al otro")
	await create_timer(.8).timeout
	verificar(grupo._vivos()==grupo.cantidad,"ambas reapariciones sin duplicar población")
	grupo.desde_diccionario({"bajas":[indice]})
	await fisica(2)
	verificar(grupo.segundos_restantes(clave)>179,"bajas antiguas sin timer reciben tres minutos, no quedan permanentes")
	grupo.desde_diccionario({"bajas":[indice],"reapariciones":[{"indice":indice,"restante":120}]})
	await fisica(2)
	var antes: float = grupo.segundos_restantes(clave)
	paused = true
	await create_timer(.2,true).timeout
	paused = false
	verificar(is_equal_approx(grupo.segundos_restantes(clave),antes),"pausa detiene las cuentas")
	var entregas: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var e: Encargo = load("res://encargos/%s.tres"%id)
		entregas.append({"id":str(id),"estado":3,"avance":e.cantidad})
	gestor.desde_diccionario({"encargos":entregas})
	var albor: Node3D = current_scene.get_node("Albor")
	verificar(albor.distribucion.separacion.x>1 and albor.distribucion.separacion.y>1,"Albor gana espacio sin escalar sus edificios")
	var ayuntamiento: Node3D = albor.get_node("Ayuntamiento")
	jugador.teletransportar(albor.convertir(Vector3(-10,2.2,-142)))
	await fisica(10)
	verificar(ayuntamiento.techo.visible,"ayuntamiento tiene techo completo visto desde fuera")
	jugador.teletransportar(current_scene.get_node("IntrigaAlbor")._lider.global_position)
	await fisica(10)
	print("AYUNTAMIENTO: jugador=",jugador.global_position," lider=",current_scene.get_node("IntrigaAlbor")._lider.global_position," edificio=",ayuntamiento.global_position," local=",ayuntamiento.to_local(jugador.global_position)," dentro=",ayuntamiento.contiene(jugador.global_position))
	verificar(not ayuntamiento.techo.visible and ayuntamiento._dentro,"cubierta se retira solo dentro del ayuntamiento")
	jugador.teletransportar(albor.convertir(Vector3(-10,2.2,-142)))
	await fisica(8)
	verificar(ayuntamiento.techo.visible,"techo se restaura al salir")
	verificar(guardado.guardar(),"guarda personaje y temporizador pendientes")
	var archivo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	var nodos: Dictionary = archivo.escenarios[SALBRUMA]
	nodos.Geografia.revision = 6
	nodos.Jugador.posicion = [-20,2.2,1358]
	var salida_archivo := FileAccess.open(ruta,FileAccess.WRITE)
	salida_archivo.store_string(JSON.stringify(archivo))
	salida_archivo.close()
	verificar(guardado.cargar(),"Continúa una partida anterior a la ampliación")
	await scene_changed
	await fisica(35)
	jugador = current_scene.get_node("Jugador")
	albor = current_scene.get_node("Albor")
	grupo = current_scene.get_node("ManadaOeste")
	var esperado: Vector3 = albor.convertir(Vector3(-20,2.0,-142))
	verificar(jugador.position.distance_to(esperado)<1 and jugador.is_on_floor(),"posición antigua de Albor migra a suelo seguro")
	verificar(grupo.segundos_restantes(clave)>100 and grupo.segundos_restantes(clave)<120 and contar_clave(grupo,clave)==0,"guardar y continuar conserva el tiempo restante")
	var poblacion: int = grupo._vivos()
	grupo._physics_process(180)
	await fisica(2)
	verificar(grupo._vivos()==poblacion+1 and contar_clave(grupo,clave)==1,"final de cuenta repone exactamente una vez después de cargar")
	grupo.reponer()
	verificar(contar_clave(grupo,clave)==1,"reintentar colocación no duplica individuos")
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	print("CORRECCIONES_COSTA_FINAL: %d comprobaciones · %d fallos"%[comprobaciones,fallos])
	quit(0 if fallos==0 else 1)
