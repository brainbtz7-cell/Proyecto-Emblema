extends RefCounted
## Plano local del recorte separado: nunca lo presenta como un barrio contiguo a Albor.
static func dibujar(lienzo: Control, jugador: Node3D, marco: Rect2, fuente: Font) -> void:
	var region := Suelo.region_en(jugador,jugador.global_position)
	var terreno := region.get_node("Terreno") as Terreno
	var origen := Vector2(terreno.global_position.x,terreno.global_position.z)
	for j in 48:
		for i in 64:
			var local := Vector2(float(i)/64,float(j)/48)*Vector2(90,70)-Vector2(45,35)
			var p := local+origen
			var h := terreno.altura_en(p.x,p.y)
			var tono: Color = Color("446b74") if h<0 else region.get_meta("color_plano",Color("c0a879"))
			lienzo.draw_rect(Rect2(marco.position+Vector2(i,j)*marco.size/Vector2(64,48),marco.size/Vector2(64,48)+Vector2.ONE),tono)
	var sentido := int(region.get_meta("sentido_del_recorrido",1))
	var anterior: Vector2 = region.get_meta("paso_anterior_pos",Vector2(-31*sentido,0))
	var bote := marco.position+(anterior+Vector2(45,35))/Vector2(90,70)*marco.size
	if not bool(region.get_meta("sin_pasos_lineales",false)):
		lienzo.draw_circle(bote,6,Color("f3cd7c"))
		lienzo.draw_string(fuente,bote+Vector2(-45,28),"Paso anterior",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("fff0d0"))
	var p := Vector2(jugador.global_position.x,jugador.global_position.z)-origen
	lienzo.draw_circle(marco.position+(p+Vector2(45,35))/Vector2(90,70)*marco.size,6,Color("adf4f0"))
	lienzo.draw_string(fuente,marco.position+Vector2(20,32),str(region.get_meta("nombre_escenario", "Etapa")),HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("fff0d0"))
	if not bool(region.get_meta("etapa_final",false)):
		var siguiente: Vector2 = region.get_meta("paso_siguiente_pos",Vector2(32*sentido,0))
		var salida := marco.position+(siguiente+Vector2(45,35))/Vector2(90,70)*marco.size
		lienzo.draw_circle(salida,6,Color("f3cd7c"))
		lienzo.draw_string(fuente,salida+Vector2(-110,28),"Paso siguiente",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("fff0d0"))
	for persona: Node3D in jugador.get_tree().get_nodes_in_group("personajes_con_nombre"):
		if not persona.is_visible_in_tree() or not region.contiene(persona.global_position): continue
		var punto := Vector2(persona.global_position.x,persona.global_position.z)-origen
		var dibujo := marco.position+(punto+Vector2(45,35))/Vector2(90,70)*marco.size
		lienzo.draw_circle(dibujo,4,Color("9cdbbd") if persona.is_in_group("puntos_descanso") else Color("f3cd7c"))
	for punto: Dictionary in region.get_meta("puntos_del_plano",[]):
		var dibujo: Vector2 = marco.position+(Vector2(punto.posicion)+Vector2(45,35))/Vector2(90,70)*marco.size
		lienzo.draw_circle(dibujo,5,Color("f3cd7c"))
		lienzo.draw_string(fuente,dibujo+Vector2(10,0),str(punto.nombre),HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("fff0d0"))
	for defensa: Node3D in jugador.get_tree().get_nodes_in_group("defensas_de_junco"):
		if not region.contiene(defensa.global_position) or not defensa.pendiente():continue
		var punto := Vector2(defensa.global_position.x,defensa.global_position.z)-origen
		var dibujo := marco.position+(punto+Vector2(45,35))/Vector2(90,70)*marco.size
		lienzo.draw_circle(dibujo,5,Color("e4b578"))
		lienzo.draw_string(fuente,dibujo+Vector2(8,-6),"Reforzar · "+str(defensa.sitio),HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("fff0d0"))
	var emboscada := jugador.get_parent().get_node_or_null("Emboscada") as Node3D
	if emboscada and region.contiene(emboscada.global_position) and Encargos.estado_de(emboscada.encargo)==Encargos.Estado.ACTIVO:
		var punto := Vector2(emboscada.global_position.x,emboscada.global_position.z)-origen
		var dibujo := marco.position+(punto+Vector2(45,35))/Vector2(90,70)*marco.size
		lienzo.draw_circle(dibujo,6,Color("e5a178"))
		lienzo.draw_string(fuente,dibujo+Vector2(8,-8),"Investigar",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("fff0d0"))
