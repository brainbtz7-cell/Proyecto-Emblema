extends RefCounted
## Plano local del recorte separado: nunca lo presenta como un barrio contiguo a Albor.
static func dibujar(lienzo: Control, jugador: Node3D, marco: Rect2, fuente: Font) -> void:
	var terreno := Suelo.region_en(jugador,jugador.global_position).get_node("Terreno") as Terreno
	var origen := Vector2(terreno.global_position.x,terreno.global_position.z)
	for j in 48:
		for i in 64:
			var local := Vector2(float(i)/64,float(j)/48)*Vector2(90,70)-Vector2(45,35)
			var p := local+origen
			var h := terreno.altura_en(p.x,p.y)
			var tono := Color("446b74") if h<0 else Color("c0a879")
			lienzo.draw_rect(Rect2(marco.position+Vector2(i,j)*marco.size/Vector2(64,48),marco.size/Vector2(64,48)+Vector2.ONE),tono)
	var bote := marco.position+(Vector2(-31,0)+Vector2(45,35))/Vector2(90,70)*marco.size
	lienzo.draw_circle(bote,6,Color("f3cd7c"))
	lienzo.draw_string(fuente,bote+Vector2(-45,28),"Barca de retorno",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("fff0d0"))
	var p := Vector2(jugador.global_position.x,jugador.global_position.z)-origen
	lienzo.draw_circle(marco.position+(p+Vector2(45,35))/Vector2(90,70)*marco.size,6,Color("adf4f0"))
	lienzo.draw_string(fuente,marco.position+Vector2(20,32),"REFUGIO DE LOS ASALTANTES",HORIZONTAL_ALIGNMENT_LEFT,-1,26,Color("fff0d0"))
