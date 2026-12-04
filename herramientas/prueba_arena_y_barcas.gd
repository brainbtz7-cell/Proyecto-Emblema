extends "res://herramientas/prueba_interiores_junco.gd"
## Reproduce el acceso, las fachadas y el salto/uso real de ambas barcas con datos independientes.
func matas_en(rectangulo: Rect2) -> int:
	var cantidad := 0
	for lote: MultiMeshInstance3D in mundo.get_node("Pasto").get_children():
		for transformacion: Transform3D in lote.get_meta("posiciones_originales",[]):
			var p := lote.to_global(transformacion.origin)
			if rectangulo.has_point(Vector2(p.x,p.z)):cantidad += 1
	return cantidad
func colocar(p: Vector3) -> void:
	jugador.teletransportar(p)
	jugador.camara.rotation.y = 0
	await fisica(40)
func correr() -> void:
	Sonido.silencio = true
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.ruta = "res://.godot/qa_arena_barcas_%d.json"%OS.get_process_id()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(45)
	mundo = current_scene
	jugador = mundo.get_node("Jugador")
	interfaz = root.get_node("Interfaz")
	var junco: Node3D = mundo.get_node("Junco")
	var paso: Node3D = junco.acceso
	verificar(paso.get_node_or_null("DestinoEnSuelo")==null,"el rótulo enterrado ya no existe en el ingreso de Junco")
	var marcas: MeshInstance3D = paso.get_node("LineaPunteada/MarcasSobreElRelieve")
	var vertices: PackedVector3Array = marcas.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var elevadas := true
	for vertice in vertices:
		var p := marcas.to_global(vertice)
		elevadas = elevadas and p.y>mundo.get_node("Terreno").altura_en(p.x,p.z)+.035
	verificar(elevadas and vertices.size()>=48,"marcas punteadas adaptadas al suelo, sin intersección")
	var este := matas_en(Rect2(16,36,20,15))
	var oeste := matas_en(Rect2(-36,36,20,15))
	print("PASTO_BAJIOS: este=",este," oeste=",oeste)
	verificar(este>0 and oeste>este*2,"césped disperso en la arena y mayor presencia al oeste")
	verificar(not junco.get_node("VistaDeBajios").find_children("*","MultiMeshInstance3D",true,false).is_empty(),"la vista de regreso utiliza el césped real del camino")
	var mercado: Node3D = mundo.get_node("Junco/Llegada/Arquitectura/CasaPrincipal")
	await colocar(mercado.to_global(Vector3(0,.9,4)))
	verificar(mercado.find_child("Techo",true,false).visible,"la galería del mercado mantiene su techo")
	verificar(jugador.camara._edificio==null,"la galería abierta no dispara la cámara interior")
	var jefe: Node3D = mundo.get_node("Junco/Plaza/Arquitectura/CasaDelJefe")
	await colocar(jefe.to_global(Vector3(0,.9,4)))
	verificar(jefe.find_child("Techo",true,false).visible,"casa del jefe completa antes de cruzar la puerta")
	await colocar(jefe.to_global(Vector3(-2,.9,0)))
	verificar(not jefe.find_child("Techo",true,false).visible and jefe.contiene(jugador.global_position),"interior del jefe sigue visible al entrar realmente")
	var rama: Node3D = mundo.get_node("RamaKlaimyr")
	var barcas: Array = junco.etapas[2].barcas
	verificar(barcas.size()==2,"ambos botes del muelle tienen un casco físico")
	var principal: Node3D = rama.acceso_bastion
	await colocar(principal.embarcacion.punto_de_embarque())
	verificar(not principal._zona.disponible,"estar a bordo no evita el requisito de la misión")
	var registros: Array[Dictionary] = []
	var cadena := preload("res://encargos/cadenas/puerto_junco.tres")
	for i in 5:
		var e: Resource = load("res://encargos/%s.tres"%cadena.encargos[i])
		registros.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	registros.append({"id":"puerto_junco_tablon_rescate","estado":1,"avance":0})
	root.get_node("Encargos").desde_diccionario({"encargos":registros})
	for acceso in [principal,rama.get_node("AccesoBastionNorte")]:
		var barca: Node3D = acceso.embarcacion
		await colocar(barca.to_global(Vector3(-1.1,1.3,-2.2)))
		verificar(jugador.is_on_floor() and not acceso._zona.disponible,"no permite embarcar desde el muelle: "+str(barca.name))
		await tecla_e()
		verificar(not interfaz.dialogo.abierto and not interfaz.en_travesia,"E fuera del casco no inicia viaje")
		Input.action_press("saltar")
		Input.action_press("mover_derecha")
		await fisica(ceili(2.2/jugador.velocidad*60))
		Input.action_release("mover_derecha")
		Input.action_release("saltar")
		await fisica(90)
		print("BARCA_APOYO: ",barca.to_local(jugador.global_position)," suelo=",jugador.is_on_floor())
		verificar(barca.permite_embarcar(jugador) and not jugador.nadando,"salta al casco, aterriza y permanece apoyado")
		verificar(acceso._zona.disponible,"E solo se habilita al estar dentro con la misión activa")
		Input.action_press("saltar")
		await fisica(6)
		verificar(not acceso._zona.disponible,"no permite viajar mientras se salta sobre el bote")
		Input.action_release("saltar")
		await fisica(90)
		verificar(barca.permite_embarcar(jugador) and acceso._zona.disponible,"recupera E al volver a apoyar los pies dentro")
	await colocar(principal.embarcacion.punto_de_embarque())
	await tecla_e()
	verificar(interfaz.dialogo.abierto,"E desde dentro abre la advertencia de peligro")
	interfaz.dialogo._terminar_de_escribir()
	await fisica(3)
	interfaz.dialogo.get_node("Caja/Columna/Opciones").get_child(0).pressed.emit()
	await fisica(130)
	verificar(Suelo.region_en(jugador,jugador.global_position)==rama.recinto,"el viaje desde la barca lleva al Bastión")
	verificar(not FileAccess.file_exists(guardado.ruta),"no escribe una partida de aventura")
	print("ARENA_BARCAS_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
