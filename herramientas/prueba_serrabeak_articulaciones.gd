extends "res://herramientas/prueba_lote_fauna.gd"
## Flexión de codos, continuidad y apoyo del paso en la figura que usa el juego.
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
	var configuracion: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://herramientas/blender/serrabeak_referencia.json"))
	for clip: StringName in [&"Reposo",&"Caminar",&"Correr",&"Ataque",&"Derrota"]:
		figura.animador.play(clip,0)
		figura.clip_actual=clip
		figura._clip_accion=clip
		figura._cayendo=clip==&"Derrota"
		var largo: float=figura.animador.get_animation(clip).length
		var pasos:=int(ceil(largo*60))
		var minimo_polo:=INF
		var flexion_min:=INF
		var flexion_max:=0.0
		var salto_max:=0.0
		var anteriores: Array[Quaternion]=[]
		for i in pasos+1:
			figura._tiempo_accion=largo*i/pasos
			figura._process(0)
			for lado in ["D","I"]:
				var a:=e.find_bone("Delantera"+lado)
				var b:=e.find_bone("CodoDelantero"+lado)
				var c:=e.find_bone("PieDelantero"+lado)
				var hombro:=e.to_global(e.get_bone_global_pose(a).origin)
				var codo:=e.to_global(e.get_bone_global_pose(b).origin)
				var pie:=e.to_global(e.get_bone_global_pose(c).origin)
				var eje:=(pie-hombro).normalized()
				var desvio:=codo-hombro
				desvio-=eje*desvio.dot(eje)
				minimo_polo=minf(minimo_polo,desvio.dot(Vector3.BACK))
				var flexion:=(codo-hombro).angle_to(pie-codo)
				flexion_min=minf(flexion_min,flexion)
				flexion_max=maxf(flexion_max,flexion)
				var indice:=0 if lado=="D" else 1
				var rotacion:=e.get_bone_pose_rotation(b)
				if i==0:anteriores.append(rotacion)
				else:salto_max=maxf(salto_max,anteriores[indice].angle_to(rotacion))
				anteriores[indice]=rotacion
		verificar(minimo_polo>-.002,str(clip)+" codos conservan su lado de flexion")
		verificar(flexion_min>.04 and flexion_max<configuracion.flexion_max_delantera_radianes+.025,str(clip)+" codos no se bloquean ni se doblan de mas")
		verificar(salto_max<.40,str(clip)+" articulaciones sin giros bruscos")
		resultados[str(clip)]={"polo_minimo":minimo_polo,"flexion_minima":flexion_min,"flexion_maxima":flexion_max,"salto_por_muestra":salto_max}
	for marcha: Dictionary in [{"clip":&"Caminar","velocidad":1.5,"apoyo":.64},{"clip":&"Correr","velocidad":4.0,"apoyo":.48}]:
		figura.restaurar_pose()
		figura.animar_movimiento(0,Vector3(0,0,-marcha.velocidad),1.5,true)
		var largo: float=figura.animador.get_animation(marcha.clip).length
		var anterior: Array[Vector3]=[]
		var fase_anterior: Array[float]=[]
		var velocidades: Array[float]=[]
		for i in 180:
			figura.position.z-=marcha.velocidad/60.0
			figura._process(1.0/60)
			var tiempo: float=figura.animador.current_animation_position
			for p in 2:
				var pie:=e.find_bone("PieDelanteroD" if p==0 else "PieDelanteroI")
				var punto:=e.to_global(e.get_bone_global_pose(pie).origin)
				var fase:=fposmod(tiempo/largo+(.0 if p==0 else .5),1)
				if i>0 and fase_anterior[p]>.04 and fase_anterior[p]<marcha.apoyo-.04 and fase>.04 and fase<marcha.apoyo-.04:
					velocidades.append(absf(punto.z-anterior[p].z)*60)
				if i==0:anterior.append(punto);fase_anterior.append(fase)
				else:anterior[p]=punto;fase_anterior[p]=fase
		velocidades.sort()
		var mediana:=velocidades[velocidades.size()/2] if not velocidades.is_empty() else INF
		verificar(velocidades.size()>30 and mediana<.20,str(marcha.clip)+" apoyo acompana la velocidad real sin patinar")
		resultados[str(marcha.clip)]["patinaje_mediano_m_s"]=mediana
	var args:=OS.get_cmdline_user_args()
	if not args.is_empty():
		var archivo:=FileAccess.open(args[0],FileAccess.WRITE)
		archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"clips":resultados},"\t"))
	current_scene=null
	mundo.queue_free()
	await process_frame
	print("ARTICULACIONES_SERRABEAK_FINAL ",fallos==0," controles=",controles)
	quit(fallos)
