extends SceneTree
## Flujo real de anuncios/compañeros y recorridos sin salto, con perfil temporal.
var mundo: Node3D
var jugador: CharacterBody3D
var gestor: Node
var interfaz: Node
var guardado: Node
var fallos := 0
var total := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	total+=1
	if not valor:fallos+=1
	print("REVISION: ",texto," = ",valor)
func cuadros(n := 15) -> void:
	for i in n:await physics_frame
func registros_previos() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for pueblo: String in ["puerto_junco","puerto_albor"]:
		var cadena: Resource = load("res://encargos/cadenas/%s.tres"%pueblo)
		for id: StringName in cadena.encargos:
			var encargo: Resource = load("res://encargos/%s.tres"%id)
			lista.append({"id":str(id),"estado":3,"avance":encargo.cantidad})
	lista.append({"id":"la_voz_desenmascara_al_impostor","estado":3,"avance":1})
	lista.append({"id":"la_voz_misterios_de_la_montana","estado":1,"avance":0})
	return lista
func mover(d: Vector3) -> void:
	Input.action_press("mover_derecha",maxf(0,d.x))
	Input.action_press("mover_izquierda",maxf(0,-d.x))
	Input.action_press("mover_atras",maxf(0,d.z))
	Input.action_press("mover_adelante",maxf(0,-d.z))
func andar(inicio: Vector3,fin: Vector3,nombre: String) -> void:
	jugador.teletransportar(inicio)
	jugador.camara.rotation.y = 0
	await cuadros(20)
	# La marcha aprobada es más lenta; el plazo debe alcanzar para recorrer el tramo real.
	var distancia:=Vector2(inicio.x-fin.x,inicio.z-fin.z).length()
	var tiempo := Time.get_ticks_msec()+int(maxf(4.5,distancia/maxf(.1,jugador.velocidad)*1.25+2.0)*1000)
	while Vector2(jugador.global_position.x-fin.x,jugador.global_position.z-fin.z).length()>.24 and Time.get_ticks_msec()<tiempo:
		jugador.camara.rotation.y = 0
		var direccion := fin-jugador.global_position
		direccion.y = 0
		mover(direccion.normalized())
		await physics_frame
	mover(Vector3.ZERO)
	await cuadros(12)
	var llego: bool = Vector2(jugador.global_position.x-fin.x,jugador.global_position.z-fin.z).length()<.5 and jugador.is_on_floor() and not jugador.nadando
	verificar(llego,"camina sin salto: "+nombre)
	if not llego:print("ATASCO: ",jugador.global_position," destino ",fin)
func correr() -> void:
	guardado = root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/revision_tablones_%d.json"%OS.get_process_id()
	guardado.reiniciar_progreso()
	gestor = root.get_node("Encargos")
	interfaz = root.get_node("Interfaz")
	Sonido.silencio = true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(45)
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	var junco: Node3D = mundo.get_node("Tablon")
	var publicaciones: Array = junco.publicaciones()
	verificar(publicaciones.size()==1 and publicaciones[0].id==&"puerto_junco_pescador_lomos","tablón inicial sin spoilers ni misiones bloqueadas")
	interfaz.abrir_tablon(junco)
	verificar(interfaz.tablon.visible and paused and interfaz.ocupada(),"E abre lista modal con pausa")
	interfaz.tablon._activar()
	var lomos: Resource = load("res://encargos/puerto_junco_pescador_lomos.tres")
	verificar(gestor.estado_de(lomos)==1,"pedido sencillo se acepta desde el tablón")
	for i in 7:gestor.contar(lomos.clave_de_conteo,StringName("lomo%d"%i))
	gestor.entregar(lomos)
	var defensas: Resource = load("res://encargos/puerto_junco_jefe_defensas.tres")
	verificar(junco.publicaciones().has(lomos) and junco.publicaciones().has(defensas),"anuncios entregados permanecen y se desbloquea siguiente tanda")
	verificar(gestor.solicitar_contacto(defensas) and gestor.estado_de(defensas)==0,"consulta no activa prematuramente defensas ni premio")
	var datos: Dictionary = gestor.a_diccionario()
	gestor.desde_diccionario(datos)
	verificar(gestor.consulta_pendiente(defensas),"consulta pendiente persiste al restaurar")
	interfaz._cerrar_tablon()
	await create_timer(.25).timeout
	mundo.get_node("JefePesquero")._al_hablar(jugador)
	await process_frame
	interfaz.dialogo._terminar_de_escribir()
	await process_frame
	var opciones: Control = interfaz.dialogo.get_node("Caja/Columna/Opciones")
	verificar(opciones.get_child_count()==2,"solicitante real ofrece la confirmación con detalles")
	if opciones.get_child_count()>0:opciones.get_child(0).pressed.emit()
	await process_frame
	verificar(not gestor.consulta_pendiente(defensas) and gestor.estado_de(defensas)==1,"confirmación del solicitante activa el objetivo sin duplicarlo")
	verificar(not paused and not interfaz.tablon.visible,"cerrar tablón restaura exploración")
	gestor.desde_diccionario({"encargos":registros_previos()})
	await cuadros(15)
	var ciudad: Node3D = mundo.get_node("Riscabruna")
	for barrio: Node3D in ciudad.etapas:
		var tablero: Node3D = barrio.get_node("TablonDeEncargos")
		verificar(tablero.publicaciones().size()==1,"tablón regional sin adelantar remanente: "+str(barrio.name))
	for ruta: String in ["PuertaDeCarga/Minero","PlazaDeTalleres/Herrero","PlazaDeTalleres/Mercader","CaminoMinero/Artesano","BarrioDeCanteros/Jefe","BarrioDeCanteros/Aldeana"]:
		var vecino: Node3D = ciudad.get_node(ruta)
		verificar(absf(wrapf(vecino.get_node("Modelo").rotation.y-PI,-PI,PI))<.01,"vecino orientado hacia la entrada: "+ruta)
	verificar(absf(ciudad.get_node("PlazaDeTalleres/Taberna/Tabernera").rotation.y)<.01,"tabernera también orientada hacia la entrada")
	var bardo: CharacterBody3D = mundo.get_node("Bardo")
	bardo.unido = true
	bardo._actualizar()
	await cuadros()
	verificar(not bardo.visible and not bardo.get_node("Interactuable").disponible,"Bardo unido sin cuerpo ni interacción E")
	var pausa: Control = interfaz.get_node("Pausa")
	interfaz._abrir_pausa(0)
	pausa.mostrar_pagina(3)
	pausa._cambiar_cancion(bardo,&"ataque")
	verificar(bardo.cancion==&"ataque" and bardo.bonos_de_cancion().ataque==1,"Tab → Compañeros equipa canción y conserva bono")
	interfaz._cerrar_pausa()
	await create_timer(.25).timeout
	interfaz._actualizar_companeros_hud()
	verificar(interfaz.get_node("CompanerosHUD").visible,"retrato del acompañante visible en HUD")
	var pos := bardo.position
	jugador.teletransportar(Vector3(-700+125,1.45,-600))
	await cuadros(35)
	var montana: Resource = load("res://encargos/la_voz_misterios_de_la_montana.tres")
	verificar(gestor.estado_de(montana)==3,"llegada a Riscabruna cierra hito sin buscar cuerpo de La Voz")
	verificar(bardo.position==pos and not bardo.visible,"viaje no materializa ni arrastra al Bardo")
	verificar(guardado.guardar(),"guarda estado de compañero y encargos en perfil temporal")
	var archivo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(guardado.ruta))
	verificar(archivo.escenarios[mundo.scene_file_path].Bardo.unido and archivo.escenarios[mundo.scene_file_path].Bardo.cancion=="ataque","compañero y canción persistentes")
	var sin_antiguo := {"Geografia":{"revision":7},"Jugador":{"posicion":[0,1,1358]}}
	var migrado: Dictionary = mundo.adaptar_guardado(sin_antiguo)
	verificar(migrado.Geografia.revision==8 and migrado.Jugador.posicion!=sin_antiguo.Jugador.posicion,"partidas anteriores de Albor retoman en entrada segura")
	# Recorridos sobre las rampas reales, sin presionar salto ni alterar el controlador.
	for barrio: Node3D in mundo.get_node("Junco").etapas:
		for casa: Node3D in barrio.solares:
			if not casa.has_method("contiene"):continue
			var fondo: float = casa.planta.y/2
			await andar(casa.to_global(Vector3(0,.05,fondo+4.4)),casa.to_global(Vector3(0,.84,fondo+1.2)),str(casa.name))
	for ruta: String in ["DescansoJunco","DescansoAlbor","HerreriaJunco"]:
		var casa: Node3D = mundo.get_node(ruta)
		var fondo: float = casa.planta.y/2
		await andar(casa.to_global(Vector3(.05,.1,-fondo-4.5)),casa.to_global(Vector3(.05,.25,-fondo+.6)),ruta)
	for distrito: Node3D in ciudad.etapas:
		for id: String in distrito.edificios:
			var casa: Node3D = distrito.edificios[id]
			if not casa.ficha.interior and casa.ficha.rol!="galeria":continue
			var lateral: float = (casa.w-1.2)/8 if casa.ficha.rol=="galeria" else 0.0
			# En las galerías públicas se pasa entre columnas, sin atravesar su pilar central.
			await andar(casa.punto_de_entrada()+Vector3.UP*.1+casa.global_basis.x*lateral,casa.to_global(Vector3(lateral,.4,casa.d/2-1)),"Riscabruna "+id)
	for casa: Node3D in mundo.get_node("Elementos").get_children():
		if casa.get_meta("poblado_visual","")!="Albor":continue
		var planta: Vector2 = casa.get_meta("planta")
		await andar(casa.to_global(Vector3(0,.1,planta.y/2+4)),casa.to_global(Vector3(0,.24,planta.y/2+.7)),"galería de Albor "+str(casa.position))
	var junco_pueblo: Node3D = mundo.get_node("Junco")
	for z: float in [-8,6]:
		var barrio: Node3D = junco_pueblo.etapas[2]
		await andar(barrio.to_global(Vector3(18,1.5,z)),barrio.to_global(Vector3(26,1.5,z)),"muelle Junco "+str(z))
	var albor: Node3D = mundo.get_node("Albor")
	await andar(albor.convertir(Vector3(8,2,-142)),albor.convertir(Vector3(24,1.5,-142)),"muelle Albor")
	# Carga de archivo histórico real: la migración corre antes de preparar accesos diferidos.
	jugador.pv_actuales = 19
	verificar(guardado.guardar(),"prepara guardado histórico temporal")
	var historico: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(guardado.ruta))
	historico.escenarios[mundo.scene_file_path].Geografia.revision = 7
	historico.escenarios[mundo.scene_file_path].Jugador.posicion = [0,1,1358]
	var escritura := FileAccess.open(guardado.ruta,FileAccess.WRITE)
	escritura.store_string(JSON.stringify(historico))
	escritura.close()
	verificar(guardado.cargar(),"Continúa archivo histórico de Albor")
	await scene_changed
	await cuadros(45)
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	ciudad = mundo.get_node("Riscabruna")
	albor = mundo.get_node("Albor")
	var entrada: Vector3 = albor.get_node("EntradaDesdeSendero").global_position
	verificar(jugador.global_position.distance_to(entrada)<1.5 and jugador.pv_actuales==19,"carga real adapta entrada y conserva vida")
	var companero: CharacterBody3D = mundo.get_node("Bardo")
	verificar(companero.unido and companero.cancion==&"ataque" and not companero.visible,"carga conserva compañía en HUD y canción")
	var finales := registros_previos()
	var cadena: Resource = load("res://encargos/cadenas/riscabruna.tres")
	for id: StringName in cadena.encargos:
		if id==&"riscabruna_verdad":continue
		var encargo: Resource = load("res://encargos/%s.tres"%id)
		finales.append({"id":str(id),"estado":3,"avance":encargo.cantidad})
	gestor.desde_diccionario({"encargos":finales})
	ciudad.get_node("CrisisMinera").pruebas.assign(["anclaje","excavacion","nidal"])
	mundo.get_node("Riscabruna/BarrioDeCanteros/Jefe")._al_hablar(jugador)
	await process_frame
	interfaz.dialogo._terminar_de_escribir()
	interfaz.dialogo._avanzado.emit()
	await process_frame
	var verdad: Resource = load("res://encargos/riscabruna_verdad.tres")
	verificar(gestor.estado_de(verdad)==3,"presentar pruebas cierra El peso de la verdad en una sola visita")
	interfaz.dialogo._terminar_de_escribir()
	interfaz.dialogo._avanzado.emit()
	await process_frame
	interfaz.dialogo.cerrar()
	for sufijo: String in ["",".bak",".tmp"]:
		if FileAccess.file_exists(guardado.ruta+sufijo):DirAccess.remove_absolute(guardado.ruta+sufijo)
	print("TABLONES_ACCESOS_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
