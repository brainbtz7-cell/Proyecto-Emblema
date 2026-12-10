extends Control
## Plano local dibujado a partir de las alturas y el trazado de la escena jugable.

const TRAZADO := preload("res://mundo/salbruma/trazado_salbruma.gd")
const LOMOS := preload("res://encargos/puerto_junco_pescador_lomos.tres")
const EMBOSCADA := preload("res://encargos/puerto_junco_guardia_emboscada.tres")
const RESCATE := preload("res://encargos/puerto_junco_tablon_rescate.tres")
const MAREA := preload("res://encargos/puerto_junco_ultima_marea.tres")
const IMPOSTOR := preload("res://encargos/la_voz_desenmascara_al_impostor.tres")
## Fuente pixel de toda la interfaz: nítida en múltiplos de 20 px.
const PIXEL := preload("res://interfaz/fuentes/pixelify_sans.ttf")
const REGION := Rect2(-180, -196, 360, 265)
const PANEL := Vector2(1150, 676)
const LAMINA := Rect2(24, 84, 796, 522)
const CONTEXTO := Rect2(840, 84, 286, 522)
const CERRAR := Rect2(930, 620, 196, 38)
const TINTA := Color("172027")
const MARFIL := Color("f2e5c5")
const LATON := Color("d5b783")
const CLARO := Color("b6c2bc")
const SENDERO := Color("e9cca4")
const POSICION := Color("adf4f0")
const OTROS_DESTINOS := {
	&"puerto_junco_pescador_lomos": TRAZADO.BAJIOS,
	&"puerto_junco_guardia_asaltantes": TRAZADO.RECONOCIMIENTO_JUNCO,
	&"puerto_junco_pescador_cuero": TRAZADO.MARISMAS,
}

@export var terreno: Terreno
@export var jugador: Jugador
## Distancia en metros al centro de Albor dentro de la que se muestra el nombre del pueblo.
@export_range(1.0, 100.0, 1.0) var radio_de_puerto_albor := 28.0
## Distancia en metros a cada lado del trazado donde se muestra Sendero de los Faros.
@export_range(1.0, 100.0, 1.0) var margen_del_sendero_de_los_faros := 24.0

var _base: ImageTexture
var _raton_anterior := Input.MOUSE_MODE_VISIBLE
var _volver := Button.new()
var _ubicacion := ""
var _primer_paso := ""
var _pausado_antes := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = preload("res://interfaz/tema.tres")
	Interfaz.establecer_mapa_disponible(true)
	Interfaz.solicitar_mapa.connect(_abrir)
	Interfaz.dispositivo_cambiado.connect(_actualizar_boton)
	_volver.theme_type_variation = &"BotonPrincipal"
	_volver.pressed.connect(_cerrar)
	add_child(_volver)
	resized.connect(_colocar_boton)
	_actualizar_ubicacion()


func _exit_tree() -> void:
	if is_instance_valid(Interfaz):
		if visible:
			_cerrar()
		Interfaz.establecer_mapa_disponible(false)


func _input(evento: InputEvent) -> void:
	if evento.is_echo():
		return
	if visible and (evento.is_action_pressed(&"ver_mapa") or evento.is_action_pressed(&"ui_cancel")):
		_cerrar()
		get_viewport().set_input_as_handled()
	elif evento.is_action_pressed(&"ver_mapa") and not Interfaz.ocupada():
		_abrir()
		get_viewport().set_input_as_handled()


func _abrir() -> void:
	if _base == null:
		_base = _dibujar_relieve()
	_raton_anterior = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_pausado_antes = get_tree().paused
	get_tree().paused = true
	Interfaz.mapa_abierto = true
	show()
	Interfaz.animar_entrada(self)
	_colocar_boton()
	_actualizar_boton()
	_volver.grab_focus()


func _actualizar_boton() -> void:
	_volver.text = "%s   Volver al juego" % Interfaz.tecla(&"ver_mapa", Interfaz.con_mando)


func _colocar_boton() -> void:
	_volver.position = _origen_del_panel() + CERRAR.position * _escala()
	_volver.size = CERRAR.size
	_volver.scale = Vector2.ONE * _escala()


func _process(_delta: float) -> void:
	_actualizar_ubicacion()
	if _base and visible:
		queue_redraw()


func _actualizar_ubicacion() -> void:
	var posicion := Vector2(jugador.global_position.x, jugador.global_position.z)
	var region := Suelo.region_en(jugador,jugador.global_position)
	var aislada := region!=null and region.is_in_group("regiones_de_ambiente")
	var lugar := str(region.get_meta("nombre_escenario","Etapa")) if aislada else TRAZADO.nombre_en(posicion, radio_de_puerto_albor, margen_del_sendero_de_los_faros)
	var primer_paso := "Abrí el plano para orientarte."
	if aislada: primer_paso = "Seguí los pasos entre etapas. El bote de la entrada de Caleta vuelve a Puerto Junco."
	if lugar=="Bastión Sumergido": primer_paso = "Evitá los conos de visión y usá las coberturas. Buscá al jefe en el cautiverio; el bote permite retirarte antes del desenlace."
	if aislada and lugar.begins_with("Riscabruna"):
		primer_paso = "Carga y Oficios vuelve al Paso o a la Gruta. El ramal sur lleva a Canteras; el pasaje cubierto conecta con Canteros y Anclajes."
	if lugar.begins_with("Canteras Escalonadas"):
		primer_paso = "Seguí las terrazas al oeste. Acercate a los derrumbes y pulsá E para inspeccionarlos. Al este se vuelve a Riscabruna."
	if lugar.begins_with("Galerías Sin Luz"):
		primer_paso = "Las marcas claras del suelo conducen a los obreros. Auxilialos con E y regresá hacia el este para volver a Canteras."
	if lugar.ends_with("Cámara del remanente") or lugar.ends_with("Veta herida"):
		primer_paso = "Escuchá al remanente y examiná los anclajes y las marcas de excavación. El camino de regreso queda al este."
	if lugar=="Nidal Herido":
		primer_paso = "Examiná los rastros del anclaje y las plumas junto a las sujeciones. Presentá las pruebas al jefe de Riscabruna."
	if aislada and region.has_meta("junco"):
		primer_paso = "El pescador está en la llegada; taberna, herrería y tablón en la plaza; el guardia y la barca en el muelle."
	if lugar == "Cayo de Salcristal":
		primer_paso = "El bote del muelle vuelve a Puerto Albor."
	elif lugar == "Puerto Albor":
		primer_paso = "Recorré el pueblo y su muelle."
	elif lugar == "Puerto Junco":
		if Encargos.estado_de(LOMOS) == Encargos.Estado.DISPONIBLE:
			primer_paso = "El guardia del muelle y el pescador de la entrada ofrecen encargos."
		elif Encargos.cadena_completa(preload("res://encargos/cadenas/puerto_junco.tres")):
			primer_paso = "El camino a Puerto Albor pasa por las marismas."
		else:
			primer_paso = "Buscá más encargos entre los habitantes o en el tablón."
	elif lugar == "Caleta de las Redes Rotas":
		primer_paso = "Buscá los Klaimyr en los claros de la ribera. Acercate y pulsá E para enfrentarlos."
	elif lugar == "Marismas del Caparazón":
		primer_paso = "El camino del norte continúa hacia el Sendero de los Faros."
	elif lugar == "Sendero de los Faros":
		primer_paso = "Seguí el sendero hacia Puerto Albor." if Encargos.cadena_completa(preload("res://encargos/cadenas/puerto_junco.tres")) else "Albor está cerrado. Entregá los siete encargos de Junco; Tab muestra las ofertas disponibles."
	elif lugar == "Bajíos de Salbruma":
		primer_paso = "Seguí el camino hacia el este para llegar a Puerto Junco."
	elif lugar == "Llegada a Salbruma":
		primer_paso = "Seguí el sendero hasta Puerto Junco."
	if lugar=="Ascenso a la Cumbre":primer_paso="Pedí ayuda al jefe junto a los tres anclajes. El camino sube hacia el este; al oeste se vuelve al Nidal."
	if lugar=="Cumbre · La Tableta":primer_paso="Resolvé el encuentro con Serrabeak y acercate a la Tableta, al este de la meseta."
	if Encargos.estado_de(preload("res://encargos/la_voz_piedad.tres"))==Encargos.Estado.COMPLETADO:primer_paso="Acto 1 completado. Podés seguir explorando Salbruma; el llamado continúa hacia la próxima región."
	if _ubicacion != lugar or _primer_paso != primer_paso:
		_ubicacion = lugar
		_primer_paso = primer_paso
		Interfaz.establecer_ubicacion(lugar, primer_paso)


func _cerrar() -> void:
	hide()
	get_tree().paused = _pausado_antes
	Input.mouse_mode = _raton_anterior
	Interfaz.registrar_cierre()
	Interfaz.mapa_abierto = false


func _escala() -> float:
	# En pasos enteros, como el resto de la interfaz, para que la fuente pixel quede pareja.
	var escala := minf((size.x - 30.0) / PANEL.x, (size.y - 24.0) / PANEL.y)
	return floorf(escala) if escala >= 1.0 else escala


func _origen_del_panel() -> Vector2:
	return (size - PANEL * _escala()) * 0.5


func _draw() -> void:
	if _base == null:
		return

	draw_rect(Rect2(Vector2.ZERO, size), Color(0.037, 0.058, 0.070, 0.72))
	draw_set_transform(_origen_del_panel(), 0.0, Vector2.ONE * _escala())
	draw_style_box(get_theme_stylebox(&"panel", &"PanelContainer"), Rect2(Vector2.ZERO, PANEL))
	var region := Suelo.region_en(jugador,jugador.global_position)
	if region!=null and region.is_in_group("regiones_de_ambiente"):
		preload("res://interfaz/plano_del_refugio.gd").dibujar(self,jugador,LAMINA,PIXEL)
		_dibujar_contexto()
		return

	draw_string(PIXEL, Vector2(24, 58), "Tierras de Salbruma", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, MARFIL)
	draw_string(PIXEL, Vector2(706, 56), "Puerto Junco y Puerto Albor", HORIZONTAL_ALIGNMENT_RIGHT, 420, 20, CLARO)
	draw_texture_rect(_base, LAMINA, false)
	_cuadricula()
	draw_rect(LAMINA, Color("746e58"), false, 1.0)

	_pintar_camino(TRAZADO.HACIA_MARISMAS, SENDERO, 3.2)
	_pintar_camino(TRAZADO.HACIA_ALBOR, SENDERO, 3.2)
	_pintar_camino(TRAZADO.DESVIO_GRUTA, SENDERO, 2.0)
	_pintar_camino(TRAZADO.CAMINO, SENDERO, 3.2)
	_pintar_camino(TRAZADO.RIBERA, SENDERO, 3.2)
	_pintar_camino(TRAZADO.HACIA_MONTANA,SENDERO,2.8)

	_rotulo(TRAZADO.LLEGADA,Vector2(-38,40),"Llegada",20,&"llegada")
	_rotulo(TRAZADO.BAJIOS,Vector2(-70,-25),"Bajíos de Salbruma",20,&"bajios")
	_rotulo(TRAZADO.PUERTO,Vector2(-50,36),"PUERTO JUNCO",20,&"pueblo")
	_rotulo(TRAZADO.CALETA,Vector2(-180,-5),"Caleta de las Redes Rotas",20,&"caleta")
	_rotulo(TRAZADO.CAMPAMENTO,Vector2(-195,-9),"Campamento del Reflujo",20,&"caleta")
	_rotulo(TRAZADO.BASTION,Vector2(-155,-14),"Bastión Sumergido",20,&"caleta")
	_rotulo(TRAZADO.MARISMAS,Vector2(-100,35),"Marismas del Caparazón",20,&"bajios")
	_rotulo(TRAZADO.FAROS,Vector2(-130,37),"Sendero de los Faros",20)
	_rotulo(TRAZADO.PUERTO_ALBOR,Vector2(-20,-25),"PUERTO ALBOR",20,&"pueblo")
	_rotulo(TRAZADO.CAYO,Vector2(22,5),"Cayo de Salcristal",20,&"bajios")
	_rotulo(TRAZADO.GRUTA,Vector2(-58,-20),"Gruta olvidada",20)
	_rotulo(TRAZADO.PRADERAS,Vector2(-30,30),"Praderas · Bardo",20)
	_rotulo(TRAZADO.PASO_MONTANA,Vector2(-20,-8),"Paso de los Vientos",20)
	_rotulo(TRAZADO.RISCABRUNA,Vector2(10,1),"RISCABRUNA",18,&"pueblo")
	_rotulo(TRAZADO.BOTE_BASTION,Vector2(17,4),"Bote",20,&"caleta")
	_escribir(_en_plano(Vector2(135,16)),"Gran Río",20,Color("b9eaec"))
	_norte()
	_dibujar_tercera_tanda()
	_dibujar_encargos()

	var posicion := Vector2(jugador.global_position.x, jugador.global_position.z)
	if REGION.has_point(posicion):
		var flecha := Vector2(-sin(jugador.modelo.global_rotation.y), -cos(jugador.modelo.global_rotation.y))
		_marcador(_en_plano(posicion), flecha)
	_dibujar_contexto()
	_escala_en_metros()
	_escribir(Vector2(250,649),"Bastión · bote directo desde Junco",18,CLARO)


func _cuadricula() -> void:
	var tono := Color("17272b27")
	var paso := 25
	for este in range(ceili(REGION.position.x / paso) * paso, ceili(REGION.end.x), paso):
		var x := _en_plano(Vector2(este, 0)).x
		draw_line(Vector2(x, LAMINA.position.y), Vector2(x, LAMINA.end.y), tono, 1.0)
	for norte in range(ceili(REGION.position.y / paso) * paso, ceili(REGION.end.y), paso):
		var y := _en_plano(Vector2(0, norte)).y
		draw_line(Vector2(LAMINA.position.x, y), Vector2(LAMINA.end.x, y), tono, 1.0)


func _escala_en_metros() -> void:
	var punto := Vector2(24, 642)
	var longitud := LAMINA.size.x * 50.0 / REGION.size.x
	draw_line(punto, punto + Vector2(longitud, 0), LATON, 2.0)
	for x in [0.0, longitud * 0.5, longitud]:
		draw_line(punto + Vector2(x, -4), punto + Vector2(x, 4), LATON, 1.4)
	draw_string(PIXEL, punto + Vector2(longitud + 10, 7), "50 m", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, CLARO)


func _dibujar_contexto() -> void:
	draw_style_box(get_theme_stylebox(&"panel", &"PanelBitacora"), CONTEXTO)
	var x := CONTEXTO.position.x + 18.0
	var ancho := CONTEXTO.size.x - 36.0
	draw_string(PIXEL, Vector2(x, 118), "Ubicación", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, LATON)
	draw_multiline_string(PIXEL, Vector2(x, 148), _ubicacion, HORIZONTAL_ALIGNMENT_LEFT, ancho, 20, 2, MARFIL)
	draw_line(Vector2(x, 190), Vector2(x + ancho, 190), Color("53615e"))
	draw_string(PIXEL, Vector2(x, 222), "Encargos en curso", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, LATON)
	var abiertos := Encargos.en_curso()
	var y := 248.0
	if abiertos.is_empty():
		draw_multiline_string(PIXEL, Vector2(x, y), "Los encargos aceptados se marcan en el plano.", HORIZONTAL_ALIGNMENT_LEFT, ancho, 20, 3, CLARO)
	for encargo in abiertos.slice(0, 3):
		var cumplido := Encargos.estado_de(encargo) == Encargos.Estado.CUMPLIDO
		var avance: String = encargo.texto_de_entrega() if cumplido else "%d/%d  ·  %s" % [
			Encargos.avance_de(encargo), encargo.cantidad, encargo.objetivo
		]
		var color := get_theme_color(&"font_color", &"EnfasisDeLaVoz") if encargo.de_la_voz else MARFIL
		# Cada bloque baja según cuántas líneas ocupen el título y el avance.
		var alto_titulo := PIXEL.get_multiline_string_size(encargo.titulo, HORIZONTAL_ALIGNMENT_LEFT, ancho, 20, 2).y
		draw_multiline_string(PIXEL, Vector2(x, y), encargo.titulo, HORIZONTAL_ALIGNMENT_LEFT, ancho, 20, 2, color)
		draw_multiline_string(PIXEL, Vector2(x, y + alto_titulo), avance, HORIZONTAL_ALIGNMENT_LEFT, ancho, 20, 2, CLARO)
		y += alto_titulo + PIXEL.get_multiline_string_size(avance, HORIZONTAL_ALIGNMENT_LEFT, ancho, 20, 2).y + 14.0
	var fila := CONTEXTO.end.y - 57.0
	draw_line(Vector2(x, fila - 20), Vector2(x + ancho, fila - 20), Color("53615e"))
	_marcador(Vector2(x + 10, fila), Vector2.UP)
	draw_string(PIXEL, Vector2(x + 28, fila + 7), "Tu posición", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, MARFIL)
	_diamante(Vector2(x + 10, fila + 29))
	draw_string(PIXEL, Vector2(x + 28, fila + 36), "Destino de encargo", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, MARFIL)


func _norte() -> void:
	var punto := Vector2(781, 127)
	var punta := PackedVector2Array([punto + Vector2(0, -18), punto + Vector2(-7, 5), punto + Vector2(0, 1), punto + Vector2(7, 5)])
	draw_colored_polygon(punta, MARFIL)
	_escribir(punto + Vector2(-6, 25), "N", 20, MARFIL)


func _pintar_camino(tramo: Array[Vector2], color: Color, grosor: float) -> void:
	var linea := PackedVector2Array()
	for punto in tramo:
		linea.append(_en_plano(punto))
	draw_polyline(linea, Color(0.13, 0.19, 0.19, 0.63), grosor + 2.8, true)
	draw_polyline(linea, color, grosor, true)


func _en_plano(punto: Vector2) -> Vector2:
	return LAMINA.position + (punto - REGION.position) / REGION.size * LAMINA.size


func _rotulo(punto: Vector2, margen: Vector2, texto: String, alto: int, simbolo: StringName = &"") -> void:
	var marca := _en_plano(punto)
	var rotulo := marca + margen
	var ancho := PIXEL.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, alto).x
	var enlace := Vector2(clampf(marca.x, rotulo.x, rotulo.x + ancho), rotulo.y - (alto if margen.y > 0 else 0))
	draw_line(marca, enlace, Color(0.93, 0.86, 0.70, 0.60), 1.0, true)
	_dibujar_hito(marca, simbolo)
	_escribir(rotulo, texto, alto, MARFIL)


func _dibujar_hito(marca: Vector2, simbolo: StringName) -> void:
	if simbolo == &"encargo":
		_diamante(marca)
		return
	draw_circle(marca, 9.5 if simbolo else 5.5, TINTA, true, -1.0, true)
	match simbolo:
		&"llegada":
			var arcilla := Color("ecad85")
			draw_line(marca + Vector2(-4, -4), marca + Vector2(4, 4), arcilla, 2.1, true)
			draw_line(marca + Vector2(-4, 4), marca + Vector2(4, -4), arcilla, 2.1, true)
		&"bajios":
			for linea in [-2.8, 2.8]:
				var puntos := PackedVector2Array([marca + Vector2(-5, linea), marca + Vector2(-2, linea + 1), marca + Vector2(2, linea - 1), marca + Vector2(5, linea)])
				draw_polyline(puntos, Color("9ad6cf"), 1.5, true)
		&"pueblo":
			draw_rect(Rect2(marca + Vector2(-4, -0.5), Vector2(8, 5.7)), MARFIL)
			draw_colored_polygon(PackedVector2Array([marca + Vector2(-6, 0), marca + Vector2(0, -5), marca + Vector2(6, 0)]), MARFIL)
		&"caleta":
			var agua := Color("9ad6cf")
			draw_circle(marca + Vector2(0, -3.9), 2.0, agua, false, 1.3, true)
			draw_line(marca + Vector2(0, -2.3), marca + Vector2(0, 4.6), agua, 1.4, true)
			draw_polyline(PackedVector2Array([marca + Vector2(-5, 0.4), marca + Vector2(-3, 3.5), marca + Vector2(0, 4.7), marca + Vector2(3, 3.5), marca + Vector2(5, 0.4)]), agua, 1.45, true)
		_:
			draw_circle(marca, 3.1, MARFIL, true, -1.0, true)


func _escribir(punto: Vector2, texto: String, alto: int, color: Color) -> void:
	draw_string_outline(PIXEL, punto, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, alto, 4, Color(0.06, 0.11, 0.13, 0.9))
	draw_string(PIXEL, punto, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, alto, color)


func _marcador(punto: Vector2, hacia: Vector2) -> void:
	draw_circle(punto, 11.2, TINTA, true, -1.0, true)
	draw_circle(punto, 9.0, POSICION, true, -1.0, true)
	var lado := hacia.orthogonal() * 3.4
	var flecha := PackedVector2Array([punto + hacia * 5.5, punto - hacia * 3.4 + lado, punto - hacia * 1.8, punto - hacia * 3.4 - lado])
	draw_colored_polygon(flecha, TINTA)


func _dibujar_encargos() -> void:
	var entregas: Array[Vector2] = []
	for encargo in Encargos.en_curso():
		if encargo == IMPOSTOR:
			_diamante(_en_plano(TRAZADO.PUERTO_ALBOR) + Vector2(15, 15))
		elif Encargos.estado_de(encargo) == Encargos.Estado.CUMPLIDO:
			var destino := TRAZADO.PUERTO
			if str(encargo.id).begins_with("riscabruna_"):destino = TRAZADO.RISCABRUNA
			elif str(encargo.id).begins_with("puerto_albor_"):destino = TRAZADO.PUERTO_ALBOR
			if not entregas.has(destino):entregas.append(destino)
		elif OTROS_DESTINOS.has(encargo.id):
			_diamante(_en_plano(OTROS_DESTINOS[encargo.id]) + Vector2(14, -13))
			if encargo.id == &"puerto_junco_guardia_asaltantes":
				_rotulo(TRAZADO.RECONOCIMIENTO_JUNCO,Vector2(-150,-35),"Reconocimiento en Junco",20)
	for destino in entregas:
		_diamante(_en_plano(destino) + Vector2(14, -13))
	for defensa in get_tree().get_nodes_in_group(&"defensas_de_junco"):
		if defensa is DefensaDeJunco and defensa.pendiente():
			var punto := Vector2(defensa.global_position.x, defensa.global_position.z)
			_diamante(_en_plano(punto))


func _dibujar_tercera_tanda() -> void:
	if Encargos.estado_de(EMBOSCADA) == Encargos.Estado.ACTIVO:
		_pintar_camino(TRAZADO.INVESTIGACION, SENDERO, 2.7)
		_rotulo(TRAZADO.EMBOSCADA, Vector2(-185, -22), "Punto de investigación", 20, &"encargo")
	if Encargos.estado_de(RESCATE) == Encargos.Estado.ACTIVO:
		if not Encargos.contado(RESCATE, &"liberar"):
			_diamante(_en_plano(TRAZADO.BOTE_BASTION))
		else:
			_diamante(_en_plano(TRAZADO.PUERTO) + Vector2(14, -13))
	if Encargos.estado_de(MAREA) == Encargos.Estado.ACTIVO:
		_diamante(_en_plano(TRAZADO.BOTE_BASTION))


func _diamante(punto: Vector2) -> void:
	draw_circle(punto, 8.5, TINTA, true, -1.0, true)
	draw_colored_polygon(PackedVector2Array([
		punto + Vector2(0, -5), punto + Vector2(5, 0),
		punto + Vector2(0, 5), punto + Vector2(-5, 0),
	]), Color("f3cd7c"))


func _dibujar_relieve() -> ImageTexture:
	var ancho := 490
	var alto := roundi(ancho * REGION.size.y / REGION.size.x)
	var imagen := Image.create(ancho, alto, false, Image.FORMAT_RGB8)
	var paso := REGION.size / Vector2(ancho, alto)
	for j in alto:
		for i in ancho:
			var punto := REGION.position + (Vector2(i, j) + Vector2.ONE * 0.5) * paso
			var h := terreno.altura_en(punto.x, punto.y)
			imagen.set_pixel(i, j, _tono(punto, h))
	return ImageTexture.create_from_image(imagen)


func _tono(punto: Vector2, h: float) -> Color:
	if h < 0.0:
		var profundo := Color("295b72")
		var bajo := Color("74b3ab")
		if h > -0.15:
			return Color("84c3b5")
		return profundo.lerp(bajo, smoothstep(-5.5, -0.15, h))
	var h_luz := terreno.altura_en(punto.x - 1.1, punto.y - 1.1)
	var h_sombra := terreno.altura_en(punto.x + 1.1, punto.y + 1.1)
	var luz := clampf((h_sombra - h_luz) * 0.29, -0.23, 0.22)
	var tono := Color("829369").lerp(Color("556f59"), smoothstep(1.0, 13.0, h))
	tono = tono.lerp(Color("cbb589"),TRAZADO.peso_costero(punto,h))
	tono = tono.lerp(Color("92938a"), smoothstep(13.0, 36.0, h))
	if h < 0.56:
		tono = Color("cbb589").lerp(tono, smoothstep(0.08, 0.56, h))
	tono = tono.lightened(luz) if luz > 0.0 else tono.darkened(-luz)
	if h > 3.0 and fposmod(h, 3.5) < 0.20:
		tono = tono.darkened(0.11)
	return tono
