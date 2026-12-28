extends SceneTree
## Recorre los diálogos en su escena y comprueba su relación con los encargos.
const LOMOS := preload("res://encargos/puerto_junco_pescador_lomos.tres")
const DUDAS := preload("res://encargos/puerto_albor_dudas_razonables.tres")
const ROSTRO := preload("res://encargos/puerto_albor_rostro_del_engano.tres")
var interfaz: Node
var total := 0
var fallos := 0


func _initialize() -> void:
	correr.call_deferred()


func verificar(valor: bool, detalle: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("VOCES: ", detalle, " = ", valor)


func avanzar() -> void:
	interfaz.dialogo._terminar_de_escribir()
	interfaz.dialogo._seguir_dialogo()
	await create_timer(.24).timeout


func texto() -> String:
	return interfaz.dialogo._texto.text


func correr() -> void:
	Sonido.silencio = true
	interfaz = root.get_node("Interfaz")
	interfaz.establecer_en_menu_principal(false)
	var guardado := root.get_node("Guardado")
	var encargos := root.get_node("Encargos")
	guardado.automatico = false
	guardado.ruta = "user://prueba_voces_puertos.json"
	guardado.voz_reconocida = false
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	var mundo := current_scene
	var bardo := mundo.get_node("Bardo")
	var actor := mundo.get_node("Jugador")
	var apariciones := bardo.get_node("Apariciones")
	for i in 120:
		if apariciones.preparada and mundo.get_node("Albor").preparada:break
		await physics_frame
	if not apariciones.preparada or not mundo.get_node("Albor").preparada:
		push_error("Los puertos no se prepararon para la revisión.")
		quit(1)
		return

	var pescador := mundo.get_node("Pescador")
	verificar(pescador.get_node("Globo").visible,"Pescador muestra aviso antes de orientar")
	pescador.get_node("Interactuable").usar(actor)
	verificar(not pescador.get_node("Globo").visible,"Pescador pierde el aviso al comenzar la charla")
	verificar("tablón" in texto() and not encargos.iniciada(LOMOS), "Pescador orienta al tablón sin aceptar el encargo")
	await avanzar()
	var leido: Dictionary=pescador.a_diccionario()
	pescador.desde_diccionario({})
	verificar(pescador.get_node("Globo").visible,"un jugador que no habló conserva el aviso")
	pescador.desde_diccionario(leido)
	verificar(not pescador.get_node("Globo").visible and pescador.get_node("Interactuable").disponible,"recargar no devuelve el aviso, permite hablar de nuevo")
	apariciones._saludar()
	verificar(texto().begins_with("Bonjour") and "Au revoir" in texto(), "Bardo saluda y se despide en Junco")
	await avanzar()
	var barquero := mundo.get_node("Barquero")
	barquero.get_node("Interactuable").usar(actor)
	verificar("la orilla está húmeda" in texto() and barquero._encargo_actual() == null, "El barquero tiene una charla sin encargo")
	await avanzar()

	encargos.desde_diccionario({"encargos": [{"id": str(LOMOS.id), "estado": encargos.Estado.COMPLETADO, "avance": LOMOS.cantidad}]})
	apariciones.desde_diccionario({"saludo_junco": true})
	verificar(apariciones.momento == apariciones.Momento.BOSQUE, "El bosque conserva el requisito de la primera entrega")
	await process_frame
	apariciones.conversar()
	verificar(texto().begins_with("Voilà"), "Primera charla del bosque")
	await avanzar()
	apariciones.conversar()
	verificar("À bientôt" in texto() and not bardo.unido and not guardado.voz_reconocida, "Segundo saludo del bosque sin adelantar la revelación")
	await avanzar()

	var intriga := mundo.get_node("IntrigaAlbor")
	encargos.desde_diccionario({"encargos": [{"id": str(DUDAS.id), "estado": encargos.Estado.ACTIVO, "avance": 0}]})
	var testimonios := {}
	for i in 3:
		intriga._conversaciones[i].usar(actor)
		testimonios[texto()] = true
		await avanzar()
	verificar(testimonios.size() == 3 and encargos.estado_de(DUDAS) == encargos.Estado.CUMPLIDO,
		"Tres voces distintas completan los mismos tres testimonios")

	encargos.desde_diccionario({"encargos": [
		{"id": str(ROSTRO.id), "estado": encargos.Estado.COMPLETADO, "avance": ROSTRO.cantidad},
		{"id": "la_voz_misterios_de_la_montana", "estado": encargos.Estado.ACTIVO, "avance": 0},
	]})
	var pescadora := mundo.get_node("Pescadora")
	verificar("todavía le debo un café" in pescadora.reaccion_actual(), "El desenlace cambia lo que dice la pescadora")
	verificar(pescadora.get_node("Globo").visible,"una reacción nueva sí avisa")
	pescadora.get_node("Interactuable").usar(actor)
	verificar(not pescadora.get_node("Globo").visible,"la reacción leída pierde el aviso")
	await avanzar()
	bardo.get_node("Interactuable").usar(actor)
	verificar("Mon ami" in texto() and "Tableta" in texto() and "Marca" in texto() and not guardado.voz_reconocida,
		"En Praderas se conservan el sueño, la Tableta y el reconocimiento de la Marca")
	interfaz.dialogo._terminar_de_escribir()
	await process_frame
	var opciones: Node = interfaz.dialogo.get_node("Caja/Columna/Opciones")
	if opciones.get_child_count() < 2:
		push_error("No aparecieron las opciones de compañía.")
		quit(1)
		return
	opciones.get_child(0).pressed.emit()
	await process_frame
	verificar("Merci" in texto() and "La Voz" in texto(), "Aceptar la compañía revela el nombre en el diálogo")
	await avanzar()
	verificar(bardo.unido and guardado.voz_reconocida and not bardo.bonos_de_cancion().is_empty(),
		"Compañía, canción y revelación siguen vinculadas a la elección")
	print("VOCES_PUERTOS_FINAL controles=", total, " fallos=", fallos)
	quit(1 if fallos else 0)
