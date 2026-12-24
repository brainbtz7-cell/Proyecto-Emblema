extends SceneTree
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("ESPERA_ESCENA: ",texto," = ",ok)
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	var espera: Control=load("res://interfaz/menu/espera_de_escena.gd").new();root.add_child(espera);await espera.mostrar("Salbruma")
	verificar(espera.visible and espera.z_index>110,"carga queda visible sobre el negro posterior a la visión")
	verificar(espera.titulo.text.contains("Salbruma") and espera.detalle.text.contains("primera carga"),"destino y espera explícitos")
	espera.entrando();verificar(espera.titulo.text.begins_with("Entrando"),"se distingue preparación de entrada real")
	var cuadrado:=PackedVector2Array([Vector2.ZERO,Vector2(5,0),Vector2(5,5),Vector2(0,5),Vector2.ZERO])
	var triangulador: Script=load("res://interfaz/brujula_de_exploracion.gd")
	var triangulos: Array=triangulador.triangulos_validos(cuadrado)
	verificar(triangulos.size()==2,"minimapa triangula contorno cerrado con vértice repetido")
	verificar(triangulador.triangulos_validos(PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])).is_empty(),"minimapa descarta recorte sin área")
	verificar(triangulador.triangulos_validos(PackedVector2Array([Vector2(NAN,0),Vector2.ONE,Vector2.UP])).is_empty(),"minimapa descarta puntos inválidos")
	espera.free();for i in 5:await process_frame
	print("ESPERA_ESCENA_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
