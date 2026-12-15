extends SceneTree
## Recorre el clip completo y la recuperación; mide las mallas y las dos palmas reales.
class SeguimientoDeHacha extends Node:
	var figura: FiguraPortavozMeshy
	var arma: ArmaDelGuerrero
	var minima := INF
	var error := 0.0
	var salto_regreso := 0.0
	var anterior := Vector3.ZERO
	var iniciado := false
	func _process(_delta: float) -> void:
		minima = minf(minima,altura(arma)-figura.global_position.y)
		for sufijo: String in ["Derecho","Izquierdo"]:
			var palma := figura.punto_de_agarre(sufijo)
			var proxy := figura.get_node("Inclinacion/Giro/Torso/Brazo"+sufijo+"/Mano") as Node3D
			error = maxf(error,palma.distance_to(proxy.global_position))
			if sufijo == "Derecho":
				if iniciado and not figura._brazos_del_clip:salto_regreso = maxf(salto_regreso,palma.distance_to(anterior))
				anterior = palma
		iniciado = true
	static func altura(objeto: Node3D) -> float:
		var minimo := INF
		for malla: MeshInstance3D in objeto.find_children("*","MeshInstance3D",true,false):
			if malla.mesh == null or not malla.is_visible_in_tree():continue
			for i in 8:minimo = minf(minimo,malla.to_global(malla.get_aabb().get_endpoint(i)).y)
		return minimo

var total := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("HACHA: ",texto," = ",valor)
func correr() -> void:
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var figura: FiguraPortavozMeshy = load("res://jugador/modelos/portavoz_klaimyr.tscn").instantiate()
	figura.perfil = figura.perfil.duplicate(true)
	mundo.add_child(figura)
	figura.set_process(false)
	var arma := ArmaDelGuerrero.new()
	arma.instalar(figura,"war_axe")
	arma.set_process(false)
	var clip := figura.perfil.corte_hacha
	var duracion := figura.animador.get_animation(clip).length
	figura._clip_forzado = clip
	figura._brazos_del_clip = true
	figura._corte_hacha_en_curso = true
	figura.animador.play(clip,0)
	figura.perfil.proteger_recorrido_hacha = false
	figura.perfil.proteger_cuerpo_equipo = false
	var sin_correccion := INF
	for paso in 91:
		figura.animador.seek(duracion*paso/90.0,true)
		figura._process(0)
		sin_correccion = minf(sin_correccion,SeguimientoDeHacha.altura(arma))
	verificar(sin_correccion < -.05,"reproduce la penetración original; mínimo="+str(sin_correccion))
	figura.perfil.proteger_recorrido_hacha = true
	figura.perfil.proteger_cuerpo_equipo = true
	for posicion: Vector3 in [Vector3.ZERO,Vector3(3,.85,-2)]:
		for angulo: float in [0.0,1.1]:
			figura.position = posicion
			figura.rotation.y = angulo
			figura._direccion_remate_hacha = -figura.global_basis.z.normalized()
			figura._rumbo_hacha = Vector3.ZERO
			var minimo := INF
			var error := 0.0
			var mayor_giro := 0.0
			var anterior := Vector3.ZERO
			for paso in 121:
				figura.animador.seek(duracion*paso/120.0,true)
				figura._process(duracion/120.0)
				minimo = minf(minimo,SeguimientoDeHacha.altura(arma)-figura.global_position.y)
				var eje := arma.global_basis.y.normalized()
				if paso > 0:mayor_giro = maxf(mayor_giro,acos(clampf(anterior.dot(eje),-1,1)))
				anterior = eje
				for sufijo: String in ["Derecho","Izquierdo"]:
					var proxy := figura.get_node("Inclinacion/Giro/Torso/Brazo"+sufijo+"/Mano") as Node3D
					error = maxf(error,proxy.global_position.distance_to(figura.punto_de_agarre(sufijo)))
			var caso := " altura="+str(posicion.y)+" giro="+str(angulo)
			verificar(minimo >= figura.perfil.margen_suelo_hacha-.002,"arma completa sobre el suelo"+caso+" mínimo="+str(minimo))
			verificar(error < .015,"ambas palmas conservan agarre"+caso+" error="+str(error))
			verificar(mayor_giro < .8,"sin inversión brusca de dirección"+caso+" máximo="+str(rad_to_deg(mayor_giro)))
	figura._brazos_del_clip = false
	figura._clip_forzado = &""
	figura._corte_hacha_en_curso = false
	figura.position = Vector3.ZERO
	figura.rotation = Vector3.ZERO
	arma.colocar(arma.reposo())
	figura.animar(.016,Vector3.ZERO,5.5,true,Vector3.ZERO)
	for i in 30:figura._process(1.0/60)
	figura.set_process(true)
	arma.set_process(true)
	var rival := Node3D.new()
	rival.position = Vector3(0,0,-2.5)
	mundo.add_child(rival)
	var gestos := GestosDeCombate.new()
	mundo.add_child(gestos)
	for intenso: bool in [false,true]:
		var monitor := SeguimientoDeHacha.new()
		monitor.figura = figura
		monitor.arma = arma
		monitor.process_priority = 50
		mundo.add_child(monitor)
		var impactos := [0]
		var origen := figura.position
		await gestos.corte(arma,figura,rival,false,intenso,func() -> void:impactos[0] += 1)
		await create_timer(.12).timeout
		verificar(monitor.minima >= figura.perfil.margen_suelo_hacha-.003,"corte y regreso completos respetan suelo; intenso="+str(intenso)+" mínimo="+str(monitor.minima))
		verificar(monitor.error < .015,"agarre durante corte y regreso; error="+str(monitor.error))
		verificar(monitor.salto_regreso < .3,"regreso continuo de manos; salto="+str(monitor.salto_regreso))
		verificar(impactos[0] == 1 and figura.position.distance_to(origen) < .001 and not figura._corte_hacha_en_curso,"impacto único y regreso a reposo; intenso="+str(intenso))
		monitor.free()
	mundo.queue_free()
	for i in 3:await process_frame
	print("HACHA_FINAL: ",total," controles; ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
