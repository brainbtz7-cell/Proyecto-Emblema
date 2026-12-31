extends SceneTree
## Prueba el mundo y los modelos que se ejecutan en la partida, con perfil temporal.

var controles := 0
var fallos := 0
var ciudad: Node3D

func _initialize() -> void:
	correr.call_deferred()

func verificar(ok: bool, descripcion: String) -> void:
	controles += 1
	if not ok:
		fallos += 1
	print("RECURSOS_2 ", descripcion, " = ", ok)

func cuadros(cantidad: int) -> void:
	for i in cantidad:
		await physics_frame

func correr() -> void:
	var guardado := root.get_node("Guardado")
	guardado.automatico = false
	guardado.nombre_protagonista = "Revision segundo lote"
	guardado.primera_vision_completada = true
	Sonido.silencio = true
	if change_scene_to_file("res://mundo/kharzun/kharzun.tscn") != OK:
		quit(1)
		return
	await scene_changed
	ciudad = current_scene as Node3D
	if ciudad.get("preparados")!=true:
		push_error("No se construyó Kharzun.")
		quit(1)
		return
	ciudad.continuacion.automatico = false
	ciudad.vida_del_distrito.automatico = false
	await cuadros(6)
	var terreno := ciudad.get_node("Terreno/PlataformaContinua") as MeshInstance3D
	verificar(terreno.material_override.get_shader_parameter("tramos").size()==12 and terreno.get_child_count()==1,
		"las transiciones de los caminos se pintan sobre el suelo continuo")
	var lecho := ciudad.cueva.recinto.terreno.get_node("LechoDeArena") as MeshInstance3D
	verificar(lecho.material_override.resource_path.ends_with("suelo_cueva.res"),"textura de tierra oscura en el piso de la cueva")
	for sitio: Node3D in [ciudad.ambiente_sumergido,ciudad.cueva.recinto]:
		var grupo := sitio.get_node("AlgasRecibidas")
		var vegetacion := grupo.find_children("*","MultiMeshInstance3D",true,false)
		verificar(vegetacion.size()==1 and vegetacion[0].multimesh.instance_count>0,"alga recibida en " + str(sitio.name))
	verificar(ciudad.habitacion.has_node("MesaRecibida") and ciudad.habitacion.has_node("SillaRecibida"),
		"mesa y silla recibidas componen el cuarto")
	verificar(ciudad.interior.find_children("RepisaDeLaForja*","Node3D",false,false).size()==3,
		"tres repisas recibidas, sobre la misma pared")
	verificar(ciudad.get_node("FormacionesRecibidas").find_children("EstratoDistante*","Node3D",false,false).size()==4,
		"tercera formación distribuida solo al fondo")

	_revisar_guardia_y_perimetro()
	await _martillo()
	await _actores()
	await _cofre()
	ciudad.queue_free()
	await process_frame
	print("SEGUNDO_LOTE_KHARZUN_FINAL controles=",controles," fallos=",fallos)
	quit(0 if fallos==0 else 1)

func _revisar_guardia_y_perimetro() -> void:
	var centinelas := ciudad.find_children("GuardiaDelColiseo*","Node3D",false,false)
	verificar(centinelas.size()==2 and (centinelas[0].position.z-18)*(centinelas[1].position.z-18)<0,
		"una guardia a cada lado del vano")
	for puesto: Node3D in [ciudad.vida_del_distrito.guardia]+centinelas:
		var figura: Node3D = puesto.figura
		figura._process(0)
		if not is_instance_valid(figura._lanza_de_guardia) or not is_instance_valid(figura._escudo_de_guardia):
			verificar(false,"la guardia tiene su equipo")
			continue
		var hombro: Vector3 = figura._posicion_hueso("BrazoDerecho")
		var codo: Vector3 = figura._posicion_hueso("AntebrazoDerecho")
		var muneca: Vector3 = figura._posicion_hueso("ManoDerecho")
		var flexion := rad_to_deg(codo.direction_to(hombro).angle_to(codo.direction_to(muneca)))
		verificar(absf(flexion-90.0)<5.0 and figura._lanza_de_guardia.global_basis.y.normalized().dot(Vector3.UP)>.98,
			"lanza vertical y codo flexionado a 90 grados")
		verificar(_rodillas_rectas(figura),"guardia firme con piernas erguidas")
	var yunque := ciudad.interior.get_node("YunqueDeTrabajo") as Node3D
	var mesa := ciudad.interior.get_node("BancoDeForja") as Node3D
	verificar(yunque.position.x<mesa.position.x and absf(yunque.position.y-1.131)<.013,
		"el yunque apoya en la esquina libre del tablero")
	verificar(ciudad.vida_del_distrito.banco.position.x<-4 and ciudad.vida_del_distrito.banco.has_node("MesaDelAyudante"),
		"la mesa recibida ocupa el lugar junto al ayudante")
	for pieza: Node3D in ciudad.get_node("FormacionesRecibidas").get_children():
		if not str(pieza.name).begins_with("RocaDeLaCiudad"):
			verificar(pieza.position.z>56,"formación de paisaje al lado opuesto de la cueva")
	var flancos := ciudad.find_children("MurallaNorte*","MeshInstance3D",false,false)
	verificar(flancos.size()>=2 and flancos[0].get_aabb().size.y>7.0,"lado de la cueva cubierto por muralla alta")

func _rodillas_rectas(figura: Node3D) -> bool:
	for lado: String in ["Derecho","Izquierdo"]:
		var cadera: Vector3 = figura._posicion_hueso("Muslo"+lado)
		var rodilla: Vector3 = figura._posicion_hueso("Pierna"+lado)
		var pie: Vector3 = figura._posicion_hueso("Pie"+lado)
		var grados := rad_to_deg(cadera.direction_to(rodilla).angle_to(rodilla.direction_to(pie)))
		if grados>13.0:
			return false
	return true

func _martillo() -> void:
	var forjador: Node3D = ciudad.forjador
	var figura: Node3D = forjador.figura
	var mesa := ciudad.interior.get_node("BancoDeForja") as Node3D
	var objetivo: Vector3 = forjador.punto_de_trabajo.global_position
	ciudad.jugador.teletransportar(Vector3(3.4,-99.95,-.9))
	await cuadros(55)
	var martillo: Node3D = figura._martillo_del_oficio
	var apagado: Node3D = figura._martillo_en_reposo
	verificar(is_instance_valid(martillo) and martillo.get_parent().bone_name == "ManoDerecho",
		"el martillo pertenece al hueso de la mano derecha")
	if not is_instance_valid(martillo):
		return
	var longitud: float = figura._longitud_martillo
	var deslizamiento := 0.0
	var minimo_borde := INF
	var mejor_contacto := INF
	var alzada := 0.0
	var mano_libre := INF
	for i in 125:
		await physics_frame
		var centro: Vector3 = figura._pose_de_la_mano_del_martillo() * figura._agarre_del_martillo
		var mango := martillo.to_global(Vector3.UP * longitud*.21)
		deslizamiento = maxf(deslizamiento, mango.distance_to(centro))
		var cara := martillo.to_global(Vector3(.226,.865,0)*longitud)
		mejor_contacto = minf(mejor_contacto, cara.distance_to(objetivo))
		alzada = maxf(alzada,cara.y-objetivo.y)
		for cabeza: Vector3 in [Vector3(.228,.75,0),Vector3(.228,1.0,0)]:
			minimo_borde = minf(minimo_borde,martillo.to_global(cabeza*longitud).y-objetivo.y)
		mano_libre = minf(mano_libre, figura._posicion_hueso("ManoIzquierdo").distance_to(cara))
	print("MEDIDAS_MARTILLO deslizamiento=",deslizamiento," contacto=",mejor_contacto,
		" alzada=",alzada," borde=",minimo_borde," mano_libre=",mano_libre)
	verificar(martillo.visible and not apagado.visible and deslizamiento < .012,"el mango permanece en la palma durante el ciclo")
	verificar(mejor_contacto < .065 and alzada > .17,"la cara del martillo baja a la pieza y vuelve a alzarse")
	verificar(minimo_borde >= -.012 and mano_libre > .09,"la cabeza no atraviesa el yunque ni toca la mano de apoyo")
	forjador.zona.usar(ciudad.jugador)
	await cuadros(33)
	var tablero := float(mesa.get_meta("altura_tablero"))
	verificar(apagado.visible and not martillo.visible and absf(apagado.position.y-tablero)<.13,
		"al hablar apoya el martillo a la altura del tablero")
	root.get_node("Interfaz").dialogo.cerrar()

func _actores() -> void:
	var distrito: Node = ciudad.vida_del_distrito
	var posadera: Node3D = ciudad.get_node("Posadera")
	verificar(not posadera.zona.disponible,"la posadera ambienta la entrada sin añadir un trámite al prólogo")
	for puesto: Node3D in [distrito.guardia,ciudad.duelos[0],ciudad.duelos[1],distrito.vecino,distrito.trabajador,posadera]:
		var visual: Node3D = puesto.figura
		var esqueleto: Skeleton3D = visual.esqueleto
		var piezas := visual.find_children("*","MeshInstance3D",true,false)
		verificar(esqueleto!=null and esqueleto.find_bone("ManoDerecho")>=0 and esqueleto.find_bone("PieIzquierdo")>=0,
			"rig de brazos y piernas en " + puesto.titulo)
		verificar(piezas.any(func(p: MeshInstance3D) -> bool:return p.skin!=null),"malla vinculada al esqueleto en " + puesto.titulo)
	var primero: Node3D = ciudad.duelos[0].figura
	var segundo: Node3D = ciudad.duelos[1].figura
	verificar(primero.animador.has_animation("Ataque") and primero.animador.has_animation("Derrota"),
		"el primer aspirante usa sus clips de ataque y derrota")
	var espada := primero.esqueleto.get_node_or_null("ArmaDelDuelo") as BoneAttachment3D
	verificar(espada!=null and espada.bone_name=="ManoDerecho" and espada.has_node("ModeloMeshy"),
		"espada del primer aspirante ajustada al rig sin falanges articuladas")
	verificar(ciudad.vida_del_distrito.guardia.figura.animador.has_animation("Caminar"),"el guardia conserva la marcha recibida")
	var tridente := segundo.esqueleto.get_node_or_null("TridenteDelAspirante") as BoneAttachment3D
	verificar(tridente!=null and tridente.bone_name=="Arma" and tridente.has_node("ModeloMeshy"),"tridente del segundo aspirante ligado al rig")
	ciudad.jugador.teletransportar(Vector3(8,.05,18))
	segundo.poner_guardia(true)
	await cuadros(5)
	if tridente!=null:
		var mano: int = segundo.esqueleto.find_bone("ManoDerecho")
		var empunadura: Vector3 = segundo.esqueleto.to_global(segundo.esqueleto.get_bone_global_pose(mano).origin)
		verificar(tridente.global_position.distance_to(empunadura)<.21,"el tridente se mantiene cerca de la mano en guardia")

func _cofre() -> void:
	var caja := load("res://mundo/secretos/figura_cofre.tscn").instantiate() as Node3D
	ciudad.add_child(caja)
	verificar(caja.get_meta("cofre_recibido",false) and caja.has_node("CuerpoRecibido"),"el cofre usa su malla partida")
	var tapa: Node3D = caja.get_node("TapaArticulada")
	var bisagra := tapa.position
	caja.mostrar_abierto(true,true)
	await cuadros(30)
	verificar(tapa.position.is_equal_approx(bisagra) and is_equal_approx(tapa.rotation.x,deg_to_rad(-105.)),
		"la tapa gira 105 grados desde la bisagra")
	caja.mostrar_abierto(false)
	verificar(is_zero_approx(tapa.rotation.x) and caja.has_node("CuerpoRecibido"),"el cierre conserva el cuerpo del cofre")
