extends SceneTree
## Descubrir, recoger y consumir en Salbruma; archivo temporal y ejecución sin ventanas.
const ID := "curacion_prueba"
const ESCENA := "res://mundo/salbruma/salbruma.tscn"
var total := 0
var fallos := 0
var jugador: CharacterBody3D
var secreto: Node3D
var interfaz: Node
var guardado: Node
var ruta := ""

func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool, texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("EXPLORACION: ",texto," = ",valor)
func cuadros(n := 8) -> void:
	for i in n:await process_frame
func fisica(n := 16) -> void:
	for i in n:await physics_frame
func tecla(codigo: Key, eco := false) -> void:
	for presionado in [true,false]:
		var evento := InputEventKey.new()
		evento.keycode = codigo
		evento.physical_keycode = codigo
		evento.pressed = presionado
		evento.echo = eco and presionado
		Input.parse_input_event(evento)
		await cuadros(3)
func enlazar() -> void:
	jugador = current_scene.get_node("Jugador")
	secreto = current_scene.get_node("SecretoBajios")
func caminar_hasta(destino: Vector3) -> bool:
	for i in 220:
		var delta := destino-jugador.global_position
		delta.y = 0
		if delta.length()<.28:break
		var direccion := delta.normalized()
		Input.action_press("mover_derecha",maxf(0,direccion.x))
		Input.action_press("mover_izquierda",maxf(0,-direccion.x))
		Input.action_press("mover_atras",maxf(0,direccion.z))
		Input.action_press("mover_adelante",maxf(0,-direccion.z))
		await physics_frame
	for accion in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante"]:Input.action_release(accion)
	await fisica(4)
	var distancia := Vector2(destino.x,destino.z).distance_to(Vector2(jugador.global_position.x,jugador.global_position.z))
	return distancia<.4

func probar_bolsa() -> void:
	var bolsa := BolsaConsumibles.new()
	verificar(bolsa.catalogo.has(ID) and bolsa.cantidad(ID)==0,"catálogo sin objetos regalados")
	verificar(not bolsa.reclamar("",ID,1) and not bolsa.reclamar("x","desconocido",1) and not bolsa.reclamar("x",ID,0),"rechaza entregas inválidas")
	verificar(bolsa.reclamar("secreto_01",ID,1),"recibo y entrega en una operación")
	verificar(not bolsa.reclamar("secreto_01",ID,1) and bolsa.cantidad(ID)==1,"mismo origen no entrega dos veces")
	verificar(bolsa.consumir(ID) and bolsa.cantidad(ID)==0 and bolsa.recogido("secreto_01"),"consumo conserva el recibo")
	verificar(not bolsa.consumir(ID),"no consume cantidades negativas")
	var copia := BolsaConsumibles.new()
	copia.restaurar(bolsa.a_diccionario())
	verificar(copia.recogido("secreto_01") and not copia.reclamar("secreto_01",ID,1),"recibo persiste después de consumir y cargar")
	for dato: Variant in [-1,0,1.5,"2",null,NAN,INF,1e100]:
		copia.restaurar({"propiedad":{ID:dato}})
		verificar(copia.propiedad.is_empty(),"cantidad inválida descartada: "+str(dato))
	copia.restaurar({"propiedad":{ID:2.0,"desconocido":5},"origenes":["a","a",3,""]})
	verificar(copia.cantidad(ID)==2 and copia.propiedad.size()==1 and copia.origenes_recogidos.size()==1,"datos compatibles y claves desconocidas filtrados")
	var datos := copia.a_diccionario()
	datos.propiedad[ID] = 50
	verificar(copia.cantidad(ID)==2,"serialización no expone el diccionario de propiedad")
	copia.restaurar({})
	verificar(copia.propiedad.is_empty() and copia.origenes_recogidos.is_empty(),"datos antiguos no reciben consumibles ni recibos")

func correr() -> void:
	Sonido.silencio = true
	probar_bolsa()
	guardado = root.get_node("Guardado")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	ruta = "res://.godot/exploracion_bajios_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	change_scene_to_file(ESCENA)
	await scene_changed
	await fisica(35)
	enlazar()
	guardado.automatico = true
	verificar(not secreto.revelado and not secreto._hueco.visible and not secreto._premio.visible,"hueco y premio ocultos al llegar")
	for estado: Variant in [1,"sí",{},[]]:secreto.desde_diccionario({"revelado":estado})
	verificar(not secreto.revelado and not secreto._premio.visible,"estados locales malformados no revelan ni entregan")
	verificar(jugador.consumibles.cantidad(ID)==0 and secreto.get_node("Interactuable").disponible,"secreto sin entrega anticipada")
	verificar(secreto.find_children("*","StaticBody3D",true,false).is_empty(),"decoración no añade obstáculos invisibles")
	verificar(interfaz.inventario.secciones.get_tab_count()>=4 and interfaz.inventario.secciones.get_tab_title(2)=="Pasivas" and interfaz.inventario.secciones.get_tab_title(3)=="Consumibles","consumibles conserva pestañas de equipo, armas y pasivas")
	var terreno: Node3D = current_scene.get_node("Terreno")
	var altura_minima := INF
	for punto: Vector2 in secreto.desvio:
		var mundo := secreto.to_global(Vector3(punto.x,0,punto.y))
		altura_minima = minf(altura_minima,terreno.altura_en(mundo.x,mundo.z))
	print("DESVIO_ALTURA_MINIMA: ",altura_minima)
	verificar(altura_minima>.16,"desvío sobre tierra firme")
	var matas_en_el_claro := 0
	var matas_cercanas := 0
	var limites: Rect2 = secreto.limites_del_desvio()
	for lote: MultiMeshInstance3D in current_scene.get_node("Pasto").get_children():
		for i in lote.multimesh.instance_count:
			var punto := lote.to_global(lote.multimesh.get_instance_transform(i).origin)
			if not limites.grow(3).has_point(Vector2(punto.x,punto.z)):continue
			matas_cercanas += 1
			if secreto.despeja_pasto_en(punto):matas_en_el_claro += 1
	verificar(matas_en_el_claro==0 and matas_cercanas>30,"claro sin pasto invasivo, conservando vegetación alrededor")
	var inicio: Vector2 = secreto.desvio[0]
	var entrada := secreto.to_global(Vector3(inicio.x,0,inicio.y))
	entrada.y = terreno.altura_en(entrada.x,entrada.z)+.08
	jugador.teletransportar(entrada)
	jugador.camara.rotation.y = 0
	await fisica(18)
	for punto: Vector2 in secreto.desvio:
		verificar(await caminar_hasta(secreto.to_global(Vector3(punto.x,0,punto.y))),"recorrido físico del desvío: "+str(punto))
	verificar(not jugador.nadando and not interfaz.combate.visible,"exploración sin nado obligatorio ni combate forzado")
	var posicion := jugador.global_position
	var inclinacion: float = jugador.camara.brazo.rotation.x
	var zoom: float = jugador.camara.distancia
	var xp: float = jugador.progreso.porcentaje
	verificar(jugador.get_node("Alcance")._a_mano==secreto.get_node("Interactuable"),"E selecciona el arbusto")
	await tecla(KEY_E)
	verificar(secreto.revelado and secreto._hueco.visible and secreto._premio.visible and jugador.consumibles.cantidad(ID)==0,"primer E descubre sin entregar el premio")
	await tecla(KEY_E,true)
	verificar(jugador.consumibles.cantidad(ID)==0,"mantener E no recoge por repetición del teclado")
	verificar(jugador.global_position.distance_to(posicion)<.15 and is_equal_approx(jugador.camara.brazo.rotation.x,inclinacion) and is_equal_approx(jugador.camara.distancia,zoom),"descubrimiento conserva posición y cámara")
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar antes de recoger")
	await scene_changed
	await fisica(30)
	enlazar()
	verificar(secreto.revelado and secreto._premio.visible and jugador.consumibles.cantidad(ID)==0,"continúa con hueco revelado y premio pendiente")
	await tecla(KEY_E)
	await cuadros()
	verificar(jugador.consumibles.cantidad(ID)==1 and jugador.consumibles.recogido(secreto.clave),"segundo E entrega una unidad real al inventario")
	verificar(not secreto._premio.visible and not secreto.get_node("Interactuable").disponible,"premio retirado y recogida desactivada")
	secreto.get_node("Interactuable").usado.emit(jugador)
	secreto.desde_diccionario({})
	verificar(jugador.consumibles.cantidad(ID)==1 and secreto.revelado and not secreto._premio.visible,"recibo evita duplicado incluso sin estado local")
	secreto._regenerar()
	verificar(secreto.revelado and not secreto._premio.visible and not secreto.get_node("Interactuable").disponible,"reconstruir decoración conserva el estado y el recibo")
	verificar(is_equal_approx(jugador.progreso.porcentaje,xp),"hallazgo no inventa EXP ni recompensas de misión")
	await tecla(KEY_I)
	var panel: Control = interfaz.inventario.consumibles
	interfaz.inventario.secciones.current_tab = 3
	verificar(interfaz.inventario.visible and panel.lista.item_count==1 and panel.usar.disabled,"inventario muestra unidad y bloquea uso con vida completa")
	panel.usar.pressed.emit()
	verificar(jugador.consumibles.cantidad(ID)==1,"vida completa no gasta el objeto")
	jugador.pv_actuales = jugador.salud_maxima()-8
	panel.actualizar(jugador)
	panel.usar.pressed.emit()
	await cuadros()
	verificar(jugador.pv_actuales==jugador.salud_maxima()-2 and jugador.consumibles.cantidad(ID)==0,"usar cura 6 PV y descuenta una unidad")
	verificar(interfaz._barra_vida.value==jugador.pv_actuales and panel.usar.disabled,"HUD actualizado y bolsa vacía sin otro uso")
	panel.usar.pressed.emit()
	verificar(jugador.pv_actuales==jugador.salud_maxima()-2,"doble pulsación no cura otra vez")
	# Dos unidades exclusivamente de prueba para comprobar tope y parámetro editable.
	jugador.consumibles.reclamar("ensayo_curacion",ID,2)
	jugador.pv_actuales = jugador.salud_maxima()-3
	verificar(jugador.usar_consumible(ID)==3 and jugador.consumibles.cantidad(ID)==1,"curación parcial no supera el máximo y usa solo una unidad")
	verificar(jugador.usar_consumible(ID)==0 and jugador.consumibles.cantidad(ID)==1,"otra llamada con vida completa conserva la unidad restante")
	var original: Resource = jugador.consumibles.catalogo[ID]
	jugador.consumibles.catalogo[ID] = original.duplicate()
	jugador.consumibles.catalogo[ID].curacion = 9
	jugador.pv_actuales = jugador.salud_maxima()-10
	verificar(jugador.usar_consumible(ID)==9,"valor de curación editable se usa realmente")
	jugador.consumibles.catalogo[ID] = original
	await cuadros()
	var archivo: Dictionary = guardado._leer(ruta)
	var guardado_jugador: Dictionary = archivo.escenarios[ESCENA].Jugador
	verificar(guardado_jugador.pv==jugador.pv_actuales and guardado_jugador.consumibles.propiedad.is_empty(),"autoguardado conserva curación y consumo juntos mientras el inventario está abierto")
	await tecla(KEY_I)
	await create_timer(.25).timeout
	verificar(guardado.cargar(),"continuar después de usar")
	await scene_changed
	await fisica(30)
	enlazar()
	verificar(jugador.consumibles.cantidad(ID)==0 and jugador.consumibles.recogido(secreto.clave) and not secreto._premio.visible,"consumo y secreto vacío persisten al continuar")
	# Misma operación de reposición de la taberna; su interacción se cubre por la regresión existente.
	call_group("manadas","_physics_process",180.0)
	jugador.recuperar_vida()
	await cuadros()
	verificar(not secreto._premio.visible and not secreto.get_node("Interactuable").disponible and jugador.consumibles.cantidad(ID)==0,"descansar no repone el premio único")
	var pasado: Dictionary = guardado._leer(ruta)
	pasado.escenarios[ESCENA].Jugador.erase("consumibles")
	pasado.escenarios[ESCENA].erase("SecretoBajios")
	guardado.automatico = false
	var fichero := FileAccess.open(ruta,FileAccess.WRITE)
	fichero.store_string(JSON.stringify(pasado))
	fichero.close()
	verificar(guardado.cargar(),"carga una partida anterior sin campos nuevos")
	await scene_changed
	await fisica(30)
	enlazar()
	verificar(jugador.consumibles.propiedad.is_empty() and not secreto.revelado and not secreto._premio.visible,"partida anterior conserva oportunidad de descubrir sin recibir regalos")
	jugador.consumibles.reclamar("ensayo_combate",ID,1)
	jugador.recuperar_vida()
	var rival: CharacterBody3D = current_scene.get_node("ManadaEste").get_child(0)
	rival.set_physics_process(false)
	jugador.teletransportar(rival.global_position+Vector3(1.5,.1,0))
	await fisica()
	rival.entrar_en_combate(jugador)
	await cuadros()
	var combate: Control = interfaz.combate
	verificar(combate.visible and jugador.usar_consumible(ID)==0 and jugador.consumibles.cantidad(ID)==1,"combate real bloquea consumo fuera del sistema de turnos")
	var limite := Time.get_ticks_msec()+10000
	while combate._ocupado and Time.get_ticks_msec()<limite:await process_frame
	combate.motor.rival.pv = 1
	combate.motor.tirar = func(caras: int) -> int:return caras
	combate._accion("atacar")
	limite = Time.get_ticks_msec()+10000
	while combate.visible and Time.get_ticks_msec()<limite:await process_frame
	verificar(not combate.visible and jugador.consumibles.cantidad(ID)==1,"victoria devuelve al sendero sin consumir el objeto")
	for especie: String in ["uscita","escarion","krabchio"]:
		var animal: CharacterBody3D = load("res://fauna/%s.tscn"%especie).instantiate()
		animal.anomala = true
		animal.position = Vector3(-180,20,-180)
		current_scene.add_child(animal)
		animal.set_physics_process(false)
		var modelo: Node3D = animal.get_node("Modelo")
		var caja := RasgoAnomalo._caja_del_modelo(modelo)
		verificar(caja.is_finite() and caja.size.y>.3 and caja.size.y<4 and modelo.has_node("RasgoAnomalo"),"Anómalo puede aparecer sin medir una piel no registrada: "+especie)
		animal.free()
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	current_scene.queue_free()
	await cuadros()
	Sonido._cache.clear()
	print("EXPLORACION_BAJIOS_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
