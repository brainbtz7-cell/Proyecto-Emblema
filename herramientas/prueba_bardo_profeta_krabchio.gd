extends "res://herramientas/prueba_lote_fauna.gd"
## Datos de piel, montaje real del instrumento, ciclos y contratos sobre escenas finales.
func pose(figura: Node3D,clip: StringName,t: float) -> void:
	figura.animador.play(clip,0)
	figura.animador.advance(0)
	figura.animador.seek(figura.animador.get_animation(clip).length*t,true)
	await process_frame
	await process_frame
func punto(figura: Node3D,nombre: String) -> Vector3:
	var i: int=figura.esqueleto.find_bone(nombre)
	return figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(i).origin)
func revisar_piel_cabeza(figura: Node3D) -> void:
	var total_cara:=0
	var incorrectos:=0
	for m: MeshInstance3D in figura.find_children("*","MeshInstance3D",true,false):
		if m.skin==null:continue
		for s in m.mesh.get_surface_count():
			var a:=m.mesh.surface_get_arrays(s)
			var vertices: PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array=a[Mesh.ARRAY_BONES]
			var pesos: PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
			var n:=int(pesos.size()/vertices.size())
			for i in vertices.size():
				var v:=vertices[i]
				if not (v.y>1.64 and v.y<1.79 and absf(v.x)<.15 and v.z>-.04):continue
				total_cara+=1
				for j in n:
					var hueso:=m.skin.get_bind_bone(indices[i*n+j])
					var nombre: StringName=figura.esqueleto.get_bone_name(hueso) if hueso>=0 else m.skin.get_bind_name(indices[i*n+j])
					if pesos[i*n+j]>.0001 and nombre!=&"Cabeza":incorrectos+=1
	verificar(total_cara>200 and incorrectos==0,"núcleo del rostro no recibe influencias de brazos, hombros o cuello")

func revisar_bardo(mundo: Node3D) -> void:
	var figura: Node3D=load("res://personajes/modelos/profeta_y_bardo/bardo.tscn").instantiate()
	mundo.add_child(figura)
	await process_frame
	figura.set_process(false)
	figura.set_physics_process(false)
	verificar(figura.esqueleto.get_bone_count()>=70 and figura.animador!=null,"Bardo usa el rig recibido y sus dedos articulados")
	verificar(figura.find_children("*","CollisionObject3D",true,false).is_empty(),"Bardo y laúd no agregan colisiones al NPC")
	verificar(figura.enlace_instrumento!=null and figura.enlace_instrumento.get_child_count()==1,"laúd remesh separado, montado en el hueso animado")
	revisar_piel_cabeza(figura)
	for clip: StringName in [&"Reposo",&"Caminar",&"Correr",&"Saludo",&"TocarDePie",&"TocarSentado",&"TocarCaminando"]:
		verificar(figura.animador.has_animation(clip),"Bardo ofrece "+str(clip))
		var primero: Array[Quaternion]=[]
		var movimiento:=0.0
		var fisica_inicial: Transform3D=figura.global_transform
		for t: float in [0,.25,.5,.75,1]:
			await pose(figura,clip,t)
			var e: Skeleton3D=figura.esqueleto
			var finitos:=true
			for i in e.get_bone_count():finitos=finitos and e.get_bone_global_pose(i).is_finite()
			verificar(finitos,"pose nativa finita: "+str(clip)+" / "+str(t))
			if t==0:
				for i in e.get_bone_count():primero.append(e.get_bone_pose_rotation(i))
			elif t<1:
				movimiento=maxf(movimiento,primero[e.find_bone("ManoDerecho")].angle_to(e.get_bone_pose_rotation(e.find_bone("ManoDerecho"))))
			if str(clip).begins_with("Tocar"):
				var m: Transform3D=(figura.enlace_instrumento.get_child(0) as Node3D).global_transform
				var izquierda:=m.affine_inverse()*punto(figura,"ManoIzquierdo")
				var derecha:=m.affine_inverse()*punto(figura,"ManoDerecho")
				if t==0:print("BPK_CONTACTOS ",clip," izquierda=",izquierda," derecha=",derecha," error_marcador=",punto(figura,"ManoIzquierdo").distance_to(punto(figura,"ApoyoManoIzquierdo"))," pistas=",figura.animador.get_animation(clip).get_track_count())
				verificar(izquierda.y>.39 and izquierda.y<.63 and absf(izquierda.x)<.15,"mano izquierda junto al mástil: "+str(clip)+" / "+str(t))
				verificar(derecha.z>.04 and derecha.y>.1 and derecha.y<.4,"mano derecha delante de la tapa, sin meterse en la roseta: "+str(clip)+" / "+str(t))
				var indice:=m.affine_inverse()*punto(figura,"PuntaIndiceDerecho")
				if t==0:print("BPK_INDICE ",clip," ",indice)
				verificar(indice.z>.065 and indice.y>.1 and indice.y<.4,"dedo de rasgueo sobre las cuerdas, por delante de la caja: "+str(clip)+" / "+str(t))
				verificar(figura.enlace_instrumento.global_position.distance_to(m.origin)<.001,"instrumento sigue su montaje: "+str(clip)+" / "+str(t))
				verificar(punto(figura,"ManoIzquierdo").distance_to(punto(figura,"ApoyoManoIzquierdo"))<.004 and punto(figura,"ManoDerecho").distance_to(punto(figura,"ApoyoManoDerecho"))<.004,"ambas manos conservan el ajuste al cambiar de animación: "+str(clip)+" / "+str(t))
				var antebrazo:=punto(figura,"ManoDerecho")-punto(figura,"AntebrazoDerecho")
				var palma:=punto(figura,"Medio1Derecho")-punto(figura,"ManoDerecho")
				verificar(rad_to_deg(antebrazo.angle_to(palma))<65,"muñeca derecha sin doblez invertido: "+str(clip)+" / "+str(t))
			if t in [0.0,.5]:
				var limites:=limites_de_piel(figura)
				verificar(limites[0].y>=-.015 and limites[0].y<.04,"botas apoyadas en el plano: "+str(clip)+" / "+str(t))
			if t==1 and clip!=&"Saludo":
				var error:=0.0
				for i in e.get_bone_count():error=maxf(error,primero[i].angle_to(e.get_bone_pose_rotation(i)))
				verificar(error<.003,"cierre de ciclo sin salto de articulaciones: "+str(clip))
		verificar(figura.global_transform.is_equal_approx(fisica_inicial),"el clip no traslada al actor físico: "+str(clip))
		if str(clip).begins_with("Tocar"):verificar(movimiento>.003,"rasgueo cambia durante el ciclo: "+str(clip))
	figura.restaurar_pose()
	figura.interpretacion_musical=true
	for paso: Dictionary in [{"velocidad":1.5,"clip":&"TocarCaminando"},{"velocidad":0.0,"clip":&"TocarDePie"}]:
		figura.animar_movimiento(0,Vector3(0,0,-paso.velocidad),4,true)
		for i in 30:figura._process(1.0/30)
		await process_frame
		verificar(figura.clip_actual==paso.clip,"controlador real elige "+str(paso.clip))
		verificar(punto(figura,"ManoDerecho").distance_to(punto(figura,"ApoyoManoDerecho"))<.004,"controlador conserva el agarre tras su mezcla: "+str(paso.clip))
	figura.free()
	var sentado: Node3D=load("res://personajes/modelos/profeta_y_bardo/bardo_musical.tscn").instantiate()
	mundo.add_child(sentado)
	await process_frame
	verificar(sentado.clip_actual==&"TocarSentado" and sentado.interpretacion_sentado,"el encuentro del bosque arranca sentado con su laúd")
	sentado.free()

func revisar_profeta(mundo: Node3D) -> void:
	var figura: Node3D=load("res://personajes/modelos/profeta_y_bardo/profeta.tscn").instantiate()
	mundo.add_child(figura)
	await process_frame
	figura.set_process(false)
	verificar(figura.animador!=null and figura.esqueleto.find_bone("Cabeza")>=0,"Profeta usa el nuevo modelo articulado")
	for clip: StringName in [&"Reposo",&"Caminar",&"Correr",&"Ataque",&"Hablar",&"Derrota"]:
		verificar(figura.animador.has_animation(clip),"Profeta ofrece "+str(clip))
		await pose(figura,clip,.5)
		var caja:=limites_de_piel(figura)
		verificar(caja[0].is_finite() and caja[1].is_finite() and caja[0].y>-.03,"piel del Profeta finita y sobre el plano: "+str(clip))
	figura.preparar_golpe(.03,.03,.04,1)
	verificar(figura._clip_accion==&"Ataque","ataque del combate existente activa el clip recibido")
	await create_timer(.15).timeout
	verificar(figura._clip_accion.is_empty(),"ataque vuelve al reposo sin conceder otra acción")
	figura.poner_guardia(true)
	figura.recibir_impacto(2,false)
	verificar(figura._guardia==1 and figura._retroceso>0,"guardia e impacto conservan el contrato visual")
	figura.free()

func revisar_crustaceos(mundo: Node3D) -> void:
	for id: String in ["krabchio","krabchio_especial","krabchio_anomalo"]:
		var figura: Node3D=load("res://fauna/modelos/krabchio_meshy_20261217/"+id+".tscn").instantiate()
		mundo.add_child(figura)
		await process_frame
		figura.set_process(false)
		var distintos:={}
		for p: String in figura.plantas:distintos[p]=true
		verificar(figura.plantas.size()==6 and distintos.size()==6,id+" tiene seis apoyos independientes")
		await pose(figura,&"Caminar",.15)
		var inicio:=punto(figura,figura.plantas[0])
		await pose(figura,&"Caminar",.25)
		var fin:=punto(figura,figura.plantas[0])
		var velocidad_pie: float=absf(fin.z-inicio.z)/(figura.animador.get_animation(&"Caminar").length*.1)
		verificar(absf(velocidad_pie-figura.velocidad_marcha)<figura.velocidad_marcha*.25,id+" cadencia calibrada al desplazamiento, pie="+str(velocidad_pie))
		for clip: StringName in [&"Reposo",&"Caminar",&"Correr",&"Ataque",&"Derrota"]:
			verificar(figura.animador.has_animation(clip),id+" ofrece "+str(clip))
			for t: float in [0,.35,.7,1]:
				await pose(figura,clip,t)
				var caja:=limites_de_piel(figura)
				if caja[0].y<-.025:print("BPK_PIEL_BAJA ",id," ",clip," ",t," minimo=",caja[0])
				verificar(caja[0].is_finite() and caja[1].is_finite() and caja[0].y>-.025,id+": piel sobre el plano / "+str(clip)+" / "+str(t))
		figura.free()
	var especial: Node3D=load("res://fauna/krabchio_especial.tscn").instantiate()
	mundo.add_child(especial)
	await process_frame
	verificar(especial._modelo.get_meta("modelo_recibido","")=="krabchio_especial" and is_equal_approx(especial._modelo.scale.x,1.3),"especial usa su diseño propio y aumento del 30 %, sin duplicarlo")
	await comprobar_arena(mundo,especial,"krabchio_especial")
	especial.free()
	var anomalo: Node3D=load("res://fauna/krabchio.tscn").instantiate()
	anomalo.anomala=true
	mundo.add_child(anomalo)
	await process_frame
	verificar(anomalo._modelo.get_meta("modelo_recibido","")=="krabchio_anomalo" and anomalo.modelo_anomalo!=null,"anómalo usa modelo y materiales propios en la fauna real")
	await comprobar_arena(mundo,anomalo,"krabchio_anomalo")
	anomalo.free()

func comprobar_arena(mundo: Node3D,animal: Node3D,id: String) -> void:
	var arena:=ArenaDeCombate.new()
	mundo.add_child(arena)
	var propio:=Node3D.new()
	mundo.add_child(propio)
	arena.presentar(propio,animal._modelo,"war_spear")
	await process_frame
	verificar(arena.modelo_rival.get_meta("modelo_recibido","")==id and arena.modelo_rival.animador!=null,id+" conserva modelo y animaciones en la arena real")
	arena.limpiar()
	arena.free()
	propio.free()

func correr() -> void:
	root.get_node("Guardado").automatico=false
	Sonido.silencio=true
	var mundo:=Node3D.new()
	root.add_child(mundo)
	current_scene=mundo
	var suelo:=StaticBody3D.new()
	var c:=CollisionShape3D.new()
	var forma:=BoxShape3D.new()
	forma.size=Vector3(100,.2,100)
	c.shape=forma
	c.position.y=-.1
	suelo.add_child(c)
	mundo.add_child(suelo)
	await physics_frame
	await revisar_bardo(mundo)
	await revisar_profeta(mundo)
	await revisar_crustaceos(mundo)
	print("BPK_FINAL controles=",controles," fallos=",fallos)
	quit(fallos)
