extends "res://herramientas/prueba_menu_salvation.gd"
## Medidas reales del reparto, alineación superior y fondo de las palabras, sin cargar aventura.
func correr() -> void:
	Sonido.silencio=true;guardado=root.get_node("Guardado");guardado.automatico=false
	var menu:=await crear_menu();await menu._abrir_menu();menu._pedir_partida_nueva()
	var panel: SeleccionDeClase=menu._seleccion
	elegir(panel,3,0);await cuadros(12)
	for medida: Vector2 in [Vector2(1280,720),Vector2(1920,1080),Vector2(960,540)]:
		menu.size=medida;menu._acomodar_menu();await cuadros(12)
		var util: float=panel._cuerpo.size.x-panel._cuerpo.get_theme_constant("separation")
		verificar(panel._cuerpo.size.x>medida.x*.88,"aprovecha el centro y ancho de pantalla: "+str(medida))
		verificar(absf(panel._elecciones.size.x/util-1.0/3.0)<.015,"elecciones ocupan el primer tercio útil: "+str(medida))
		verificar(absf(panel._ficha.size.x/util-2.0/3.0)<.015,"ficha ocupa los otros dos tercios: "+str(medida))
		verificar(absf(panel._titulo_ficha.global_position.y-panel._encabezado.global_position.y)<1,"ambas secciones comienzan a la misma altura: "+str(medida))
	for boton: Button in [panel.clases,panel.subclases,panel.aceptar]:
		var fuente:=boton.get_theme_font("font");var tamano:=boton.get_theme_font_size("font_size")
		var ancho:=fuente.get_string_size(boton.text,HORIZONTAL_ALIGNMENT_LEFT,-1,tamano).x
		var inicio:=boton.get_theme_stylebox("normal").get_content_margin(SIDE_LEFT)
		if boton.alignment==HORIZONTAL_ALIGNMENT_CENTER:inicio=(boton.size.x-ancho)*.5
		var niebla: Control=boton.get_node("NieblaDeFondo")
		verificar(absf(niebla.position.x+niebla.size.x*.5-inicio-ancho*.5)<1,"niebla centrada con las palabras: "+boton.text)
		if boton is OptionButton:verificar(niebla.size.x<boton.size.x,"niebla independiente del ancho del desplegable: "+boton.text)
	verificar(menu._fondo_cueva.titulo.texture is AtlasTexture,"imagen aprobada en lugar del título tipográfico")
	var titulo: TextureRect=menu._fondo_cueva.titulo
	var atlas:=titulo.texture as AtlasTexture
	verificar(FileAccess.get_sha256(atlas.atlas.resource_path)=="c0790393b3360eebce70cb14e112b457933cc224a2b0f4e42714e8cf6276fd40","PNG aprobado íntegro, sin retoques")
	verificar(atlas.atlas.get_image().get_pixel(0,0).a==0,"fondo realmente transparente")
	verificar(titulo.mouse_filter==Control.MOUSE_FILTER_IGNORE,"el logo no intercepta el menú")
	for medida: Vector2 in [Vector2(1280,720),Vector2(1920,1080),Vector2(960,540),Vector2(640,480)]:
		menu.size=medida;menu._acomodar_menu();await cuadros(8)
		verificar(absf(titulo.size.x/titulo.size.y-atlas.region.size.x/atlas.region.size.y)<.001,"proporciones del logo conservadas: "+str(medida))
		var limites:=titulo.get_global_rect()
		verificar(limites.position.x>=0 and limites.end.x<=medida.x+1 and limites.position.y>=0,"logo dentro del encuadre: "+str(medida))
	verificar(is_zero_approx(titulo.self_modulate.a),"selector compacto legible sin logo superpuesto")
	menu.free();current_scene=null
	await super.correr()
