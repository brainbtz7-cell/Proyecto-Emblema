extends SceneTree
## Comprueba el reloj con tiempo simulado y una escena mínima, sin cargar la aventura.
class Registro extends Node:
	var valor := 7
	func a_diccionario() -> Dictionary:return {"valor":valor}

var controles := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles+=1
	if not valor:fallos+=1
	print("AUTOGUARDADO: ",texto," = ",valor)
func leer_valor(g: Node) -> int:
	var datos: Dictionary=g._leer(g.ruta)
	return int(datos.escenarios[""]["Jugador"].valor) if not datos.is_empty() else -1
func correr() -> void:
	var g:=root.get_node("Guardado")
	g.set_process(false)
	g.automatico=false
	g.reiniciar_progreso()
	g.ruta="user://prueba_intervalo_%d/partida.json"%OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(g.ruta.get_base_dir())
	var escena:=Node.new()
	var registro:=Registro.new()
	registro.name="Jugador"
	escena.add_child(registro)
	root.add_child(escena)
	current_scene=escena
	registro.add_to_group("persistentes")
	verificar(is_equal_approx(g.intervalo_autoguardado,120.0),"intervalo inicial de dos minutos")
	g.automatico=true
	for i in 20:g.solicitar_guardado()
	await process_frame
	verificar(not g.hay_partida(),"muchos eventos no escriben inmediatamente")
	g._process(119.9)
	verificar(not g.hay_partida(),"no guarda antes de dos minutos")
	g._process(.2)
	verificar(g.hay_partida() and leer_valor(g)==7,"el intervalo guarda los datos actuales")
	registro.valor=9
	g.solicitar_guardado()
	g._process(119.8)
	verificar(leer_valor(g)==7,"cambios posteriores esperan el siguiente intervalo")
	g._process(.3)
	verificar(leer_valor(g)==9,"segundo intervalo guarda sin perder cambios")
	registro.valor=11
	g._process(110)
	verificar(g.guardar() and leer_valor(g)==11 and is_zero_approx(g._tiempo_desde_guardado),"guardado manual inmediato y reinicia el reloj")
	registro.valor=13
	g._process(119.9)
	verificar(leer_valor(g)==11,"el manual evita otro autoguardado enseguida")
	g._process(.2)
	verificar(leer_valor(g)==13,"también guarda posición/estado sin una señal nueva")
	current_scene=null
	g._process(1000)
	verificar(is_zero_approx(g._tiempo_desde_guardado),"no cuenta tiempo en el menú sin aventura")
	current_scene=escena
	g.automatico=false
	g._process(120)
	verificar(is_zero_approx(g._tiempo_desde_guardado),"las herramientas sin autoguardado no cuentan tiempo")
	g.automatico=true
	g._bloqueado=true
	g._process(120)
	verificar(is_zero_approx(g._tiempo_desde_guardado),"un archivo bloqueado no se sobrescribe automáticamente")
	g._bloqueado=false
	registro.valor=17
	g._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	verificar(leer_valor(g)==17,"suspender la aplicación conserva el guardado de seguridad")
	var ruta: String=g.ruta
	g.ruta="user://carpeta_inexistente_%d/partida.json"%OS.get_process_id()
	var errores: Array[bool]=[]
	g.resultado.connect(func(correcto: bool,_texto: String) -> void:if not correcto:errores.append(false))
	g._process(120)
	g._process(.1)
	verificar(errores.size()==1 and g._tiempo_desde_guardado<1,"un fallo de disco no reintenta en cada cuadro")
	g.automatico=false
	for archivo in [ruta,ruta+".bak",ruta+".tmp"]:
		if FileAccess.file_exists(archivo):DirAccess.remove_absolute(archivo)
	current_scene=null
	escena.queue_free()
	await process_frame
	print("AUTOGUARDADO_FINAL controles=",controles," fallos=",fallos)
	quit(fallos)
