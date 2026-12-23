extends SceneTree
var controles:=0
var fallos:=0
var ui: Node
var guardado: Node
func _initialize() -> void:correr.call_deferred()
func cuadros(n:=3) -> void:
	for i in n:await process_frame
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("IDENTIDAD_VOZ: ",texto," = ",ok)
func escribir(datos: Dictionary) -> void:
	var archivo:=FileAccess.open(guardado.ruta,FileAccess.WRITE)
	archivo.store_string(JSON.stringify(datos));archivo.close()
func encabezado(pagina: Control,i: int) -> String:
	return pagina._dialogos[i].caja.get_child(0).get_child(0).text
func elegir(bardo: CharacterBody3D,indice: int) -> void:
	await create_timer(.4).timeout; bardo._conversar(null);await cuadros()
	ui.dialogo._terminar_de_escribir();await cuadros()
	verificar(ui.dialogo._opciones.get_child_count()==2,"oferta de compañía disponible")
	if ui.dialogo._opciones.get_child_count()==2:ui.dialogo._opciones.get_child(indice).pressed.emit()
	await cuadros()
func correr() -> void:
	ui=root.get_node("Interfaz");guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://identidad_voz.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Émil";Sonido.silencio=true
	var identidad:=load("res://nucleo/conocimiento_de_la_voz.gd")
	verificar(not identidad.conocida() and identidad.nombre_visible()=="Voz en la cueva","nueva partida desconoce el nombre")
	var pagina: Control=load("res://interfaz/narrativa/pagina_de_vinetas.gd").new();root.add_child(pagina)
	pagina.cargar_pagina("primera");await cuadros()
	verificar(encabezado(pagina,0)=="Voz en la cueva" and encabezado(pagina,2)=="Voz en la cueva" and encabezado(pagina,4)=="Voz en la cueva","tres llamadas con Voz en la cueva desde la primera")
	for tipo: String in ["despertar","segunda"]:
		pagina.cargar_pagina(tipo);await cuadros()
		verificar(encabezado(pagina,0)=="Voz en la cueva","nombre reservado en "+tipo)
	ui.dialogo._mostrar("La Voz","La Voz te guía.")
	verificar(ui.dialogo._nombre.text=="Voz en la cueva" and not ui.dialogo._texto.text.contains("La Voz"),"diálogo y prosa no adelantan el nombre")
	verificar(ui.dialogo._caja.theme_type_variation==&"PanelDialogoDeLaVoz" and ui.dialogo._banda.text=="Solo vos escuchás esta voz","identidad interna y carácter privado conservados")
	ui.dialogo.cerrar()
	var encargo:=Encargo.new();encargo.de_la_voz=true
	verificar(root.get_node("Encargos").region_de(encargo)=="Voz en la cueva","diario no adelanta el nombre")
	var bardo: CharacterBody3D=load("res://personajes/encuentro_bardo.gd").new()
	var zona: Area3D=load("res://nucleo/interactuable.gd").new();zona.name="Interactuable";bardo.add_child(zona);root.add_child(bardo);bardo.set_physics_process(false)
	await elegir(bardo,1)
	verificar(not bardo.unido and not guardado.voz_reconocida,"rechazar compañía no revela el nombre")
	await elegir(bardo,0)
	verificar(not bardo.unido and not guardado.voz_reconocida and ui.dialogo._texto.text.contains("La Voz"),"el Bardo explica el nombre antes de confirmar la incorporación")
	ui.dialogo._terminar_de_escribir();ui.dialogo._seguir_dialogo();await cuadros()
	verificar(bardo.unido and guardado.voz_reconocida,"compañía aceptada revela el nombre")
	ui.dialogo._mostrar("La Voz","La Voz te guía.")
	verificar(ui.dialogo._nombre.text=="La Voz" and ui.dialogo._texto.text=="La Voz te guía.","diálogos posteriores usan el nombre conocido");ui.dialogo.cerrar()
	verificar(root.get_node("Encargos").region_de(encargo)=="La Voz","diario posterior usa el nombre conocido")
	verificar(guardado.guardar_inicio(),"conocimiento guardado con la identidad")
	guardado.voz_reconocida=false
	verificar(guardado.cargar() and guardado.voz_reconocida,"recarga conserva la revelación")
	var ruta: String=guardado.ruta;guardado.ruta="user://ausente/partida.json"
	verificar(not guardado.iniciar_nueva_partida("Guerrero","especialista","Otro") and guardado.voz_reconocida,"fallo de nueva partida restaura el conocimiento")
	guardado.ruta=ruta
	verificar(guardado.iniciar_nueva_partida("Guerrero","especialista","Otro") and not guardado.voz_reconocida,"nueva partida válida reinicia el misterio")
	var antiguos:={"version":1,"fecha":"prueba","escenarios":{"res://mundo/salbruma.tscn":{"Bardo":{"unido":true,"cancion":"iniciativa"}}},"sistemas":{"encargos":{},"fauna_anomala":{}}}
	escribir(antiguos)
	verificar(guardado.cargar() and guardado.voz_reconocida,"partida anterior con Bardo conserva el nombre conocido")
	antiguos.escenarios.clear();escribir(antiguos)
	verificar(guardado.cargar() and not guardado.voz_reconocida,"partida anterior sin Bardo conserva el misterio")
	antiguos.sistemas["relato"]={"voz_reconocida":"incorrecto"};escribir(antiguos)
	verificar(guardado._leer(guardado.ruta).is_empty(),"dato narrativo inválido rechazado")
	pagina.free();bardo.free();ui.dialogo.cerrar();await cuadros(10)
	print("IDENTIDAD_VOZ_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
