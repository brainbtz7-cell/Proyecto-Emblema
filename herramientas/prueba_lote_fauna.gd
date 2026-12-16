extends SceneTree
## Copias reales de los ocho modelos: cinco clips, piel, variantes y arena en perfil temporal.
const MODELOS: Array[String]=["uscita_especial","uscita_anomalo","escarion","escarion_especial","escarion_anomalo","krabchio","desgarracarnes","serrabeak"]
var controles:=0
var fallos:=0
var resultados: Dictionary={}
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles+=1
	if not valor:fallos+=1
	print("LOTE_FAUNA ",texto," = ",valor)
func limites_de_piel(figura: Node3D) -> Array[Vector3]:
	var menor:=Vector3(INF,INF,INF)
	var mayor:=-menor
	var e: Skeleton3D=figura.esqueleto
	for m: MeshInstance3D in figura.find_children("*","MeshInstance3D",true,false):
		if m.skin==null:continue
		var bases: Array[Transform3D]=[]
		for i in m.skin.get_bind_count():
			var hueso:=m.skin.get_bind_bone(i)
			if hueso<0:hueso=e.find_bone(m.skin.get_bind_name(i))
			bases.append(e.global_transform*e.get_bone_global_pose(hueso)*m.skin.get_bind_pose(i))
		var a:=m.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array=a[Mesh.ARRAY_VERTEX]
		var huesos: PackedInt32Array=a[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array=a[Mesh.ARRAY_WEIGHTS]
		var influencias:=int(pesos.size()/vertices.size())
		for i in range(0,vertices.size(),3):
			var p:=Vector3.ZERO
			for j in influencias:p+=(bases[huesos[i*influencias+j]]*vertices[i])*pesos[i*influencias+j]
			menor=menor.min(p)
			mayor=mayor.max(p)
	return [menor,mayor]
func correr() -> void:
	root.get_node("Guardado").automatico=false
	Sonido.silencio=true
	var mundo:=Node3D.new()
	root.add_child(mundo)
	current_scene=mundo
	var suelo:=StaticBody3D.new()
	suelo.collision_layer=1
	var forma:=BoxShape3D.new()
	forma.size=Vector3(100,.2,100)
	var colision:=CollisionShape3D.new()
	colision.shape=forma
	colision.position.y=-.1
	suelo.add_child(colision)
	mundo.add_child(suelo)
	await physics_frame
	await physics_frame
	for id: String in MODELOS:
		var figura: Node3D=load("res://fauna/modelos/lote_meshy_20261216/"+id+".tscn").instantiate()
		mundo.add_child(figura)
		figura.set_process(false)
		await process_frame
		verificar(figura.esqueleto!=null and figura.animador!=null,id+" tiene rig y animador")
		if figura.animador==null:continue
		var clips: PackedStringArray=figura.animador.get_animation_list()
		verificar(["Reposo","Caminar","Correr","Ataque","Derrota"].all(func(n: String) -> bool:return n in clips),id+" ofrece los cinco clips")
		verificar(figura.animador.get_animation("Reposo").loop_mode==Animation.LOOP_LINEAR and figura.animador.get_animation("Derrota").loop_mode==Animation.LOOP_NONE,id+" reposo cíclico y derrota de una vez")
		verificar(not figura.apoyo.grupos.is_empty(),id+" tiene muestras de las plantas")
		var pieles: Array[Node]=figura.find_children("*","MeshInstance3D",true,false)
		var texturas:=false
		for m: MeshInstance3D in pieles:
			var material:=m.get_active_material(0) as StandardMaterial3D
			if material!=null and material.albedo_texture!=null:texturas=true
		verificar(texturas,id+" conserva material y textura de color")
		var e: Skeleton3D=figura.esqueleto
		var cuerpo: int=figura._huesos.Cuerpo
		var cabeza: int=figura._huesos.Cabeza
		verificar(e.get_bone_global_rest(cabeza).origin.is_finite(),id+" cabeza válida")
		if id=="serrabeak":
			verificar(e.find_bone("PieDelanteroD")>=0 and e.find_bone("PieDelanteroI")>=0 and figura.plantas.size()==4,"Serrabeak incluye las dos patas delanteras")
		if id=="krabchio":verificar(figura.plantas.size()==6 and e.find_bone("PieFrontalD")>=0,"Krabchio mueve seis patas caminadoras separadas de las pinzas")
		var registro: Dictionary={}
		for paso: Dictionary in [{"id":"reposo","v":0.0},{"id":"caminar","v":1.5},{"id":"carrera","v":4.0}]:
			figura.restaurar_pose()
			figura.animar_movimiento(0,Vector3(0,0,-paso.v),1.5,true)
			var minimo:=INF
			var maximo:=-INF
			var anterior:=e.get_bone_pose_rotation(cuerpo)
			var cambio:=0.0
			var pie:=e.find_bone(figura.plantas[0])
			var pie_anterior:=e.get_bone_global_pose(pie).origin
			var paso_maximo:=0.0
			for i in 85:
				figura._process(1.0/30.0)
				var p: Vector3=figura.apoyo.punto_mas_bajo()
				if p.is_finite():minimo=minf(minimo,p.y);maximo=maxf(maximo,p.y)
				cambio=maxf(cambio,anterior.angle_to(e.get_bone_pose_rotation(cuerpo)))
				paso_maximo=maxf(paso_maximo,pie_anterior.distance_to(e.get_bone_global_pose(pie).origin))
			verificar(figura.estado==paso.id,id+" cambia a "+str(paso.id))
			verificar(minimo>-.012 and maximo<.25,id+" apoyos "+str(paso.id)+" min="+str(minimo)+" max="+str(maximo))
			if paso.v>0:verificar(paso_maximo>.005,id+" mueve patas en "+str(paso.id))
			registro[paso.id]={"minimo":minimo,"maximo":maximo,"recorrido_pie":paso_maximo,"giro_cuerpo":cambio}
		figura.restaurar_pose()
		var limites_iniciales:=limites_de_piel(figura)
		figura.preparar_golpe(.06,.08,.08,1)
		await create_timer(.10).timeout
		figura._process(0)
		verificar(figura.estado=="ataque" and figura.clip_actual==&"Ataque",id+" ataque usa los tiempos existentes")
		await create_timer(.16).timeout
		figura._process(.15)
		verificar(figura.estado=="reposo",id+" ataque recupera")
		await figura.animar_caida(.08)
		verificar(figura.estado=="derrota" and figura._caida>.99,id+" derrota llega al final y se mantiene")
		var limites_finales:=limites_de_piel(figura)
		verificar(limites_finales[0].y>-.025 and limites_finales[0].y<.04,id+" piel de derrota apoya sin hundirse")
		# Un caparazón ancho puede medir un poco más al quedar de costado.
		verificar(limites_finales[1].y<limites_iniciales[1].y*1.15,id+" derrota no queda elevada por sus extremidades")
		registro["derrota"]={"minimo":limites_finales[0].y,"maximo":limites_finales[1].y,"altura_inicial":limites_iniciales[1].y}
		figura.restaurar_pose()
		verificar(not figura._cayendo and figura.estado=="reposo",id+" restaura después de derrota")
		resultados[id]=registro
		figura.queue_free()
		await process_frame
	for especie: String in ["uscita","escarion"]:
		var animal: CharacterBody3D=load("res://fauna/"+especie+".tscn").instantiate()
		animal.anomala=true
		mundo.add_child(animal)
		animal.set_physics_process(false)
		await process_frame
		verificar(animal._modelo.get_meta("aspecto_anomalo_propio",false),especie+" Anómalo usa su modelo aprobado")
		verificar(not animal._modelo.has_node("RasgoAnomalo"),especie+" Anómalo conserva paleta sin cristales genéricos")
		verificar(animal.nombre_de_combate.ends_with(" Anómalo") and animal.anomala,especie+" conserva identidad y recompensa Anómala")
		var arena:=ArenaDeCombate.new()
		mundo.add_child(arena)
		var propio:=Node3D.new()
		mundo.add_child(propio)
		arena.presentar(propio,animal._modelo,"war_spear")
		verificar(arena.modelo_rival.get_meta("aspecto_anomalo_propio",false),especie+" mantiene el modelo Anómalo en arena")
		arena.limpiar()
		arena.queue_free()
		propio.queue_free()
		animal.queue_free()
		await process_frame
	var args:=OS.get_cmdline_user_args()
	if not args.is_empty():
		var archivo:=FileAccess.open(args[0],FileAccess.WRITE)
		archivo.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"modelos":resultados},"\t"))
	current_scene=null
	mundo.queue_free()
	await process_frame
	print("LOTE_FAUNA_FINAL ",fallos==0," controles=",controles)
	quit(fallos)
