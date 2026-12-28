extends StaticBody3D
## Conserva entrenamiento y préstamo; su representación visual es intercambiable.
@export var nombre := "Instructor del Guerrero"
@export var mostrar_nombre := true
## Reparto provisional autorizado: albatros de chaleco mostaza ya aprobado.
@export var modelo_visual: PackedScene = preload("res://personajes/modelos/habitantes/animados/instructor_albatros.tscn")

func _ready() -> void:
	if modelo_visual != null:$Modelo.add_child(modelo_visual.instantiate())
	add_to_group(&"instructores_de_estilos")
	add_to_group(&"personajes_con_nombre")
	$Interactuable.usado.connect(_hablar)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var altura := Suelo.altura_en(self, global_position.x, global_position.z, [get_rid()])
	if not is_nan(altura):
		global_position.y = altura

func _hablar(jugador: Jugador) -> void:
	var dialogo := Interfaz.dialogo
	if jugador.estilo_de_pelea.clase != "Guerrero":
		await dialogo.decir(nombre,"Acercate. Yo enseño el oficio del Guerrero. Si venís a repasar las técnicas de tu propia clase, fijate en I → Habilidades. Alguna de esas te va a sacar de un apuro antes que mis consejos.")
		dialogo.cerrar()
		return
	var abierto := true
	while abierto:
		var actual: String = EstiloDelGuerrero.ESTILOS[jugador.estilo_de_pelea.estilo]
		var arma: String = ArmaDelGuerrero.ARMAS[jugador.estilo_de_pelea.arma]
		var opcion: int = await dialogo.preguntar(nombre,
			"A ver cómo te queda esa empuñadura. Si algo te incomoda, este es el momento de probar otra cosa.\n\nEstilo: %s · Arma: %s" % [actual, arma],
			["Especialista", "Bárbaro", "Armas", "Volver", "Técnicas"], 3)
		match opcion:
			0, 1:
				var estilo := "especialista" if opcion == 0 else "barbaro"
				var aceptar: int = await dialogo.preguntar(nombre,
					"¿Querés adoptar el estilo %s? Te prestaré un arma compatible." % EstiloDelGuerrero.ESTILOS[estilo],
					["Entrenar", "Cancelar"], 1)
				if aceptar == 0:
					if jugador.nivel_de_prueba < 2:
						await dialogo.decir(nombre,"Las técnicas se eligen desde el nivel 2. Todavía no cambié tu estilo ni tu arma.")
						continue
					var tecnica := await _seleccionar_tecnica(estilo)
					if not tecnica.is_empty() and jugador.entrenar_estilo(self, estilo, tecnica):
						_guardar()
						await dialogo.decir(nombre, "Aprendiste %s y elegiste %s. Podés alternar sus armas desde I → Armas." % [EstiloDelGuerrero.ESTILOS[estilo],KitGuerrero.NOMBRES[tecnica]])
			2:
				var seleccion: int = await dialogo.preguntar(nombre,
					"Elegí un arma de los estilos aprendidos y con técnica confirmada. También están en I → Armas.",
					["Lanza", "Tridente", "Mandoble", "Hacha", "Volver"], 4)
				if seleccion < 4:
					var id: String = ArmaDelGuerrero.ARMAS.keys()[seleccion]
					if jugador.equipar_arma(id):
						_guardar()
						await dialogo.decir(nombre, "Equipaste " + ArmaDelGuerrero.ARMAS[id] + ".")
					else:
						await dialogo.decir(nombre, jugador.estilo_de_pelea.motivo_bloqueo(id))
			4:
				var tecnica := await _seleccionar_tecnica(jugador.estilo_de_pelea.estilo)
				if not tecnica.is_empty():
					if jugador.elegir_tecnica(self, tecnica):
						_guardar()
						await dialogo.decir(nombre, "Equipaste " + str(KitGuerrero.NOMBRES[tecnica]) + ".")
					else:
						await dialogo.decir(nombre, "Esta técnica requiere nivel 2.")
			3:
				abierto = false
	dialogo.cerrar()

func _guardar() -> void:
	if Guardado.automatico:
		Guardado.guardar()

func _seleccionar_tecnica(estilo: String) -> String:
	var ids: Array = KitGuerrero.ALTERNATIVAS[estilo]
	var kit: KitGuerrero = preload("res://nucleo/combate/kit_guerrero_prueba.tres")
	var titulos := PackedStringArray()
	var descripciones := PackedStringArray()
	for id: String in ids:
		titulos.append(KitGuerrero.NOMBRES[id])
		descripciones.append(kit.descripcion(id))
	titulos.append("Volver")
	var elegida: int = await Interfaz.dialogo.preguntar(nombre,"Nivel 2 · Elegí tu técnica. Pasá el mouse por cada opción para leerla.",titulos,ids.size(),descripciones)
	if elegida >= ids.size():return ""
	var confirmar: int = await Interfaz.dialogo.preguntar(nombre,kit.descripcion(ids[elegida])+"\n¿Confirmás esta técnica?",["Confirmar","Cancelar"],1)
	return str(ids[elegida]) if confirmar == 0 else ""
