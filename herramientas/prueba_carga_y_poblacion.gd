extends SceneTree
## Menú, población, puntos de cacería y continuidad en un archivo temporal; sin duelos.
var controles:=0
var fallos:=0
var guardado: Node
var gestor: Node
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles+=1
	if not valor:fallos+=1
	print("CARGA_INTEGRADA ",texto," = ",valor)
func cuadros(cantidad := 16) -> void:
	for i in cantidad:await physics_frame
func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	gestor=root.get_node("Encargos")
	guardado.automatico=false
	guardado.ruta="user://prueba_carga_%d.json"%OS.get_process_id()
	guardado.reiniciar_progreso()
	change_scene_to_file("res://interfaz/menu_principal.tscn")
	await scene_changed
	var menu: Control=current_scene
	verificar(not menu._preparacion.solicitada,"la portada no carga el mundo antes de Comenzar aventura")
	await menu._abrir_menu()
	verificar(menu._preparacion.solicitada or menu._preparacion.recurso!=null,"el menú prepara recursos en segundo plano")
	menu._pedir_partida_nueva()
	menu._seleccion.clases.select(3)
	menu._seleccion.clases.item_selected.emit(3)
	menu._confirmar_seleccion()
	verificar(menu._cargando_mundo and menu._selector_clase.disabled,"bloquea la selección mientras entra")
	menu._confirmar_seleccion()
	await scene_changed
	await cuadros()
	var mundo: Node3D=current_scene
	var jugador: Node3D=mundo.get_node("Jugador")
	jugador.get_node("AvistamientoDeFauna").set_physics_process(false)
	verificar(jugador.estilo_de_pelea is EstiloDelExplorador and jugador.estilo_de_pelea.a_diccionario().estilo=="domador","nueva partida conserva Domador elegido")
	var total_fauna:=get_nodes_in_group("criaturas_de_caza").size()
	verificar(total_fauna==35,"población inicial total: 35")
	var esperadas:={"ManadaOeste":5,"ManadaEste":3,"UscitasFaros":2,"LagartosPoniente":4,"LagartosOriente":4,"LagartosFaros":3,"Krabchios":7}
	for nombre: String in esperadas:
		var manada: Node3D=mundo.get_node(nombre)
		var animales: Array=manada.get_children().filter(func(n: Node) -> bool:return n.is_in_group("criaturas_de_caza"))
		verificar(animales.size()==esperadas[nombre],nombre+" conserva la cantidad solicitada")
		var separados:=true
		var libres:=true
		for i in animales.size():
			animales[i].set_physics_process(false)
			libres=libres and manada._libre_de_obstaculos(animales[i]._hogar)
			for j in i:
				var a: Vector3=animales[i]._hogar
				var b: Vector3=animales[j]._hogar
				separados=separados and Vector2(a.x,a.z).distance_to(Vector2(b.x,b.z))>=manada.separacion-.01
		verificar(separados and libres,nombre+" aparece separado y fuera de obstáculos")
	var puesto: Node3D=mundo.get_node("CaceriaDeClase")
	puesto._process(1)
	verificar(puesto.ejemplares.is_empty(),"ningún especial aparece sin sus entregas")
	var c: CaceriasDelExplorador=jugador.estilo_de_pelea.cacerias
	var entregas: Array[Dictionary]=[]
	for ficha: Resource in c.kit.definiciones_de_caceria:
		entregas.append({"id":str(ficha.encargo_de_desbloqueo),"estado":gestor.Estado.COMPLETADO})
		gestor.desde_diccionario({"encargos":entregas})
		puesto._process(1)
		verificar(is_instance_valid(puesto.ejemplares.get(str(ficha.clave))) and puesto.ejemplares.size()==entregas.size(),"entrega habilita el ejemplar único: "+str(ficha.especie))
		puesto._process(1)
		verificar(puesto.ejemplares.size()==entregas.size(),"no duplica: "+str(ficha.especie))
	var primera: Resource=c.kit.definiciones_de_caceria[0]
	verificar(c.registrar_victoria(primera.especie,2,str(primera.clave)),"recibo del primer especial")
	puesto._process(1)
	await cuadros(2)
	# La preparación directa de entregas no pasa por la concesión normal de objetos.
	jugador._recuperar_recompensas_de_encargos()
	jugador.pv_actuales=11
	var equipo: Dictionary=jugador.equipo.a_diccionario()
	var progreso: Dictionary=jugador.progreso.a_diccionario()
	var manada: Node3D=mundo.get_node("ManadaEste")
	manada.registrar_derrota(manada._clave(0))
	manada.set_physics_process(false)
	manada._reapariciones[0]=47.0
	verificar(guardado.guardar(),"guarda estado real sin cambiar el formato de partida")
	change_scene_to_file("res://interfaz/menu_principal.tscn")
	await scene_changed
	await cuadros()
	menu=current_scene
	menu._pedir_partida_nueva()
	guardado.automatico=true
	menu._confirmar_seleccion()
	verificar(menu._confirmacion.visible and not menu._cargando_mundo,"partida existente exige confirmar antes de reemplazar")
	menu._cancelar_borrado()
	menu._cargar_partida()
	guardado.automatico=false
	await scene_changed
	await cuadros()
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	verificar(jugador.pv_actuales==11,"Continuar restaura Salud")
	verificar(jugador.equipo.a_diccionario()==equipo,"Continuar restaura equipo")
	verificar(jugador.progreso.a_diccionario()==progreso,"Continuar restaura EXP")
	verificar(jugador.estilo_de_pelea is EstiloDelExplorador and jugador.estilo_de_pelea.cacerias.completada(str(primera.clave)),"Continuar restaura clase y recompensa de cacería")
	verificar(gestor.entregado(&"riscabruna_relevo"),"Continuar conserva las entregas")
	manada=mundo.get_node("ManadaEste")
	verificar(manada._bajas.has(0) and manada._reapariciones[0]>45 and manada._reapariciones[0]<=47,"Continuar conserva la cuenta individual de reaparición")
	verificar(not mundo.get_node("CaceriaDeClase").ejemplares.has(str(primera.clave)),"especial vencido no reaparece")
	for archivo: String in [guardado.ruta,guardado.ruta+".bak",guardado.ruta+".tmp"]:
		if FileAccess.file_exists(archivo):DirAccess.remove_absolute(archivo)
	current_scene=null
	mundo.queue_free()
	await cuadros(2)
	print("CARGA_INTEGRADA_FINAL ",fallos==0," controles=",controles)
	quit(fallos)
