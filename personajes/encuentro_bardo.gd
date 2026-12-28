extends CharacterBody3D
## Encuentro de compañía; las apariciones ambientales opcionales usan la misma identidad.
@export var nombre := "Bardo viajero"
@export var mostrar_nombre := true
## La oferta de compañía corresponde al viaje posterior al desenlace de Albor.
@export var encargo_requerido: Encargo
## Texto de prueba basado en el sueño y reconocimiento de la Marca definidos.
@export_multiline var presentacion := "Mon ami, soñé con una Tableta. La vi desde este mismo lugar. Mirá que suelo perderme hasta siguiendo una línea recta, pero acá llegué sin dudar. Y ahora que veo tu Marca... ¿Me dejás acompañarte?"
## Primera explicación del nombre; solo se escucha al aceptar su compañía.
@export_multiline var explicacion_de_la_voz := "Merci. Y ahora, algo que te digo en serio. A esa presencia que te guía la llamamos La Voz."
## Nombres descriptivos y cifras revisables; no ocupa una habilidad del Guerrero.
@export var canciones: CancionesDelBardo = preload("res://nucleo/canciones_bardo_prueba.tres")
var unido := false
var cancion: StringName = &"iniciativa"
var seguimiento:=preload("res://personajes/seguimiento_de_personaje.gd").new()
var apariciones: Node
@onready var _zona: Interactuable = $Interactuable

func _ready() -> void:
	add_to_group(&"persistentes")
	add_to_group(&"acompanantes")
	add_to_group(&"personajes_con_nombre")
	_zona.usado.connect(_conversar)
	Encargos.cambiado.connect(_actualizar)
	_actualizar()

func _actualizar() -> void:
	visible = not unido and (encargo_requerido==null or Encargos.iniciada(encargo_requerido))
	_zona.disponible = visible and not unido
	_zona.accion = "Hablar · "+nombre
	if apariciones != null:apariciones._actualizar_momento()

func _conversar(_quien: Node3D) -> void:
	if Interfaz.ocupada():return
	if apariciones != null and apariciones.preparada and apariciones.momento != apariciones.Momento.DEFINITIVO:
		await apariciones.conversar()
		return
	if unido:
		return
	else:
		var opcion: int = await Interfaz.dialogo.preguntar(nombre,presentacion,["Acompañame","Ahora no"],1)
		if opcion==0:
			await Interfaz.dialogo.decir(nombre,explicacion_de_la_voz,true)
			unido = true;Guardado.voz_reconocida=true
			Interfaz.dialogo.cerrar()
			Interfaz.mostrar_aviso_contextual("Compañero incorporado","El Bardo te acompaña. Cambiá su canción desde Tab → Compañeros.")
			Guardado.solicitar_guardado()
	Interfaz.dialogo.cerrar()
	_actualizar()

func bonos_de_cancion() -> Dictionary:
	return canciones.bonos_de(cancion) if unido else {}

func equipar_cancion(id: StringName) -> bool:
	if not unido or id not in [&"iniciativa",&"ataque"] or Interfaz.combate.visible or Interfaz.en_secuencia or Interfaz.en_travesia: return false
	cancion = id
	_actualizar()
	Guardado.solicitar_guardado()
	return true

func _physics_process(delta: float) -> void:
	if unido:
		var jugador:=get_tree().get_first_node_in_group("protagonista") as CharacterBody3D
		var mostrar:=jugador!=null and visible_como_companero(jugador.global_position) and not Interfaz.combate.visible and not Interfaz.en_travesia
		visible=mostrar
		_zona.disponible=false
		if mostrar:seguimiento.avanzar(self,jugador,delta)
		else:seguimiento.detener(self)
		return
	if apariciones != null:apariciones.conducir(delta)

## El mismo actor vuelve a reunirse: no se crean copias del Bardo.
func visible_como_companero(p: Vector3) -> bool:
	var mundo:=get_parent()
	for ruta: String in ["Junco","Albor"]:
		var pueblo:=mundo.get_node_or_null(ruta)
		if pueblo!=null and pueblo.contiene(p):return true
	var ciudad:=mundo.get_node_or_null("Riscabruna")
	if ciudad!=null:
		for distrito: Node3D in ciudad.etapas:
			if distrito.contiene(p):return true
	return TrazadoSalbruma.nombre_en(Vector2(p.x,p.z))=="Praderas de Piedra"

func reunir_tras_viaje(_jugador_actual: Node3D) -> void:
	if unido:
		velocity = Vector3.ZERO
		seguimiento.detener(self)
		_actualizar()

func a_diccionario() -> Dictionary:
	var datos := {"unido":unido,"posicion":[position.x,position.y,position.z],"cancion":String(cancion)}
	if apariciones != null:datos["apariciones"] = apariciones.a_diccionario()
	return datos

func desde_diccionario(datos: Dictionary) -> void:
	unido = datos.get("unido",false) is bool and datos.get("unido",false)
	var elegida: Variant = datos.get("cancion","iniciativa")
	cancion = StringName(elegida) if elegida is String and elegida in ["iniciativa","ataque"] else &"iniciativa"
	var p: Variant = datos.get("posicion",[])
	if p is Array and p.size()==3 and p.all(func(v: Variant) -> bool:return (v is int or v is float) and is_finite(float(v))):position = Vector3(p[0],p[1],p[2])
	if apariciones != null:
		var previas: Variant = datos.get("apariciones")
		if not previas is Dictionary:
			previas = {"saludo_junco":unido or Encargos.iniciada(preload("res://encargos/puerto_junco_pescador_lomos.tres"))}
		apariciones.desde_diccionario(previas)
	_actualizar()
