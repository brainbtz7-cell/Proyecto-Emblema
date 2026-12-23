extends SceneTree
const PROGRESO = preload("res://mundo/kharzun/progreso_del_origen.gd")
var controles := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool, detalle: String) -> void:
	controles += 1
	if not valor:fallos += 1
	print("KHARZUN_PROGRESO: ",detalle," = ",valor)
func correr() -> void:
	var origen := PROGRESO.new()
	verificar(origen.desde_diccionario({}) and not origen.activo(),"partida anterior no inicia ni fuerza el prólogo")
	verificar(not origen.completar("armamento"),"una partida anterior no avanza por una señal tardía")
	origen.iniciar()
	verificar(origen.activo() and origen.paso == "armamento","nueva continuidad comienza después de la primera visión")
	verificar(not origen.completar("coliseo"),"no se saltea la preparación del armamento")
	verificar(origen.registrar_hito("prueba:unica") and not origen.registrar_hito("prueba:unica"),"una señal repetida no duplica un hito")
	var punto := origen.a_diccionario()
	punto.hitos["externo"] = true
	verificar(not origen.hitos.has("externo"),"la instantánea no comparte hitos mutables")
	verificar(origen.completar("armamento") and not origen.completar("armamento"),"doble confirmación no saltea el coliseo")
	var recuperado := PROGRESO.new()
	verificar(recuperado.desde_diccionario(JSON.parse_string(JSON.stringify(origen.a_diccionario()))) and recuperado.paso == "coliseo","recupera el punto mediante el formato real JSON")
	var anterior := recuperado.a_diccionario()
	var danado := anterior.duplicate(true);danado.paso = "fase_inexistente"
	verificar(not recuperado.desde_diccionario(danado) and recuperado.a_diccionario() == anterior,"dato inválido conserva el último punto válido")
	danado = anterior.duplicate(true);danado.hitos = {"invalido":false}
	verificar(not recuperado.desde_diccionario(danado) and recuperado.a_diccionario() == anterior,"hitos inválidos no aplican una restauración parcial")
	for paso: String in PROGRESO.PASOS:
		if paso == "armamento" or paso == "completado":continue
		verificar(recuperado.completar(paso),"continuidad canónica: "+paso)
	verificar(not recuperado.activo() and recuperado.paso == "completado" and not recuperado.completar("completado"),"el prólogo terminado no se repite ni avanza fuera del arco")
	print("KHARZUN_PROGRESO_FINAL controles=",controles," fallos=",fallos)
	quit(fallos)
