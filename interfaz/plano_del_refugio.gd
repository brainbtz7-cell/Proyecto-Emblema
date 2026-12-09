extends RefCounted
## Plano local del recorte separado: nunca lo presenta como un barrio contiguo a Albor.
static func dibujar(lienzo: Control, jugador: Node3D, marco: Rect2, fuente: Font) -> void:
	var region := Suelo.region_en(jugador,jugador.global_position)
	var terreno := region.get_node("Terreno") as Terreno
	var centro: Vector3 = region.get_meta("origen_plano",terreno.global_position)
	var origen := Vector2(centro.x,centro.z)
	var rect: Rect2 = region.get_meta("plano_rect",Rect2(-45,-35,90,70))
	for j in 48:
		for i in 64:
			var local := Vector2(float(i)/64,float(j)/48)*rect.size+rect.position
			var p := local+origen
			var h := terreno.altura_en(p.x,p.y)
			var tono: Color = Color("446b74") if h<0 else region.get_meta("color_plano",Color("c0a879"))
			lienzo.draw_rect(Rect2(marco.position+Vector2(i,j)*marco.size/Vector2(64,48),marco.size/Vector2(64,48)+Vector2.ONE),tono)
	if region.has_meta("pueblo_unificado"):
		var calle := PackedVector2Array()
		var junco := str(region.get_meta("nombre_escenario"))=="Puerto Junco"
		for i in 80:
			var x := -32+i*1.78 if junco else -35+i*.78
			var z := 8*(1-smoothstep(22,43,x)) if junco else 0.0
			calle.append(marco.position+(Vector2(x,z)-rect.position)/rect.size*marco.size)
		if region.has_meta("calles_del_plano"):
			for trazado: Dictionary in region.get_meta("calles_del_plano"):
				var puntos := PackedVector2Array()
				var ancho := maxf(2,float(trazado.ancho)/rect.size.x*marco.size.x)
				var limite := marco.grow(-ancho/2)
				for punto: Array in trazado.puntos:
					var dibujo := marco.position+(Vector2(punto[0],punto[1])-rect.position)/rect.size*marco.size
					puntos.append(dibujo.clamp(limite.position,limite.end))
				if puntos.size()>1:lienzo.draw_polyline(puntos,Color("dbc29a"),ancho,true)
		else:lienzo.draw_polyline(calle,Color("dbc29a"),6,true)
		for casa: Dictionary in region.get_meta("casas_del_plano",[]):
			var poligono := PackedVector2Array()
			for esquina in [Vector2(-.5,-.5),Vector2(.5,-.5),Vector2(.5,.5),Vector2(-.5,.5)]:
				var punto: Vector2 = Vector2(casa.posicion)+(esquina*Vector2(casa.planta)).rotated(-float(casa.giro))
				poligono.append(marco.position+(punto-rect.position)/rect.size*marco.size)
			lienzo.draw_colored_polygon(poligono,Color("8c7654"))
			lienzo.draw_polyline(poligono+PackedVector2Array([poligono[0]]),Color("65563e"),1.5,true)
	var sentido := int(region.get_meta("sentido_del_recorrido",1))
	var anterior: Vector2 = region.get_meta("paso_anterior_pos",Vector2(-31*sentido,0))
	var bote := marco.position+(anterior-rect.position)/rect.size*marco.size
	if not region.has_meta("pueblo_unificado") and not bool(region.get_meta("sin_pasos_lineales",false)):
		lienzo.draw_circle(bote,6,Color("f3cd7c"))
		lienzo.draw_string(fuente,bote+Vector2(-45,28),"Paso anterior",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("fff0d0"))
	var p := Vector2(jugador.global_position.x,jugador.global_position.z)-origen
	lienzo.draw_circle(marco.position+(p-rect.position)/rect.size*marco.size,6,Color("adf4f0"))
	lienzo.draw_string(fuente,marco.position+Vector2(20,32),str(region.get_meta("nombre_escenario", "Etapa")),HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("fff0d0"))
	if not region.has_meta("pueblo_unificado") and not bool(region.get_meta("etapa_final",false)):
		var siguiente: Vector2 = region.get_meta("paso_siguiente_pos",Vector2(32*sentido,0))
		var salida := marco.position+(siguiente-rect.position)/rect.size*marco.size
		lienzo.draw_circle(salida,6,Color("f3cd7c"))
		lienzo.draw_string(fuente,salida+Vector2(-110,28),"Paso siguiente",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("fff0d0"))
	for persona: Node3D in jugador.get_tree().get_nodes_in_group("personajes_con_nombre"):
		if not persona.is_visible_in_tree() or not region.contiene(persona.global_position): continue
		var punto := Vector2(persona.global_position.x,persona.global_position.z)-origen
		var dibujo := marco.position+(punto-rect.position)/rect.size*marco.size
		lienzo.draw_circle(dibujo,4,Color("9cdbbd") if persona.is_in_group("puntos_descanso") else Color("f3cd7c"))
	for punto: Dictionary in region.get_meta("puntos_del_plano",[]):
		var dibujo: Vector2 = marco.position+(Vector2(punto.posicion)-rect.position)/rect.size*marco.size
		dibujo = dibujo.clamp(marco.position+Vector2.ONE*6,marco.end-Vector2.ONE*6)
		lienzo.draw_circle(dibujo,5,Color("f3cd7c"))
		var texto := str(punto.nombre)
		var ancho := fuente.get_string_size(texto,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
		var etiqueta := Vector2(clampf(dibujo.x+10,marco.position.x+8,marco.end.x-ancho-8),dibujo.y-8)
		lienzo.draw_string(fuente,etiqueta,texto,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("fff0d0"))
	for grupo in jugador.get_tree().get_nodes_in_group("reconocimiento_de_junco"):
		for rival in grupo.get_children():
			if not rival is CharacterBody3D or rival.is_queued_for_deletion() or not region.contiene(rival.global_position):continue
			var lugar_rival := Vector2(rival.global_position.x,rival.global_position.z)-origen
			lienzo.draw_circle(marco.position+(lugar_rival-rect.position)/rect.size*marco.size,5,Color("e68f77"))
	for defensa: Node3D in jugador.get_tree().get_nodes_in_group("defensas_de_junco"):
		if not region.contiene(defensa.global_position) or not defensa.pendiente():continue
		var punto := Vector2(defensa.global_position.x,defensa.global_position.z)-origen
		var dibujo := marco.position+(punto-rect.position)/rect.size*marco.size
		lienzo.draw_circle(dibujo,5,Color("e4b578"))
		lienzo.draw_string(fuente,dibujo+Vector2(8,-6),"Reforzar · "+str(defensa.sitio),HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("fff0d0"))
	var emboscada := jugador.get_parent().get_node_or_null("Emboscada") as Node3D
	if emboscada and region.contiene(emboscada.global_position) and Encargos.estado_de(emboscada.encargo)==Encargos.Estado.ACTIVO:
		var punto := Vector2(emboscada.global_position.x,emboscada.global_position.z)-origen
		var dibujo := marco.position+(punto-rect.position)/rect.size*marco.size
		lienzo.draw_circle(dibujo,6,Color("e5a178"))
		lienzo.draw_string(fuente,dibujo+Vector2(8,-8),"Investigar",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("fff0d0"))
