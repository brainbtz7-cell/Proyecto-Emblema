extends SceneTree
## Revisa transiciones y articulaciones reales; no dibuja ni importa modelos.
var controles := 0
var fallos := 0
var figura: FiguraPortavozMeshy
var anteriores: Dictionary = {}
var maximo_giro := 0.0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles += 1
	if not valor:fallos += 1
	print("LOCOMOCION: ",texto," = ",valor)
func paso(v: float,c := 0.0,direccion := Vector3.ZERO,dt := 1.0/60) -> void:
	figura.animar(dt,Vector3(0,0,-v),3.0,true,direccion,c)
	figura._process(dt)
	for lado: String in ["Derecho","Izquierdo"]:
		for parte: String in ["Clavicula","Brazo","Antebrazo","Mano"]:
			var nombre := parte+lado
			var giro := figura.esqueleto.get_bone_pose_rotation(figura.esqueleto.find_bone(nombre))
			if anteriores.has(nombre):maximo_giro = maxf(maximo_giro,rad_to_deg(giro.angle_to(anteriores[nombre])))
			anteriores[nombre] = giro
func correr() -> void:
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	figura = load("res://jugador/modelos/portavoz_meshy.tscn").instantiate()
	mundo.add_child(figura)
	figura.set_process(false)
	for i in 60:paso(0)
	for lado: String in ["Derecho","Izquierdo"]:
		var h := figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("Brazo"+lado)).origin
		var c := figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("Antebrazo"+lado)).origin
		verificar(rad_to_deg((figura.esqueleto.global_basis*(c-h)).angle_to(Vector3.DOWN))<20,"hombro relajado sin volver a T: "+lado)
	var estable := true
	for i in 24:
		paso(.13 if i%2==0 else .11)
		estable = estable and figura._clip==figura.perfil.reposo
	verificar(estable,"oscilaciones minimas no encienden y apagan la marcha")
	for i in 65:paso(3.0)
	verificar(figura._clip==figura.perfil.caminar,"desplazamiento deliberado activa caminar")
	var antes := figura.animador.current_animation_position/figura.animador.current_animation_length
	paso(7.81,1.0,Vector3.ZERO,0)
	var despues := figura.animador.current_animation_position/figura.animador.current_animation_length
	verificar(absf(wrapf(despues-antes-figura.perfil.desfase_carrera_libre,-.5,.5))<.001,"marcha a carrera conserva fase del paso")
	for i in 90:paso(7.81,1.0)
	for lado: String in ["Derecho","Izquierdo"]:
		verificar(is_equal_approx(figura._cierres_manos[lado],figura.perfil.dedos_relajados_carrera) and figura._cierres_manos[lado]<.5,"carrera curva los dedos suavemente, sin cerrar el puno: "+lado)
		var muneca := figura.esqueleto.find_bone("Mano"+lado)
		var giro := figura.esqueleto.get_bone_pose_rotation(muneca)
		figura._cerrar_dedos(null,.01)
		verificar(giro.is_equal_approx(figura.esqueleto.get_bone_pose_rotation(muneca)),"relajar los dedos no retuerce la muneca: "+lado)
	estable = true
	for i in 24:
		paso(6.0,.21 if i%2==0 else .19)
		estable = estable and figura._clip==figura.perfil.correr
	verificar(estable,"carrera no alterna cada cuadro alrededor del umbral anterior")
	for i in 20:paso(3.0,0.0)
	verificar(figura._clip==figura.perfil.caminar,"soltar carrera vuelve a marcha")
	verificar(figura._cierres_manos.Derecho<.01 and figura._cierres_manos.Izquierdo<.01,"caminar devuelve las manos libres sin agarre residual")
	var reloj_antes := figura.animador.current_animation_position
	paso(3.0)
	var avance := fposmod(figura.animador.current_animation_position-reloj_antes,figura.animador.current_animation_length)
	verificar(avance>.005 and avance<.04,"actualizar el ritmo no reinicia el clip")
	maximo_giro = 0.0
	for i in 60:paso(0.0)
	verificar(figura._clip==figura.perfil.reposo and maximo_giro<20,"freno sin saltos bruscos de hombro, codo o muneca; max="+str(maximo_giro))
	var giro_anterior := figura.rotation.y
	paso(3.0,0.0,Vector3.RIGHT)
	verificar(absf(wrapf(figura.rotation.y-giro_anterior,-PI,PI))<.5,"giro de un cuarto de vuelta se interpola")
	for lado: String in ["Derecho","Izquierdo"]:
		for parte: String in ["Antebrazo","Mano"]:
			var indice := figura.esqueleto.find_bone(parte+lado)
			verificar(figura.esqueleto.get_bone_pose_position(indice).is_equal_approx(figura.esqueleto.get_bone_rest(indice).origin),"longitud de segmentos intacta: "+parte+lado)
	figura.nadando = true
	figura.animar(.016,Vector3.ZERO,3.0,false,Vector3.ZERO)
	figura._process(.016)
	verificar(not figura._reloj_locomocion and figura._clip==figura.perfil.caminar and is_zero_approx(figura._velocidad_clip),"nado conserva su presentacion anterior y su reloj")
	figura.nadando = false
	figura.animar(.016,Vector3.ZERO,3.0,true,Vector3.ZERO)
	figura._process(.016)
	verificar(figura._reloj_locomocion and figura._clip==figura.perfil.reposo,"salir del agua recupera reposo libre")
	var arma := ArmaDelGuerrero.new()
	arma.instalar(figura,"greatsword")
	for i in 20:paso(0)
	verificar(not figura._reloj_locomocion and is_equal_approx(figura.animador.get_playing_speed(),1.0),"equipar arma devuelve el reloj de combate sin velocidad heredada")
	# El controlador real recibe desplazamiento efectivo: no marcha contra una pared.
	var piso := StaticBody3D.new()
	piso.collision_layer = Suelo.CAPA_DEL_MUNDO
	var forma := BoxShape3D.new()
	forma.size = Vector3(20,.2,20)
	var colision := CollisionShape3D.new()
	colision.shape = forma
	piso.position.y = -.1
	piso.add_child(colision)
	mundo.add_child(piso)
	var pared := StaticBody3D.new()
	pared.collision_layer = Suelo.CAPA_DEL_MUNDO
	forma = BoxShape3D.new()
	forma.size = Vector3(20,4,.4)
	colision = CollisionShape3D.new()
	colision.shape = forma
	pared.position = Vector3(0,1.5,-1.0)
	pared.add_child(colision)
	mundo.add_child(pared)
	var interfaz: Node = root.get_node("Interfaz")
	interfaz._en_menu_principal = false
	interfaz._explorando = true
	var jugador: CharacterBody3D = load("res://jugador/jugador.tscn").instantiate()
	mundo.add_child(jugador)
	jugador.camara.rotation.y = 0
	Input.action_press("mover_adelante")
	for i in 45:await physics_frame
	Input.action_release("mover_adelante")
	verificar(jugador.get_real_velocity().length()<.05 and jugador.modelo._rapidez_visual<.05,"pared bloquea desplazamiento y animacion de marcha")
	verificar(jugador.modelo._clip==jugador.modelo.perfil.reposo,"reposo contra pared con entrada sostenida")
	mundo.queue_free()
	await process_frame
	await process_frame
	print("LOCOMOCION_FINAL: ",fallos==0," · ",controles," controles")
	quit(0 if fallos==0 else 1)
