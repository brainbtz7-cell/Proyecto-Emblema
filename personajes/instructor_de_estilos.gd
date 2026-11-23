extends StaticBody3D
## Instructor provisional con cambio de estilo y préstamo de armas para probarlo.
@export var nombre := "Instructor del Guerrero"
@export var mostrar_nombre := true

func _ready() -> void:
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
	var abierto := true
	while abierto:
		var actual: String = EstiloDelGuerrero.ESTILOS[jugador.estilo_de_pelea.estilo]
		var arma: String = ArmaDelGuerrero.ARMAS[jugador.estilo_de_pelea.arma]
		var opcion: int = await dialogo.preguntar(nombre,
			"Guerrero · %s\nArma equipada · %s" % [actual, arma],
			["Especialista", "Bárbaro", "Armas", "Volver", "Técnicas"], 3)
		match opcion:
			0, 1:
				var estilo := "especialista" if opcion == 0 else "barbaro"
				var aceptar: int = await dialogo.preguntar(nombre,
					"¿Querés adoptar el estilo %s? Te prestaré un arma compatible." % EstiloDelGuerrero.ESTILOS[estilo],
					["Entrenar", "Cancelar"], 1)
				if aceptar == 0 and jugador.entrenar_estilo(self, estilo):
					_guardar()
					await dialogo.decir(nombre, "Ya podés usar %s." % ("lanza y tridente" if estilo == "especialista" else "mandoble y hacha de guerra"))
			2:
				var seleccion: int = await dialogo.preguntar(nombre,
					"Estilo activo · %s. Para usar armas de otro estilo, primero tenés que entrenarlo." % actual,
					["Lanza", "Tridente", "Mandoble", "Hacha", "Volver"], 4)
				if seleccion < 4:
					var id: String = ArmaDelGuerrero.ARMAS.keys()[seleccion]
					if jugador.equipar_arma(id):
						_guardar()
						await dialogo.decir(nombre, "Equipaste " + ArmaDelGuerrero.ARMAS[id] + ".")
					else:
						await dialogo.decir(nombre, "Primero tenés que adoptar el estilo " + EstiloDelGuerrero.ESTILOS[EstiloDelGuerrero.ARMAS[id]] + " con un instructor.")
			4:
				var ids: Array = KitGuerrero.ALTERNATIVAS[jugador.estilo_de_pelea.estilo]
				var titulos := PackedStringArray()
				for id: String in ids:
					titulos.append(KitGuerrero.NOMBRES[id].replace("Postura ", "").replace("Golpe ", "").replace("Estocada de ", ""))
				titulos.append("Volver")
				var elegida: int = await dialogo.preguntar(nombre, "Nivel 2 · Elegí una técnica para acompañar tu insignia.", titulos, 4)
				if elegida < 4:
					if jugador.elegir_tecnica(self, ids[elegida]):
						_guardar()
						await dialogo.decir(nombre, "Equipaste " + str(KitGuerrero.NOMBRES[ids[elegida]]) + ".")
					else:
						await dialogo.decir(nombre, "Esta técnica requiere nivel 2.")
			3:
				abierto = false
	dialogo.cerrar()

func _guardar() -> void:
	if Guardado.automatico:
		Guardado.guardar()
