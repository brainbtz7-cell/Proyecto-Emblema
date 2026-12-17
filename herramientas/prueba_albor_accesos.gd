extends "res://herramientas/prueba_redistribucion_albor.gd"
## Recorre las puertas con el protagonista real y comprueba los huecos laterales de la salida.
func revisar_modulos(casas: Array[Node3D]) -> void:
	await super.revisar_modulos(casas)
	for casa: Node3D in casas:
		var interior:=casa.get_node("InteriorHabitable")
		var planta: Vector2=casa.get_meta("planta")
		var desde:=casa.to_global(Vector3(0,.4,planta.y*.5+6.0))
		var hasta:=casa.to_global(Vector3(0,.4,0))
		await andar(desde,hasta,"entrada amplia de vivienda "+str(casa.name))
		verificar(interior.dentro and interior.sala.visible and not interior.modelo.visible,"interior abierto sin salto: "+str(casa.name))
		await andar(hasta,desde,"retorno al porche "+str(casa.name))
		verificar(not interior.dentro and interior.modelo.visible,"fachada completa al salir: "+str(casa.name))
	var salida:=albor.get_node("SalidaAlSendero")
	verificar(absf(albor.distribucion.invertir(salida.position).x+40)<.01,"el límite de viaje coincide con el cerco")
	for z: float in [-141,-130]:
		var inicio: Vector3=sitio(Vector2(-36,z))+Vector3.UP*.1
		jugador.teletransportar(inicio);await cuadros(3)
		var direccion:=Vector3.LEFT
		for i in 100:
			mover(direccion)
			if i==20:Input.action_press("saltar")
			if i==22:Input.action_release("saltar")
			await physics_frame
		mover(Vector3.ZERO)
		var q: Vector3=albor.distribucion.invertir(jugador.global_position-albor.desplazamiento)
		verificar(q.x>-40.1 and albor.contiene(jugador.global_position),"cerco impide el rodeo lateral incluso saltando: "+str(z))
	var leyendas:=mundo.get_node("MaestroYLeyendas")
	var registros:=registros_previos();registros.append({"id":"animales_raros","estado":1})
	gestor.desde_diccionario({"encargos":registros});leyendas._sincronizar()
	await cuadros(10)
	verificar(is_instance_valid(leyendas.ejemplar) and Vector2(leyendas.ejemplar.global_position.x,leyendas.ejemplar.global_position.z).distance_to(Vector2(-150,-25))<2,"primera leyenda en la colina al oeste de Marismas")
	verificar(leyendas.ejemplar.global_position.y>15,"Uscita azul sobre la colina, no en la planicie de Llegada")
	gestor.desde_diccionario({"encargos":registros_previos()});await cuadros(4)
