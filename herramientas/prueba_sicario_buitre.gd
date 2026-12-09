extends SceneTree
## Modelo real, animaciones y encuentro de misión con una partida temporal.
const TESTIGO := preload("res://encargos/puerto_albor_testigo_silenciado.tres")
var total := 0
var fallos := 0
var carpeta := ""
var ruta := ""

func _initialize() -> void:correr.call_deferred()

func verificar(valor: bool,texto: String) -> void:
	total+=1
	if not valor:fallos+=1
	print("SICARIO: ",texto," = ",valor)

func cuadros(n := 10) -> void:
	for i in n:await physics_frame

func foto(nombre: String) -> void:
	if carpeta.is_empty() or DisplayServer.get_name()=="headless":return
	await cuadros(12)
	RenderingServer.force_draw()
	await process_frame
	print("SICARIO_JUEGO_CAPTURA: ",root.get_texture().get_image().save_png(carpeta.path_join(nombre+".png"))==OK)

func finitos(esqueleto: Skeleton3D) -> bool:
	for i in esqueleto.get_bone_count():
		if not esqueleto.get_bone_global_pose(i).is_finite():return false
	return true

func correr() -> void:
	var guardado := root.get_node("Guardado")
	var gestor := root.get_node("Encargos")
	var interfaz := root.get_node("Interfaz")
	guardado.automatico = false
	guardado.reiniciar_progreso()
	ruta = "res://.godot/sicario_buitre_%d.json"%OS.get_process_id()
	guardado.ruta = ruta
	if not OS.get_cmdline_user_args().is_empty():
		carpeta = OS.get_cmdline_user_args()[0]
		DirAccess.make_dir_recursive_absolute(carpeta)
		root.position = Vector2i(-20000,-20000)
		root.size = Vector2i(1600,1000)
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(30)
	var registros: Array[Dictionary] = []
	for id in ["puerto_albor_gruta_olvidada","puerto_albor_arena","puerto_albor_caparazones","puerto_albor_dudas_razonables"]:
		var e: Encargo = load("res://encargos/%s.tres"%id)
		registros.append({"id":id,"estado":3,"avance":e.cantidad})
	registros.append({"id":str(TESTIGO.id),"estado":1,"avance":1,"elementos":["cuerpo"]})
	gestor.desde_diccionario({"encargos":registros})
	await cuadros(10)
	var intriga: Node3D = current_scene.get_node("IntrigaAlbor")
	var rival: CharacterBody3D = intriga.get_node("Sicario")
	var figura: Node3D = rival.get_node("Modelo")
	var jugador: CharacterBody3D = current_scene.get_node("Jugador")
	verificar(figura.has_method("animar_movimiento") and figura.has_method("restaurar_pose"),"usa el contrato de animación de los habitantes")
	var esqueleto: Skeleton3D = figura.get("esqueleto")
	verificar(esqueleto!=null and esqueleto.get_bone_count()==21 and finitos(esqueleto),"21 huesos con poses finitas")
	verificar(figura.find_children("*","CollisionObject3D",true,false).is_empty(),"modelo sin colisiones o interacciones nuevas")
	var materiales: Array[String] = []
	var mallas: Array[Node] = figura.find_children("*","MeshInstance3D",true,false)
	var daga: MeshInstance3D
	for malla: MeshInstance3D in mallas:
		for i in malla.mesh.get_surface_count():
			var mat := malla.mesh.surface_get_material(i)
			if mat:
				materiales.append(mat.resource_name)
				if mat.resource_name.contains("filo"):daga=malla
	verificar(materiales.any(func(n: String) -> bool:return n.contains("piel")) and materiales.any(func(n: String) -> bool:return n.contains("pico")),"materiales y cabeza propios, sin el visual genérico")
	verificar(daga!=null and daga.skin!=null,"daga unida al esqueleto")
	rival.set_physics_process(false)
	var brazo := esqueleto.find_bone("BrazoDerecho")
	var reposo := esqueleto.get_bone_pose_rotation(brazo)
	figura.animar_movimiento(0,Vector3(0,0,-1.6),1.6,true)
	await cuadros(25)
	verificar(finitos(esqueleto) and esqueleto.get_bone_pose_rotation(brazo).angle_to(reposo)>.01,"el modelo puede marchar sin romper sus pesos")
	figura.animar_movimiento(0,Vector3.ZERO,1.6,true)
	figura._parpadeo = .04
	figura._process(.01)
	var parpado := esqueleto.find_bone("ParpadoDerecho")
	verificar(esqueleto.get_bone_pose_scale(parpado).y<.8 and finitos(esqueleto),"parpadeo conserva cabeza y expresión finitas")
	verificar(rival.encuentro_unico and rival.clave_de_derrota_unica==&"sicario" and rival.derrota_que_cuenta==TESTIGO.clave_de_conteo,"identidad y objetivo únicos conservados")
	verificar(rival.ficha_de_combate.id_arma=="daga_sicario" and rival.ficha_de_combate.salud==16,"conserva ficha, arma y salud existentes")
	rival.set_physics_process(true)
	jugador.teletransportar(rival.global_position+Vector3(1.4,.15,1.4))
	jugador.camara.rotation.y = .65
	jugador.camara.centrar()
	await cuadros(15)
	await foto("06_Sicario_en_el_Cayo")
	var panel: Control = interfaz.combate
	panel.pausa_de_victoria = .03
	rival.entrar_en_combate(jugador)
	var limite := Time.get_ticks_msec()+15000
	while (not panel.visible or panel._ocupado or panel.motor.fase!=MotorDeCombate.Fase.JUGADOR) and Time.get_ticks_msec()<limite:await physics_frame
	verificar(panel.visible and not panel._usando_legado,"encuentro usa la arena y el combate actuales")
	if not panel.visible:
		quit(1)
		return
	verificar(panel.arena.modelo_rival.has_method("animar_movimiento") and panel.arena.modelo_rival.find_children("*","Skeleton3D",true,false).size()==1,"arena duplica el modelo nuevo con su esqueleto")
	await foto("07_Sicario_en_combate")
	panel.motor.rival.pv = 1
	panel.motor.tirar = func(caras: int) -> int:return caras
	panel._accion("atacar")
	while panel.visible and Time.get_ticks_msec()<limite+10000:await physics_frame
	await cuadros(12)
	verificar(not panel.visible and not intriga.has_node("Sicario"),"victoria devuelve a exploración y retira el modelo")
	verificar(gestor.contado(TESTIGO,&"sicario") and gestor.avance_de(TESTIGO)==2,"mismo avance de misión, una sola vez")
	verificar(guardado.guardar() and guardado.cargar(),"guardar y continuar después del sicario")
	await scene_changed
	await cuadros(35)
	verificar(not current_scene.get_node("IntrigaAlbor").has_node("Sicario") and gestor.avance_de(TESTIGO)==2,"la derrota persiste sin repetir el encuentro o premio")
	for sufijo in ["",".bak",".tmp"]:
		if FileAccess.file_exists(ruta+sufijo):DirAccess.remove_absolute(ruta+sufijo)
	print("SICARIO_BUITRE_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
