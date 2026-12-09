extends "res://herramientas/prueba_cofre_marismas.gd"
## Tienda real por E, cierre narrativo, dinero, inventario y guardados aislados.
const MAREA := preload("res://encargos/puerto_junco_ultima_marea.tres")
const ROSTRO := preload("res://encargos/puerto_albor_rostro_del_engano.tres")
const MONTANA := preload("res://encargos/la_voz_misterios_de_la_montana.tres")
var mercader: Node3D

func enlazar() -> void:
	super.enlazar()
	mercader = current_scene.get_node("MercaderAlbor")

func hablar(nombre: String) -> void:
	var npc: Node3D = current_scene.get_node(nombre)
	jugador.teletransportar(npc.global_position+Vector3(-1.2,.1,0))
	await fisica(20)
	await create_timer(.25).timeout
	await tecla(KEY_E)
	await cuadros()

func aceptar_oferta() -> void:
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
	await cuadros()
	await create_timer(.25).timeout

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	ruta = "res://.godot/tienda_albor_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	root.size = Vector2i(1280,720)
	change_scene_to_file(ESCENA)
	await scene_changed
	await fisica(35)
	enlazar()
	guardado.automatico = true
	var encargos: Node = root.get_node("Encargos")
	verificar(jugador.monedero.saldo==0 and not mercader.habilitado(),"sin dinero inicial y comercio cerrado por historia")
	verificar(mercader.catalogo.encargo_requerido==ROSTRO and mercader.comercio.existencias[ID]==3,"desbloqueo narrativo y existencias editables")
	# Se preparan entregas anteriores; aceptación y entrega de La última marea pasan por el tablón.
	var registros: Array[Dictionary] = []
	for id: StringName in preload("res://encargos/cadenas/puerto_junco.tres").encargos:
		if id!=MAREA.id:registros.append({"id":String(id),"estado":3,"avance":100})
	encargos.desde_diccionario({"encargos":registros})
	await hablar("Tablon")
	verificar(interfaz.dialogo.abierto,"tablón ofrece La última marea con E")
	await aceptar_oferta()
	verificar(encargos.estado_de(MAREA)==1 and jugador.monedero.saldo==0,"aceptar no entrega monedas")
	encargos.contar(MAREA.clave_de_conteo)
	await cuadros()
	verificar(encargos.estado_de(MAREA)==2 and jugador.monedero.saldo==0,"vencer aún exige entregar")
	await hablar("Tablon")
	verificar(encargos.estado_de(MAREA)==3 and jugador.monedero.saldo==20,"entrega del tablón concede veinte monedas")
	await cerrar_dialogo()
	var xp: float = jugador.progreso.porcentaje
	encargos.entregar(MAREA)
	jugador._recuperar_recompensas_de_encargos()
	verificar(jugador.monedero.saldo==20 and is_equal_approx(jugador.progreso.porcentaje,xp),"repetir entrega no duplica dinero ni EXP")
	await hablar("MercaderAlbor")
	verificar(interfaz.dialogo.abierto and not interfaz.comercio.visible,"mercader explica cierre en lugar de comerciar antes de tiempo")
	await cerrar_dialogo()
	interfaz.abrir_comercio(mercader,jugador)
	verificar(not interfaz.comercio.visible,"apertura directa también respeta el requisito")
	# Se prepara el arco previo del profeta sin simular de nuevo sus encuentros legacy.
	registros = encargos.a_diccionario().encargos
	for id: StringName in preload("res://encargos/cadenas/puerto_albor.tres").encargos:
		if id!=ROSTRO.id:registros.append({"id":String(id),"estado":3,"avance":100})
	encargos.desde_diccionario({"encargos":registros})
	encargos.aceptar(ROSTRO)
	encargos.contar(ROSTRO.clave_de_conteo)
	verificar(encargos.estado_de(ROSTRO)==2 and not mercader.habilitado(),"profeta vencido mantiene entrega final pendiente")
	for i in 8:
		await create_timer(.3).timeout
		if interfaz.dialogo.abierto:await cerrar_dialogo()
		if encargos.estado_de(MONTANA)==1 and not interfaz.dialogo.abierto and not current_scene.get_node("IntrigaAlbor")._resolviendo:break
	verificar(encargos.estado_de(ROSTRO)==3 and mercader.habilitado() and encargos.estado_de(MONTANA)==1,"cierre y visión existentes restablecen comercio sin alterarlos")
	await hablar("MercaderAlbor")
	var tienda: PanelComercio = interfaz.comercio
	verificar(tienda.visible and paused and interfaz.ocupada(),"E abre puesto y pausa exploración")
	if not tienda.visible:
		guardado.automatico = false
		quit(1)
		return
	verificar(not interfaz.brujula.visible and not interfaz._panel_experiencia.visible and not interfaz._atajos.visible,"tienda no se superpone al HUD de exploración")
	await cuadros(25)
	verificar(root.get_visible_rect().encloses(tienda.panel.get_global_rect()),"tienda cabe en 1280×720")
	verificar(tienda.saldo.text.contains("20") and not tienda.comprar.disabled and tienda.vender.disabled,"saldo y botones iniciales correctos")
	tienda.comprar.pressed.emit()
	await cuadros()
	verificar(jugador.monedero.saldo==15 and jugador.consumibles.cantidad(ID)==1 and mercader.comercio.existencias[ID]==2,"compra real cobra cinco y entrega una unidad")
	verificar(not tienda.comprar.disabled and not tienda.vender.disabled,"botones se actualizan tras transacción")
	var persistido: Dictionary = guardado._leer(ruta)
	verificar(persistido.escenarios[ESCENA].Jugador.monedero.saldo==15 and persistido.escenarios[ESCENA].Jugador.consumibles.propiedad[ID]==1 and persistido.escenarios[ESCENA].MercaderAlbor.existencias[ID]==2,"autoguardado captura saldo, objeto y stock juntos")
	tienda.vender.pressed.emit()
	await cuadros()
	verificar(jugador.monedero.saldo==17 and jugador.consumibles.cantidad(ID)==0 and mercader.comercio.existencias[ID]==3,"venta real devuelve objeto al puesto y paga dos")
	for i in 3:tienda.comprar.pressed.emit()
	await cuadros()
	verificar(jugador.monedero.saldo==2 and jugador.consumibles.cantidad(ID)==3 and mercader.comercio.existencias[ID]==0 and tienda.comprar.disabled,"agotamiento bloquea compra y muestra estado")
	tienda.comprar.pressed.emit()
	verificar(jugador.monedero.saldo==2 and jugador.consumibles.cantidad(ID)==3,"clic repetido agotado no modifica la operación")
	var antes := jugador.global_position
	Input.action_press("mover_adelante")
	await create_timer(.15).timeout
	Input.action_release("mover_adelante")
	verificar(jugador.global_position.distance_to(antes)<.02,"comprar no mueve al personaje")
	await tecla(KEY_ESCAPE)
	verificar(not tienda.visible and not paused,"Esc devuelve controles y cierra la tienda")
	await create_timer(.25).timeout
	jugador.pv_actuales = 11
	await tecla(KEY_I)
	interfaz.inventario.secciones.current_tab = 3
	verificar(interfaz.inventario.saldo.text.contains("2") and interfaz.inventario.consumibles.lista.item_count==1,"saldo y mercancía visibles en inventario")
	interfaz.inventario.consumibles.usar.pressed.emit()
	verificar(jugador.pv_actuales==17 and jugador.consumibles.cantidad(ID)==2,"curativo comprado usa la lógica existente de seis PV")
	await tecla(KEY_I)
	await create_timer(.25).timeout
	await continuar()
	verificar(jugador.monedero.saldo==2 and jugador.consumibles.cantidad(ID)==2 and mercader.comercio.existencias[ID]==0,"continuar conserva gasto, curativo usado y tienda agotada")
	call_group("manadas","_physics_process",180.0)
	jugador.recuperar_vida()
	await cuadros()
	verificar(mercader.comercio.existencias[ID]==0 and jugador.monedero.saldo==2,"descanso no repone stock ni dinero")
	# Partida anterior al comercio: había entregado ambas cadenas, pero no tenía monedero o tienda.
	verificar(guardado.guardar(),"guardar antes de prueba histórica")
	var historica: Dictionary = guardado._leer(ruta)
	historica.escenarios[ESCENA].Jugador.erase("monedero")
	historica.escenarios[ESCENA].erase("MercaderAlbor")
	xp = jugador.progreso.porcentaje
	guardado.automatico = false
	var archivo := FileAccess.open(ruta,FileAccess.WRITE)
	archivo.store_string(JSON.stringify(historica))
	archivo.close()
	guardado.automatico = true
	verificar(guardado.cargar(),"continúa partida anterior sin campos nuevos")
	await scene_changed
	await fisica(35)
	enlazar()
	verificar(jugador.monedero.saldo==20 and mercader.comercio.existencias[ID]==3 and mercader.habilitado(),"entrega histórica recupera veinte una vez y crea tienda")
	verificar(is_equal_approx(jugador.progreso.porcentaje,xp),"recuperación histórica no repite EXP")
	persistido = guardado._leer(ruta)
	verificar(persistido.escenarios[ESCENA].Jugador.monedero.saldo==20,"recuperación histórica se autoguarda")
	await hablar("MercaderAlbor")
	verificar(tienda.visible,"tienda histórica abre por E")
	verificar(guardado.cargar(),"recarga con tienda abierta")
	await scene_changed
	await fisica(35)
	enlazar()
	verificar(not tienda.visible and not paused and jugador.monedero.saldo==20,"cambio de escena cierra puesto, libera referencias y conserva pago único")
	guardado.automatico = false
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	current_scene.queue_free()
	await cuadros()
	Sonido._cache.clear()
	print("TIENDA_ALBOR_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
