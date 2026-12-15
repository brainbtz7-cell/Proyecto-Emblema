extends SceneTree
## Visor aislado: usar gráficamente sólo con autorización. No carga la aventura ni el guardado.
## Requiere modelos/whiskerwolf.glb y referencia.glb importados con animation/fps=240.
## El sondeo de apoyos es parcial; complementa la verificación completa de Blender/FBX.
const CLIPS := ["dog_walk","dog_run","leopard_skill2","leopard_skill_feipu","leopard_skill_shuaiwei","horse_Swim_Forward"]
const NOMBRES := ["Caminar original","Carrera","Ataque con giro","Salto de ataque","Ataque de cola","Nado original"]
var mundo: Node3D
var modelos: Array[Node3D] = []
var actores: Array[Node3D] = []
var reproductores: Array[AnimationPlayer] = []
var esqueletos: Array[Skeleton3D] = []
var muestras: Array = []
var camara: Camera3D
var suelo: MeshInstance3D
var agua: MeshInstance3D
var titulo: Label
var detalle: Label
var estado: Label
var salida := ""
var inspeccionar := false
var listo := false
var fase := 0
var tiempo := 0.0
var duracion := 0.0
var repeticiones := 1
var fotografias := {}
var resultados := {}
var pendiente_foto := false
var pasadas := 2

func _initialize() -> void:correr.call_deferred()

func correr() -> void:
	for argumento in OS.get_cmdline_user_args():
		if argumento.begins_with("--salida="):salida = argumento.trim_prefix("--salida=")
		if argumento == "--inspeccionar":inspeccionar = true
		if argumento.begins_with("--pasadas="):pasadas = clampi(int(argumento.trim_prefix("--pasadas=")),1,2)
	if not salida.is_empty():DirAccess.make_dir_recursive_absolute(salida)
	mundo = Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var escena := load("res://modelos/whiskerwolf.glb") as PackedScene
	var referencia := (load("res://modelos/referencia.glb") as PackedScene).instantiate() as Node3D
	mundo.add_child(referencia)
	var reproductor_fuente := referencia.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
	var biblioteca := reproductor_fuente.get_animation_library(reproductor_fuente.get_animation_library_list()[0]).duplicate(true) as AnimationLibrary
	for i in 2:
		var escenario := Node3D.new()
		escenario.position.x = -1.10 if i == 0 else 1.10
		escenario.rotation.y = -.55
		mundo.add_child(escenario)
		var modelo := escena.instantiate() as Node3D
		escenario.add_child(modelo)
		var reproductor := modelo.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
		reproductor.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		reproductor.stop()
		if i == 0:
			for nombre in reproductor.get_animation_library_list():reproductor.remove_animation_library(nombre)
			reproductor.add_animation_library(&"",biblioteca)
		actores.append(escenario)
		modelos.append(modelo)
		reproductores.append(reproductor)
		esqueletos.append(modelo.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D)
		muestras.append(preparar_muestras(modelo,esqueletos[-1]))
		print("VISOR_MODELO ",i," huesos=",esqueletos[-1].get_bone_count()," muestras=",muestras[-1].size()," clips=",reproductor.get_animation_list())
	referencia.free()
	for clip: String in CLIPS:
		for reproductor in reproductores:
			if not reproductor.has_animation(clip):push_error("Falta animación: "+clip);quit(1);return
	if inspeccionar:
		await comprobar()
		return
	crear_escenario()
	listo = true
	empezar_fase()

func preparar_muestras(modelo: Node3D,esqueleto: Skeleton3D) -> Array:
	var salida_muestras: Array = []
	var nombres := ["frontLeg.R_04","other.R_01","frontLeg.L_04","other.L_01","rearFoot.R_01","rearFoot.L_01"]
	for malla: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		if malla.mesh == null:continue
		if malla.skin == null:malla.skin = esqueleto.create_skin_from_rest()
		print("VISOR_MALLA ",malla.name," enlaces=",malla.skin.get_bind_count()," limite=",malla.get_aabb()," base=",malla.global_transform)
		var enlaces: Array[Transform3D] = []
		var indices: Array[int] = []
		var pies: Array[int] = []
		for enlace in malla.skin.get_bind_count():
			var indice := malla.skin.get_bind_bone(enlace)
			if indice < 0:indice = esqueleto.find_bone(malla.skin.get_bind_name(enlace))
			indices.append(indice)
			enlaces.append(malla.skin.get_bind_pose(enlace))
			if indice >= 0 and esqueleto.get_bone_name(indice) in nombres:pies.append(enlace)
		print("VISOR_ENLACES_PIES ",pies)
		var puntos: Array = []
		for superficie in malla.mesh.get_surface_count():
			var datos := malla.mesh.surface_get_arrays(superficie)
			var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
			var huesos: PackedInt32Array = datos[Mesh.ARRAY_BONES]
			var pesos: PackedFloat32Array = datos[Mesh.ARRAY_WEIGHTS]
			if huesos.is_empty():continue
			var cantidad := int(pesos.size()/vertices.size())
			print("VISOR_DATOS vertices=",vertices.size()," influencias=",cantidad," primer_y=",vertices[0].y)
			var elegidos := 0
			for v in vertices.size():
				if vertices[v].y > .145:continue
				var peso_pies := 0.0
				for j in cantidad:
					if huesos[v*cantidad+j] in pies:peso_pies += pesos[v*cantidad+j]
				if peso_pies < .55:continue
				elegidos += 1
				if elegidos%8 != 0:continue
				puntos.append({"punto":vertices[v],"huesos":huesos.slice(v*cantidad,(v+1)*cantidad),"pesos":pesos.slice(v*cantidad,(v+1)*cantidad)})
		if not puntos.is_empty():salida_muestras.append({"esqueleto":esqueleto,"enlaces":enlaces,"indices":indices,"puntos":puntos})
	return salida_muestras

func altura_patas(numero: int) -> float:
	var minima := INF
	for grupo: Dictionary in muestras[numero]:
		var esqueleto: Skeleton3D = grupo.esqueleto
		var bases: Array[Transform3D] = []
		for i in grupo.indices.size():
			bases.append(esqueleto.global_transform*esqueleto.get_bone_global_pose(grupo.indices[i])*grupo.enlaces[i])
		for punto: Dictionary in grupo.puntos:
			var global := Vector3.ZERO
			var total := 0.0
			for i in punto.pesos.size():
				var peso: float = punto.pesos[i]
				if peso <= 0:continue
				global += (bases[punto.huesos[i]]*punto.punto)*peso
				total += peso
			if total > 0:minima = minf(minima,global.y/total)
	return minima

func diferencia_original() -> float:
	var mayor := 0.0
	for i in esqueletos[0].get_bone_count():
		var a := actores[0].global_transform.affine_inverse()*esqueletos[0].global_transform*esqueletos[0].get_bone_global_pose(i)
		var j := esqueletos[1].find_bone(esqueletos[0].get_bone_name(i))
		var b := actores[1].global_transform.affine_inverse()*esqueletos[1].global_transform*esqueletos[1].get_bone_global_pose(j)
		mayor = maxf(mayor,a.origin.distance_to(b.origin))
	return mayor

func posar(clip: String,segundo: float) -> void:
	for reproductor in reproductores:
		if str(reproductor.current_animation) != clip:reproductor.play(clip,0)
		reproductor.seek(segundo,true)

func comprobar() -> void:
	var fallos := 0
	for clip: String in CLIPS:
		var largo := reproductores[1].get_animation(clip).length
		var minimo := INF
		var original := INF
		var diferencia := 0.0
		for i in int(ceil(largo*120))+1:
			posar(clip,minf(largo,i/120.0))
			minimo = minf(minimo,altura_patas(1))
			original = minf(original,altura_patas(0))
			if clip in ["dog_walk","horse_Swim_Forward"]:diferencia = maxf(diferencia,diferencia_original())
		var valida := diferencia < .0001 if clip in ["dog_walk","horse_Swim_Forward"] else is_finite(minimo) and minimo >= -.001
		if not valida:fallos += 1
		resultados[clip] = {"original":original,"corregido":minimo,"diferencia_pose":diferencia,"valida":valida,"duracion":largo}
		print("VISOR_COMPROBACION ",clip," ",resultados[clip])
	guardar("comprobacion_motor.json",resultados)
	mundo.queue_free()
	await process_frame
	print("VISOR_COMPROBACION_FINAL fallos=",fallos)
	quit(0 if fallos == 0 else 1)

func crear_escenario() -> void:
	root.size = Vector2i(1280,720)
	root.mesh_lod_threshold = 0.0
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = Color("303b45")
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color("d4dbe2")
	ambiente.environment.ambient_light_energy = .30
	mundo.add_child(ambiente)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-48,-25,0)
	luz.light_energy = .82
	luz.shadow_enabled = true
	mundo.add_child(luz)
	suelo = plano(Color("404a45"))
	agua = plano(Color("24647a"))
	agua.visible = false
	camara = Camera3D.new()
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	camara.size = 2.3
	mundo.add_child(camara)
	camara.current = true
	var capa := CanvasLayer.new()
	root.add_child(capa)
	for altura in [0.0,650.0]:
		var fondo := ColorRect.new()
		fondo.position.y = altura
		fondo.size = Vector2(1280,120 if altura == 0 else 70)
		fondo.color = Color(0,0,0,.55)
		capa.add_child(fondo)
	titulo = etiqueta(capa,Vector2(24,16),26)
	detalle = etiqueta(capa,Vector2(24,52),17)
	var a := etiqueta(capa,Vector2(220,92),20)
	a.text = "ORIGINAL"
	var b := etiqueta(capa,Vector2(890,92),20)
	b.text = "CORREGIDO"
	estado = etiqueta(capa,Vector2(24,665),19)

func plano(color: Color) -> MeshInstance3D:
	var objeto := MeshInstance3D.new()
	var forma := PlaneMesh.new()
	forma.size = Vector2(20,20)
	objeto.mesh = forma
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .9
	objeto.material_override = material
	mundo.add_child(objeto)
	return objeto

func etiqueta(padre: Node,posicion: Vector2,tamano: int) -> Label:
	var nueva := Label.new()
	nueva.position = posicion
	nueva.add_theme_font_size_override("font_size",tamano)
	nueva.add_theme_color_override("font_color",Color.WHITE)
	nueva.add_theme_color_override("font_shadow_color",Color.BLACK)
	nueva.add_theme_constant_override("shadow_offset_x",1)
	nueva.add_theme_constant_override("shadow_offset_y",1)
	padre.add_child(nueva)
	return nueva

func empezar_fase() -> void:
	var indice := fase%CLIPS.size()
	var clip: String = CLIPS[indice]
	tiempo = 0
	fotografias.clear()
	duracion = reproductores[1].get_animation(clip).length
	repeticiones = 4 if clip == "dog_run" else 2 if clip == "dog_walk" else 1
	suelo.visible = clip != "horse_Swim_Forward"
	agua.visible = not suelo.visible
	suelo.position.y = -.09 if clip == "dog_walk" else 0.0
	var lateral := fase >= CLIPS.size()
	for i in actores.size():
		actores[i].rotation.y = -PI*.5 if lateral else -.55
		actores[i].position.x = (-.65 if i == 0 else .65) if clip == "horse_Swim_Forward" else (-1.10 if i == 0 else 1.10)
	camara.size = 1.5 if clip == "horse_Swim_Forward" else 2.3
	camara.position = Vector3(0,.65 if lateral else 1.15,4.5)
	camara.look_at(Vector3(0,.05 if clip == "horse_Swim_Forward" else .35,0))
	titulo.text = NOMBRES[indice]+(" · vista lateral baja" if lateral else " · vista tres cuartos")
	detalle.text = "Caminar: piso alineado al apoyo original (-0,09 m); archivo intacto." if clip == "dog_walk" else "Nado: cuerpo sumergido a la altura original. No se corrige contra el piso." if clip == "horse_Swim_Forward" else "Plano de apoyo: 0 m · ambas versiones a la misma escala · velocidad 50 %."
	resultados[str(fase)+"_"+clip] = {"minimo_original":INF,"minimo_corregido":INF,"diferencia_pose":0.0}
	print("VISOR_FASE ",fase," ",clip," duracion=",duracion)

func _process(delta: float) -> bool:
	if not listo:return false
	tiempo += delta*.5
	var indice := fase%CLIPS.size()
	var clip: String = CLIPS[indice]
	var t := fmod(tiempo,duracion)
	posar(clip,t)
	var clave := str(fase)+"_"+clip
	var a := altura_patas(0)
	var b := altura_patas(1)
	resultados[clave].minimo_original = minf(resultados[clave].minimo_original,a)
	resultados[clave].minimo_corregido = minf(resultados[clave].minimo_corregido,b)
	if clip in ["dog_walk","horse_Swim_Forward"]:
		resultados[clave].diferencia_pose = maxf(resultados[clave].diferencia_pose,diferencia_original())
		estado.text = "Movimiento original conservado · diferencia de articulaciones: %.4f mm"%(1000*float(resultados[clave].diferencia_pose))
	else:estado.text = "Apoyo original: %+.1f mm     |     corregido: %+.1f mm"%[1000*a,1000*b]
	for fraccion: float in [.15,.50,.80]:
		if tiempo >= duracion*fraccion and not fotografias.has(fraccion):
			fotografias[fraccion] = true
			foto(clave+"_"+str(int(fraccion*100)))
	if tiempo >= duracion*repeticiones:
		fase += 1
		if fase >= CLIPS.size()*pasadas:
			listo = false
			guardar("revision_movimiento.json",resultados)
			print("VISOR_FINAL revisión completa")
			quit()
		else:empezar_fase()
	return false

func foto(nombre: String) -> void:
	if salida.is_empty() or pendiente_foto:return
	pendiente_foto = true
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	pendiente_foto = false

func guardar(nombre: String,datos: Dictionary) -> void:
	if salida.is_empty():return
	var archivo := FileAccess.open(salida.path_join(nombre),FileAccess.WRITE)
	archivo.store_string(JSON.stringify(datos,"\t"))
