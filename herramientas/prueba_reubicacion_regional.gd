extends SceneTree
## Terreno real, recorrido físico, bloqueo de ciudad, costa y migración de partidas.
const T := preload("res://mundo/salbruma/trazado_salbruma.gd")
var total := 0
var fallos := 0
var jugador: CharacterBody3D
var terreno: Node3D
var guardado: Node
var gestor: Node
var ruta := ""

func _initialize() -> void: correr.call_deferred()
func comprobar(valor: bool,texto: String) -> void:
	total += 1
	if not valor: fallos += 1
	print("GEOGRAFIA: ",texto," = ",valor)
func fisica(n := 12) -> void:
	for i in n: await physics_frame
func enlazar() -> void:
	jugador = current_scene.get_node("Jugador")
	terreno = current_scene.get_node("Terreno")
func colocar(p: Vector2) -> void:
	jugador.teletransportar(Vector3(p.x,terreno.altura_en(p.x,p.y)+.15,p.y))
func soltar() -> void:
	for a in ["mover_derecha","mover_izquierda","mover_atras","mover_adelante","correr"]: Input.action_release(a)
func mover(d: Vector2) -> void:
	Input.action_press("mover_derecha",maxf(0,d.x))
	Input.action_press("mover_izquierda",maxf(0,-d.x))
	Input.action_press("mover_atras",maxf(0,d.y))
	Input.action_press("mover_adelante",maxf(0,-d.y))
func caminar(puntos: Array[Vector2]) -> void:
	colocar(puntos[0])
	jugador.camara.rotation.y = 0
	await fisica(12)
	Input.action_press("correr")
	var nado := false
	for p in puntos.slice(1):
		var fin := Time.get_ticks_msec()+12000
		while Vector2(jugador.position.x,jugador.position.z).distance_to(p)>.7 and Time.get_ticks_msec()<fin:
			mover((p-Vector2(jugador.position.x,jugador.position.z)).normalized())
			await physics_frame
			nado = nado or jugador.nadando
		comprobar(Time.get_ticks_msec()<fin,"paso físico sin salto hasta "+str(p))
		if Time.get_ticks_msec()>=fin:
			print("ATASCO: ",jugador.global_position)
			break
	soltar()
	comprobar(not nado,"sendero firme sin nado obligatorio")
	await fisica()

func correr() -> void:
	Sonido.silencio = true
	guardado = root.get_node("Guardado")
	gestor = root.get_node("Encargos")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	ruta = "res://.godot/reubicacion_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await fisica(30)
	enlazar()
	comprobar(T.PUERTO_ALBOR.x<T.PUERTO.x-30 and T.PUERTO_ALBOR.y<T.PUERTO.y,"Albor al noroeste de Junco")
	comprobar(T.CAYO.y>T.PUERTO_ALBOR.y+25,"Cayo al sur de Albor")
	comprobar(T.nombre_en(T.CAYO)=="Cayo de Salcristal" and T.nombre_en(T.PUERTO_ALBOR)=="Puerto Albor","mapa y fondos identifican ambos destinos")
	comprobar(T.nombre_en(Vector2(-32,-166))=="Puerto Albor","patio y combate del profeta pertenecen a Albor")
	for x in [100.0,140.0]:
		comprobar(absf(T.distancia_al_rio(Vector2(x,-64.999))-T.distancia_al_rio(Vector2(x,-65.001)))<.01,"ribera continua al enlazar el cauce original: "+str(x))
	var acceso: Node3D = current_scene.get_node("AccesoAlbor")
	colocar(T.PUERTO_ALBOR)
	await fisica()
	comprobar(not acceso.recinto.has_point(Vector2(jugador.position.x,jugador.position.z)),"continuar en ciudad cerrada devuelve al exterior nuevo")
	var registros: Array[Dictionary] = []
	for id in (load("res://encargos/cadenas/puerto_junco.tres") as CadenaDeEncargos).encargos:
		var e := load("res://encargos/%s.tres"%id) as Encargo
		registros.append({"id":id,"estado":3,"avance":e.cantidad})
	registros.append({"id":"la_voz_desenmascara_al_impostor","estado":1,"avance":0})
	gestor.desde_diccionario({"encargos":registros})
	jugador._recuperar_recompensas_de_encargos()
	await fisica()
	comprobar(acceso.abierto,"siete entregas conservan admisión a Albor")
	var minimo := INF
	var pendiente := 0.0
	var punto_pendiente := Vector2.ZERO
	var punto_bajo := Vector2.ZERO
	for i in range(1,T.HACIA_ALBOR.size()):
		var a := T.HACIA_ALBOR[i-1]
		var b := T.HACIA_ALBOR[i]
		var pasos := ceili(a.distance_to(b)*2)
		for j in pasos:
			var p := a.lerp(b,float(j)/pasos)
			var siguiente := a.lerp(b,float(j+1)/pasos)
			var h: float = terreno.altura_en(p.x,p.y)
			if h<minimo: minimo = h; punto_bajo = p
			var inclinacion: float = absf(h-terreno.altura_en(siguiente.x,siguiente.y))/p.distance_to(siguiente)
			if inclinacion>pendiente: pendiente = inclinacion; punto_pendiente = p
	print("PERFIL: altura mínima ",minimo," en ",punto_bajo," · pendiente máxima ",pendiente," en ",punto_pendiente)
	comprobar(minimo>.6 and pendiente<.4,"perfil de acceso seco y pendiente caminable")
	if "perfil" in OS.get_cmdline_user_args(): quit(0 if fallos==0 else 1); return
	if not "migracion" in OS.get_cmdline_user_args(): await caminar(T.HACIA_ALBOR)
	for nombre in ["HabitanteDeAlbor","Barquero","Pescadora","MercaderAlbor","InstructorAlbor","DescansoAlbor"]:
		var n := current_scene.get_node(nombre) as Node3D
		comprobar(Vector2(n.position.x,n.position.z).distance_to(T.PUERTO_ALBOR)<26,"servicio y habitantes trasladados: "+nombre)
	var altura_orillas := -INF
	for i in 32:
		var p := T.CAYO+Vector2(cos(i*TAU/32)*17,sin(i*TAU/32)*13)
		altura_orillas = maxf(altura_orillas,terreno.altura_en(p.x,p.y))
	comprobar(altura_orillas<-.5,"el Cayo está rodeado por agua real")
	comprobar(current_scene.get_node("Krabchios").get_child_count()>=5,"fauna insular suficiente para la misión")
	comprobar(terreno.altura_en(112,-186)<.2 or T.nombre_en(Vector2(112,-186))!="Cayo de Salcristal","se retiró la isla de la ubicación anterior")
	# Carga real sin marcador de revisión: preserva todo salvo la coordenada trasladada.
	colocar(T.PUERTO_ALBOR)
	await fisica()
	jugador.pv_actuales = 19
	comprobar(guardado.guardar(),"guardar estado de referencia")
	var datos: Dictionary = guardado._leer(ruta)
	var nodos: Dictionary = datos.escenarios[current_scene.scene_file_path]
	nodos.erase("Geografia")
	nodos.Jugador.posicion = [80,2.3,-161]
	var fuente := nodos.duplicate(true)
	var copia: Dictionary = current_scene.adaptar_guardado(nodos)
	comprobar(nodos==fuente,"migración no altera los datos originales en memoria")
	comprobar(current_scene.adaptar_guardado(copia)==copia,"revisión evita trasladar dos veces")
	for par in [[Vector2(115,-190),T.CAYO+Vector2(3,4)],[Vector2(24,-150),T.GRUTA+Vector2(0,-3)],[Vector2(74,29),Vector2(74,29)],[Vector2(3220,0),Vector2(3220,0)]]:
		var prueba := fuente.duplicate(true)
		prueba.Jugador.posicion = [par[0].x,2,par[0].y]
		var migrado: Dictionary = current_scene.adaptar_guardado(prueba)
		comprobar(Vector2(migrado.Jugador.posicion[0],migrado.Jugador.posicion[2]).is_equal_approx(par[1]),"compatibilidad de posición "+str(par[0]))
	var archivo := FileAccess.open(ruta,FileAccess.WRITE)
	archivo.store_string(JSON.stringify(datos))
	archivo.close()
	comprobar(guardado.cargar(),"continuar partida histórica de Albor")
	await scene_changed
	await fisica(30)
	enlazar()
	comprobar(Vector2(jugador.position.x,jugador.position.z).distance_to(Vector2(-4,-161))<1 and jugador.pv_actuales==19,"continuar traslada al nuevo Albor sin curar")
	var intactas := true
	for registro: Dictionary in datos.sistemas.encargos.encargos:
		var encargo := load("res://encargos/%s.tres"%registro.id) as Encargo
		intactas = intactas and gestor.estado_de(encargo)==int(registro.estado) and gestor.avance_de(encargo)==int(registro.avance)
	comprobar(intactas,"misiones y avance conservados")
	for par in [["armaduras",jugador.equipo.a_diccionario()],["progreso",jugador.progreso.a_diccionario()],["monedero",jugador.monedero.a_diccionario()]]:
		var normalizado: Variant = JSON.parse_string(JSON.stringify(par[1]))
		if normalizado!=fuente.Jugador[par[0]]: print("DATOS: ",par[0]," actual=",normalizado," anterior=",fuente.Jugador[par[0]])
		comprobar(normalizado==fuente.Jugador[par[0]],"se conserva "+str(par[0]))
	comprobar(guardado.guardar() and guardado.cargar(),"guardar y volver a continuar la ubicación migrada")
	await scene_changed
	await fisica(25)
	enlazar()
	comprobar(Vector2(jugador.position.x,jugador.position.z).distance_to(Vector2(-4,-161))<1,"segunda carga no aplica otro desplazamiento")
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo): DirAccess.remove_absolute(ruta+sufijo)
	print("REUBICACION_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
