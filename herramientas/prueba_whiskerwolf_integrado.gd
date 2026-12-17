extends SceneTree
## Ensayo acotado, sin ventanas ni partida habitual. Usa un suelo y una poza simples.
class Impactos extends GestosDeCombate:
	var cantidad := 0
	var atacante: Node3D
	func impacto_del_arma(actor: Node3D,_rival: Node3D,_dano: int) -> void:
		cantidad += 1
		atacante = actor

var fallos := 0
var controles := 0
var mundo: Node3D
var jugador: CharacterBody3D
var interfaz: Node
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles += 1
	if not valor:fallos += 1
	print("WHISKERWOLF: ",texto," = ",valor)
func cuadros(n := 3) -> void:
	for i in n:await physics_frame
func suelo(posicion: Vector3,tamano: Vector3) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = Suelo.CAPA_DEL_MUNDO
	cuerpo.position = posicion
	var colision := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tamano
	colision.shape = forma
	cuerpo.add_child(colision)
	mundo.add_child(cuerpo)

func correr() -> void:
	interfaz = root.get_node("Interfaz")
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").clase_inicial = "Explorador"
	root.get_node("Guardado").subclase_inicial = "domador"
	interfaz._en_menu_principal = false
	interfaz._explorando = true
	mundo = Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var agua := Node3D.new()
	agua.name = "Agua"
	mundo.add_child(agua)
	suelo(Vector3(0,-.1,0),Vector3(16,.2,16))
	suelo(Vector3(15,-3.1,0),Vector3(12,.2,16))
	jugador = load("res://jugador/jugador.tscn").instantiate()
	mundo.add_child(jugador)
	jugador.set_physics_process(false)
	await cuadros()
	var acompanante: CharacterBody3D = jugador.acompanante_domador
	verificar(is_instance_valid(acompanante),"nueva partida Domador crea un solo compañero")
	if not is_instance_valid(acompanante):quit(1);return
	verificar(get_nodes_in_group("acompanantes_domador").size()==1,"sin duplicados")
	verificar(acompanante.collision_layer==0,"no bloquea al protagonista ni activa interacciones")
	verificar(not jugador.estilo_de_pelea.cacerias.vinculo,"el modelo no regala Vínculo ni cambia cacerías")
	interfaz._pausa._actualizar_companeros()
	var rotulos: Array[Node] = interfaz._pausa._companeros.find_children("*","Label",true,false)
	verificar(rotulos.any(func(rotulo: Label) -> bool:return "Whiskerwolf" in rotulo.text),"Tab incluye la ficha del compañero")
	verificar(not rotulos.any(func(rotulo: Label) -> bool:return "No hay compañeros" in rotulo.text),"sin mensaje contradictorio de grupo vacío")
	var figura: Node3D = acompanante.figura
	var reproductor: AnimationPlayer = figura.animaciones
	for clip in ["dog_walk","dog_run","horse_Swim_Forward","leopard_skill2","leopard_skill_feipu","leopard_skill_shuaiwei"]:
		verificar(reproductor.has_animation(clip),"clip importado: "+clip)
	var ajustes := ConfigFile.new()
	ajustes.load("res://fauna/companeros/whiskerwolf/whiskerwolf.glb.import")
	verificar(ajustes.get_value("params","animation/fps")==240,"importación conserva claves intermedias a 240")
	figura.locomocion(3.0,false)
	figura._process(0)
	verificar(reproductor.current_animation=="dog_walk" and absf(figura.apoyo.punto_mas_bajo().y-.003)<.003,"caminar original con apoyo dinámico sobre el piso")
	figura.set_process(false)
	var apoyo_minimo := INF
	var apoyo_maximo := -INF
	for i in 40:
		figura._process(1.0/60)
		var altura: float = figura.apoyo.punto_mas_bajo().y
		apoyo_minimo = minf(apoyo_minimo,altura)
		apoyo_maximo = maxf(apoyo_maximo,altura)
	verificar(apoyo_minimo>=-.001 and apoyo_maximo<.008,"un ciclo completo de marcha conserva contacto, sin elevación fija")
	figura.locomocion(0,false)
	figura._process(.15)
	var cola: int = figura.esqueleto.find_bone("tail_01")
	var cola_inicial: Quaternion = figura.esqueleto.get_bone_pose_rotation(cola)
	figura._process(1.0)
	verificar(reproductor.current_animation=="Reposo_Whiskerwolf" and reproductor.is_playing(),"reposo propio animado en lugar de congelar caminar")
	verificar(cola_inicial.angle_to(figura.esqueleto.get_bone_pose_rotation(cola))>.001,"movimiento suave de cola en reposo")
	figura.set_process(true)
	figura.locomocion(7.0,false)
	verificar(reproductor.current_animation=="dog_run","carrera corregida")
	verificar(is_equal_approx(reproductor.speed_scale,1.0),"las animaciones conservan su velocidad")
	var esqueleto := figura.cuerpo.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
	var cabeza := esqueleto.find_bone("head_01")
	var frontal: Vector3 = figura.cuerpo.transform*esqueleto.get_bone_global_rest(cabeza).origin
	verificar(frontal.z<0,"el rostro apunta hacia delante en la aventura")
	var inicial := acompanante.global_position
	for i in 85:
		jugador.global_position.x += .06
		await physics_frame
	verificar(acompanante.global_position.x>inicial.x+1.0,"seguimiento físico por el recorrido del jugador")
	verificar(acompanante.global_position.y>-.05,"apoyo sobre el terreno")
	jugador.teletransportar(Vector3(1,0,0))
	verificar(acompanante.global_position.distance_to(jugador.global_position)<1.6 and acompanante.global_position.distance_to(jugador.global_position)>.7 and acompanante.recorrido.is_empty(),"transiciones lo sitúan al costado, sin rutas antiguas ni superposición con el jugador")
	jugador.global_position = Vector3(14,-.65,0)
	acompanante.global_position = Vector3(12,0,0)
	acompanante.ultima_posicion = jugador.global_position
	acompanante.recorrido.assign([jugador.global_position])
	await cuadros(8)
	verificar(acompanante.nadando and reproductor.current_animation=="horse_Swim_Forward","poza profunda selecciona el nado original")
	verificar(absf(acompanante.global_position.y)<.03 and is_zero_approx(figura.cuerpo.position.y),"origen sobre agua; el clip sumerge el cuerpo una sola vez")
	interfaz.combate.show()
	await cuadros()
	verificar(not acompanante.visible,"la copia de exploración se oculta durante el duelo")
	interfaz.combate.hide()
	jugador.teletransportar(Vector3.ZERO)
	await cuadros()
	verificar(acompanante.visible,"vuelve al terminar el duelo")
	var rival := Node3D.new()
	rival.position = Vector3(2,0,-2)
	mundo.add_child(rival)
	var arena := ArenaDeCombate.new()
	root.add_child(arena)
	arena.presentar(jugador.modelo,rival,"whip")
	verificar(is_instance_valid(arena.companero_domador),"la arena habitual muestra Whiskerwolf junto al Domador")
	var impactos := Impactos.new()
	var gestos := GestosDomador.new()
	root.add_child(impactos)
	root.add_child(gestos)
	var origen: Vector3 = arena.companero_domador.position
	await gestos.acosar(arena.modelo_propio,arena.modelo_rival,3,impactos,arena.companero_domador,"marca_rastreo")
	verificar(impactos.cantidad==1 and impactos.atacante==arena.companero_domador,"Acoso anima al animal y muestra un único impacto")
	verificar(arena.companero_domador.position.distance_to(origen)<.001,"regresa a su sitio al terminar")
	for orden: String in ["orden_impacto","orden_cegadora","orden_desgarro"]:
		var duracion: float = arena.companero_domador.atacar(orden)
		verificar(duracion>0 and arena.companero_domador.animaciones.current_animation==arena.companero_domador.ataques[orden],"orden enlazada a ataque corregido: "+orden)
	arena.limpiar()
	verificar(arena.companero_domador==null,"la limpieza de combate retira su copia")
	jugador._actualizar_acompanante_domador()
	verificar(get_nodes_in_group("acompanantes_domador").size()==1,"restaurar Domador no duplica compañero")
	var cacerias: CaceriasDelExplorador = jugador.estilo_de_pelea.cacerias
	var primera: Resource = cacerias.kit.primera_caceria()
	# Respeta el hito y la asignación actuales del Maestro antes de simular la victoria.
	var gestor:=root.get_node("Encargos")
	gestor.desde_diccionario({"encargos":[{"id":str(primera.encargo_de_desbloqueo),"estado":gestor.Estado.COMPLETADO}]})
	verificar(cacerias.asignar(str(primera.clave),jugador.nivel_de_prueba),"el Maestro asigna la cacería tras el primer encargo de Junco")
	cacerias.avistar(str(primera.especie))
	cacerias.registrar_victoria(str(primera.especie),jugador.nivel_de_prueba,str(primera.clave))
	verificar(cacerias.vinculo,"la cacería habitual sigue desbloqueando Vínculo")
	var datos: Dictionary = jugador.a_diccionario()
	jugador.desde_diccionario(datos)
	verificar(jugador.estilo_de_pelea.cacerias.vinculo and jugador.acompanante_domador==acompanante,"continuar conserva progreso y compañero sin duplicarlo")
	verificar(not datos.has("acompanante_domador"),"sin otra copia de estado o salud en el guardado")
	jugador.estilo_de_pelea = CatalogoDeClases.crear("Explorador","cazador")
	jugador._actualizar_acompanante_domador()
	verificar(not is_instance_valid(jugador.acompanante_domador),"Cazador no recibe compañero del Domador")
	jugador.desde_diccionario(datos)
	verificar(is_instance_valid(jugador.acompanante_domador) and get_nodes_in_group("acompanantes_domador").size()==1,"restaurar una partida Domador crea su compañero desde otra clase inicial")
	jugador.estilo_de_pelea = CatalogoDeClases.crear("Guerrero","especialista")
	jugador._actualizar_acompanante_domador()
	verificar(jugador.acompanante_domador==null,"otras clases conservadas")
	gestos.queue_free()
	impactos.queue_free()
	arena.queue_free()
	mundo.queue_free()
	await cuadros()
	print("WHISKERWOLF_INTEGRADO_FINAL: ",fallos==0," · ",controles," controles")
	quit(0 if fallos==0 else 1)
