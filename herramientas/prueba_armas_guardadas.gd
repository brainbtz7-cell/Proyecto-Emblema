extends SceneTree
## Comprueba manos libres reales y que la arena reconstruye el arma equipada.
var controles := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles += 1
	if not valor:fallos += 1
	print("ARMAS_GUARDADAS: ",texto," = ",valor)
func correr() -> void:
	root.get_node("Guardado").automatico = false
	Sonido.silencio = true
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var jugador: CharacterBody3D = load("res://jugador/jugador.tscn").instantiate()
	mundo.add_child(jugador)
	jugador.set_physics_process(false)
	var figura := jugador.modelo as FiguraPortavozMeshy
	figura.set_process(false)
	var estilo: Dictionary = jugador.estilo_de_pelea.a_diccionario().duplicate(true)
	verificar(not jugador._arma_visible.en_manos and not jugador._arma_visible.visible,"aventura oculta el arma desde su montaje")
	verificar(figura._arma_actual()==null,"no hay agarre que fuerce hombros o munecas")
	var referencia: FiguraPortavozMeshy = load("res://jugador/modelos/portavoz_meshy.tscn").instantiate()
	mundo.add_child(referencia)
	referencia.set_process(false)
	for id: String in ["whip","war_spear","trident","greatsword","war_axe","mace_shield","scepter_shield","shortsword_dagger","dual_daggers","bow"]:
		jugador._arma_visible.free()
		var arma := ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		jugador._arma_visible = arma
		arma.en_manos = false
		verificar(not arma.is_visible_in_tree() and figura._arma_actual()==null,"oculta y sin IK: "+id)
		var error := 0.0
		for marcha: bool in [false,true]:
			for i in 8:
				for copia: FiguraPortavozMeshy in [figura,referencia]:
					copia.animar(.04,Vector3(0,0,-5.5) if marcha else Vector3.ZERO,5.5,true,Vector3.ZERO)
					copia._process(.04)
				for nombre: String in ["BrazoDerecho","AntebrazoDerecho","ManoDerecho","BrazoIzquierdo","AntebrazoIzquierdo","ManoIzquierdo"]:
					var a := figura.esqueleto.get_bone_pose_rotation(figura.esqueleto.find_bone(nombre))
					var b := referencia.esqueleto.get_bone_pose_rotation(referencia.esqueleto.find_bone(nombre))
					error = maxf(error,a.angle_to(b))
		verificar(error<.002,"brazos y munecas coinciden con movimiento sin arma: "+id)
		verificar(figura._cierres_manos.Derecho<.01 and figura._cierres_manos.Izquierdo<.01,"manos libres: "+id)
	jugador._actualizar_arma_visible()
	verificar(not jugador._arma_visible.en_manos,"reconstruir equipo conserva la ocultacion")
	jugador.mostrar_arma_en_exploracion = true
	verificar(jugador._arma_visible.en_manos,"opcion de presentacion reversible sin reequipar")
	jugador.mostrar_arma_en_exploracion = false
	verificar(jugador.estilo_de_pelea.a_diccionario()==estilo,"clase, arma y habilidades equipadas intactas")
	var rival := Node3D.new()
	mundo.add_child(rival)
	rival.position = Vector3(3,0,0)
	var arena := ArenaDeCombate.new()
	root.add_child(arena)
	arena.presentar(figura,rival,jugador.estilo_de_pelea.arma)
	verificar(arena.arma_propia.en_manos and arena.arma_propia.visible,"combate reconstruye el arma en manos")
	verificar((arena.modelo_propio as FiguraPortavozMeshy)._arma_actual()==arena.arma_propia,"arena conserva su agarre propio")
	arena.limpiar()
	arena.queue_free()
	mundo.queue_free()
	await process_frame
	await process_frame
	print("ARMAS_GUARDADAS_FINAL: ",fallos==0," · ",controles," controles")
	quit(0 if fallos==0 else 1)
