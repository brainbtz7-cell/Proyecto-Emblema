extends "res://herramientas/prueba_albor_accesos.gd"
## Comprueba el suelo compartido, el canal del cayo y los nuevos cierres del perímetro.
func revisar_modulos(casas: Array[Node3D]) -> void:
	await super.revisar_modulos(casas)
	var continente: Terreno=mundo.get_node("Terreno")
	verificar(continente.preparado_en_uso and albor.terreno.preparado_en_uso and mundo.get_node("Junco/Terreno").preparado_en_uso,"tres terrenos preparados válidos al arrancar")
	for casa: Node3D in casas:
		var planta: Vector2=casa.get_meta("planta")
		var apoyada:=true;var coinciden:=true
		for x: float in [-.4,.4]:
			for z: float in [-.4,.4]:
				var local:=Vector3(planta.x*x,0,planta.y*z)
				var exterior: Vector3=casa.to_global(local)-albor.desplazamiento
				var alto:=continente.altura_en(exterior.x,exterior.z)
				apoyada=apoyada and absf(alto-casa.global_position.y)<.4
				coinciden=coinciden and absf(alto-albor.terreno.altura_en(exterior.x,exterior.z+1500))<.001
		verificar(apoyada,"terreno bajo toda la vivienda exterior: "+str(casa.name))
		verificar(coinciden,"misma altura dentro y fuera: "+str(casa.name))
	verificar(mundo.get_node("Krabchios").get_child_count()>=7,"siete Krabchio conservados")
	for p: Vector2 in [Vector2(20,-103),Vector2(13,-103),Vector2(27,-103),Vector2(20,-97)]:
		verificar(continente.altura_en(p.x,p.y)>.3,"cayo conserva suelo seco: "+str(p))
	for p: Vector2 in [Vector2(20,-116),Vector2(3,-103),Vector2(37,-103)]:
		verificar(continente.altura_en(p.x,p.y)<0,"canal del cayo permanece abierto: "+str(p))
	var muelle:=sitio(Vector2(26,-142))
	var rayo:=PhysicsRayQueryParameters3D.create(muelle+Vector3.UP*8,muelle-Vector3.UP*8,1)
	var apoyo:=jugador.get_world_3d().direct_space_state.intersect_ray(rayo)
	verificar(not apoyo.is_empty(),"muelle mantiene su apoyo físico")
	for q: Vector2 in [Vector2(-28,-117),Vector2(12,-121),Vector2(21,-153),Vector2(-30,-169)]:
		var punto:=sitio(q)+Vector3.UP*.8
		var d:=Vector3(0,0,1) if q.y>-130 else Vector3(1,0,0) if q.x>15 else Vector3(0,0,-1)
		var consulta:=PhysicsRayQueryParameters3D.create(punto-d*2,punto+d*2,1)
		verificar(not jugador.get_world_3d().direct_space_state.intersect_ray(consulta).is_empty(),"cierre físico contextualizado por cerco: "+str(q))

	jugador.camara.rotation.y=0
	var paso: Node3D=albor.get_node("SalidaAlSendero")
	jugador.teletransportar(paso.global_position+Vector3(2,.2,0));await cuadros(3)
	for i in 70:mover(Vector3.LEFT);await physics_frame
	mover(Vector3.ZERO);await cuadros(90)
	verificar(jugador.global_position.z<1000,"cruce real por el cerco devuelve al Sendero")
	jugador.teletransportar(albor.acceso.global_position+Vector3(-2,.2,0));await cuadros(3)
	for i in 70:mover(Vector3.RIGHT);await physics_frame
	mover(Vector3.ZERO);await cuadros(90)
	verificar(albor.contiene(jugador.global_position),"cruce real de retorno entra al pueblo")
