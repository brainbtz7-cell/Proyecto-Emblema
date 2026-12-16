extends SceneTree
## Integración acotada: actores, piel, contratos de combate y ejemplares especiales.
var controles := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles += 1
	if not valor:fallos += 1
	print("FAUNA_MESHY: ",texto," = ",valor)
func correr() -> void:
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	# Registra sólo las seis texturas nuevas, sin importar el proyecto completo.
	for especie: String in ["uscita","escarion"]:
		for mapa: String in ["Color","Normal","PBR"]:
			var ruta := "res://fauna/modelos/meshy/"+especie+"_"+mapa+".png"
			var configuracion := ConfigFile.new()
			configuracion.load(ruta+".import")
			var id := ResourceUID.text_to_id(configuracion.get_value("remap","uid"))
			if not ResourceUID.has_id(id):ResourceUID.add_id(id,ruta)
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var suelo := StaticBody3D.new()
	suelo.collision_layer = Suelo.CAPA_DEL_MUNDO
	var forma := BoxShape3D.new()
	forma.size = Vector3(30,.2,30)
	var colision := CollisionShape3D.new()
	colision.shape = forma
	suelo.position.y = -.1
	suelo.add_child(colision)
	mundo.add_child(suelo)
	await physics_frame
	for especie: String in ["uscita","escarion"]:
		var actor: CharacterBody3D = load("res://fauna/"+especie+".tscn").instantiate()
		mundo.add_child(actor)
		actor.set_physics_process(false)
		await process_frame
		var figura: Node3D = actor._modelo
		figura.set_process(false)
		var e: Skeleton3D = figura.esqueleto
		verificar(figura.get_script().resource_path.ends_with("figura_fauna_meshy.gd" if especie=="uscita" else "figura_fauna_lote.gd"),especie+" usa la adaptacion en su actor habitual")
		verificar(e.get_bone_count()==(33 if especie=="uscita" else 62),especie+" conserva su esqueleto recibido: "+str(e.get_bone_count()))
		verificar((actor.ficha_de_combate==null if especie=="uscita" else actor.ficha_de_combate!=null) and actor.objeto_de_encargo==(&"lomo_de_uscita" if especie=="uscita" else &"cuero_de_lagarto_armado"),especie+" conserva ficha predeterminada y objeto de encargo")
		verificar(actor.get_node("Colision").shape!=null,especie+" conserva colision del actor")
		verificar(not figura.apoyo.grupos.is_empty(),especie+" prepara muestras de piel de las plantas")
		if especie=="uscita":
			verificar(figura.animador.get_animation_list().size()==7,"siete clips recibidos del Uscita disponibles")
			verificar(figura.animador.has_animation("horse_Swim_Forward"),"nado recibido conservado sin inventar conducta acuatica")
		else:verificar(figura.animador.has_animation("Caminar") and figura.animador.has_animation("Derrota"),"Escarion usa los clips creados sobre el rig recibido")
		var cabeza: int = figura._huesos.Cabeza
		var pose_cabeza := e.get_bone_pose_rotation(cabeza)
		var cuerpo: int = figura._huesos.Cuerpo
		var pose_cuerpo := e.get_bone_pose_position(cuerpo)
		verificar(e.to_global(e.get_bone_global_pose(cabeza).origin).z<e.to_global(e.get_bone_global_pose(cuerpo).origin).z,especie+" mira hacia el frente del controlador (-Z)")
		figura.animar_movimiento(.02,Vector3.ZERO,1.5,true)
		for i in 25:figura._process(.02)
		verificar(pose_cabeza.angle_to(e.get_bone_pose_rotation(cabeza))>.001 if especie=="uscita" else pose_cuerpo.distance_to(e.get_bone_pose_position(cuerpo))>.0001,especie+" reposo nativo o respiracion procedural")
		var origen := figura.position
		var articulacion: int = e.find_bone("frontLeg.R_02" if especie=="uscita" else figura.plantas[0])
		var anterior := e.get_bone_pose_rotation(articulacion)
		var maximo := 0.0
		var minimo_apoyo := INF
		var maximo_apoyo := -INF
		figura.animar_movimiento(.02,Vector3(0,0,-1.4),1.5,true)
		for i in 80:
			figura._process(.033)
			maximo = maxf(maximo,anterior.angle_to(e.get_bone_pose_rotation(articulacion)))
			var p: Vector3 = figura.apoyo.punto_mas_bajo()
			minimo_apoyo = minf(minimo_apoyo,p.y)
			maximo_apoyo = maxf(maximo_apoyo,p.y)
		verificar(maximo>.03,especie+" marcha mueve las articulaciones")
		verificar(figura.position.is_equal_approx(origen),especie+" animacion no desplaza al controlador")
		verificar(minimo_apoyo>-.008 and maximo_apoyo<.025,especie+" apoyo en plano, min="+str(minimo_apoyo)+" max="+str(maximo_apoyo))
		print("FAUNA_DIMENSIONES ",especie," visual=",figura.visual.transform," huesos=",e.get_bone_count())
		figura.restaurar_pose()
		figura.preparar_golpe(.08,.10,.12,1.0)
		await create_timer(.17).timeout
		figura._process(.0)
		verificar(absf(figura._golpe)>.1 if especie=="uscita" else figura.estado=="ataque",especie+" preparacion y ataque usan el contrato existente")
		await create_timer(.20).timeout
		verificar(absf(figura._golpe)<.001,especie+" ataque recupera sin cambiar tiempo de impacto")
		figura.poner_guardia(true)
		figura.recibir_impacto(1,false)
		figura._process(.0)
		verificar(figura._guardia>0 and figura._impacto>0,especie+" conserva guardia e impacto")
		await figura.animar_caida(.05)
		figura._process(.0)
		verificar(figura._caida>.99,especie+" caida disponible para el encuentro")
		figura.restaurar_pose()
		verificar(figura._caida==0 and figura._guardia==0,especie+" restaurar borra el estado visual de combate")
		var especial: Node3D = load("res://fauna/modelos/pruebas/"+especie+"_especial.tscn").instantiate()
		mundo.add_child(especial)
		especial.set_process(false)
		await process_frame
		await process_frame
		verificar(especial.get_meta("modelo_recibido","")==especie+"_especial" and especial.esqueleto!=null,especie+" usa su modelo especial recibido y articulado")
		var arena := ArenaDeCombate.new()
		mundo.add_child(arena)
		var adversario := Node3D.new()
		mundo.add_child(adversario)
		arena.presentar(adversario,figura,"war_spear")
		verificar(arena.modelo_rival!=null and arena.modelo_rival.get_script()==figura.get_script(),especie+" arena reutiliza la figura nueva")
		arena.limpiar()
		arena.queue_free()
		adversario.queue_free()
		actor.queue_free()
		especial.queue_free()
		await process_frame
	mundo.queue_free()
	await process_frame
	await process_frame
	print("FAUNA_MESHY_FINAL: ",fallos==0," · ",controles," controles")
	quit(0 if fallos==0 else 1)
