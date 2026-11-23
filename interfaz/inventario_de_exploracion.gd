class_name InventarioDeExploracion
extends Control
## Vista del equipo actual y pertenencias que ya existen en la partida.
signal cerrar
var texto: RichTextLabel

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var velo := ColorRect.new()
	velo.color = Color(.025, .055, .065, .78)
	add_child(velo)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centrador := CenterContainer.new()
	add_child(centrador)
	centrador.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(570, 430)
	centrador.add_child(panel)
	var margen := MarginContainer.new()
	for lado in ["left", "right", "top", "bottom"]:
		margen.add_theme_constant_override("margin_" + lado, 24)
	panel.add_child(margen)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 16)
	margen.add_child(columna)
	var titulo := Label.new()
	titulo.text = "Inventario"
	titulo.add_theme_font_size_override("font_size", 26)
	columna.add_child(titulo)
	texto = RichTextLabel.new()
	texto.bbcode_enabled = true
	texto.custom_minimum_size = Vector2(510, 280)
	texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columna.add_child(texto)
	var boton := Button.new()
	boton.text = "Cerrar · I / Esc"
	boton.pressed.connect(func() -> void: cerrar.emit())
	columna.add_child(boton)
	hide()

func actualizar(jugador: Node3D) -> void:
	var equipo: EstiloDelGuerrero = jugador.estilo_de_pelea
	var contenido := "[b]Equipo[/b]\nClase: Guerrero · Nivel %d\nEstilo: %s\nArma: %s\n" % [jugador.nivel_de_prueba, EstiloDelGuerrero.ESTILOS[equipo.estilo], ArmaDelGuerrero.ARMAS[equipo.arma]]
	var datos := (preload("res://nucleo/combate/reglas_especialista.tres") as ReglasDeCombate).leer()
	equipo.aplicar_al_duelo(datos, jugador.nivel_de_prueba)
	for pieza: Dictionary in datos.player.armor:
		var nombre: String = str(pieza.displayName)
		if nombre == "Primera pieza del tutorial":
			nombre = "Protección equipada"
		contenido += "%s · +%d Defensa\n" % [nombre, pieza.defense]
	contenido += "\n[b]Objetos de misión reunidos[/b]\n"
	var encontrados := false
	for encargo in get_node("/root/Encargos").en_curso():
		var cantidad: int = get_node("/root/Encargos").avance_de(encargo)
		if cantidad > 0 and encargo.mostrar_objetos_en_inventario:
			contenido += "%s · %d\n" % [encargo.objetivo, cantidad]
			encontrados = true
	if not encontrados:
		contenido += "Todavía no llevás objetos de misión.\n"
	contenido += "\n[b]Colección[/b]\nFichas Anómalas: %d\n\nEl instructor del pueblo enseña estilos y habilita sus armas." % FaunaAnomala.fichas
	texto.text = contenido
