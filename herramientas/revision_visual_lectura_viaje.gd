extends "res://herramientas/revision_visual_apertura_v3.gd"
## Comprobación gráfica enfocada de cartelas y recortes; sin mundo 3D ni partidas.
func _initialize() -> void:
	salida="C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/PrologoAmpliado/lectura_final";super._initialize()
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida);Engine.max_fps=40;root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,720);root.content_scale_size=Vector2i.ZERO;root.title="Emblema · revisión autorizada de las viñetas del viaje";root.show();root.grab_focus()
	root.get_node("Guardado").automatico=false;root.get_node("Guardado").nombre_protagonista="Emilio";Sonido.silencio=true;ui=root.get_node("Interfaz");ui.establecer_en_menu_principal(true)
	var contenedor:=Control.new();contenedor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);root.add_child(contenedor);current_scene=contenedor
	var pagina: Control=load("res://interfaz/narrativa/pagina_de_vinetas.gd").new();pagina.archivo_paginas="res://mundo/kharzun/vida/viaje.json";pagina.tipo="viaje";contenedor.add_child(pagina)
	for i in 5:pagina.revelar(i);pagina.avanzar_tiempo(1)
	pagina.avanzar_tiempo(1)
	for tamano: Vector2i in [Vector2i(1280,720),Vector2i(1024,768),Vector2i(1920,1080)]:
		root.size=tamano;await cuadros(25);pagina._dimensionar();await cuadros(15)
		for fila: Dictionary in pagina._dialogos:
			var caja: Control=fila.caja;var columna: Control=caja.get_child(0);var cuerpo: Label=columna.get_child(1)
			var margen: float=caja.get_global_rect().end.y-cuerpo.get_global_rect().end.y
			verificar(margen>=5,"texto completo sin recorte: panel %d en %s"%[int(fila.panel),str(tamano)])
			observaciones.append({"pantalla":str(tamano),"panel":int(fila.panel),"margen_inferior":margen,"letra":cuerpo.get_theme_font_size("font_size")})
		verificar(pagina.todas_aparecieron() and pagina.opacidad_borde()>.95,"página completa y marco final en "+str(tamano))
		await foto("viaje_%dx%d"%[tamano.x,tamano.y])
	finalizar()
func finalizar() -> void:
	var f:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE);f.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"observaciones":observaciones,"revision_grafica":true},"	"));f.close()
	var anterior:=current_scene;current_scene=null
	if is_instance_valid(anterior):anterior.queue_free()
	await cuadros(20);print("LECTURA_VIAJE_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
