extends "res://herramientas/prueba_tablones_y_accesos.gd"
## Revisión gráfica autorizada: aventura real, perfil de prueba y capturas fuera del escritorio.
var salida:="res://arte_fuente/cruces_y_cubiertas_20261217"
var margen_minimo:=INF
var cuadros_con_cruce:=0
var muestras_fisicas:=0
var albor: Node3D
var bardo: Node3D
var obra: Node3D
var camara: Camera3D
var lente: Camera3D
var muestras: Array[Dictionary]=[]
var grabar:=false
var reloj_foto:=0.0
var fotograma:=0
var actor_camara: Node3D
var retiro_camara:=Vector3(7,5,9)
func foto(nombre: String) -> void:
	await cuadros(12)
	await RenderingServer.frame_post_draw
	var error:=root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
	verificar(error==OK,"captura "+nombre)
func _process(delta: float) -> bool:
	if is_instance_valid(actor_camara):
		camara.global_position=actor_camara.global_position+retiro_camara
		camara.look_at(actor_camara.global_position+Vector3.UP)
	if grabar:
		reloj_foto+=delta
		if reloj_foto>=.12:
			reloj_foto=0
			capturar_paso.call_deferred()
	return false
func capturar_paso() -> void:
	await RenderingServer.frame_post_draw
	if not grabar:return
	root.get_texture().get_image().save_png(salida.path_join("movimiento/%04d.png"%fotograma))
	fotograma+=1
	var animal: Node3D=jugador.acompanante_domador
	muestras.append({"cuadro":fotograma,"jugador":str(jugador.global_position),"bardo":str(bardo.global_position),"bardo_visible":bardo.visible,"nehemias":str(obra.constructor.global_position),"nehemias_siguiendo":obra.acompanando,"whiskerwolf":str(animal.global_position),"estado_whiskerwolf":animal.figura.estado})
func sitio(p: Vector2) -> Vector3:
	var referencia: Terreno=albor.get("_terreno")
	return albor.convertir(Vector3(p.x,referencia.altura_en(p.x,p.y)+.1,p.y))
func inspeccion(desde: Vector3,hacia: Vector3) -> void:
	actor_camara=null
	camara.global_position=desde
	camara.look_at(hacia)
	camara.make_current()
func avanzar_hasta(fin: Vector3,segundos:=6.0) -> void:
	var hasta:=Time.get_ticks_msec()+int(segundos*1000)
	while Vector2(jugador.global_position.x-fin.x,jugador.global_position.z-fin.z).length()>.3 and Time.get_ticks_msec()<hasta:
		jugador.camara.rotation.y=0
		var d:=fin-jugador.global_position;d.y=0
		mover(d.normalized())
		await physics_frame
	mover(Vector3.ZERO)
	await cuadros(24)
func correr() -> void:
	DirAccess.make_dir_recursive_absolute(salida.path_join("movimiento"))
	root.mode=Window.MODE_WINDOWED
	root.position=Vector2i(-20000,-20000)
	root.size=Vector2i(1280,720)
	guardado=root.get_node("Guardado")
	guardado.automatico=false
	guardado.ruta="user://revision_visual_aislada.json"
	guardado.clase_inicial="Explorador"
	guardado.subclase_inicial="domador"
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	interfaz.establecer_en_menu_principal(false)
	Sonido.silencio=true
	gestor.desde_diccionario({"encargos":registros_previos()})
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	albor=mundo.get_node("Albor")
	while not albor.preparada:await process_frame
	await cuadros(25)
	jugador.get_node("AvistamientoDeFauna").set_physics_process(false)
	bardo=mundo.get_node("Bardo")
	bardo.unido=true;bardo._actualizar()
	obra=mundo.get_node("Riscabruna/Reconstruccion")
	obra.escenas.assign(["aviso","llegada","plan","convocar","cierre"])
	camara=Camera3D.new();camara.fov=45;camara.environment=albor.ambiente
	mundo.add_child(camara)
	lente=jugador.get_node("Camara/Brazo/Lente")
	jugador.teletransportar(sitio(Vector2(-16,-140)))
	await cuadros(40)
	inspeccion(sitio(Vector2(24,-111))+Vector3.UP*31,sitio(Vector2(-10,-141))+Vector3.UP)
	await foto("01_albor_conjunto")
	lente.make_current();jugador.camara.rotation.y=0
	await foto("02_albor_plaza_camara_jugable")
	jugador.teletransportar(sitio(Vector2(-11,-150)))
	await cuadros(25)
	inspeccion(sitio(Vector2(-7,-141))+Vector3.UP*9,sitio(Vector2(-23,-154))+Vector3.UP*2)
	await foto("03_ayuntamiento_rampa")
	jugador.teletransportar(sitio(Vector2(-28,-130)))
	await cuadros(25)
	inspeccion(sitio(Vector2(-22,-116))+Vector3.UP*7,sitio(Vector2(-25,-125))+Vector3.UP*1.5)
	await foto("04_viviendas_taberna")
	jugador.teletransportar(sitio(Vector2(11,-142)))
	await cuadros(25)
	inspeccion(sitio(Vector2(7,-122))+Vector3.UP*9,sitio(Vector2(20,-139))+Vector3.UP)
	await foto("05_muelle_cobertizo")
	if "cubiertas" in OS.get_cmdline_user_args():
		print("REVISION_CUBIERTAS_FINAL controles=",total," fallos=",fallos)
		quit(1 if fallos else 0)
		return
	jugador.teletransportar(sitio(Vector2(-11,-161)))
	await cuadros(25)
	inspeccion(sitio(Vector2(-2,-148))+Vector3.UP*8,sitio(Vector2(-11,-178))+Vector3.UP)
	await foto("06_ramal_praderas")
	# Marcha y reposo reales de los dos compañeros en la calle de Albor.
	jugador.teletransportar(sitio(Vector2(-28,-140)))
	await cuadros(30)
	actor_camara=jugador;retiro_camara=Vector3(4,3.5,7);camara.make_current()
	grabar=true
	await avanzar_hasta(sitio(Vector2(-10,-140)))
	await cuadros(90)
	grabar=false
	await foto("07_bardo_whiskerwolf_reposo")
	var quieto: Vector3=bardo.global_position
	await cuadros(60)
	verificar(bardo.global_position.distance_to(quieto)<.1,"Bardo estabilizado tras caminar")
	# Nehemías en una inspección de Canteras, sin simular su reclutamiento final.
	var registros:=registros_previos();registros.append({"id":"riscabruna_mandamas","estado":1})
	gestor.desde_diccionario({"encargos":registros})
	var cantera:=mundo.get_node("Riscabruna/BordesClausurados")
	jugador.teletransportar(cantera.to_global(Vector3(10,1.4,0)))
	await cuadros(30)
	camara.environment=preload("res://mundo/junco/ambiente_junco.tres")
	actor_camara=jugador;retiro_camara=Vector3(5,3.5,7)
	grabar=true
	await avanzar_hasta(cantera.to_global(Vector3(-2,1.4,0)))
	await cuadros(75)
	grabar=false
	verificar(obra.acompanando,"Nehemías acompaña inspección")
	await foto("08_nehemias_inspeccion")
	# Repaso cercano de los apoyos de personajes en tierra firme.
	actor_camara=obra.constructor;retiro_camara=Vector3(2.3,1.6,3.7)
	await foto("09_nehemias_apoyo")
	jugador.teletransportar(sitio(Vector2(-8,-140)))
	await cuadros(35)
	camara.environment=albor.ambiente
	actor_camara=bardo;retiro_camara=Vector3(2.4,1.6,3.8)
	await foto("10_bardo_apoyo")
	actor_camara=jugador.acompanante_domador;retiro_camara=Vector3(2.5,1.6,3.8)
	await foto("11_whiskerwolf_apoyo")
	# Ambos compañeros humanos y Whiskerwolf juntos, incluyendo un giro en la ciudad.
	var de_obra:=registros_previos()
	de_obra.append({"id":"riscabruna_mandamas","estado":3})
	de_obra.append({"id":"riscabruna_almacenes","estado":1})
	gestor.desde_diccionario({"encargos":de_obra})
	var distrito: Node3D=mundo.get_node("Riscabruna").etapas[0]
	jugador.teletransportar(distrito.to_global(Vector3(118,1.4,0)))
	await cuadros(35)
	actor_camara=jugador;retiro_camara=Vector3(7,6,12);camara.make_current()
	grabar=true
	await avanzar_hasta(distrito.to_global(Vector3(94,1.4,0)),8)
	await avanzar_hasta(distrito.to_global(Vector3(94,1.4,14)),6)
	await cuadros(120)
	grabar=false
	verificar(bardo.visible and obra.acompanando,"Bardo, Nehemías y Whiskerwolf acompañan juntos en Riscabruna")
	verificar(bardo.global_position.distance_to(jugador.global_position)<8 and obra.constructor.global_position.distance_to(jugador.global_position)<9,"los compañeros llegan sin quedar abandonados después del giro")
	await foto("12_grupo_riscabruna")
	verificar(cuadros_con_cruce==0,"sin cruces entre compañeros en todos los pasos físicos grabados")
	var datos:={"margen_minimo":margen_minimo,"cuadros_con_cruce":cuadros_con_cruce,"muestras_fisicas":muestras_fisicas,"capturas":12,"fotogramas_movimiento":fotograma,"controles":total,"fallos":fallos,"muestras":muestras}
	var archivo:=FileAccess.open(salida.path_join("revision.json"),FileAccess.WRITE)
	archivo.store_string(JSON.stringify(datos,"\t"))
	print("REVISION_VISUAL_ALBOR_COMPANIA_FINAL controles=",total," fallos=",fallos," fotogramas=",fotograma)
	quit(1 if fallos else 0)

func _physics_process(_delta: float) -> bool:
	if not grabar or jugador==null or obra==null:return false
	var animales:=get_nodes_in_group("acompanantes_domador")+get_nodes_in_group("seguidores_visibles")
	for i in animales.size():
		var a:=animales[i] as Node3D
		if not a.is_visible_in_tree():continue
		for j in range(i+1,animales.size()):
			var b:=animales[j] as Node3D
			if not b.is_visible_in_tree() or absf(a.global_position.y-b.global_position.y)>.8:continue
			var espacio: Script=load("res://personajes/espacio_de_acompanantes.gd")
			var limite: float=espacio.radio(a)+espacio.radio(b)
			var distancia:=Vector2(a.global_position.x-b.global_position.x,a.global_position.z-b.global_position.z).length()
			margen_minimo=minf(margen_minimo,distancia-limite)
			muestras_fisicas+=1
			if distancia<limite-.02:cuadros_con_cruce+=1
	return false
