extends "res://herramientas/prueba_tablones_y_accesos.gd"
func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	interfaz=root.get_node("Interfaz")
	change_scene_to_file("res://mundo/terreno_de_prueba.tscn")
	await scene_changed
	await cuadros(40)
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	var paraje: Script=load("res://mundo/cumbre/paraje_de_cumbre.gd")
	var ascenso: Node3D=paraje.new()
	ascenso.name="AscensoDeEnsayo"
	ascenso.ascenso=true
	ascenso.position=Vector3(600,40,600)
	mundo.add_child(ascenso)
	await cuadros(4)
	verificar(ascenso.puentes.size()==3 and ascenso.consultas.size()==3,"tres pasos físicos en el ascenso")
	verificar(ascenso.puentes.all(func(p: Node3D) -> bool:return not p.visible),"el camino antiguo empieza derrumbado")
	var datos: Dictionary=ascenso.a_diccionario()
	verificar(datos.pasos_instalados.is_empty(),"ningún paso se instala por visitar el tramo")
	jugador.doble_salto=false
	for i in 3:
		ascenso.mostrar_paso(i,true)
		await cuadros(3)
		var x: float=ascenso.RELIEVE.CORTES[i]
		var a := Vector3(x-5,ascenso.terreno.call("altura_del_camino",x-5)+.2,0)
		var b := Vector3(x+5,ascenso.terreno.call("altura_del_camino",x+5)+.2,0)
		await andar(ascenso.to_global(a),ascenso.to_global(b),"pasarela %d sin doble salto"%(i+1))
	datos=ascenso.a_diccionario()
	ascenso.desde_diccionario({})
	await cuadros(2)
	verificar(ascenso.puentes.all(func(p: Node3D) -> bool:return not p.visible),"restaurar vacío no inventa anclajes")
	ascenso.desde_diccionario(JSON.parse_string(JSON.stringify(datos)))
	await cuadros(2)
	verificar(ascenso.puentes.all(func(p: Node3D) -> bool:return p.visible),"los tres pasos conservan su estado")
	jugador.teletransportar(ascenso.to_global(Vector3(-27,2,0)))
	await cuadros(20)
	jugador.teletransportar(ascenso.to_global(Vector3(-14,-3,0)))
	await cuadros(3)
	verificar(ascenso.to_local(jugador.global_position).y>0,"caída de montaña recupera apoyo local sin caer al mapa costero")
	var meseta: Node3D=paraje.new()
	meseta.name="MesetaDeEnsayo"
	meseta.position=Vector3(960,54,600)
	mundo.add_child(meseta)
	var modelo := preload("res://fauna/modelos/serrabeak/serrabeak.tscn").instantiate()
	modelo.position=Vector3(0,1.25,0)
	meseta.add_child(modelo)
	await cuadros(8)
	verificar(modelo.esqueleto!=null and modelo._huesos.has("MusloDD") and modelo._huesos.has("MusloDI") and modelo._huesos.has("MusloTD") and modelo._huesos.has("MusloTI"),"Serrabeak conserva cuatro patas aviares articuladas")
	verificar(modelo._huesos.has("AlaD") and modelo._huesos.has("AlaI"),"alas propias de equilibrio")
	verificar(meseta.tableta!=null and meseta.tableta.mesh!=null,"Tableta incrustada en la pared, sin inscripción inventada")
	if "--capturas" in OS.get_cmdline_user_args():
		root.position=Vector2i(-20000,-20000)
		root.size=Vector2i(1600,1000)
		jugador.teletransportar(ascenso.to_global(Vector3(-25,3,1)))
		await cuadros(25)
		await fotografiar("ascenso",ascenso.to_global(Vector3(-3,27,26)),ascenso.to_global(Vector3(0,8,0)))
		jugador.teletransportar(meseta.to_global(Vector3(-6,1.5,5)))
		await cuadros(20)
		await fotografiar("serrabeak",meseta.to_global(Vector3(8,7,-6)),meseta.to_global(Vector3(0,3,0)))
		await fotografiar("tableta",meseta.to_global(Vector3(21,7,6)),meseta.to_global(Vector3(27,5,-3)))
	print("ASCENSO_FINAL: ",fallos==0," · ",total," comprobaciones")
	quit(0 if fallos==0 else 1)

func fotografiar(nombre: String,p: Vector3,objetivo: Vector3) -> void:
	var lente := Camera3D.new()
	mundo.add_child(lente)
	lente.global_position=p
	lente.environment=preload("res://mundo/junco/ambiente_junco.tres")
	lente.far=130
	lente.look_at(objetivo)
	lente.current=true
	for i in 5:await process_frame
	RenderingServer.force_draw()
	await process_frame
	root.get_texture().get_image().save_png("C:/Users/Emi/Desktop/Emblema/Codex/CierreCumbre20261210/%s.png"%nombre)
	lente.queue_free()
