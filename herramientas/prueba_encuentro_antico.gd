extends SceneTree
## Interacción real y guardado; solo sustituye capital/modelo por un alojamiento mínimo.
var controles:=0
var fallos:=0
var ciudad: Node3D
var ui: Node
var guardado: Node
func _initialize() -> void:correr.call_deferred()
func cuadros(n:=3) -> void:
	for i in n:await process_frame
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("ANTICO: ",texto," = ",ok)
func cambiar_fase(paso: String) -> void:
	var datos: Dictionary=ciudad.estado.a_diccionario();datos.paso=paso;ciudad.estado.desde_diccionario(datos)
func siguiente() -> void:
	ui.dialogo._terminar_de_escribir();ui.dialogo._seguir_dialogo();await cuadros()
func abrir() -> void:
	await create_timer(.4).timeout
	ciudad.encuentro_antico._hablar(ciudad.get_node("Jugador"));await cuadros()
func ofrecer(con_reconocimiento:=false) -> void:
	if con_reconocimiento:
		for texto: String in ciudad.ajustes_antico.reconocimiento:await siguiente()
	for texto: String in ciudad.ajustes_antico.encargo:await siguiente()
	ui.dialogo._terminar_de_escribir();await cuadros()
func elegir(indice: int) -> void:
	if ui.dialogo._opciones.get_child_count()!=2:
		verificar(false,"dos respuestas disponibles");return
	ui.dialogo._opciones.get_child(indice).pressed.emit();await cuadros()
func correr() -> void:
	ui=root.get_node("Interfaz");guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://antico.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Émil";guardado.primera_vision_completada=true;Sonido.silencio=true
	var recurso:=load("res://herramientas/dobles/kharzun_antico_acotado.tscn") as PackedScene
	verificar(recurso!=null,"alojamiento acotado disponible")
	if recurso==null:print("ANTICO_FINAL controles=",controles," fallos=1");quit(1);return
	ciudad=recurso.instantiate();root.add_child(ciudad);current_scene=ciudad;await cuadros()
	verificar(not ciudad.encuentro_antico.puesto.visible and not ciudad.encuentro_antico.puesto.zona.disponible,"Antico no interrumpe habitación, forja o pruebas")
	verificar(not ciudad.estado.aplicar("marca_reconocida") and not ciudad.estado.aplicar("encargo_antico"),"no se adelanta el encuentro al origen")
	cambiar_fase("segunda_vision")
	verificar(not ciudad.encuentro_antico.puesto.visible,"segunda visión debe terminar antes del encuentro")
	cambiar_fase("mision_antico")
	verificar(ciudad.encuentro_antico.puesto.visible and ciudad.encuentro_antico.puesto.zona.disponible,"terminar la visión habilita al consejero")
	verificar(ciudad.estado.objetivo()==ciudad.ajustes_antico.objetivo_consejero and ciudad.estado.objetivo().contains("Antico"),"objetivo indica persona y lugar")
	verificar(not ciudad.estado.aplicar("encargo_antico"),"encargo requiere reconocimiento previo")
	var texto: String=" ".join(ciudad.ajustes_antico.reconocimiento)+" "+" ".join(ciudad.ajustes_antico.encargo)+" "+ciudad.ajustes_antico.propuesta+" "+ciudad.ajustes_antico.recordatorio
	verificar(not texto.to_lower().contains("trampa") and not texto.to_lower().contains("falsa") and not texto.contains("El Marcado") and texto.contains("patrulla") and texto.contains("solo"),"diálogo conserva patrulla y soledad sin revelar el engaño")
	verificar(guardado.guardar(),"checkpoint inicial real")
	await abrir()
	verificar(ciudad.encuentro_antico.en_dialogo and ciudad.conversando and ui.en_secuencia,"conversación bloquea movimiento y otras interacciones")
	var primera: String=ui.dialogo._texto.text;ciudad.encuentro_antico._hablar(ciudad.get_node("Jugador"))
	verificar(ui.dialogo._texto.text==primera and not ciudad.estado.origen.hitos.has("marca_reconocida"),"doble interacción no salta líneas ni confirma antes de leer")
	await ofrecer(true)
	verificar(ciudad.estado.origen.hitos.has("marca_reconocida"),"reconocimiento confirmado después de leerlo")
	var archivo: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(guardado.ruta))
	verificar(archivo.escenarios[ciudad.scene_file_path].ProgresoDelOrigen.hitos.has("marca_reconocida"),"reconocimiento escrito en la partida")
	await elegir(1)
	verificar(ciudad.estado.origen.paso=="mision_antico" and not ciudad.estado.origen.hitos.has("encargo_antico"),"prepararse conserva el encargo sin aceptar")
	verificar(not ui.en_secuencia and not ciudad.conversando and not ui.dialogo.abierto,"aplazar devuelve el control completo")
	verificar(guardado.cargar(),"recarga real tras aplazar")
	await scene_changed;ciudad=current_scene;await cuadros()
	verificar(ciudad.estado.origen.paso=="mision_antico" and ciudad.estado.origen.hitos.has("marca_reconocida"),"recargar conserva el reconocimiento y la oferta pendiente")
	await abrir()
	verificar(ui.dialogo._texto.text==ciudad.ajustes_antico.encargo[0],"no repite la presentación ya escuchada")
	await ofrecer()
	var ruta: String=guardado.ruta;guardado.ruta="user://ausente/antico.json";await elegir(0);guardado.ruta=ruta
	verificar(ciudad.estado.origen.paso=="mision_antico" and not ciudad.estado.origen.hitos.has("encargo_antico"),"fallo de escritura no confirma la misión")
	verificar(not ui.en_secuencia and not ciudad.conversando,"fallo de guardado no bloquea la aventura")
	var encargos: Dictionary=root.get_node("Encargos").a_diccionario().duplicate(true)
	await abrir();await ofrecer();await elegir(0)
	verificar(ciudad.estado.origen.paso=="cueva" and ciudad.estado.origen.hitos.has("encargo_antico"),"aceptar confirma la búsqueda y avanza una sola fase")
	verificar(not ciudad.confirmar_accion("encargo_antico") and not ciudad.confirmar_accion("marca_reconocida"),"interacciones repetidas no duplican hitos")
	verificar(root.get_node("Encargos").a_diccionario()==encargos,"misión privada no altera encargos ni entrega premios del pueblo")
	verificar(ciudad.estado.objetivo().contains("patrulla") and ciudad.estado.objetivo().contains("brújula"),"búsqueda concreta y guía al acceso construido explícitas")
	verificar(ciudad.encuentro_antico.puesto.zona.disponible and not ciudad.encuentro_antico.puesto.rotulo.text.begins_with("!"),"recordatorio disponible sin símbolo de encargo nuevo")
	verificar(guardado.cargar(),"recarga real tras aceptar")
	await scene_changed;ciudad=current_scene;await cuadros()
	verificar(ciudad.estado.origen.paso=="cueva" and ciudad.estado.origen.hitos.has_all(["marca_reconocida","encargo_antico"]),"recargar conserva misión y reconocimiento")
	var antes:=FileAccess.get_file_as_string(guardado.ruta)
	await abrir()
	verificar(ui.dialogo._texto.text==ciudad.ajustes_antico.recordatorio,"Antico recuerda la misión activa")
	await siguiente()
	verificar(FileAccess.get_file_as_string(guardado.ruta)==antes and ciudad.estado.origen.paso=="cueva","recordatorio no escribe ni avanza el arco")
	await abrir();ciudad.free();current_scene=null;await cuadros(8)
	verificar(not ui.en_secuencia and not ui.dialogo.abierto,"salir de la escena durante el diálogo libera la interfaz")
	verificar(not guardado.voz_reconocida,"Antico no revela el nombre de La Voz")
	print("ANTICO_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
