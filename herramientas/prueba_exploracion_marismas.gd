extends "res://herramientas/prueba_exploracion_bajios.gd"
## Reutiliza helpers de teclado/recorrido. Ambas recompensas se guardan en un archivo aislado.

func enlazar() -> void:
	jugador = current_scene.get_node("Jugador")
	secreto = current_scene.get_node("SecretoMarismas")

func guardar_y_continuar() -> void:
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar")
	await scene_changed
	await fisica(30)
	enlazar()

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	ruta = "res://.godot/exploracion_marismas_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	change_scene_to_file(ESCENA)
	await scene_changed
	await fisica(35)
	enlazar()
	guardado.automatico = true
	var bajios: Node3D = current_scene.get_node("SecretoBajios")
	var xp: float = jugador.progreso.porcentaje
	verificar(secreto.clave=="marismas_roca_01" and bajios.clave=="bajios_arbusto_01","claves propias y clave anterior conservada")
	verificar(secreto.get_script().get_base_script()==bajios.get_script().get_base_script(),"dos presentaciones comparten interacción y guardado")
	verificar(not secreto.revelado and not secreto._premio.visible and not secreto._hueco.visible,"premio y rincón ocultos antes de examinar")
	verificar(secreto.get_node("Visual/LajaApartable/FisuraVisible").is_visible_in_tree(),"fisura natural visible antes de examinar")
	verificar(secreto.accion_examinar=="Examinar fisura de la roca" and secreto.recompensa.curacion==6 and secreto.cantidad==1,"acción propia y mismo consumible provisional editable")
	var terreno: Node3D = current_scene.get_node("Terreno")
	var nombre := TrazadoSalbruma.nombre_en(Vector2(secreto.global_position.x,secreto.global_position.z))
	verificar(nombre=="Marismas del Caparazón","posición en entrada de Marismas")
	var minimo := INF
	for p: Vector2 in secreto.desvio:
		var mundo := secreto.to_global(Vector3(p.x,0,p.y))
		minimo = minf(minimo,terreno.altura_en(mundo.x,mundo.z))
	print("MARISMAS_ALTURA_MINIMA: ",minimo)
	verificar(minimo>.16,"acceso sobre tierra firme")
	var limites: Rect2 = secreto.limites_del_desvio()
	var invasoras := 0
	var vecinas := 0
	for lote: MultiMeshInstance3D in current_scene.get_node("Pasto").get_children():
		for i in lote.multimesh.instance_count:
			var p := lote.to_global(lote.multimesh.get_instance_transform(i).origin)
			if not limites.grow(3).has_point(Vector2(p.x,p.z)):continue
			vecinas += 1
			if secreto.despeja_pasto_en(p):invasoras += 1
	verificar(invasoras==0 and vecinas>30,"claro local sin eliminar vegetación circundante")
	var cuerpo: MeshInstance3D = secreto.get_node("Visual/CuerpoDePiedra")
	var forma: CollisionShape3D = secreto.get_node("CuerpoDeLaRoca/Forma")
	var caja_visible := cuerpo.global_transform*cuerpo.mesh.get_aabb()
	var medida: Vector3 = (forma.shape as BoxShape3D).size
	var caja_solida := forma.global_transform*AABB(-medida*.5,medida)
	verificar(caja_visible.grow(.05).encloses(caja_solida),"colisión dentro del cuerpo visible de piedra")
	var desde := secreto.to_global(Vector3(0,2,-.35))
	var consulta := PhysicsRayQueryParameters3D.create(desde,desde-Vector3.UP*3,1)
	var impacto := jugador.get_world_3d().direct_space_state.intersect_ray(consulta)
	verificar(not impacto.is_empty() and impacto.collider==secreto.get_node("CuerpoDeLaRoca"),"cuerpo de roca tiene colisión real")
	var entrada: Vector2 = secreto.desvio[0]
	var inicio := secreto.to_global(Vector3(entrada.x,0,entrada.y))
	inicio.y = terreno.altura_en(inicio.x,inicio.z)+.08
	jugador.teletransportar(inicio)
	jugador.camara.rotation.y = 0
	await fisica()
	for punto: Vector2 in secreto.desvio:
		verificar(await caminar_hasta(secreto.to_global(Vector3(punto.x,0,punto.y))),"camina hasta la fisura: "+str(punto))
	verificar(not jugador.nadando and not interfaz.combate.visible,"acceso sin nado ni combate obligatorio")
	verificar(jugador.get_node("Alcance")._a_mano==secreto.get_node("Interactuable"),"E selecciona la roca")
	var posicion := jugador.global_position
	var zoom: float = jugador.camara.distancia
	var inclinacion: float = jugador.camara.brazo.rotation.x
	await tecla(KEY_E)
	verificar(secreto.revelado and secreto._premio.visible and jugador.consumibles.cantidad(ID)==0,"examinar descubre sin entregar")
	verificar(jugador.global_position.distance_to(posicion)<.15 and is_equal_approx(zoom,jugador.camara.distancia) and is_equal_approx(inclinacion,jugador.camara.brazo.rotation.x),"interacción conserva posición y cámara")
	var cubierta: Node3D = secreto.get_node("Visual/LajaApartable")
	verificar(cubierta.position.x>1 and secreto._premio.position.z>.6,"laja apartada deja libre la presentación del premio")
	await guardar_y_continuar()
	verificar(secreto.revelado and secreto._premio.visible and jugador.consumibles.cantidad(ID)==0,"premio pendiente permanece al continuar")
	await tecla(KEY_E)
	await cuadros()
	verificar(jugador.consumibles.cantidad(ID)==1 and jugador.consumibles.recogido(secreto.clave),"recoger registra origen de Marismas")
	verificar(not jugador.consumibles.recogido("bajios_arbusto_01") and not current_scene.get_node("SecretoBajios").revelado,"roca no consume ni revela el secreto de Bajíos")
	secreto.get_node("Interactuable").usado.emit(jugador)
	secreto.desde_diccionario({})
	secreto._regenerar()
	verificar(jugador.consumibles.cantidad(ID)==1 and not secreto._premio.visible and not secreto.get_node("Interactuable").disponible,"recibo evita duplicación aun reconstruyendo o perdiendo estado local")
	bajios = current_scene.get_node("SecretoBajios")
	jugador.teletransportar(bajios.global_position+Vector3(0,.1,.35))
	await fisica(22)
	await tecla(KEY_E)
	await tecla(KEY_E)
	verificar(jugador.consumibles.cantidad(ID)==2 and jugador.consumibles.recogido(bajios.clave),"Bajíos también entrega su premio independiente")
	verificar(is_equal_approx(jugador.progreso.porcentaje,xp),"sin EXP ni objetivos de misión añadidos")
	await tecla(KEY_I)
	interfaz.inventario.secciones.current_tab = 3
	var panel: Control = interfaz.inventario.consumibles
	verificar(panel.lista.item_count==1 and panel.lista.get_item_text(0).contains("×2"),"inventario reúne las dos unidades del mismo objeto")
	jugador.pv_actuales = jugador.salud_maxima()-7
	panel.actualizar(jugador)
	panel.usar.pressed.emit()
	await cuadros()
	verificar(jugador.pv_actuales==jugador.salud_maxima()-1 and jugador.consumibles.cantidad(ID)==1,"curación compartida gasta una sola unidad")
	await tecla(KEY_I)
	await create_timer(.25).timeout
	await guardar_y_continuar()
	bajios = current_scene.get_node("SecretoBajios")
	verificar(jugador.consumibles.cantidad(ID)==1 and not secreto._premio.visible and not bajios._premio.visible,"ambos hallazgos y consumo persisten al continuar")
	call_group("manadas","_physics_process",180.0)
	jugador.recuperar_vida()
	await cuadros()
	verificar(jugador.consumibles.cantidad(ID)==1 and not secreto.get_node("Interactuable").disponible and not bajios.get_node("Interactuable").disponible,"descanso conserva ambos recibos sin reponer objetos únicos")
	# Simula el formato de la entrega anterior: Bajíos encontrado y ninguna entrada de Marismas.
	verificar(guardado.guardar(),"guardar antes de comprobar compatibilidad")
	var anterior: Dictionary = guardado._leer(ruta)
	anterior.escenarios[ESCENA].erase("SecretoMarismas")
	anterior.escenarios[ESCENA].Jugador.consumibles.origenes.erase("marismas_roca_01")
	guardado.automatico = false
	var fichero := FileAccess.open(ruta,FileAccess.WRITE)
	fichero.store_string(JSON.stringify(anterior))
	fichero.close()
	verificar(guardado.cargar(),"carga guardado anterior a la roca")
	await scene_changed
	await fisica(30)
	enlazar()
	verificar(jugador.consumibles.cantidad(ID)==1 and jugador.consumibles.recogido("bajios_arbusto_01") and not current_scene.get_node("SecretoBajios")._premio.visible,"conserva consumible y recibo de Bajíos de la versión anterior")
	verificar(not secreto.revelado and not secreto._premio.visible and secreto.get_node("Interactuable").disponible,"nueva roca queda disponible sin regalar premio al cargar")
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	current_scene.queue_free()
	await cuadros()
	Sonido._cache.clear()
	print("EXPLORACION_MARISMAS_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
