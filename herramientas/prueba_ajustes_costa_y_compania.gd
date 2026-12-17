extends "res://herramientas/prueba_tablones_y_accesos.gd"
## Contraste de los contratos del tablón, los seguidores y el suelo real con perfil aislado.
func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta="user://ajustes_costa_y_compania.json"
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	gestor.desde_diccionario({"encargos":registros_previos()})
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	while not mundo.get_node("Albor").preparada:await process_frame
	await cuadros(15)
	jugador.get_node("AvistamientoDeFauna").set_physics_process(false)
	jugador.estilo_de_pelea=EstiloDelExplorador.new()
	var c: CaceriasDelExplorador=jugador.estilo_de_pelea.cacerias
	var tablon:=mundo.get_node("Tablon")
	verificar(tablon.cacerias_publicadas().size()==3,"tablón publica solo los tres hitos costeros entregados")
	interfaz.tablon.abrir(tablon)
	var indice: int=interfaz.tablon._publicaciones.find(c.definicion("uscita_especial_bajios"))
	verificar(indice>=0,"cacería de Uscita figura en el tablón")
	interfaz.tablon._seleccionar(indice)
	verificar("Maestro de cacerías" in interfaz.tablon.detalle.text and not interfaz.tablon.accion.disabled,"anuncio indica al Maestro y permite buscarlo")
	verificar(c.asignar("uscita_especial_bajios",2),"la cacería conserva la asignación existente")
	interfaz.tablon.actualizar()
	interfaz.tablon._seleccionar(interfaz.tablon._publicaciones.find(c.definicion("uscita_especial_bajios")))
	verificar(interfaz.tablon.accion.disabled and interfaz.tablon.accion.text=="En curso","aceptada no vuelve a ofrecerse")
	c.registrar_victoria("uscita",2,"uscita_especial_bajios")
	interfaz.tablon.mostrar_grupo(true)
	verificar(c.definicion("uscita_especial_bajios") in interfaz.tablon._publicaciones,"cacería completada va al grupo de completadas")
	interfaz.tablon.hide()
	var albor:=mundo.get_node("Albor")
	var referencia: Terreno=albor.get("_terreno")
	verificar(albor.terreno.preparado_en_uso,"Albor arranca usando la geometría preparada")
	for p: Vector2 in [Vector2(-30,-124),Vector2(11,-127),Vector2(-3,-155),Vector2(8,-154),Vector2(-1,-124),Vector2(-18,-128),Vector2(-23,-154),Vector2(16,-132)]:
		var centro:=referencia.altura_en(p.x,p.y)
		var desnivel:=0.0
		for d: Vector2 in [Vector2(-2,-2),Vector2(2,2),Vector2(-2,2),Vector2(2,-2)]:desnivel=maxf(desnivel,absf(referencia.altura_en(p.x+d.x,p.y+d.y)-centro))
		verificar(desnivel<.01,"solar firme, sin loma dentro de la estructura: "+str(p))
		var q: Vector3=albor.convertir(Vector3(p.x,centro,p.y))
		verificar(absf(albor.terreno.altura_en(q.x,q.z)-centro)<.01,"consulta y meseta usan la misma cota: "+str(p))
	var datos:=preload("res://mundo/geometria_terreno_preparada.gd").new()
	datos.registrar(albor.terreno)
	var perfil:="res://mundo/albor/perfil_del_suelo.gd"
	datos.fuentes[perfil]=datos.huella_fuente(perfil)
	datos.malla=albor.terreno._malla.mesh
	datos.forma=albor.terreno._colision.shape
	verificar(ResourceSaver.save(datos,"res://mundo/preparados/albor.res",ResourceSaver.FLAG_COMPRESS)==OK,"terreno de Albor preparado fuera del arranque")
	verificar(datos.sirve_para(albor.terreno),"geometría preparada coincide con la configuración")
	var bardo:=mundo.get_node("Bardo")
	bardo.unido=true;bardo._actualizar()
	verificar(bardo.visible_como_companero(Vector3(0,1,900)) and bardo.visible_como_companero(albor.convertir(Vector3(-8,1,-140))),"Bardo visible en Junco y Albor")
	verificar(bardo.visible_como_companero(Vector3(-85,1,-170)) and not bardo.visible_como_companero(Vector3(-20,1,0)),"Bardo visible en Praderas; no invade el resto de la costa")
	var obra:=mundo.get_node("Riscabruna/Reconstruccion")
	verificar(obra.nombre=="Nehemías" and not "relevo" in obra.misiones_con_compania and not "manos" in obra.misiones_con_compania and not "verdad" in obra.misiones_con_compania,"Nehemías conserva trabajo propio durante los recados")
	var registro:=registros_previos()
	registro.append({"id":"riscabruna_mandamas","estado":1})
	gestor.desde_diccionario({"encargos":registro})
	var cantera:=mundo.get_node("Riscabruna/BordesClausurados")
	jugador.teletransportar(cantera.to_global(Vector3(0,1.4,0)))
	await cuadros(5)
	verificar(obra.debe_acompanar() and obra.acompanando and obra.constructor.visible,"Nehemías sigue durante la inspección de Canteras")
	obra.vinculo_roto=true
	verificar(not obra.debe_acompanar(),"atacar al remanente conserva la pérdida de compañía")
	obra.vinculo_roto=false
	jugador.teletransportar(albor.convertir(Vector3(-8,referencia.altura_en(-8,-140)+.1,-140)))
	await cuadros(10)
	verificar(not obra.debe_acompanar() and bardo.visible,"Bardo acompaña en Albor y Nehemías vuelve a su trabajo")
	var quieto: Vector3=bardo.global_position
	await cuadros(90)
	verificar(bardo.global_position.distance_to(quieto)<.1,"Bardo se queda quieto sin dar vueltas junto al jugador")
	var animal: CharacterBody3D=load("res://fauna/companeros/acompanante_del_domador.gd").new()
	animal.name="CompaneroDeRevision"
	jugador.add_child(animal)
	await cuadros(10)
	animal.recorrido.assign([animal.global_position+Vector3(.02,0,.02),jugador.global_position])
	await cuadros(90)
	verificar(Vector2(animal.velocity.x,animal.velocity.z).length()<.05 and animal.recorrido.is_empty(),"Whiskerwolf abandona huellas residuales y reposa")
	await revisar_escariones()
	await tramo_corto(albor,referencia)
	verificar(bardo.global_position.distance_to(jugador.global_position)<6 and bardo.visible,"Bardo mantiene una distancia contenida tras caminar por Albor")
	print("AJUSTES_COSTA_FINAL controles=",total," fallos=",fallos)
	quit(1 if fallos else 0)
func tramo_corto(albor: Node3D,referencia: Terreno) -> void:
	var desde: Vector2=Vector2(-29,-140)
	var hasta: Vector2=Vector2(-15,-140)
	await andar(albor.convertir(Vector3(desde.x,referencia.altura_en(desde.x,desde.y)+.1,desde.y)),albor.convertir(Vector3(hasta.x,referencia.altura_en(hasta.x,hasta.y)+.1,hasta.y)),"calle de Albor adaptada al nuevo terreno")

func revisar_escariones() -> void:
	for id: String in ["escarion","escarion_especial","escarion_anomalo"]:
		var modelo: Node3D=load("res://fauna/modelos/lote_meshy_20261216/%s.tscn"%id).instantiate()
		mundo.add_child(modelo)
		modelo.set_process(false)
		for clip: StringName in [&"Caminar",&"Correr"]:
			modelo.animador.play(clip,0)
			modelo.animador.advance(0)
			modelo.animador.seek(.2,true)
			modelo.esqueleto.force_update_all_bone_transforms()
			var pie: int=modelo.esqueleto.find_bone(modelo.plantas[0])
			var a: Vector3=modelo.esqueleto.to_global(modelo.esqueleto.get_bone_global_pose(pie).origin)
			modelo.animador.seek(.25,true)
			modelo.esqueleto.force_update_all_bone_transforms()
			var b: Vector3=modelo.esqueleto.to_global(modelo.esqueleto.get_bone_global_pose(pie).origin)
			var medida:=Vector2(a.x-b.x,a.z-b.z).length()/.05
			var referencia: float=modelo.velocidad_marcha if clip==&"Caminar" else modelo.velocidad_carrera
			verificar(absf(medida-referencia)<referencia*.2,"cadencia medida de pata coincide con el desplazamiento: %s/%s"%[id,clip])
		modelo.free()
