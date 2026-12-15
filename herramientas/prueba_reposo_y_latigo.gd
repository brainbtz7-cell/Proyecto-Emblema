extends SceneTree
## Revisa anatomía y agarre reales, y la correa, sin ventanas ni importar modelos.
var total := 0
var fallos := 0
var figura: FiguraPortavozMeshy
var arma: ArmaDelGuerrero
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("REPOSO_LATIGO: ",texto," = ",valor)
func posar(marcha: bool,delta := .04) -> void:
	figura.animar(delta,Vector3(0,0,-5.5) if marcha else Vector3.ZERO,5.5,true,Vector3.ZERO)
	figura._process(delta)
	if is_instance_valid(arma.latigo):arma.latigo._process(delta)
func angulo(sufijo: String) -> float:
	var h := figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("Brazo"+sufijo)).origin)
	var c := figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("Antebrazo"+sufijo)).origin)
	return rad_to_deg(h.direction_to(c).angle_to(Vector3.DOWN))
func error_agarre() -> float:
	var mayor := 0.0
	for sufijo: String in ["Derecho","Izquierdo"]:
		var palma := figura.get_node("Inclinacion/Giro/Torso/Brazo"+sufijo+"/Mano") as Node3D
		mayor = maxf(mayor,palma.global_position.distance_to(figura.punto_de_agarre(sufijo)))
	return mayor
func longitud_real(latigo: LatigoDelDomador) -> float:
	var largo := 0.0
	for i in latigo.puntos.size()-1:largo += latigo.puntos[i].distance_to(latigo.puntos[i+1])
	return largo
func correr() -> void:
	root.get_node("Guardado").automatico = false
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	for altura: float in [-.1,3.0]:
		var superficie := StaticBody3D.new()
		superficie.position.y = altura
		var colision := CollisionShape3D.new()
		var caja := BoxShape3D.new()
		caja.size = Vector3(12,.2,12)
		colision.shape = caja
		superficie.add_child(colision)
		mundo.add_child(superficie)
	await physics_frame
	figura = load("res://jugador/modelos/portavoz_meshy.tscn").instantiate()
	mundo.add_child(figura)
	figura.set_process(false)
	var resultados := {}
	for id: String in ["whip","war_spear","trident","greatsword","war_axe","mace_shield","scepter_shield","shortsword_dagger","dual_daggers","bow"]:
		if is_instance_valid(arma):arma.free()
		arma = ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		arma.set_process(false)
		if is_instance_valid(arma.latigo):arma.latigo.set_process(false)
		posar(false,.0)
		verificar(angulo("Derecho")<45 and angulo("Izquierdo")<45,"brazos bajos desde la primera pose: "+id)
		var error := error_agarre()
		var brazos := Vector2.ZERO
		for i in 20:
			posar(false)
			error = maxf(error,error_agarre())
		for sufijo: String in ["Derecho","Izquierdo"]:verificar(angulo(sufijo)<45,"húmero orientado hacia abajo en reposo: "+id+" "+sufijo)
		for i in 12:
			posar(true,.06)
			brazos.x = maxf(brazos.x,angulo("Derecho"))
			brazos.y = maxf(brazos.y,angulo("Izquierdo"))
			error = maxf(error,error_agarre())
		verificar(brazos.x<55 and brazos.y<55,"marcha sin brazos horizontales: "+id)
		arma.colocar(ArmaDelGuerrero.Postura.GUARDIA)
		for i in 10:posar(false)
		verificar(figura._portado<.01,"la guardia conserva su pose de combate: "+id)
		arma.colocar(arma.reposo())
		for i in 12:posar(false)
		verificar(angulo("Derecho")<45 and angulo("Izquierdo")<45,"vuelve a brazos bajos al terminar: "+id)
		verificar(error<.015,"palmas mantienen el agarre: "+id)
		resultados[id] = {"angulo_marcha":brazos,"agarre":error,"reposo_derecho":angulo("Derecho"),"reposo_izquierdo":angulo("Izquierdo")}
		print("MEDIDA ",id," ",resultados[id])
	arma.free()
	arma = ArmaDelGuerrero.new()
	arma.instalar(figura,"whip")
	arma.set_process(false)
	var latigo := arma.latigo
	latigo.set_process(false)
	posar(false,0)
	var mano_baja := figura.punto_de_agarre("Derecho")
	arma.colocar(ArmaDelGuerrero.Postura.CARGA,.16)
	figura._process(0)
	# La separación del cuerpo puede desplazar unos centímetros el conjunto; no debe volver al pecho.
	verificar(figura.punto_de_agarre("Derecho").distance_to(mano_baja)<.04 and figura.punto_de_agarre("Derecho").y<figura.global_position.y+1.1,"la preparación parte del agarre visible sin saltar al objetivo alto")
	figura.animar(.016,Vector3(0,0,-5.5),5.5,true,Vector3.ZERO)
	figura._process(.04)
	verificar(is_zero_approx(figura._portado),"la marcha no impone brazos de reposo durante el ataque")
	arma.colocar(arma.reposo())
	for i in 20:posar(false)
	latigo.reiniciar()
	verificar(latigo.puntos[0].direction_to(latigo.puntos[1]).dot(latigo.global_basis.y.normalized())>.85,"la correa sale siguiendo el mango, sin doblarse hacia abajo de inmediato")
	verificar(latigo.puntos[2].y>latigo.puntos[0].y+.08,"el comienzo forma un arco sobre el mango")
	verificar(latigo.get_node("CorreaContinua").mesh.get_surface_count()==1,"superficie continua sin cilindros separados")
	for i in 90:latigo._process(1.0/60)
	verificar(latigo.segmentos.size()==16 and latigo.puntos.size()==17,"correa continua con sus dieciséis tramos")
	verificar(latigo.puntos[0].distance_to(latigo.to_global(latigo.anclaje))<.0001,"correa unida a la salida del mango")
	verificar(latigo.puntos[-1].y<latigo.puntos[0].y-.4,"caída de la correa por gravedad en reposo")
	verificar(absf(longitud_real(latigo)-latigo.longitud)<.05,"longitud conservada en reposo")
	latigo.rotation.z = PI*.5
	for i in 90:latigo._process(1.0/60)
	verificar(latigo.puntos[-1].y<latigo.puntos[0].y-.4,"girar mango no gira la gravedad")
	latigo.rotation.z = 0
	latigo.reiniciar()
	latigo.tension = 1.0
	for i in 8:latigo._process(1.0/60)
	var adelante := -figura.global_basis.z.normalized()
	var avance := (latigo.puntos[-1]-latigo.puntos[0]).dot(adelante)
	verificar(avance>1.0,"latigazo se despliega hacia el adversario en su tiempo de ataque")
	verificar(absf(longitud_real(latigo)-latigo.longitud)<.08,"el latigazo no estira artificialmente la correa")
	latigo.tension = 0
	for i in 120:latigo._process(1.0/60)
	verificar(latigo.puntos[-1].y<latigo.puntos[0].y-.4,"recupera la caída después del ataque")
	var minima := INF
	for punto: Vector3 in latigo.puntos:minima = minf(minima,punto.y)
	verificar(minima>=figura.global_position.y+.02,"la correa respeta el piso")
	var maxima := -INF
	for punto: Vector3 in latigo.puntos:maxima = maxf(maxima,punto.y)
	verificar(maxima<=latigo.puntos[0].y+.22,"bajo un techo, permite el arco inicial y cae hacia el piso")
	figura.position.x += 50
	latigo._process(1.0/60)
	verificar(latigo.puntos[0].distance_to(latigo.to_global(latigo.anclaje))<.0001 and absf(longitud_real(latigo)-latigo.longitud)<.08,"teletransporte restablece la correa sin dejarla en el escenario anterior")
	print("CORREA longitud=",longitud_real(latigo)," avance_ataque=",avance," minimo=",minima)
	mundo.queue_free()
	await process_frame
	await process_frame
	print("REPOSO_LATIGO_FINAL: ",fallos==0," · ",total," controles")
	quit(0 if fallos==0 else 1)
