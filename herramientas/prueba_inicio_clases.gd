extends SceneTree
## Flujo real del menú principal y todas las opciones jugables, con guardado aislado.
const MENU := "res://interfaz/menu_principal.tscn"
const MUNDO := "res://mundo/salbruma/salbruma.tscn"
var fallos := 0
var comprobaciones := 0
var guardado: Node
var interfaz: Node

func _initialize() -> void:call_deferred("correr")

func verificar(valor: bool, texto: String) -> void:
	comprobaciones+=1
	print("INICIO_CLASES: ",texto," = ",valor)
	if not valor:fallos+=1

func cuadros(n := 6) -> void:
	for i in n:await process_frame

func menu() -> void:
	change_scene_to_file(MENU)
	await scene_changed
	await cuadros()

func elegir(clase: int, subclase: int) -> void:
	current_scene.get_node("Inicio/Columna/Acciones/Nueva").pressed.emit()
	var panel: SeleccionDeClase=current_scene._seleccion
	panel.clases.select(clase)
	panel.clases.item_selected.emit(clase)
	panel.subclases.select(subclase)
	panel.subclases.item_selected.emit(subclase)
	await cuadros()

func correr() -> void:
	root.size=Vector2i(1280,720)
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	interfaz=root.get_node("Interfaz")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta=OS.get_environment("TEMP").path_join("emblema_inicio_clases_%d.json"%OS.get_process_id())
	var ruta: String=guardado.ruta
	var base: Dictionary=preload("res://nucleo/combate/reglas_especialista.tres").leer()
	for id in ["especialista","barbaro"]:
		var estilo:=CatalogoDeClases.crear("Guerrero",id)
		var restaurado:=EstiloDelGuerrero.new()
		restaurado.restaurar(estilo.a_diccionario())
		verificar(restaurado.estilo==id and restaurado.aprendido(id),"subclase inicial conserva su aprendizaje al restaurar: "+id)
		verificar(not restaurado.aprendido("barbaro" if id=="especialista" else "especialista"),"no regala el aprendizaje de la otra subclase")
	verificar(CatalogoDeClases.crear("Clérigo","inexistente")==null,"rechaza subclases sin implementar")
	verificar(CatalogoDeClases.crear("Guerrero","muro")==null,"rechaza combinación incompatible")
	for configuracion in [
		{"clase":0,"subclase":0,"nombre":"Guerrero","id":"especialista","arma":"war_spear","insignia":"specialist_signature","pv":27},
		{"clase":0,"subclase":1,"nombre":"Guerrero","id":"barbaro","arma":"greatsword","insignia":"barbarian_signature","pv":27},
		{"clase":1,"subclase":0,"nombre":"Clérigo","id":"muro","arma":"mace_shield","insignia":"represalia","pv":30},
		{"clase":1,"subclase":1,"nombre":"Clérigo","id":"asedio","arma":"scepter_shield","insignia":"aura_asedio","pv":30},
		{"clase":2,"subclase":0,"nombre":"Pícaro","id":"duelista","arma":"shortsword_dagger","insignia":"parry","pv":24},
		{"clase":2,"subclase":1,"nombre":"Pícaro","id":"asesino","arma":"dual_daggers","insignia":"camuflaje","pv":24},
		{"clase":3,"subclase":0,"nombre":"Explorador","id":"domador","arma":"whip","insignia":"marca_rastreo","pv":22},
	]:
		await menu()
		await elegir(configuracion.clase,configuracion.subclase)
		var panel: SeleccionDeClase=current_scene._seleccion
		verificar(panel.visible and current_scene.scene_file_path==MENU,"Nueva partida espera elegir clase y subclase")
		verificar(panel.clases.item_count==CatalogoDeClases.CLASES.size() and panel.subclases.item_count==CatalogoDeClases.CLASES[configuracion.nombre].size(),"solo enumera las combinaciones jugables")
		verificar(root.get_visible_rect().encloses(current_scene.get_node("Inicio").get_global_rect()),"selección cabe dentro de la ventana")
		verificar(not panel.descripcion.text.is_empty(),"la subclase informa su arma y enfoque")
		panel.aceptar.pressed.emit()
		await scene_changed
		for i in 25:await physics_frame
		var jugador: CharacterBody3D=current_scene.get_node("Jugador")
		verificar(current_scene.scene_file_path==MUNDO and jugador.estilo_de_pelea.clase==configuracion.nombre and jugador.estilo_de_pelea.estilo==configuracion.id,"la elección entra en la aventura principal: "+configuracion.id)
		verificar(jugador.pv_actuales==configuracion.pv and jugador._arma_visible.id==configuracion.arma,"vida y arma equipadas corresponden a la subclase")
		var datos:=base.duplicate(true)
		jugador.configurar_duelo(datos)
		verificar((jugador.estilo_de_pelea.kit.insignia_automatica() and datos.player.abilities.is_empty()) if configuracion.id=="asedio" else datos.player.abilities[0].id==configuracion.insignia,"insignia corresponde a la subclase elegida")
		var m:=MotorDeCombate.new(preload("res://nucleo/combate/reglas_especialista.tres"),datos)
		verificar(m.probabilidad_acierto()>79,"Uscita supera 79 por ciento con el personaje del mundo")
		interfaz.inventario.abrir(jugador)
		verificar(interfaz.inventario.texto.text.contains(configuracion.nombre),"el inventario refleja la clase real")
		interfaz.inventario.hide()
		verificar(guardado.guardar(),"guardar la clase elegida en archivo aislado")
		var archivo_antes:=FileAccess.get_file_as_string(ruta)
		await menu()
		guardado.automatico=true
		await elegir(0,0)
		verificar(FileAccess.get_file_as_string(ruta)==archivo_antes,"abrir y cambiar la selección no reemplaza la partida")
		current_scene._seleccion.aceptar.pressed.emit()
		verificar(current_scene.get_node("Inicio/Columna/Confirmacion").visible,"si hay partida solicita confirmación después de elegir")
		current_scene.get_node("Inicio/Columna/Confirmacion/Cancelar").pressed.emit()
		verificar(FileAccess.get_file_as_string(ruta)==archivo_antes,"cancelar la confirmación conserva el archivo sin cambios")
		var almacenado:=JSON.parse_string(archivo_antes) as Dictionary
		var estado: Dictionary=almacenado.escenarios[MUNDO].Jugador.equipo_guerrero
		verificar(estado.clase==configuracion.nombre and estado.estilo==configuracion.id,"el archivo conserva clase y subclase, sin sustituir por selección cancelada")
		guardado.automatico=false
		guardado.reiniciar_progreso()
	for archivo in [ruta,ruta+".bak",ruta+".tmp"]:
		if FileAccess.file_exists(archivo):DirAccess.remove_absolute(archivo)
	print("INICIO_CLASES_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
