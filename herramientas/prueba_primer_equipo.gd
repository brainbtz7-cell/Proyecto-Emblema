extends "res://herramientas/prueba_cofre_marismas.gd"
## Obtención real por entregas y cofre, cuatro ranuras, interfaz y migración aislada.
const LOMOS := preload("res://encargos/puerto_junco_pescador_lomos.tres")
const CUERO := preload("res://encargos/puerto_junco_pescador_cuero.tres")
const ASALTANTES := preload("res://encargos/puerto_junco_guardia_asaltantes.tres")

func hablar_pescador() -> void:
	var pescador: Node3D = current_scene.get_node("Pescador")
	jugador.teletransportar(pescador.global_position+Vector3(-1.15,.1,0))
	await fisica(20)
	await create_timer(.25).timeout
	await tecla(KEY_E)
	verificar(interfaz.dialogo.abierto,"pescador responde con E")

func aceptar_pescador() -> void:
	await hablar_pescador()
	interfaz.dialogo._terminar_de_escribir()
	await cuadros()
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
	await cuadros()
	await create_timer(.25).timeout

func contar_objetivos(encargo: Encargo) -> void:
	for i in encargo.cantidad:root.get_node("Encargos").contar(encargo.clave_de_conteo)
	await cuadros()

func equipar_desde_ui(id: String) -> void:
	var inventario: Control = interfaz.inventario
	var encontrado := false
	for i in inventario.lista.item_count:
		if inventario.lista.get_item_metadata(i)!=id:continue
		inventario.lista.select(i)
		inventario.lista.item_selected.emit(i)
		verificar(not inventario.equipar.disabled,"pieza elegible: "+id)
		inventario.equipar.pressed.emit()
		encontrado = true
		break
	verificar(encontrado,"pieza listada con icono: "+id)
	await cuadros()

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	interfaz = root.get_node("Interfaz")
	guardado.automatico = false
	ruta = "res://.godot/primer_equipo_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	guardado.reiniciar_progreso()
	root.size = Vector2i(1280,720)
	change_scene_to_file(ESCENA)
	await scene_changed
	await fisica(35)
	enlazar()
	guardado.automatico = true
	var encargos: Node = root.get_node("Encargos")
	verificar(jugador.equipo.propiedad.size()==1 and jugador.equipo.equipados=={"torso":"tutorial_piece"},"inicio conserva solo la protección original")
	verificar(LOMOS.recompensas_equipo.size()==1 and LOMOS.recompensas_equipo[0].id=="casco_sencillo","casco por entrega configurable")
	verificar(CUERO.recompensas_equipo.size()==1 and CUERO.recompensas_equipo[0].id=="protector_cola","cola por entrega configurable")
	for pieza: PiezaArmadura in jugador.equipo.catalogo.values():
		verificar(pieza.defensa==1 and pieza.icono!=null and not pieza.obtencion.is_empty(),"pieza inicial editable, con icono y procedencia: "+pieza.id)
	await aceptar_pescador()
	verificar(encargos.estado_de(LOMOS)==1 and not jugador.equipo.propiedad.has("casco_sencillo"),"aceptar pesca no entrega casco")
	await contar_objetivos(LOMOS)
	verificar(encargos.estado_de(LOMOS)==2 and not jugador.equipo.propiedad.has("casco_sencillo"),"reunir lomos no reemplaza entregar")
	await hablar_pescador()
	verificar(encargos.estado_de(LOMOS)==3 and jugador.equipo.propiedad.get("casco_sencillo")==1,"entrega real concede un casco")
	verificar(not jugador.equipo.equipados.has("cabeza"),"no se equipa automáticamente")
	verificar(interfaz.dialogo.get_node("Caja/Columna/Texto").text.contains("casco"),"cierre explica premio e inventario")
	await cerrar_dialogo()
	var xp: float = jugador.progreso.porcentaje
	encargos.entregar(LOMOS)
	jugador._recuperar_recompensas_de_encargos()
	verificar(jugador.equipo.propiedad.casco_sencillo==1 and is_equal_approx(jugador.progreso.porcentaje,xp),"reentrega/recuperación no duplica pieza ni EXP")
	encargos.aceptar(ASALTANTES)
	await contar_objetivos(ASALTANTES)
	encargos.entregar(ASALTANTES)
	await aceptar_pescador()
	verificar(encargos.estado_de(CUERO)==1 and not jugador.equipo.propiedad.has("protector_cola"),"segunda tanda conserva requisitos y aceptación sin premio")
	await contar_objetivos(CUERO)
	verificar(encargos.estado_de(CUERO)==2 and not jugador.equipo.propiedad.has("protector_cola"),"reunir cueros aún no entrega cola")
	await hablar_pescador()
	verificar(encargos.estado_de(CUERO)==3 and jugador.equipo.propiedad.get("protector_cola")==1,"entrega real concede protector de cola")
	await cerrar_dialogo()
	encargos.aceptar(DEFENSAS)
	for acopio: Node3D in get_nodes_in_group("defensas_de_junco"):acopio.get_node("Interactuable").usado.emit(jugador)
	await hablar_jefe()
	await cerrar_dialogo()
	await acercar_cofre()
	await tecla(KEY_E)
	await create_timer(.45).timeout
	await tecla(KEY_E)
	verificar(jugador.equipo.propiedad.size()==4 and jugador.equipo.propiedad.get(PIEZA)==1,"conjunto completo conseguible por recorrido existente")
	var posicion := jugador.global_transform
	var modelo_original: Node3D = jugador.modelo
	await tecla(KEY_I)
	var inventario: Control = interfaz.inventario
	inventario.secciones.current_tab = 0
	await cuadros(25)
	verificar(inventario.retrato.modelo!=modelo_original and inventario.retrato.vista.own_world_3d,"retrato usa copia aislada del personaje actual")
	verificar(jugador.global_transform.is_equal_approx(posicion) and jugador.modelo==modelo_original,"abrir inventario no modifica personaje real")
	verificar(inventario.retrato.modelo.find_children("*","ArmaDelGuerrero",true,false).size()==1,"retrato tiene solo el arma activa")
	var encuadrado := true
	for malla: MeshInstance3D in inventario.retrato.modelo.find_children("*","MeshInstance3D",true,false):
		if not malla.is_visible_in_tree() or malla.mesh==null:continue
		for i in 8:
			var punto: Vector2 = inventario.retrato.camara.unproject_position(malla.global_transform*malla.get_aabb().get_endpoint(i))
			if not Rect2(Vector2.ZERO,Vector2(inventario.retrato.vista.size)).has_point(punto):encuadrado = false
	verificar(encuadrado,"encuadre incluye modelo, cola y arma sin cortar geometría")
	inventario.secciones.current_tab = 1
	await cuadros()
	verificar(not is_instance_valid(inventario.retrato.modelo),"otra pestaña libera el retrato")
	inventario.secciones.current_tab = 0
	await cuadros()
	verificar(is_instance_valid(inventario.retrato.modelo),"volver a Equipo reconstruye la vista")
	var arma_original: String = jugador.estilo_de_pelea.arma
	verificar(not jugador.equipar_arma("war_axe") and jugador.estilo_de_pelea.arma==arma_original,"armaduras no desbloquean estilos de arma")
	var panel: Control = inventario.secciones.get_parent().get_parent().get_parent()
	var rect := panel.get_global_rect()
	verificar(rect.position.y>=0 and rect.end.y<=720 and rect.position.x>=0 and rect.end.x<=1280,"equipo completo cabe en 1280×720")
	inventario.ranuras.cabeza.pressed.emit()
	verificar(inventario._id_elegido=="casco_sencillo" and not inventario.equipar.disabled,"ranura vacía selecciona pieza disponible")
	for id: String in ["casco_sencillo",PIEZA,"protector_cola"]:await equipar_desde_ui(id)
	verificar(jugador.equipo.defensa_total()==4 and jugador.equipo.equipados.size()==4,"cuatro ranuras aportan +4 sin bono inventado")
	verificar(inventario.resumen_equipo.text.contains("4 / 4") and inventario.resumen_equipo.text.contains("+4"),"inventario muestra conjunto equipado y Defensa total")
	for ranura: String in EquipoJugador.RANURAS:
		verificar(inventario.ranuras[ranura].icon!=null and not inventario.ranuras[ranura].text.contains("Sin equipar"),"ranura equipada visible: "+ranura)
	inventario.ranuras.cola.pressed.emit()
	inventario.retirar.pressed.emit()
	verificar(not jugador.equipo.equipados.has("cola") and jugador.equipo.propiedad.protector_cola==1 and jugador.equipo.defensa_total()==3,"retirar conserva propiedad y resta solo esa pieza")
	inventario.ranuras.cola.pressed.emit()
	verificar(inventario._id_elegido=="protector_cola","ranura vacía recupera pieza de la bolsa")
	inventario.equipar.pressed.emit()
	var datos := (load("res://nucleo/combate/reglas_especialista.tres") as ReglasDeCombate).leer()
	jugador.configurar_duelo(datos)
	var motor := MotorDeCombate.new(load("res://nucleo/combate/reglas_especialista.tres"),datos)
	verificar(motor.jugador.armadura()==4 and jugador.estilo_de_pelea.clase=="Guerrero","motor recibe las cuatro piezas sin cambiar clase")
	await tecla(KEY_I)
	verificar(not is_instance_valid(inventario.retrato.modelo),"cerrar libera copia y no deja animación oculta")
	await create_timer(.25).timeout
	await continuar()
	verificar(jugador.equipo.equipados.size()==4 and jugador.equipo.defensa_total()==4 and jugador.equipo.propiedad.size()==4,"conjunto equipado persiste al continuar")
	call_group("manadas","_physics_process",180.0)
	jugador.recuperar_vida()
	jugador._recuperar_recompensas_de_encargos()
	verificar(jugador.equipo.propiedad.casco_sencillo==1 and jugador.equipo.propiedad.protector_cola==1,"descanso no repone premios de misión")
	verificar(guardado.guardar(),"guardar antes de simular partida histórica")
	var historica: Dictionary = guardado._leer(ruta)
	var registro: Dictionary = historica.escenarios[ESCENA].Jugador
	registro.armaduras.propiedad.erase("casco_sencillo")
	registro.armaduras.propiedad.erase("protector_cola")
	registro.armaduras.equipados.erase("cabeza")
	registro.armaduras.equipados.erase("cola")
	registro.armaduras.erase("origenes")
	xp = jugador.progreso.porcentaje
	guardado.automatico = false
	var archivo := FileAccess.open(ruta,FileAccess.WRITE)
	archivo.store_string(JSON.stringify(historica))
	archivo.close()
	guardado.automatico = true
	verificar(guardado.cargar(),"continuar partida anterior con encargos entregados")
	await scene_changed
	await fisica(35)
	enlazar()
	verificar(jugador.equipo.propiedad.casco_sencillo==1 and jugador.equipo.propiedad.protector_cola==1,"recupera premios históricos una vez")
	verificar(jugador.equipo.equipados.get("brazos")==PIEZA and jugador.equipo.equipados.get("torso")=="tutorial_piece" and not jugador.equipo.equipados.has("cola"),"recuperación preserva elección de equipo")
	verificar(is_equal_approx(jugador.progreso.porcentaje,xp),"compatibilidad no repite EXP")
	var actualizado: Dictionary = guardado._leer(ruta)
	verificar(actualizado.escenarios[ESCENA].Jugador.armaduras.propiedad.get("casco_sencillo")==1,"recuperación se autoguarda")
	await continuar()
	verificar(jugador.equipo.propiedad.casco_sencillo==1 and jugador.equipo.propiedad.protector_cola==1,"segunda carga conserva recibos únicos")
	guardado.automatico = false
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	current_scene.queue_free()
	await cuadros()
	Sonido._cache.clear()
	print("PRIMER_EQUIPO_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
