extends "res://herramientas/revision_visual_prologo_ampliado.gd"
## Revisión autorizada enfocada: figuras reales y salvación real en una sola carga de Kharzun.
var lente_revision: Camera3D
var cueva: Node
var medidas: Array[Dictionary]=[]
func _initialize() -> void:
	salida="C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/AlientoVisual/final"
	for argumento:String in OS.get_cmdline_user_args():
		if argumento.begins_with("--salida="):salida=argumento.trim_prefix("--salida=")
	correr.call_deferred()
func centro_marca(marca: MeshInstance3D) -> Vector3:
	if marca.skin==null:return marca.global_position
	var s:Skeleton3D=marca.get_node(marca.skeleton)
	var a:Array=marca.mesh.surface_get_arrays(0);var vs:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var resultado:=Vector3.ZERO;var cuenta:=0
	var cantidad:int=a[Mesh.ARRAY_BONES].size()/vs.size()
	for i in vs.size():
		var uv:Vector2=a[Mesh.ARRAY_TEX_UV][i]
		if uv.x<.15 or uv.x>.85 or uv.y<.15 or uv.y>.85:continue
		var punto:=Vector3.ZERO
		for j in cantidad:
			var k:int=i*cantidad+j;var w:float=a[Mesh.ARRAY_WEIGHTS][k]
			if w<=0:continue
			var enlace:int=a[Mesh.ARRAY_BONES][k];var nombre:StringName=marca.skin.get_bind_name(enlace)
			var hueso:int=s.find_bone(nombre) if not nombre.is_empty() else marca.skin.get_bind_bone(enlace)
			punto+=(s.get_bone_global_pose(hueso)*marca.skin.get_bind_pose(enlace)*vs[i])*w
		resultado+=s.to_global(punto);cuenta+=1
	return resultado/maxi(1,cuenta)
func acercar(figura:Node3D,distancia:=1.1,lateral:=.10) -> MeshInstance3D:
	var marca:MeshInstance3D=figura.find_child("MarcaAliento",true,false)
	verificar(marca!=null,"figura tiene marca: "+String(figura.name))
	if marca==null:return null
	var centro:=centro_marca(marca)
	lente_revision.global_position=centro-figura.global_basis.z*distancia+figura.global_basis.x*lateral+Vector3.UP*.08
	lente_revision.look_at(centro+Vector3.UP*.02);lente_revision.environment=cueva.recinto.get_meta("ambiente");lente_revision.make_current()
	return marca
func punto_de_piel(marca:MeshInstance3D,a:Array,i:int) -> Vector3:
	var v:Vector3=a[Mesh.ARRAY_VERTEX][i]
	if marca.skin==null:return marca.to_global(v)
	var s:Skeleton3D=marca.get_node(marca.skeleton);var p:=Vector3.ZERO
	var cantidad:int=a[Mesh.ARRAY_BONES].size()/a[Mesh.ARRAY_VERTEX].size()
	for j in cantidad:
		var k:int=i*cantidad+j;var w:float=a[Mesh.ARRAY_WEIGHTS][k]
		if w<=0:continue
		var enlace:int=a[Mesh.ARRAY_BONES][k];var nombre:StringName=marca.skin.get_bind_name(enlace)
		var hueso:int=s.find_bone(nombre) if not nombre.is_empty() else marca.skin.get_bind_bone(enlace)
		p+=(s.get_bone_global_pose(hueso)*marca.skin.get_bind_pose(enlace)*v)*w
	return s.to_global(p)
func proyectar_trazo(marca:MeshInstance3D,uv:Vector2) -> Vector2:
	var a:Array=marca.mesh.surface_get_arrays(0);var indices:PackedInt32Array=a[Mesh.ARRAY_INDEX]
	if indices.is_empty():
		for i in a[Mesh.ARRAY_VERTEX].size():indices.append(i)
	for i in range(0,indices.size(),3):
		var ia:int=indices[i];var ib:int=indices[i+1];var ic:int=indices[i+2]
		var u:Vector2=a[Mesh.ARRAY_TEX_UV][ia];var v:Vector2=a[Mesh.ARRAY_TEX_UV][ib];var w:Vector2=a[Mesh.ARRAY_TEX_UV][ic]
		var den:float=(v.y-w.y)*(u.x-w.x)+(w.x-v.x)*(u.y-w.y)
		if absf(den)<.00001:continue
		var pa:float=((v.y-w.y)*(uv.x-w.x)+(w.x-v.x)*(uv.y-w.y))/den
		var pb:float=((w.y-u.y)*(uv.x-w.x)+(u.x-w.x)*(uv.y-w.y))/den
		if minf(pa,minf(pb,1.0-pa-pb))<-.001:continue
		var p:Vector3=punto_de_piel(marca,a,ia)*pa+punto_de_piel(marca,a,ib)*pb+punto_de_piel(marca,a,ic)*(1.0-pa-pb)
		return lente_revision.unproject_position(p)
	return Vector2(-1000,-1000)
func uv_de_trazos() -> Array[Vector2]:
	var imagen:Image=load("res://efectos/marcas/aliento.tres").lamina.get_image();var puntos:Array[Vector2]=[]
	for centro:Vector2 in [Vector2(.50,.22),Vector2(.68,.51),Vector2(.48,.86)]:
		var mejor:=centro;var distancia:=10000.0
		for y in range(maxi(0,int(centro.y*173)-15),mini(173,int(centro.y*173)+15)):
			for x in range(maxi(0,int(centro.x*275)-20),mini(275,int(centro.x*275)+20)):
				var c:Color=imagen.get_pixel(1160+x,207+y);var uv:=Vector2(x/275.0,y/173.0)
				var d:float=uv.distance_squared_to(centro)
				if c.r>.8 and c.r-c.b>.16 and d<distancia:mejor=uv;distancia=d
		puntos.append(mejor)
	return puntos
func contraste_marca(marca:MeshInstance3D,etiqueta:String) -> void:
	await cuadros(3);await RenderingServer.frame_post_draw
	var visible:=root.get_texture().get_image();var centro:Vector2=lente_revision.unproject_position(centro_marca(marca))
	marca.hide();await cuadros(3);await RenderingServer.frame_post_draw;var oculta:=root.get_texture().get_image();marca.show();await cuadros(2)
	var cambiados:=0;var diferencia:=0.0
	for y in range(maxi(0,int(centro.y)-70),mini(visible.get_height(),int(centro.y)+70)):
		for x in range(maxi(0,int(centro.x)-90),mini(visible.get_width(),int(centro.x)+90)):
			var a:=visible.get_pixel(x,y);var b:=oculta.get_pixel(x,y)
			var d:float=maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))
			diferencia=maxf(diferencia,d)
			if d>.025:cambiados+=1
	medidas.append({"etiqueta":etiqueta,"pixeles_con_diferencia":cambiados,"diferencia_maxima":diferencia,"centro_pantalla":str(centro)})
	verificar(cambiados>30,"marca realmente visible al renderizar: "+etiqueta)

	var origen:Vector2=Vector2(.10,.70);var extremo:Vector2=Vector2(.80,.25)
	var invertida:bool=bool(marca.material_override.get_shader_parameter("invertida"))
	if invertida:origen=Vector2.ONE-origen;extremo=Vector2.ONE-extremo
	var origen_en_pantalla:Vector2=proyectar_trazo(marca,origen);var extremo_en_pantalla:Vector2=proyectar_trazo(marca,extremo)
	verificar(origen_en_pantalla.x>extremo_en_pantalla.x if invertida else origen_en_pantalla.x<extremo_en_pantalla.x,"orientación frontal sin espejo: "+etiqueta)
	var punto_cartela:Vector2=Vector2(.1,.1)
	if invertida:punto_cartela=Vector2.ONE-punto_cartela
	var punto_residuo:Vector2=proyectar_trazo(marca,punto_cartela);var resto:=0.0
	if root.get_visible_rect().has_point(punto_residuo):
		var a:=visible.get_pixelv(Vector2i(punto_residuo));var b:=oculta.get_pixelv(Vector2i(punto_residuo))
		resto=maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))
	verificar(resto<.025,"sin restos de la cartela sobre la piel: "+etiqueta)
	var n:=0
	for uv:Vector2 in uv_de_trazos():
		var parametro:Vector2=Vector2.ONE-uv if bool(marca.material_override.get_shader_parameter("invertida")) else uv
		var punto:Vector2=proyectar_trazo(marca,parametro);var maximo_trazo:=0.0;n+=1
		if root.get_visible_rect().has_point(punto):
			for y in range(maxi(0,int(punto.y)-3),mini(visible.get_height(),int(punto.y)+4)):
				for x in range(maxi(0,int(punto.x)-3),mini(visible.get_width(),int(punto.x)+4)):
					var a:=visible.get_pixel(x,y);var b:=oculta.get_pixel(x,y)
					maximo_trazo=maxf(maximo_trazo,maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b))))
		verificar(maximo_trazo>.045,"trazo %d libre de armadura o barba: %s"%[n,etiqueta])
		medidas.append({"trazo":n,"etiqueta":etiqueta,"punto":str(punto),"uv":str(uv),"diferencia":maximo_trazo})

func pose(figura:Node3D,clip:StringName,fraccion:float) -> void:
	figura.set_process(false);figura.animador.play(clip);figura.animador.seek(figura.animador.get_animation(clip).length*fraccion,true);figura.esqueleto.force_update_all_bone_transforms()
func correr() -> void:
	seed(4821);DirAccess.make_dir_recursive_absolute(salida);Engine.max_fps=40
	root.mode=Window.MODE_WINDOWED;root.position=Vector2i(40,40);root.size=Vector2i(1280,900);root.content_scale_size=Vector2i.ZERO
	root.title="Emblema · revisión autorizada de Aliento y salvación";root.show();root.grab_focus()
	Sonido.silencio=true;ui=root.get_node("Interfaz");guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://marcas_visual.json";guardado.reiniciar_progreso();guardado.nombre_protagonista="Portavoz";guardado.primera_vision_completada=true;guardado.origen_kharzun=true
	guardado.clase_inicial="Guerrero";guardado.subclase_inicial="especialista"
	var hitos:Dictionary={}
	for h:String in ["veterano_intro","encargo_forja","ayuda_taller","equipo_preparado","duelo_0","duelo_1","arma_forjada","coliseo","reconocimiento","segunda_vision","marca_reconocida","encargo_antico","viaje_cueva","llegada_cueva"]:hitos[h]=true
	guardado._datos={"escenarios":{"res://mundo/kharzun/kharzun.tscn":{"ProgresoDelOrigen":{"version":1,"iniciado":true,"paso":"cueva","hitos":hitos}}}}
	ui.establecer_en_menu_principal(false)
	if not await cargar_real("res://mundo/kharzun/kharzun.tscn"):verificar(false,"carga de Kharzun real");finalizar();return
	ciudad.continuacion.automatico=false;cueva=ciudad.cueva
	verificar(ciudad.estado.origen.paso=="cueva" and not ui.dialogo.abierto,"checkpoint de revisión no abre una intro superpuesta")
	jugador.teletransportar(cueva.recinto.to_global(Vector3(22,.05,3)));await cuadros(45)
	verificar(ciudad.en_cueva(jugador.global_position),"recinto y atmósfera parda reales")
	jugador.set_physics_process(false);jugador.modelo.global_rotation.y=0
	lente_revision=Camera3D.new();lente_revision.name="CamaraDeRevisionDeMarcas";lente_revision.fov=38;lente_revision.near=.025;ciudad.add_child(lente_revision)
	pose(jugador.modelo,&"Reposo_neutro",.25)
	var marca:MeshInstance3D=acercar(jugador.modelo)
	if marca==null:finalizar();return
	await cuadros(25);await contraste_marca(marca,"Portavoz en reposo");await foto("01_portavoz_marca_reposo")
	for fila:Array in [["Walking",.3,"02_portavoz_marca_caminar"],["Running",.55,"03_portavoz_marca_correr"],["Attack",.45,"04_portavoz_marca_ataque"]]:
		pose(jugador.modelo,StringName(fila[0]),fila[1]);acercar(jugador.modelo,1.05,.20);await cuadros(10);await foto(fila[2])

	for clip:StringName in [&"Reposo_neutro",&"Walking",&"Running"]:
		jugador.modelo.set_process(true)
		var velocidad:Vector3=Vector3.ZERO if clip==&"Reposo_neutro" else Vector3(0,0,-3 if clip==&"Walking" else -6)
		var carrera:float=1.0 if clip==&"Running" else 0.0
		for i in 28:
			jugador.modelo.animar(.025,velocidad,6.0,true,Vector3.FORWARD,carrera);acercar(jugador.modelo,1.05,.18);await process_frame
		verificar(jugador.modelo.find_children("MarcaAliento","MeshInstance3D",true,false).size()==1,"marca única con controlador de locomoción: "+String(clip))
		await foto("movimiento_"+String(clip))
	jugador.modelo.set_process(false)
	pose(jugador.modelo,&"Reposo_neutro",.25);acercar(jugador.modelo,2.7,.30);await cuadros(12);await foto("05_portavoz_cuerpo_completo")
	var invertida:MeshInstance3D=acercar(cueva.figura,.95,.03);await cuadros(15)
	if invertida!=null:await contraste_marca(invertida,"Marcado");await foto("06_marcado_marca_invertida")
	acercar(cueva.figura,2.7,.25);await cuadros(12);await foto("07_marcado_figura_provisional")
	# Devuelve el control al modelo y abre el encuentro real de tres rondas; no altera sus reglas.
	jugador.modelo.set_process(true);jugador.set_physics_process(true);jugador.camara.get_node("Brazo/Lente").make_current()
	verificar(cueva.abrir_encuentro(jugador),"combate narrativo actual disponible")
	await cuadros(40);await foto("08_arena_con_ambas_marcas")
	verificar(ui.combate.arena.modelo_propio.find_children("MarcaAliento","MeshInstance3D",true,false).size()==1 and ui.combate.arena.modelo_rival.find_children("MarcaAliento","MeshInstance3D",true,false).size()==1,"arena conserva una marca por personaje")
	ui.combate.motor.tirar=func(caras:int)->int:return 12 if caras==20 else maxi(1,ceili(caras*.5))
	var inicio:=Time.get_ticks_msec();var encuadrada:=false;var fotobaja:=false;var fotomedia:=false;var fotoalta:=false;var maximo:=0.0
	while Time.get_ticks_msec()-inicio<100000:
		if ui.combate.visible and not ui.combate._ocupado and ui.combate.motor.fase==MotorDeCombate.Fase.JUGADOR:ui.combate._accion("guardia")
		if ciudad.estado.origen.paso=="salvacion" and is_instance_valid(cueva._resplandor):
			if not encuadrada:
				acercar(jugador.modelo,1.15,.1);encuadrada=true
			var intensidad:float=marca.material_override.get_shader_parameter("resplandor");maximo=maxf(maximo,intensidad)
			if intensidad>.10 and not fotobaja:await foto("09_salvacion_inicio");fotobaja=true
			elif intensidad>.65 and not fotomedia:await foto("10_salvacion_marca_encendida");fotomedia=true
			elif intensidad>1.25 and not fotoalta:await foto("11_salvacion_luz_maxima");fotoalta=true
		if ciudad.estado.origen.paso=="posada" and not cueva.ocupado:break
		await process_frame
	verificar(ui.combate.motor.ronda==4 and ciudad.estado.origen.paso=="posada","tres rondas concluyen con salvación y despertar reales")
	verificar(encuadrada and fotobaja and fotomedia and fotoalta and maximo>1.25,"resplandor progresivo visible sin adelantar el fundido")
	verificar(is_zero_approx(float(marca.material_override.get_shader_parameter("resplandor"))),"la luz de la marca se apaga al despertar")
	lente_revision.environment=null;acercar(jugador.modelo,1.2,.12);lente_revision.environment=jugador.camara.get_node("Brazo/Lente").environment
	await cuadros(12);await foto("12_marca_tras_despertar")
	verificar(not ui.en_secuencia and not ciudad.combatiendo and not ciudad.conversando,"control devuelto sin bloqueo")
	observaciones.append({"marcas":medidas,"maximo_salvacion":maximo,"rondas":ui.combate.motor.ronda,"modelo_marcado":"provisional"})
	finalizar()
func finalizar() -> void:
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	for accion:String in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante","correr"]:Input.action_release(accion)
	var f:=FileAccess.open(salida.path_join("resultado.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"controles":controles,"fallos":fallos,"capturas":capturas,"observaciones":observaciones,"revision_grafica":true,"principal_modificado":false,"perfil_temporal":OS.get_environment("APPDATA"),"checkpoint_preparado":"cueva; no se repitió todo el prólogo"},"	"));f.close()
	var escena:=current_scene;current_scene=null;ciudad=null;jugador=null;cueva=null
	if is_instance_valid(escena):escena.queue_free()
	await cuadros(25);load("res://interfaz/menu/niebla_de_opcion.gd")._texturas.clear()
	print("ALIENTO_VISUAL_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
