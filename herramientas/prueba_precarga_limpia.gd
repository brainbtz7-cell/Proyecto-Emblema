extends SceneTree
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("PRECARGA_LIMPIA: ",texto," = ",ok)
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	var nodos:=root.get_child_count()
	var preparacion: RefCounted=load("res://interfaz/menu/preparacion_de_escena.gd").new("res://mundo/kharzun/kharzun.tscn")
	verificar(preparacion.iniciar()==OK,"precarga real iniciada")
	verificar(preparacion.iniciar()==OK,"repetir la solicitud no duplica el trabajador")
	var limite:=Time.get_ticks_msec()+60000
	while preparacion.estado()==ResourceLoader.THREAD_LOAD_IN_PROGRESS and Time.get_ticks_msec()<limite:await process_frame
	var recurso: PackedScene=preparacion.recoger()
	verificar(recurso!=null and preparacion.estado()==ResourceLoader.THREAD_LOAD_LOADED,"escena real disponible")
	verificar(recurso==preparacion.recoger() and preparacion.progreso()==1.0,"recogida estable y finalización real")
	verificar(root.get_child_count()==nodos,"trabajador no instancia el mundo")
	recurso=null;preparacion=null
	preparacion=load("res://interfaz/menu/preparacion_de_escena.gd").new("res://mundo/kharzun/kharzun.tscn");preparacion.iniciar();preparacion=null
	for i in 10:await process_frame
	verificar(root.get_child_count()==nodos,"cancelar una precarga termina su trabajador sin añadir nodos")
	print("PRECARGA_LIMPIA_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
