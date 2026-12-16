extends "res://herramientas/prueba_lote_fauna.gd"
## Ciclo completo y ataque de la referencia; mide apoyos, continuidad y articulación.
func correr() -> void:
	root.get_node("Guardado").automatico=false
	Sonido.silencio=true
	var mundo:=Node3D.new()
	root.add_child(mundo)
	current_scene=mundo
	var figura: Node3D=load("res://fauna/modelos/serrabeak/serrabeak.tscn").instantiate()
	mundo.add_child(figura)
	figura.set_process(false)
	var e: Skeleton3D=figura.esqueleto
	var ajuste: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://herramientas/blender/serrabeak_referencia.json"))
	verificar(figura.animador.get_animation_list().size()==5,"Serrabeak conserva cinco clips")
	verificar(e.get_bone_count()==40 and figura.plantas.size()==4,"rig corregido y cuatro plantas conservados")
	verificar(is_equal_approx(figura.animador.get_animation("Reposo").length,ajuste.reposo_segundos),"reposo usa el ciclo largo configurable")
	verificar(figura.get_meta("encuadre_combate").has("rival"),"escena habitual conserva encuadre del encuentro")
	var origen:=figura.transform
	var plantas: Array[int]=[]
	for nombre: String in figura.plantas:plantas.append(e.find_bone(nombre))
	for clip: StringName in [&"Reposo",&"Ataque"]:
		figura.visual.position.y=0
		figura.animador.play(clip,0)
		figura.animador.seek(0,true)
		figura.clip_actual=clip
		figura._clip_accion=clip
		figura._tiempo_accion=0
		figura._process(0)
		var largo: float=figura.animador.get_animation(clip).length
		var cabeza:=e.find_bone("Bone_025")
		var ala:=e.find_bone("Bone_019")
		var pico:=e.find_bone("Bone_023")
		var altura_pico:=e.to_global(e.get_bone_global_pose(pico).origin).y
		var bajada_pico:=0.0
		var cabeza_inicial:=e.get_bone_pose_rotation(cabeza)
		var ala_inicial:=e.get_bone_pose_rotation(ala)
		var cabeza_anterior:=cabeza_inicial
		var pies_iniciales: Array[Vector3]=[]
		for pie in plantas:pies_iniciales.append(e.to_global(e.get_bone_global_pose(pie).origin))
		var mayor_cabeza:=0.0
		var mayor_ala:=0.0
		var mayor_salto:=0.0
		var mayor_deriva:=0.0
		var mayor_horizontal:=0.0
		var mayor_vertical:=0.0
		var minimo:=INF
		var maximo:=-INF
		var minimo_sin_apoyo:=INF
		var mayor_ajuste:=0.0
		var pasos:=int(ceil(largo*60))
		for i in pasos+1:
			figura._tiempo_accion=largo*i/pasos
			figura._process(0)
			var rotacion:=e.get_bone_pose_rotation(cabeza)
			mayor_cabeza=maxf(mayor_cabeza,cabeza_inicial.angle_to(rotacion))
			mayor_ala=maxf(mayor_ala,ala_inicial.angle_to(e.get_bone_pose_rotation(ala)))
			mayor_salto=maxf(mayor_salto,cabeza_anterior.angle_to(rotacion))
			cabeza_anterior=rotacion
			bajada_pico=maxf(bajada_pico,altura_pico-e.to_global(e.get_bone_global_pose(pico).origin).y)
			for p in plantas.size():
				var desplazamiento:=e.to_global(e.get_bone_global_pose(plantas[p]).origin)-pies_iniciales[p]
				mayor_deriva=maxf(mayor_deriva,desplazamiento.length())
				mayor_horizontal=maxf(mayor_horizontal,Vector2(desplazamiento.x,desplazamiento.z).length())
				mayor_vertical=maxf(mayor_vertical,absf(desplazamiento.y))
			var apoyo: Vector3=figura.apoyo.punto_mas_bajo()
			minimo=minf(minimo,apoyo.y)
			maximo=maxf(maximo,apoyo.y)
			var correccion: float=figura.visual.position.y*figura.global_basis.y.length()
			minimo_sin_apoyo=minf(minimo_sin_apoyo,apoyo.y-correccion)
			mayor_ajuste=maxf(mayor_ajuste,absf(correccion))
		verificar(mayor_cabeza>(.35 if clip==&"Ataque" else .16),str(clip)+" cuello articulado y visible")
		verificar(mayor_ala>.08,str(clip)+" alas acompañan el gesto")
		verificar(mayor_salto<.08,str(clip)+" cuello sin saltos bruscos")
		# El tobillo puede flexionar al cargar peso; la planta no debe deslizarse en el plano.
		verificar(mayor_horizontal<.015 and mayor_vertical<.04,str(clip)+" cuatro patas sin arrastre")
		verificar(minimo>-.015 and maximo<.045,str(clip)+" plantas sobre el suelo")
		verificar(mayor_ajuste<.05,str(clip)+" apoyo del controlador solo corrige unos centimetros")
		verificar(cabeza_inicial.angle_to(e.get_bone_pose_rotation(cabeza))<.001,str(clip)+" cuello vuelve al reposo inicial")
		if clip==&"Ataque":verificar(bajada_pico>.35,"preparacion se diferencia de reposo: pico baja mas de 35 cm")
		resultados[str(clip)]={"giro_cabeza":mayor_cabeza,"giro_ala":mayor_ala,"bajada_pico":bajada_pico,"salto_maximo":mayor_salto,"deriva_pies":mayor_deriva,"deriva_horizontal":mayor_horizontal,"recorrido_vertical":mayor_vertical,"minimo":minimo,"maximo":maximo,"minimo_sin_apoyo":minimo_sin_apoyo,"mayor_ajuste":mayor_ajuste}
	verificar(figura.transform==origen,"gestos no desplazan al controlador")
	figura.restaurar_pose()
	figura.set_process(true)
	await process_frame
	await process_frame
	await create_timer(.15).timeout
	var cabeza_antes:=e.get_bone_pose_rotation(e.find_bone("Bone_025"))
	figura.preparar_golpe(.20,.25,.20,1)
	await create_timer(.32).timeout
	figura._process(0)
	verificar(figura.estado=="ataque","ataque conserva contrato de combate")
	verificar(cabeza_antes.angle_to(e.get_bone_pose_rotation(e.find_bone("Bone_025")))>.06,"ataque muestra el gesto durante el juego, además del clip aislado")
	await create_timer(.40).timeout
	figura._process(0)
	verificar(figura.estado=="reposo","ataque recupera sin otra acción")
	var args:=OS.get_cmdline_user_args()
	if not args.is_empty():
		var archivo:=FileAccess.open(args[0],FileAccess.WRITE)
		archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"muestras":resultados},"\t"))
	current_scene=null
	mundo.queue_free()
	await process_frame
	print("SERRABEAK_REFERENCIA_FINAL ",fallos==0," controles=",controles)
	quit(fallos)
