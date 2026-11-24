class_name BotonConAyuda
extends Button
## Limita el ancho de las descripciones para que se puedan leer dentro de la ventana.
func _make_custom_tooltip(texto: String) -> Object:
	var panel := PanelContainer.new()
	panel.theme = theme
	panel.theme_type_variation = &"TooltipPanel"
	panel.add_theme_stylebox_override("panel",get_theme_stylebox("panel","TooltipPanel"))
	var margen := MarginContainer.new()
	for lado: String in ["left","right","top","bottom"]:
		margen.add_theme_constant_override("margin_"+lado,12)
	panel.add_child(margen)
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.custom_minimum_size.x = 420
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rotulo.add_theme_font_size_override("font_size",18)
	rotulo.add_theme_font_override("font",get_theme_font("font"))
	rotulo.add_theme_color_override("font_color",Color("f2e5c5"))
	margen.add_child(rotulo)
	return panel
