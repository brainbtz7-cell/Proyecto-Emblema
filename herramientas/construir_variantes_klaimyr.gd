extends "res://herramientas/construir_portavoz_klaimyr.gd"
## Adaptaciones de las referencias 1 y 4. Reutiliza geometría y contrato del Portavoz.
const VARIANTES := ["masculino_principal","femenino_principal","masculino_alternativo","femenino_alternativo"]

func placa_cerrada(nombre: String, padre: Node, pos: Vector3, ancho: float, alto: float, relieve: float, mat: Material) -> MeshInstance3D:
	var puntos: Array[Vector3] = [Vector3(-ancho*.5,0,0),Vector3(0,-alto*.5,0),Vector3(ancho*.5,0,0),Vector3(0,alto*.5,0)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var j := (i+1)%4
		var a := puntos[i]
		var b := puntos[j]
		var ra := a+Vector3(0,0,.028)
		var rb := b+Vector3(0,0,.028)
		triangulo(st,Vector3(0,0,-relieve),a,b,Color.WHITE.darkened(.025*i))
		triangulo(st,Vector3(0,0,.045),rb,ra,Color.WHITE.darkened(.12))
		triangulo(st,a,ra,rb,Color.WHITE.darkened(.18))
		triangulo(st,a,rb,b,Color.WHITE.darkened(.18))
	return malla(nombre,padre,st.commit(),pos,Vector3.ONE,mat)

func _paleta(alternativo: bool) -> void:
	piedra = material("8f7963" if not alternativo else "777e76")
	clara = material("bfa381" if not alternativo else "a7a68d")
	oscura = material("4e5755" if not alternativo else "404e51")
	cobre = material("b77945" if not alternativo else "aa7850")
	tela = material("655c49")
	metal = material("89928b")
	oro = material("a88c5b")
	ojo = StandardMaterial3D.new()
	ojo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ojo.albedo_color = Color("92c7bd")
	cola_mat = ShaderMaterial.new()
	cola_mat.shader = load("res://shaders/cola_klaimyr.gdshader")
	cola_mat.set_shader_parameter("color",Color.WHITE)
	cola_mat.set_shader_parameter("amplitud",.0144)
	cola_mat.resource_local_to_scene = true

func _cola_mineral(padre: Node3D, femenina: bool, alternativo: bool) -> void:
	_cola(padre)
	for pieza in padre.get_children():
		if str(pieza.name).begins_with("PlacaCaudal"):
			pieza.free()
	var cola: MeshInstance3D = padre.get_node("Cola")
	var datos := cola.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
	var colores := PackedColorArray()
	for i in vertices.size():
		var tono := Color("a78b69") if (i/6)%12 > 6 else Color("817663")
		if alternativo:
			tono = Color("a1a187") if (i/6)%12 > 6 else Color("687870")
		if i >= 720:
			tono = Color("b77945")
		colores.append(tono.darkened(.025*(i%3)).srgb_to_linear())
	datos[Mesh.ARRAY_COLOR] = colores
	var nueva := ArrayMesh.new()
	nueva.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,datos)
	cola.mesh = nueva
	padre.scale = Vector3(.90 if femenina else 1.03,1.0,1.12 if alternativo else 1.0)
	for fila in 4:
		var x := -.07-fila*.1
		var escama := placa_cerrada("PlacaDorsal%d"%fila,padre,Vector3(x,.48-fila*.05,.30+fila*.18),.28,.28,.055,oscura)
		escama.rotation.x = -.7
		escama.rotation.y = -.2

func _coral(padre: Node3D, lado: int, femenina: bool) -> void:
	var raiz := Vector3(lado*.19,.55,.11)
	var punta := Vector3(lado*.27,.96 if femenina else .88,.18)
	barra("CoralRaiz%d"%lado,padre,raiz,punta,.016,cobre)
	for i in 3:
		var desde := raiz.lerp(punta,.30+i*.20)
		var hasta := desde+Vector3(lado*(.10+i*.015),.08+i*.012,.025)
		barra("CoralRama%d_%d"%[lado,i],padre,desde,hasta,.011,cobre)

func _aletas_dorsales(padre: Node3D, lado: int, femenina: bool) -> void:
	for i in 3:
		var aleta := placa_cerrada("AletaDorsal%d_%d"%[lado,i],padre,Vector3(lado*(.26+i*.027),.65-i*.14,.18),.30 if femenina else .38,.34,.04,cobre)
		aleta.rotation.y = lado*-.50
		aleta.rotation.z = lado*-.58

func _cabeza(torso: Node3D, femenina: bool, alternativo: bool) -> void:
	var cabeza := nodo("Cabeza",torso,Vector3(0,.84,-.015))
	ovalo("Craneo",cabeza,Vector3(0,.02,.01),Vector3(.36 if femenina else .43,.42,.35),piedra,16,8)
	ovalo("Mandibula",cabeza,Vector3(0,-.075,-.12),Vector3(.28 if femenina else .34,.17,.25),clara,12,6)
	caja("HocicoPetreo",cabeza,Vector3(0,-.01,-.215),Vector3(.22 if femenina else .27,.10,.14),piedra)
	caja("Boca",cabeza,Vector3(0,-.073,-.27),Vector3(.20,.010,.034),oscura)
	var ojos := nodo("Ojos",cabeza)
	for lado in [-1,1]:
		var ceja := placa_cerrada("Ceja%d"%lado,cabeza,Vector3(lado*.118,.073,-.162),.17,.08,.035,oscura)
		ceja.rotation.z = lado*.08
		ovalo("Ojo%d"%lado,ojos,Vector3(lado*.12,.038,-.205),Vector3(.045,.026,.02),ojo)
		placa_cerrada("Pomulo%d"%lado,cabeza,Vector3(lado*.155,-.047,-.142),.14,.13,.028,oscura)
		aleta_cefalica(cabeza,lado)
		var aleta: MeshInstance3D = cabeza.get_node("AletaCefalica%d"%lado)
		aleta.scale = Vector3(.86 if femenina else .98,.91 if not alternativo else 1.03,.83)
		for i in 3:
			var cresta := placa_cerrada("Cresta%d_%d"%[lado,i],cabeza,Vector3(lado*(.07+i*.065),.20-i*.015,.02+i*.06),.09,.17 if not alternativo else .21,.023,oscura)
			cresta.rotation.z = lado*(-.12-i*.12)

func _brazos(torso: Node3D, femenina: bool, alternativo: bool) -> void:
	for lado in [-1,1]:
		var ancho := .35 if femenina else .43
		var brazo := nodo("BrazoIzquierdo" if lado < 0 else "BrazoDerecho",torso,Vector3(lado*ancho,.58,0))
		ovalo("Hombro",brazo,Vector3(lado*.015,-.02,.01),Vector3(.30 if femenina else .39,.28,.35),oscura,12,6)
		for fila in 2:
			var hombrera := placa_cerrada("PlacaHombro%d"%fila,brazo,Vector3(lado*.02,-fila*.10,-.165),.32 if femenina else .40,.26,.06,piedra)
			hombrera.rotation.z = lado*-.20
		ovalo("Brazo",brazo,Vector3(lado*.045,-.24,0),Vector3(.19 if femenina else .25,.38,.23),piedra,12,6)
		ovalo("Antebrazo",brazo,Vector3(lado*.055,-.42,-.02),Vector3(.22,.27,.25),oscura,12,6)
		placa_cerrada("PlacaAntebrazo",brazo,Vector3(lado*.06,-.40,-.15),.21,.25,.035,piedra)
		ovalo("Mano",brazo,Vector3(lado*.05,-.58,-.03),Vector3(.17,.19,.18),clara)
		for dedo in 3:
			barra("Dedo%d"%dedo,brazo,Vector3(lado*.05+(dedo-1)*.043,-.60,-.10),Vector3(lado*.05+(dedo-1)*.043,-.68,-.105),.018,piedra)
		if alternativo:
			var aleta := placa_cerrada("AletaAntebrazo",brazo,Vector3(lado*.15,-.38,.025),.17,.31,.025,cobre)
			aleta.rotation.y = lado*1.1

func _construir() -> void:
	DirAccess.make_dir_recursive_absolute("res://personajes/modelos/klaimyr")
	for id: String in VARIANTES:
		var femenina := id.begins_with("femenino")
		var alternativo := id.ends_with("alternativo")
		_paleta(alternativo)
		figura = Node3D.new()
		figura.name = "Klaimyr" + id.to_pascal_case()
		figura.set_script(load("res://jugador/figura_klaimyr.gd"))
		figura.set_meta("referencia", "Bastiones · diseño 4" if alternativo else "Bastiones · diseño 1")
		figura.set_meta("variante",id)
		var inclinacion := nodo("Inclinacion",figura)
		var giro := nodo("Giro",inclinacion)
		var falda := nodo("Falda",giro)
		_cola_mineral(falda,femenina,alternativo)
		var torso := nodo("Torso",giro,Vector3(0,.68,0))
		ovalo("Abdomen",torso,Vector3(0,.13,0),Vector3(.46 if femenina else .59,.50,.41),piedra,14,7)
		ovalo("Torax",torso,Vector3(0,.43,.01),Vector3(.64 if femenina else .83,.65,.46),oscura,14,7)
		for lado in [-1,1]:
			for fila in 3:
				var placa := placa_cerrada("Peto%d_%d"%[lado,fila],torso,Vector3(lado*(.14-fila*.02),.61-fila*.16,-.23),.28 if femenina else .33,.24,.05,piedra)
				placa.rotation.z = lado*-.12
			if alternativo:
				_aletas_dorsales(torso,lado,femenina)
			else:
				_coral(torso,lado,femenina)
			var cadera := placa_cerrada("PlacaCadera%d"%lado,torso,Vector3(lado*.19,-.02,-.17),.25,.28,.045,oscura)
			cadera.rotation.z = lado*-.15
		_cabeza(torso,femenina,alternativo)
		_brazos(torso,femenina,alternativo)
		var capa := nodo("Capa",torso)
		var media := nodo("CapaMedia",capa)
		nodo("CapaBaja",media)
		var escena := PackedScene.new()
		var error := escena.pack(figura)
		if error == OK:
			error = ResourceSaver.save(escena,"res://personajes/modelos/klaimyr/%s.tscn"%id)
		print("KLAIMYR_VARIANTE: ",id," = ",error)
		figura.free()
		if error != OK:
			quit(error)
			return
	quit()
