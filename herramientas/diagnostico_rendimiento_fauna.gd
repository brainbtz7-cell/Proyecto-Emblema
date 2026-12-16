extends SceneTree
## Medición breve y aislada. El modo regional gráfico requiere permiso expreso.
var salida := ""
var informe := {}
var cuadros: Array[Dictionary] = []
var medir := false
var ultimo := 0
func _initialize() -> void:correr.call_deferred()
func _process(_delta: float) -> bool:
	var ahora := Time.get_ticks_usec()
	if medir and ultimo>0:
		cuadros.append({"cuadro_ms":(ahora-ultimo)/1000.0,"proceso_ms":Performance.get_monitor(Performance.TIME_PROCESS)*1000,"fisica_ms":Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,"render_cpu_ms":RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()),"gpu_ms":RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()),"dibujos":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"primitivas":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)})
	ultimo = ahora
	return false
func resumen(valores: Array[float]) -> Dictionary:
	valores.sort()
	return {"mediana":valores[valores.size()/2],"p95":valores[mini(valores.size()-1,int(valores.size()*.95))],"maximo":valores[-1]}
func registrar(nombre: String) -> void:
	var datos := {}
	for clave: String in cuadros[0]:
		var valores: Array[float] = []
		for c: Dictionary in cuadros:valores.append(float(c[clave]))
		datos[clave] = resumen(valores)
	informe[nombre] = datos
	print("RENDIMIENTO ",nombre," ",JSON.stringify(datos))
func correr() -> void:
	var args := OS.get_cmdline_user_args()
	salida = args[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.get_node("Guardado").automatico = false
	root.get_node("Interfaz").establecer_en_menu_principal(false)
	root.get_node("Interfaz")._explorando = true
	Sonido.silencio = true
	if args.size()>1 and args[1]=="regional":await regional()
	else:await micro()
	var archivo := FileAccess.open(salida.path_join("informe.json"),FileAccess.WRITE)
	archivo.store_string(JSON.stringify(informe,"\t"))
	quit()
func micro() -> void:
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	for especie: String in ["uscita","escarion"]:
		var inicio := Time.get_ticks_usec()
		var recurso: PackedScene = load("res://fauna/modelos/aprobados/"+especie+".tscn")
		var carga_ms := (Time.get_ticks_usec()-inicio)/1000.0
		inicio = Time.get_ticks_usec()
		var figura: Node3D = recurso.instantiate()
		mundo.add_child(figura)
		var preparar_ms := (Time.get_ticks_usec()-inicio)/1000.0
		figura.set_process(false)
		var animacion: Array[float] = []
		var apoyo: Array[float] = []
		var muestras := 0
		for g: Dictionary in figura.apoyo.grupos:muestras+=g.puntos.size()
		for i in 32:
			figura.animar_movimiento(1.0/60,Vector3(0,0,-1.4),1.5,true)
			inicio=Time.get_ticks_usec()
			figura._process(1.0/60)
			animacion.append((Time.get_ticks_usec()-inicio)/1000.0)
			inicio=Time.get_ticks_usec()
			figura.apoyo.punto_mas_bajo()
			apoyo.append((Time.get_ticks_usec()-inicio)/1000.0)
		informe[especie]={"carga_ms":carga_ms,"preparar_ms":preparar_ms,"muestras_planta":muestras,"animacion_ms":resumen(animacion),"solo_apoyo_ms":resumen(apoyo)}
		print("MICRO_FAUNA ",especie," ",JSON.stringify(informe[especie]))
		figura.queue_free()
		await process_frame
	mundo.queue_free()
	await process_frame
func regional() -> void:
	if DisplayServer.get_name()=="headless":push_error("La medicion regional necesita render real autorizado.");return
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,720)
	Engine.max_fps=60
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	var inicio := Time.get_ticks_usec()
	var recurso: PackedScene = load("res://mundo/salbruma/salbruma.tscn")
	informe["carga_recursos_ms"]=(Time.get_ticks_usec()-inicio)/1000.0
	inicio=Time.get_ticks_usec()
	change_scene_to_packed(recurso)
	await scene_changed
	var mundo := current_scene as Node3D
	informe["construccion_mundo_ms"]=(Time.get_ticks_usec()-inicio)/1000.0
	await create_timer(2.0).timeout
	var fauna := get_nodes_in_group("criaturas_de_caza")
	var costos := {}
	for actor: Node in fauna:
		var figura: Node3D=actor.get("_modelo")
		if figura==null or not figura.has_method("_process"):continue
		var ruta: String=figura.get_script().resource_path
		var n:=Time.get_ticks_usec()
		figura._process(0.0)
		var ms:=(Time.get_ticks_usec()-n)/1000.0
		if not costos.has(ruta):costos[ruta]={"cantidad":0,"total_una_pasada_ms":0.0,"muestras":0}
		costos[ruta].cantidad+=1
		costos[ruta].total_una_pasada_ms+=ms
		if figura.get("apoyo")!=null:
			for g: Dictionary in figura.apoyo.grupos:costos[ruta].muestras+=g.puntos.size()
	informe["costos_figuras"]=costos
	print("COSTOS_FIGURAS ",JSON.stringify(costos))
	var vecinos: Array[Node3D]=[]
	for n: Node3D in mundo.find_children("*","Node3D",true,false):
		if n is FiguraHabitante:vecinos.append(n)
	informe["equipo"]={"gpu":RenderingServer.get_video_adapter_name(),"metodo":RenderingServer.get_current_rendering_method(),"nodos":Performance.get_monitor(Performance.OBJECT_NODE_COUNT),"criaturas":fauna.size(),"ventana":str(root.size),"camara":str(root.get_camera_3d().get_path()),"posicion_camara":str(root.get_camera_3d().global_position),"posicion_jugador":str(mundo.get_node("Jugador").global_position),"memoria_motor_mb":Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0,"memoria_video_mb":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0}
	var tramos: Array[Dictionary]=[{"nombre":"aventura_normal","fauna":true},{"nombre":"aventura_caminando","fauna":true},{"nombre":"sin_animacion_fauna","fauna":false},{"nombre":"sin_animacion_vecinos","fauna":false},{"nombre":"sin_hud","fauna":false}]
	if OS.get_cmdline_user_args().has("corto"):tramos=tramos.slice(0,2)
	for tramo: Dictionary in tramos:
		for actor: Node in fauna:
			if actor.get("_modelo")!=null:actor._modelo.set_process(tramo.fauna)
		if tramo.nombre in ["sin_animacion_vecinos","sin_hud"]:
			for n: Node3D in vecinos:n.set_process(false)
		if tramo.nombre=="sin_hud":
			var interfaz:=root.get_node("Interfaz")
			interfaz.visible=false
			for n: Node in interfaz.find_children("*","Node",true,false):n.set_process(false)
			interfaz.set_process(false)
		if tramo.nombre=="aventura_caminando":Input.action_press("mover_derecha")
		await create_timer(1.2).timeout
		cuadros.clear()
		medir=true
		await create_timer(3.0).timeout
		medir=false
		registrar(tramo.nombre)
		Input.action_release("mover_derecha")
	print("REGION_EQUIPO ",JSON.stringify(informe.equipo)," carga=",informe.carga_recursos_ms," construir=",informe.construccion_mundo_ms)
	current_scene=null
	mundo.queue_free()
	await process_frame
