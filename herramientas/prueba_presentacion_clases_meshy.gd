extends SceneTree
## Auditoría breve del actor real, sin aventura, renderizado ni simulaciones de balance.
class ImpactosDeEnsayo extends GestosDeCombate:
	var distancias: Array[float] = []
	func impacto_del_arma(actor: Node3D, rival: Node3D, _dano: int) -> void:
		var diferencia := actor.global_position-rival.global_position
		diferencia.y = 0
		distancias.append(diferencia.length())

var total := 0
var fallos := 0
var figura: FiguraPortavozMeshy
var arma: ArmaDelGuerrero

func _initialize() -> void:
	correr.call_deferred()

func verificar(valor: bool, texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("PRESENTACION: ",texto," = ",valor)

func contacto() -> float:
	var error := 0.0
	for sufijo: String in ["Derecho","Izquierdo"]:
		var proxy := figura.get_node("Inclinacion/Giro/Torso/Brazo"+sufijo+"/Mano") as Node3D
		error = maxf(error,proxy.global_position.distance_to(figura.punto_de_agarre(sufijo)))
	return error

func contacto_fisico() -> float:
	var sufijo := "Izquierdo" if arma.id == "bow" else "Derecho"
	var error := arma.global_position.distance_to(figura.punto_de_agarre(sufijo))
	if arma.con_escudo():
		var maneral := arma.find_child("ManeralEscudo",true,false) as Node3D
		error = maxf(error,maneral.global_position.distance_to(figura.punto_de_agarre("Izquierdo")))
	elif arma.doble():
		var daga := arma.get_node("DagaIzquierda") as Node3D
		error = maxf(error,daga.global_position.distance_to(figura.punto_de_agarre("Izquierdo")))
	elif arma.id in ["war_spear","trident","greatsword","war_axe"]:
		var apoyo := figura.punto_de_agarre("Izquierdo")-arma.global_position
		error = maxf(error,apoyo.slide(arma.global_basis.y.normalized()).length())
	return error

func extension_de_brazos() -> float:
	var extension := 1.0
	for sufijo: String in ["Derecho","Izquierdo"]:
		for nombre: String in ["Antebrazo","Mano"]:
			var indice := figura.esqueleto.find_bone(nombre+sufijo)
			var largo := figura.esqueleto.get_bone_rest(indice).origin.length()
			if largo > .001:extension = maxf(extension,figura.esqueleto.get_bone_pose_position(indice).length()/largo)
	return extension

func correr() -> void:
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	figura = load("res://jugador/modelos/portavoz_klaimyr.tscn").instantiate()
	mundo.add_child(figura)
	for i in 3:await process_frame
	var esperadas := {
		"especialista":"war_spear", "barbaro":"greatsword", "muro":"mace_shield",
		"asedio":"scepter_shield", "duelista":"shortsword_dagger", "asesino":"dual_daggers",
		"domador":"whip", "cazador":"bow",
	}
	var reglas: Dictionary = preload("res://nucleo/combate/reglas_especialista.tres").leer()
	for clase: String in CatalogoDeClases.CLASES:
		for variante: String in CatalogoDeClases.CLASES[clase]:
			var estilo := CatalogoDeClases.crear(clase,variante)
			var datos := reglas.duplicate(true)
			estilo.aplicar_al_duelo(datos,4)
			var restaurado := CatalogoDeClases.restaurar(estilo.a_diccionario())
			verificar(estilo.arma == esperadas[variante] and datos.player.weapon.id == estilo.arma,
				"arma y ficha coherentes: "+variante)
			verificar(restaurado.clase == clase and restaurado.estilo == variante and restaurado.arma == estilo.arma,
				"guardado conserva clase/estilo/arma: "+variante)
			verificar(not estilo.equipar("arma_inexistente"),"rechaza arma ajena: "+variante)
	var guerrero := CatalogoDeClases.crear("Guerrero","especialista")
	verificar(not guerrero.equipar("war_axe"),"no equipa un estilo sin aprender")
	guerrero.entrenar("barbaro")
	verificar(not guerrero.equipar("war_axe"),"no equipa sin confirmar técnica")
	guerrero.elegir_tecnica("rompeguardia")
	verificar(guerrero.equipar("war_axe") and guerrero.clase == "Guerrero","cambio aprendido conserva clase")
	# Un ciclo de carrera y salto por objeto; prueba mezcla, no sólo una foto de reposo.
	figura.set_process(false)
	for id: String in esperadas.values()+["trident","war_axe"]:
		if is_instance_valid(arma):arma.free()
		arma = ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		arma.set_process(false)
		figura.rotation.y = .73
		figura.animar(.016,Vector3(0,0,-7.81),5.5,true,Vector3.ZERO,1.0)
		var error := 0.0
		var error_objeto := 0.0
		var extension := 1.0
		for paso in 60:
			arma._process(1.0/60)
			figura._process(1.0/60)
			error = maxf(error,contacto())
			error_objeto = maxf(error_objeto,contacto_fisico())
			extension = maxf(extension,extension_de_brazos())
		verificar(error < .015 and figura._clip == figura.perfil.correr,"agarres durante carrera girada: "+id)
		verificar(error_objeto < .015,"palmas sobre el objeto físico en carrera: "+id+" error="+str(error_objeto))
		verificar(extension < 1.10,"brazos sin alargamiento excesivo durante carrera: "+id)
		if arma.con_escudo():
			verificar(arma.get_node("EscudoGrande").global_basis.y.normalized().dot(Vector3.UP) > .9,
				"escudo vertical durante la marcha: "+id)
		if id == "bow":verificar(arma.global_basis.y.normalized().dot(Vector3.UP) > .9,"arco vertical durante la marcha")
		arma.free()
		arma = ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		arma.set_process(false)
		figura._process(1.0/60)
		verificar(contacto_fisico() < .015,"reequipar en marcha conserva el montaje: "+id)
		# Contrato vigente: las armas se ocultan en exploración; el salto recibido mueve los brazos libres.
		arma.en_manos=false
		figura.animar(.016,Vector3.ZERO,5.5,false,Vector3.ZERO)
		for paso in 24:figura._process(1.0/60)
		verificar(figura._salto_del_clip and not arma.en_manos and not arma.visible,"salto recibido con brazos libres y arma oculta: "+id)
		arma.en_manos=true
		figura.animar(.016,Vector3.ZERO,5.5,true,Vector3.ZERO)
		for paso in 25:
			arma._process(1.0/60)
			figura._process(1.0/60)
		# El reposo nuevo conserva portado bajo; el Bárbaro usa sus agarres bajos propios.
		var portado_esperado := 0.0 if id in ["greatsword","war_axe"] else 1.0
		verificar(contacto() < .015 and absf(figura._portado-portado_esperado)<.001,"recupera reposo bajo tras aterrizar: "+id)
		verificar(contacto_fisico() < .015,"objeto físico sigue en la palma al parar: "+id+" error="+str(contacto_fisico()))
		if id in ["greatsword","war_axe"]:
			arma.colocar(arma.reposo())
			for paso in 24:figura._process(1.0/60)
			for sufijo: String in ["Derecho","Izquierdo"]:
				var brazo := figura.esqueleto.find_bone("Brazo"+sufijo)
				var codo := figura.esqueleto.find_bone("Antebrazo"+sufijo)
				var hombro := figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(brazo).origin)
				var codo_mundo := figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(codo).origin)
				var palma := figura.punto_de_agarre(sufijo)
				var enlace := figura.esqueleto.to_global(figura._reposos[brazo].origin)
				verificar(hombro.y < enlace.y-.01,"hombro baja respecto de la pose T: "+id+"/"+sufijo)
				verificar(codo_mundo.y < hombro.y-.12 and palma.y < hombro.y-.25,
					"codo y mano bajos en reposo: "+id+"/"+sufijo)
				var sobre_mango := arma.to_local(palma)
				verificar(Vector2(sobre_mango.x,sobre_mango.z).length() < .015 and sobre_mango.y >= -.01 and sobre_mango.y <= .27,
					"palma dentro del mango y bajo la guarda: "+id+"/"+sufijo)
			var mano_d := figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("ManoDerecho"))
			var mano_i := figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("ManoIzquierdo"))
			verificar((-mano_d.basis.x.normalized()).dot(mano_i.basis.x.normalized()) < -.9,
				"manos opuestas alrededor del mango pesado: "+id)
		var maximo_pose := 1.0
		for pose: int in ArmaDelGuerrero.EMPUNADURAS.keys():
			arma.colocar(pose)
			figura._process(0.0)
			maximo_pose = maxf(maximo_pose,extension_de_brazos())
		verificar(maximo_pose < 1.10,"poses procedurales dentro del alcance anatómico: "+id+" extensión="+str(maximo_pose))
		arma.colocar(arma.reposo())
	figura.set_process(true)
	var rival := Node3D.new()
	mundo.add_child(rival)
	var impactos := ImpactosDeEnsayo.new()
	mundo.add_child(impactos)
	var duelista := GestosDuelista.new()
	mundo.add_child(duelista)
	var domador := GestosDomador.new()
	mundo.add_child(domador)
	for id: String in ["shortsword_dagger","dual_daggers","whip"]:
		arma.free()
		arma = ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		figura.position = Vector3(-2.6,0,2.2)
		rival.position = Vector3(2.6,0,-2.2)
		figura.look_at(rival.position)
		var origen := figura.position
		impactos.distancias.clear()
		if id == "whip":await domador.atacar(arma,figura,rival,1,impactos)
		else:await duelista.atacar(arma,figura,rival,1,impactos)
		var distancia := impactos.distancias[0] if not impactos.distancias.is_empty() else INF
		verificar(impactos.distancias.size() == 1,"un solo impacto de la acción: "+id)
		var alcance_visual:=maxf(arma.alcance(),figura.minimo_contacto_visual())
		verificar(absf(distancia-alcance_visual)<.02,"contacto visual sin superponer cuerpos: "+id+" distancia="+str(distancia))
		if id!="whip":verificar(is_equal_approx(arma.alcance(),.48 if id=="dual_daggers" else .72),"alcance mecánico conservado: "+id)
		verificar(figura.position.distance_to(origen) < .001,"regresa a su puesto: "+id)
		verificar(contacto() < .015,"palmas acopladas tras acción: "+id)
		verificar(contacto_fisico() < .015,"objeto acoplado tras acción: "+id)
	# Un objetivo cercano no debe provocar un paso hacia atrás ni atravesarlo.
	figura.position = Vector3.ZERO
	rival.position = Vector3(0,0,-.2)
	verificar(GestosDeCombate.posicion_de_contacto(figura,rival,.5).is_equal_approx(figura.position),
		"conserva su puesto si ya está al alcance")
	var otro_espacio := Node3D.new()
	mundo.add_child(otro_espacio)
	otro_espacio.position = Vector3(3,0,-2)
	rival.reparent(otro_espacio,false)
	rival.position = Vector3(0,0,-3)
	var destino := GestosDeCombate.posicion_de_contacto(figura,rival,.7)
	verificar(absf(destino.distance_to(rival.global_position)-figura.minimo_contacto_visual()) < .001,
		"calcula contacto con un rival en otra jerarquía")
	mundo.queue_free()
	for i in 3:await process_frame
	print("PRESENTACION_FINAL: ",total," controles; ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
