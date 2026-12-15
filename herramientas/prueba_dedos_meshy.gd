extends SceneTree
## Comprueba malla deformable, cierre/liberación, eje real del mango y copias independientes.
var total := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("DEDOS: ",texto," = ",valor)
func correr() -> void:
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var figura: FiguraPortavozMeshy = load("res://jugador/modelos/portavoz_klaimyr.tscn").instantiate()
	mundo.add_child(figura)
	figura.set_process(false)
	var malla := figura.find_child("KlaimyrMeshy",true,false) as MeshInstance3D
	verificar(malla.mesh.get_blend_shape_count() == 2,"el cuerpo contiene dos cierres independientes")
	for sufijo: String in ["Derecho","Izquierdo"]:
		var indice := malla.find_blend_shape_by_name("Agarre"+sufijo)
		verificar(indice >= 0,"deformación localizada disponible: "+sufijo)
		if indice < 0:quit(1);return
		var datos: Array = malla.mesh.surface_get_blend_shape_arrays(0)[indice]
		var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
		var originales: PackedVector3Array = malla.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var desplazados := 0
		var diferentes := 0
		for i in vertices.size():
			if vertices[i].length() > .00001:desplazados += 1
			if vertices[i].distance_to(originales[i]) > .00001:diferentes += 1
		# El importador puede representar la forma con posiciones finales o con deltas.
		var modificados := mini(desplazados,diferentes)
		verificar(modificados > 40 and modificados < vertices.size()/4,"la forma modifica una región localizada de geometría: "+sufijo)
	var arma: ArmaDelGuerrero
	for id: String in ["war_spear","trident","greatsword","war_axe","mace_shield","scepter_shield","shortsword_dagger","dual_daggers","whip","bow"]:
		if is_instance_valid(arma):arma.free()
		arma = ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		arma.set_process(false)
		figura._process(0)
		for sufijo: String in ["Derecho","Izquierdo"]:
			var libre := id == "whip" and sufijo == "Izquierdo" or id == "bow" and sufijo == "Derecho"
			var indice := malla.find_blend_shape_by_name("Agarre"+sufijo)
			verificar(is_equal_approx(malla.get_blend_shape_value(indice),0.0 if libre else 1.0),"cierra sólo la mano ocupada: "+id+"/"+sufijo)
			if not libre:
				var hueso := figura.esqueleto.find_bone("Mano"+sufijo)
				var ancho := (figura.esqueleto.global_basis*figura.esqueleto.get_bone_global_pose(hueso).basis.z).normalized()
				verificar(absf(ancho.dot(arma.eje_de_agarre(sufijo))) > .98,"mango cruza el ancho de la palma: "+id+"/"+sufijo)
		figura.nadando = true
		for paso in 15:figura._process(1.0/60)
		verificar(malla.get_blend_shape_value(0) < .01 and malla.get_blend_shape_value(1) < .01,"nado abre ambas manos: "+id)
		figura.nadando = false
		figura._process(0)
		if id == "bow":
			arma.colocar(ArmaDelGuerrero.Postura.CARGA)
			figura._process(0)
			verificar(malla.get_blend_shape_value(malla.find_blend_shape_by_name("AgarreDerecho")) > .99,"mano de cuerda cierra durante el tensado")
	var copia := figura.duplicate() as FiguraPortavozMeshy
	mundo.add_child(copia)
	copia.set_process(false)
	copia.nadando = true
	copia._process(0)
	var otra := copia.find_child("KlaimyrMeshy",true,false) as MeshInstance3D
	verificar(otra.get_blend_shape_value(0) < .01 and otra.get_blend_shape_value(1) < .01 and malla.get_blend_shape_value(0) > .99,
		"la copia puede abrir los dedos sin modificar al original")
	figura.set_process(true)
	var rival := Node3D.new()
	rival.position = Vector3(0,0,-2.5)
	mundo.add_child(rival)
	var gestos := GestosDeCombate.new()
	mundo.add_child(gestos)
	for id: String in ["greatsword","war_axe"]:
		arma.free()
		arma = ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		figura._process(0)
		var impactos := [0]
		var contacto := func() -> void:
			impactos[0] += 1
			var original := (figura.esqueleto.global_basis*figura._mano_del_clip.basis.x).normalized()
			var eje := arma.global_basis.y.normalized()
			verificar(eje.dot(original) > .98 if id == "greatsword" else eje.y >= original.y-.001,"dirección del mandoble conservada y descenso del hacha acotado: "+id)
			var mano := figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("ManoDerecho"))
			var ancho := (figura.esqueleto.global_basis*mano.basis.z).normalized()
			verificar(absf(ancho.dot(arma.global_basis.y.normalized())) > .98 and malla.get_blend_shape_value(0) > .99,
				"mano cerrada y alineada durante el contacto nativo: "+id)
		await gestos.corte(arma,figura,rival,false,false,contacto)
		verificar(impactos[0] == 1,"un impacto del corte al adaptar los dedos: "+id)
	mundo.queue_free()
	for i in 3:await process_frame
	print("DEDOS_FINAL: ",total," controles; ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
