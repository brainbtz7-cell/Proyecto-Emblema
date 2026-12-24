class_name BrujulaDeExploracion
extends Control
## Mapa local circular: norte fijo, flecha del personaje y trazado del mundo actual.
## Radio visible en metros. No necesita una segunda cámara.
@export var radio_mundo := 38.0
## Opacidad del relieve para dejar ver el mundo detrás.
@export_range(0.1, 1.0) var opacidad := 0.58
## Intervalo entre consultas al relieve.
@export var intervalo := 0.25
var proveedor_local: Callable
var jugador: Node3D
var terreno: Node3D
var _tiempo := 0.0
var _muestras: Array[Dictionary] = []
const TRAZADO := preload("res://mundo/salbruma/trazado_salbruma.gd")
var _fuente: Font
const DORADO := Color("dbc18b")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fuente=get_theme_font("font","Label")

func _process(delta: float) -> void:
	if not visible:
		return
	jugador = get_tree().get_first_node_in_group("protagonista") as Node3D
	if not is_instance_valid(jugador) or not jugador.is_inside_tree():
		return
	if proveedor_local.is_valid():queue_redraw();return
	var region := Suelo.region_en(jugador, jugador.global_position)
	terreno = region.get_node_or_null("Terreno") if region != null else null
	_tiempo -= delta
	if _tiempo <= 0:
		_tiempo = intervalo
		_muestrear()
	queue_redraw()

func _muestrear() -> void:
	_muestras.clear()
	if not is_instance_valid(terreno) or not terreno.is_inside_tree() or not terreno.has_method("altura_en"):
		return
	var paso := radio_mundo / 14.0
	var region := terreno.get_parent() as Node3D
	for x in range(-13, 14):
		for z in range(-13, 14):
			var local := Vector2(x, z) * paso
			if local.length() > radio_mundo - paso:
				continue
			var altura: float = terreno.altura_en(jugador.global_position.x + local.x, jugador.global_position.z + local.y)
			var color := Color("345e72") if altura < 0 else Color("809167") if altura < 2.0 else Color("97917d")
			if altura>=0 and region.has_meta("color_plano"):
				color = region.get_meta("color_plano")
			elif altura>=0:
				var p := Vector2(jugador.global_position.x+local.x,jugador.global_position.z+local.y)
				color = color.lerp(Color("c0aa7e"),TRAZADO.peso_costero(p,altura))
			color.a = opacidad
			_muestras.append({"posicion": local, "color":color})

func _punto(posicion: Vector2) -> Vector2:
	return size * .5 + posicion * ((size.x * .5 - 24.0) / radio_mundo)

func _draw() -> void:
	var centro := size * .5
	var radio := size.x * .5 - 22.0
	draw_circle(centro, radio + 5.0, Color(0.04, 0.10, 0.12, .52))
	if proveedor_local.is_valid():
		_dibujar_local(proveedor_local.call());_dibujar_marco();return
	for muestra: Dictionary in _muestras:
		var punto := _punto(muestra.posicion)
		var lado := radio / 14.0 + .6
		draw_rect(Rect2(punto - Vector2.ONE * lado * .5, Vector2.ONE * lado), muestra.color)
	if is_instance_valid(jugador) and jugador.is_inside_tree():
		var origen := Vector2(jugador.global_position.x, jugador.global_position.z)
		var region := Suelo.region_en(jugador,jugador.global_position)
		if region!=null and region.has_meta("pueblo_unificado"):
			var centro_pueblo: Vector3 = region.get_meta("origen_plano")
			var junco: bool = str(region.get_meta("nombre_escenario"))=="Puerto Junco"
			for trazado: Dictionary in region.get_meta("calles_del_plano",[]):
				for i in trazado.puntos.size()-1:
					var a := Vector2(trazado.puntos[i][0],trazado.puntos[i][1])
					var b := Vector2(trazado.puntos[i+1][0],trazado.puntos[i+1][1])
					var pasos := maxi(1,ceili(a.distance_to(b)/1.5))
					for n in pasos+1:
						var cerca := Vector2(centro_pueblo.x,centro_pueblo.z)+a.lerp(b,float(n)/pasos)-origen
						if cerca.length()<radio_mundo-2:draw_circle(_punto(cerca),1.6,Color(.91,.78,.52,.82))
			for i in (0 if region.has_meta("calles_del_plano") else 96):
				var x := -32+i*1.5 if junco else -35+i*.65
				var z := 8*(1-smoothstep(22,43,x)) if junco else 0.0
				var cerca := Vector2(centro_pueblo.x+x,centro_pueblo.z+z)-origen
				if cerca.length()<radio_mundo-2:draw_circle(_punto(cerca),1.6,Color(.91,.78,.52,.82))
		if region!=null and region.has_meta("sentido_del_recorrido") and not region.has_meta("calles_del_plano"):
			for i in 47:
				var p := region.to_global(Vector3(-34+i*1.5,0,float(region.get_meta("centro_camino",0.0))))
				var cerca := Vector2(p.x,p.z)-origen
				if cerca.length()<radio_mundo-2: draw_circle(_punto(cerca),1.6,Color(.91,.78,.52,.82))
		if jugador.get_parent().scene_file_path == "res://mundo/salbruma/salbruma.tscn":
			for camino: Array in [TRAZADO.CAMINO, TRAZADO.RIBERA, TRAZADO.HACIA_MARISMAS, TRAZADO.HACIA_ALBOR, TRAZADO.HACIA_MONTANA]:
				for i in range(1, camino.size()):
					var a: Vector2 = camino[i - 1]
					var b: Vector2 = camino[i]
					var pasos := maxi(1, ceili(a.distance_to(b) / 1.5))
					for n in pasos + 1:
						var local := a.lerp(b, float(n) / pasos) - origen
						if local.length() < radio_mundo - 2.0:
							draw_circle(_punto(local), 1.6, Color(.91, .78, .52, .82))
		for grupo in get_tree().get_nodes_in_group("manadas") + get_tree().get_nodes_in_group("reconocimiento_de_junco"):
			for animal: Node3D in grupo.get_children():
				if not animal is CharacterBody3D or not animal.is_inside_tree() or animal.is_queued_for_deletion():
					continue
				var local := Vector2(animal.global_position.x, animal.global_position.z) - origen
				if local.length() < radio_mundo - 2.0:
					draw_circle(_punto(local), 2.3, Color("d88569") if int(animal.get("nivel_hostil")) > 0 else Color("d8d4b0"))
		for persona: Node3D in get_tree().get_nodes_in_group("personajes_con_nombre"):
			if not persona.is_visible_in_tree(): continue
			if persona.is_in_group("puntos_descanso"):
				continue
			var local := Vector2(persona.global_position.x, persona.global_position.z) - origen
			if local.length() < radio_mundo - 2.0:
				draw_circle(_punto(local), 2.6, DORADO)
		for vigia: Node3D in get_tree().get_nodes_in_group("centinelas_de_sigilo"):
			if not vigia.is_visible_in_tree() or vigia.is_queued_for_deletion(): continue
			var cerca := Vector2(vigia.global_position.x,vigia.global_position.z)-origen
			if cerca.length()<radio_mundo-2: draw_circle(_punto(cerca),3,Color("ef765d") if float(vigia.get("sospecha"))>.1 else Color("dbb86f"))
		for descanso: Node3D in get_tree().get_nodes_in_group("puntos_descanso"):
			var local := Vector2(descanso.global_position.x, descanso.global_position.z) - origen
			if local.length() < radio_mundo - 2:
				var centro_descanso := _punto(local)
				draw_line(centro_descanso - Vector2(4,0), centro_descanso + Vector2(4,0), Color("9cdbbd"), 2)
				draw_line(centro_descanso - Vector2(0,4), centro_descanso + Vector2(0,4), Color("9cdbbd"), 2)
		if jugador.get_parent().scene_file_path == "res://mundo/salbruma/salbruma.tscn" and Encargos.estado_de(preload("res://encargos/puerto_junco_guardia_asaltantes.tres")) == Encargos.Estado.ACTIVO:
			var destino := TRAZADO.RECONOCIMIENTO_JUNCO
			var en_junco: bool = region!=null and str(region.get_meta("nombre_escenario",""))=="Puerto Junco"
			if en_junco:
				destino = Vector2(84,900)
				var menor := INF
				for animal in jugador.get_parent().get_node("Asaltantes").get_children():
					if not animal is CharacterBody3D or animal.is_queued_for_deletion():continue
					var posicion_recon := Vector2(animal.global_position.x,animal.global_position.z)
					var distancia_recon := posicion_recon.distance_squared_to(origen)
					if distancia_recon<menor:
						menor = distancia_recon
						destino = posicion_recon
			var hacia_caleta: Vector2 = destino - origen
			var punto_caleta := _punto(hacia_caleta.limit_length(radio_mundo - 4))
			if not TRAZADO.en_refugio(origen):
				draw_circle(punto_caleta,5,Color("e2a25d"))
				draw_string(_fuente,punto_caleta+Vector2(-24,-9),"Klaimyr" if en_junco else "Junco",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("ffdfae"))
		var modelo := jugador.get_node_or_null("Modelo") as Node3D
		var giro := modelo.global_rotation.y if modelo else jugador.global_rotation.y
		var punta := Vector2(-sin(giro), -cos(giro))
		var lado := punta.orthogonal()
		draw_colored_polygon(PackedVector2Array([centro + punta * 9, centro - punta * 5 + lado * 5, centro - punta * 5 - lado * 5]), Color("d2f2e7"))
	_dibujar_marco()

func _dibujar_marco() -> void:
	var centro:=size*.5
	var radio:=size.x*.5-22.0
	draw_arc(centro, radio + 5, 0, TAU, 80, DORADO, 1.5, true)
	draw_arc(centro, radio + 1, 0, TAU, 80, Color(.86, .76, .55, .4), 1, true)
	for i in 16:
		var direccion := Vector2(sin(i * TAU / 16), -cos(i * TAU / 16))
		draw_line(centro + direccion * (radio + 7), centro + direccion * (radio + (12 if i % 4 == 0 else 9)), DORADO, 1)
	for par: Array in [["N",Vector2(-5,-radio-14)],["S",Vector2(-4,radio+23)],["O",Vector2(-radio-21,5)],["E",Vector2(radio+14,5)]]:
		draw_string(_fuente, centro + par[1], par[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, DORADO)

func _dibujar_local(datos: Dictionary) -> void:
	if size.x<=52.0 or float(datos.get("radio",0))<=0:return
	var origen: Vector2=datos.origen
	var radio: float=datos.radio
	var centro:=size*.5;var escala: float=(size.x*.5-24)/radio
	var circulo:=PackedVector2Array()
	for i in 32:circulo.append(centro+Vector2(cos(TAU*i/32),sin(TAU*i/32))*(size.x*.5-24))
	for casa: Rect2 in datos.get("edificios",[]):
		var r:=Rect2(centro+(casa.position-origen)*escala,casa.size*escala)
		var poligono:=PackedVector2Array([r.position,r.position+Vector2(r.size.x,0),r.end,r.position+Vector2(0,r.size.y)])
		# El recorte puede devolver vértices coincidentes en los bordes tangentes.
		# Enviar triángulos validados evita volver a triangular un contorno degenerado en el render.
		for parte: PackedVector2Array in Geometry2D.intersect_polygons(poligono,circulo):
			for triangulo: PackedVector2Array in triangulos_validos(parte):draw_primitive(triangulo,PackedColorArray([Color(.46,.36,.24,.5)]),PackedVector2Array())
	for calle: Array in datos.get("calles",[]):
		for i in calle.size()-1:
			var a: Vector2=calle[i]-origen;var b: Vector2=calle[i+1]-origen
			for j in 25:
				var p:=a.lerp(b,j/24.0)
				if p.length()<radio-1:draw_circle(centro+p*escala,1.4,Color("b49a70"))
	for recinto: Dictionary in datos.get("circulos",[]):
		for i in 64:
			var angulo:=TAU*i/64.0
			if absf(wrapf(angulo-PI,-PI,PI))<.30:continue
			var p: Vector2=recinto.centro+Vector2(cos(angulo),sin(angulo))*float(recinto.radio)-origen
			if p.length()<radio-1:draw_circle(centro+p*escala,1.1,DORADO)
	var objetivo: Dictionary=datos.get("objetivo",{})
	if not objetivo.is_empty():
		var hacia: Vector2=objetivo.posicion-origen
		var punto:=centro+hacia.limit_length(radio-4)*escala
		draw_circle(punto,5,DORADO);draw_string(_fuente,punto+Vector2(-2,4),"!",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("241c10"))
		var texto: String=objetivo.nombre+" · %d m"%roundi(hacia.length())
		draw_string(_fuente,centro+Vector2(-75,size.x*.29),texto,HORIZONTAL_ALIGNMENT_LEFT,150,14,DORADO)
	var giro: float=datos.get("giro",0.0)
	var frente:=Vector2(-sin(giro),-cos(giro));var lado:=frente.orthogonal()
	draw_colored_polygon(PackedVector2Array([centro+frente*8,centro-frente*5+lado*4,centro-frente*5-lado*4]),Color("d2f2e7"))

static func triangulos_validos(poligono: PackedVector2Array) -> Array[PackedVector2Array]:
	var resultado: Array[PackedVector2Array]=[]
	if poligono.size()<3:return resultado
	var limpio:=PackedVector2Array()
	for p in poligono:
		if not p.is_finite():return resultado
		if limpio.is_empty() or limpio[-1].distance_squared_to(p)>.000001:limpio.append(p)
	if limpio.size()>1 and limpio[0].distance_squared_to(limpio[-1])<.000001:limpio.remove_at(limpio.size()-1)
	if limpio.size()<3:return resultado
	var indices:=Geometry2D.triangulate_polygon(limpio)
	for i in range(0,indices.size(),3):
		var a:=limpio[indices[i]];var b:=limpio[indices[i+1]];var c:=limpio[indices[i+2]]
		if absf((b-a).cross(c-a))>.000001:resultado.append(PackedVector2Array([a,b,c]))
	return resultado
