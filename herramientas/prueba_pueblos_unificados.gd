extends "res://herramientas/prueba_interiores_junco.gd"
## Accesos y recorridos físicos de pueblos completos, vistas sin lógica y guardados anteriores.
func ir(p: Vector3) -> void:
	jugador.teletransportar(p)
	jugador.camara.rotation.y = 0
	await fisica(20)
func cruzar(paso: Node3D,destino: Vector3,texto: String) -> void:
	await ir(paso.global_position)
	await fisica(100)
	verificar(jugador.global_position.distance_to(destino)<1.0,texto)
func tramo(p: Vector3) -> void:
	var fin := Time.get_ticks_msec()+14000
	while Vector2(jugador.global_position.x-p.x,jugador.global_position.z-p.z).length()>.45 and Time.get_ticks_msec()<fin:
		var d: Vector3 = (p-jugador.global_position).normalized()
		Input.action_press("mover_derecha",maxf(d.x,0))
		Input.action_press("mover_izquierda",maxf(-d.x,0))
		Input.action_press("mover_atras",maxf(d.z,0))
		Input.action_press("mover_adelante",maxf(-d.z,0))
		await physics_frame
	for a in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante"]:Input.action_release(a)
	verificar(Time.get_ticks_msec()<fin and jugador.is_on_floor() and not interfaz.en_travesia,"recorrido continuo sin fundido en "+str(p))
func correr() -> void:
	Sonido.silencio = true
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/qa_pueblos_%d.json"%OS.get_process_id()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	interfaz = root.get_node("Interfaz")
	await fisica(40)
	var junco := mundo.get_node("Junco")
	var albor := mundo.get_node("Albor")
	verificar(junco.preparada and albor.preparada and mundo.get_node("AcabadoCostero").preparada,"pueblos y exploración preparados")
	verificar(junco.pasos.size()==2,"Junco solo tiene acceso exterior y retorno, sin pasos internos")
	verificar(junco.is_in_group("regiones_de_ambiente") and albor.is_in_group("regiones_de_ambiente"),"un escenario por pueblo")
	for barrio: Node3D in junco.etapas:verificar(barrio.visible and not barrio.is_in_group("regiones_de_ambiente"),"barrio visible y contiguo, no etapa independiente")
	for vista: Node3D in [junco.get_node("VistaExteriorSinInteracciones"),mundo.get_node("VistaExteriorSinInteracciones")]:
		verificar(vista.get_child_count()>0,"vista exterior con arquitectura real")
		verificar(vista.find_children("*","CollisionObject3D",true,false).is_empty(),"vista exterior sin habitantes, colisiones ni interactuables duplicados")
	verificar(not albor.acceso._zona.disponible,"Albor exige la cadena de Junco")
	await cruzar(junco.acceso,junco.acceso.destino.global_position,"entrada a Junco con fundido y aparición separada del retorno")
	for p in [Vector3(18,1.3,908),Vector3(43,1.3,900),Vector3(76,1.3,900),Vector3(99,1.3,900)]:await tramo(p)
	verificar(junco.etapas.all(func(n: Node3D) -> bool:return n.visible),"los tres barrios siguen presentes durante todo el recorrido")
	var jefe := mundo.get_node("Junco/Plaza/Arquitectura/CasaDelJefe") as Node3D
	await probar(jefe,1,mundo.get_node("JefePesquero"),"Casa del jefe")
	var registros: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		var encargo: Resource = load("res://encargos/%s.tres"%id)
		registros.append({"id":str(id),"estado":3,"avance":encargo.cantidad})
	root.get_node("Encargos").desde_diccionario({"encargos":registros})
	await fisica()
	verificar(albor.acceso._zona.disponible,"siete entregas habilitan el acceso exterior de Albor")
	await cruzar(albor.acceso,albor.acceso.destino.global_position,"entrada al escenario completo de Albor")
	verificar(Suelo.region_en(jugador,jugador.global_position)==albor,"suelo y contexto locales correctos en Albor")
	var taberna := mundo.get_node("DescansoAlbor") as Node3D
	await ir(taberna.punto_de_atencion())
	verificar(taberna.en_interior and jugador.is_on_floor(),"taberna conserva acceso y apoyo en el recinto")
	await tecla_e()
	verificar(interfaz.dialogo.abierto,"tabernera conserva su interacción")
	interfaz.dialogo.cerrar()
	for i in 3:
		var p := Vector3(500*i-20,1.5,904)
		var nuevo: Dictionary = mundo.adaptar_guardado({"Geografia":{"revision":4},"Jugador":{"posicion":[p.x,p.y,p.z],"pv":17,"marca":"conservar"}})
		verificar(is_equal_approx(float(nuevo.Jugador.posicion[0]),42*i-20) and nuevo.Jugador.pv==17 and nuevo.Jugador.marca=="conservar","migra barrio antiguo sin perder estado: "+str(i))
	var previo: Dictionary = mundo.adaptar_guardado({"Geografia":{"revision":4},"Jugador":{"posicion":[-4,2.3,-131],"pv":13}})
	verificar(is_equal_approx(float(previo.Jugador.posicion[2]),1369) and previo.Jugador.pv==13,"migra Albor sin reiniciar el personaje")
	await cruzar(albor.get_node("SalidaAlSendero"),mundo.get_node("RetornoDeAlbor").global_position,"retorno de Albor sin rebote")
	verificar(root.scaling_3d_scale==1.0,"exploración conserva la definición gráfica de los pueblos")
	verificar(not albor.get_node("SalidaAPraderas")._zona.disponible,"la salida a montaña espera los siete encargos de Albor")
	for id: StringName in preload("res://encargos/cadenas/puerto_albor.tres").encargos:
		var encargo: Resource = load("res://encargos/%s.tres"%id)
		registros.append({"id":str(id),"estado":3,"avance":encargo.cantidad})
	registros.append({"id":"la_voz_misterios_de_la_montana","estado":1,"avance":0})
	root.get_node("Encargos").desde_diccionario({"encargos":registros})
	await fisica()
	verificar(albor.get_node("SalidaAPraderas")._zona.disponible,"Albor completo habilita el enlace a Praderas y Bardo")
	await cruzar(albor.get_node("SalidaAPraderas"),mundo.get_node("RetornoDeAlborAPraderas").global_position,"salida hacia el camino montañoso")
	await cruzar(mundo.get_node("EntradaAAlborDesdePraderas"),albor.get_node("EntradaDesdePraderas").global_position,"retorno desde Praderas al mismo escenario de Albor")

	verificar(mundo.get_node("Krabchios")._vivos()==7,"siete Krabchio conservados en el Cayo")
	verificar(not FileAccess.file_exists(guardado.ruta),"no modifica la partida personal")
	print("PUEBLOS_UNIFICADOS_FINAL: ",total," comprobaciones, fallos=",fallos)
	quit(0 if fallos==0 else 1)
