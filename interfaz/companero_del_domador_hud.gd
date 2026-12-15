extends PanelContainer
## Estado del vínculo; el Whiskerwolf se representa también en exploración y combate.
var texto: Label
var interfaz: CanvasLayer

func _ready() -> void:
	name="CompaneroDelDomadorHUD"
	interfaz=get_parent() as CanvasLayer
	theme=preload("res://interfaz/menu/tipografia_hud.tres").crear_tema(preload("res://interfaz/tema.tres"))
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left=-232
	offset_right=-20
	offset_top=244
	var fila := HBoxContainer.new()
	fila.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(fila)
	var icono := TextureRect.new()
	icono.texture=preload("res://interfaz/iconos/rastreo.svg")
	icono.custom_minimum_size=Vector2(44,48)
	icono.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icono.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono.mouse_filter=Control.MOUSE_FILTER_IGNORE
	fila.add_child(icono)
	texto=Label.new()
	texto.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	texto.add_theme_font_size_override("font_size",18)
	texto.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	texto.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	texto.mouse_filter=Control.MOUSE_FILTER_IGNORE
	fila.add_child(texto)
	hide()

func _process(_delta: float) -> void:
	var jugador := get_tree().get_first_node_in_group("protagonista") as Node3D
	visible=jugador!=null and jugador.estilo_de_pelea is EstiloDelExplorador and (interfaz._explorando or interfaz.combate.visible) and not interfaz._en_menu_principal and not interfaz.mapa_abierto and not interfaz._pausa.visible and not interfaz.dialogo.abierto
	if not visible:return
	var c: CaceriasDelExplorador=jugador.estilo_de_pelea.cacerias
	if jugador.estilo_de_pelea.estilo=="cazador":
		var aprendidas: Array[String]=c.recompensas_aprendidas(jugador.nivel_de_prueba)
		texto.text="Cazador\n"+("Pulso · %d flechas"%(aprendidas.size()-1) if "pulso_cazador" in aprendidas else "Uscita especial · 0/1" if c.disponible(jugador.nivel_de_prueba) else "Buscá rastros · Tab")
	else:texto.text="Whiskerwolf\n"+("Vínculo activo · %d órdenes"%c.ordenes_aprendidas(jugador.nivel_de_prueba).size() if c.vinculo else "Compañero pasivo · Uscita especial 0/1" if c.disponible(jugador.nivel_de_prueba) else "Compañero pasivo · Buscá rastros · Tab")
	var alto := maxf(244,interfaz._notificacion.position.y+interfaz._notificacion.size.y+12) if interfaz._notificacion.visible else 244.0
	for panel: PanelContainer in [interfaz._companeros_hud,interfaz._narrativos_hud]:
		if panel.visible:alto=maxf(alto,panel.position.y+panel.size.y+12)
	position.y=alto
