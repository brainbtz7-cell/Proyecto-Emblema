extends SceneTree
var controles:=0
var fallos:=0
var ciudad: Node3D
var guardado: Node
var ui: Node
class CargaAcotada extends RefCounted:
	var escena: PackedScene
	var falla:=false
	func iniciar() -> Error:return ERR_CANT_OPEN if falla else OK
	func estado() -> int:return ResourceLoader.THREAD_LOAD_FAILED if falla else ResourceLoader.THREAD_LOAD_LOADED
	func recoger() -> PackedScene:return escena if not falla else null
func _initialize() -> void:correr.call_deferred()
func cuadros(n:=6) -> void:
	for i in n:await process_frame
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("SALIDA_PROVISIONAL: ",texto," = ",ok)
func abrir() -> void:
	await create_timer(.25).timeout
	ciudad.encuentro_antico._hablar(ciudad.get_node("Jugador"));await cuadros();ui.dialogo._terminar_de_escribir();await cuadros()
func elegir(indice: int) -> void:
	if ui.dialogo._opciones.get_child_count()!=2:verificar(false,"dos opciones disponibles");return
	ui.dialogo._opciones.get_child(indice).pressed.emit();await cuadros(15)
func correr() -> void:
	guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://salida_de_prueba.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Prueba salida";guardado.primera_vision_completada=true;guardado.clase_inicial="Explorador";guardado.subclase_inicial="domador"
	ui=root.get_node("Interfaz");ui.establecer_en_menu_principal(false);Sonido.silencio=true
	ciudad=load("res://herramientas/dobles/origen_salida_acotado.tscn").instantiate();root.add_child(ciudad);current_scene=ciudad;await cuadros()
	var servicio: Node=ciudad.salida_de_prueba;var actor: Node3D=ciudad.get_node("Jugador")
	var originales: Dictionary=actor.a_diccionario();var progreso: Dictionary=ciudad.estado.a_diccionario().duplicate(true)
	verificar(servicio.disponible() and ciudad.estado.origen.paso=="cueva","opción disponible al terminar el encargo actual")
	var carga:=CargaAcotada.new();carga.escena=load("res://herramientas/dobles/destino_salida_acotado.tscn")
	servicio.crear_preparacion=func(destino: String)->RefCounted:verificar(destino=="res://mundo/salbruma/salbruma.tscn","solicitud dirigida a Salbruma");return carga
	verificar(guardado.guardar(),"punto original guardado con el sistema real")
	var antes: Dictionary=guardado._datos.duplicate(true)
	await abrir()
	verificar(ui.dialogo.abierto and ui.dialogo._opciones.get_child(0).text=="Continuar a Salbruma (prueba)","Antico ofrece la salida de prueba de forma explícita")
	verificar(ui.dialogo._texto.text.contains("pendientes") and ui.dialogo._texto.text.contains("\n\n"),"aviso distingue la prueba del avance narrativo")
	await elegir(1)
	verificar(current_scene==ciudad and not servicio.ocupado and not ciudad.conversando and not ui.en_secuencia,"cancelar devuelve el control en Kharzun")
	verificar(guardado._datos==antes and guardado.origen_kharzun,"cancelar no altera el guardado ni el destino")
	carga.falla=true;await abrir();await elegir(0)
	verificar(current_scene==ciudad and guardado._datos==antes and guardado.origen_kharzun and not ui.en_secuencia,"fallo de carga no mueve ni cambia la partida")
	carga.falla=false
	var ruta: String=guardado.ruta;guardado.ruta="user://carpeta_inexistente/salida.json"
	verificar(not guardado.guardar_salida_provisional_del_origen(originales),"se detecta fallo de escritura")
	verificar(guardado._datos==antes and guardado.origen_kharzun and ciudad.estado.a_diccionario()==progreso,"fallo de escritura revierte datos y conserva misión pendiente")
	guardado.ruta=ruta
	guardado._datos.escenarios["res://mundo/salbruma/salbruma.tscn"]={"Jugador":{"nivel":4}}
	var protegidos: Dictionary=guardado._datos.duplicate(true)
	verificar(not guardado.guardar_salida_provisional_del_origen(originales) and guardado._datos==protegidos,"no sobrescribe un progreso previo en Salbruma")
	guardado._datos=antes.duplicate(true)
	ciudad.estado.origen.paso="armamento"
	verificar(not guardado.guardar_salida_provisional_del_origen(originales),"no permite saltar desde fases anteriores")
	ciudad.estado.origen.paso="cueva"
	await abrir();await elegir(0)
	for i in 40:await process_frame
	verificar(current_scene!=null and current_scene.scene_file_path=="res://mundo/salbruma/salbruma.tscn","confirmar ejecuta el cambio de escena")
	verificar(not guardado.origen_kharzun and guardado.escena_de_entrada()=="res://mundo/salbruma/salbruma.tscn","Continuar apunta al Acto 1")
	var conservado: Dictionary=guardado._datos.escenarios["res://mundo/kharzun/kharzun.tscn"].ProgresoDelOrigen
	verificar(conservado.paso=="cueva" and conservado.hitos.has("encargo_antico") and not conservado.hitos.has("huida"),"cueva y huida no se marcan completadas")
	var llegada: Node3D=current_scene.get_node("Jugador")
	verificar(llegada.position.is_equal_approx(Vector3(-35,.05,33)) and not llegada.recibidos.has("posicion"),"destino usa su entrada de Bajíos sin coordenadas de Kharzun")
	var esperado:=originales.duplicate(true);esperado.erase("posicion")
	verificar(JSON.parse_string(JSON.stringify(llegada.recibidos))==JSON.parse_string(JSON.stringify(esperado)),"clase, equipo, EXP, salud, bolsa, llaves y monedas llegan intactos")
	verificar(not ui.en_secuencia and not ui.has_node("EsperaSalidaDePrueba"),"traslado libera la interfaz y retira la espera")
	var escena:=current_scene;current_scene=null;escena.queue_free();await cuadros()
	print("SALIDA_PROVISIONAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
