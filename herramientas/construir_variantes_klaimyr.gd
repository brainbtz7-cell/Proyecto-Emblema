extends "res://herramientas/construir_portavoz_klaimyr.gd"
## Construye anatomía propia de Bastión; comparte solo auxiliares y animación del Portavoz.
const VARIANTES := ["masculino_principal", "femenino_principal", "masculino_alternativo", "femenino_alternativo"]
const PerfilVisual = preload("res://personajes/modelos/klaimyr/perfiles/perfil_visual_klaimyr.gd")
var perfil: PerfilVisual
var alturas := PackedFloat32Array()
var medidas: Array[Vector2] = []

func _material_visual(tono: Color) -> ShaderMaterial:
	var resultado := material(tono.to_html(false))
	resultado.set_shader_parameter("luz_propia", .17)
	return resultado

func _paleta() -> void:
	piedra = _material_visual(perfil.roca)
	clara = _material_visual(perfil.placa)
	oscura = _material_visual(perfil.hendidura)
	cobre = _material_visual(perfil.membrana)
	oro = _material_visual(perfil.placa.darkened(.10))
	ojo = StandardMaterial3D.new()
	ojo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ojo.albedo_color = Color("a0b8ab")
	cola_mat = ShaderMaterial.new()
	cola_mat.shader = load("res://shaders/cola_klaimyr.gdshader")
	cola_mat.set_shader_parameter("color", Color.WHITE)
	cola_mat.resource_local_to_scene = true

# Orientar por la normal exterior permite espejar aletas sin abrir o invertir sus caras.
func _cara(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, exterior: Vector3, tono: Color, uv := Vector2.ZERO) -> void:
	if (c-a).cross(b-a).dot(exterior) < 0:
		triangulo(st, a, c, b, tono, uv, uv, uv)
	else:
		triangulo(st, a, b, c, tono, uv, uv, uv)

func _lamina(st: SurfaceTool, puntos: Array[Vector3], normal: Vector3, espesor: float, tono: Color, uv := Vector2.ZERO) -> void:
	var n := normal.normalized()
	var u := n.cross(Vector3.UP).normalized()
	if u.length_squared() < .1:
		u = n.cross(Vector3.RIGHT).normalized()
	var v := n.cross(u).normalized()
	var plano := PackedVector2Array()
	var area := Vector3.ZERO
	for i in puntos.size():
		plano.append(Vector2(puntos[i].dot(u),puntos[i].dot(v)))
		area += puntos[i].cross(puntos[(i+1)%puntos.size()])
	# La triangulación de polígonos cóncavos conserva las muescas sin invertir las caras.
	var indices := Geometry2D.triangulate_polygon(plano)
	if indices.is_empty():
		push_error("Contorno de aleta inválido")
		return
	for i in range(0,indices.size(),3):
		var a := puntos[indices[i]]
		var b := puntos[indices[i+1]]
		var c := puntos[indices[i+2]]
		_cara(st,a+n*espesor,b+n*espesor,c+n*espesor,n,tono,uv)
		_cara(st,a-n*espesor,b-n*espesor,c-n*espesor,-n,tono.darkened(.04),uv)
	for i in puntos.size():
		var a := puntos[i]
		var b := puntos[(i+1)%puntos.size()]
		var exterior := (b-a).cross(n)*signf(area.dot(n))
		_cara(st,a+n*espesor,a-n*espesor,b-n*espesor,exterior,tono.darkened(.13),uv)
		_cara(st,a+n*espesor,b-n*espesor,b+n*espesor,exterior,tono.darkened(.13),uv)

func _escama_en(st: SurfaceTool, pos: Vector3, base: Basis, ancho: float, alto: float, tono: Color, uv := Vector2.ZERO) -> void:
	var forma: Array[Vector2] = [Vector2(-.48,.26), Vector2(-.22,.46),Vector2(.22,.46), Vector2(.48,.26), Vector2(.46,-.08), Vector2(.20,-.40), Vector2(0,-.48),Vector2(-.30,-.32)]
	if perfil.diseno == 1:
		forma = [Vector2(-.46,.35),Vector2(.20,.46),Vector2(.47,.15),Vector2(.35,-.22),Vector2(0,-.55),Vector2(-.40,-.22)]
	var puntos: Array[Vector3] = []
	var normales := base*Vector3.FORWARD
	for punto in forma:
		var curva := ancho*.40*punto.x*punto.x + alto*.12*punto.y*punto.y
		puntos.append(pos+base*Vector3(punto.x*ancho,punto.y*alto,curva))
	var frente := pos+base*Vector3(0,-alto*.025,-.010)
	var dorso := pos+base*Vector3(0,0,.018)
	for i in puntos.size():
		var a := puntos[i]
		var b := puntos[(i+1)%puntos.size()]
		var ra := a-normales*.012
		var rb := b-normales*.012
		_cara(st,frente,a,b,normales,tono,uv)
		_cara(st,dorso,rb,ra,-normales,tono.darkened(.035),uv)
		var exterior := (a+b)*.5-pos
		_cara(st,a,ra,rb,exterior,tono.darkened(.08),uv)
		_cara(st,a,rb,b,exterior,tono.darkened(.08),uv)

func _escama(nombre: String, padre: Node, pos: Vector3, ancho: float, alto: float, mat: Material, giro := Vector3.ZERO) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_escama_en(st,Vector3.ZERO,Basis.IDENTITY,ancho,alto,Color.WHITE)
	return malla(nombre,padre,st.commit(),pos,Vector3.ONE,mat) if giro == Vector3.ZERO else _rotada(nombre,padre,st.commit(),pos,mat,giro)

func _rotada(nombre: String, padre: Node, mesh: Mesh, pos: Vector3, mat: Material, giro: Vector3) -> MeshInstance3D:
	var pieza := malla(nombre,padre,mesh,pos,Vector3.ONE,mat)
	pieza.rotation = giro
	return pieza

func _anillos(centros: Array[Vector3], radios: Array[Vector2], lados: int) -> Array[PackedVector3Array]:
	var resultado: Array[PackedVector3Array] = []
	for i in centros.size():
		var tangente := (centros[mini(i+1,centros.size()-1)]-centros[maxi(i-1,0)]).normalized()
		var a := Vector3.RIGHT-tangente*tangente.x
		if a.length_squared() < .01:
			a = Vector3.UP-tangente*tangente.y
		a = a.normalized()
		var b := a.cross(tangente).normalized()
		var anillo := PackedVector3Array()
		for j in lados:
			var angulo := TAU*j/lados
			anillo.append(centros[i]+a*cos(angulo)*radios[i].x+b*sin(angulo)*radios[i].y)
		resultado.append(anillo)
	return resultado

func _piel(centros: Array[Vector3], radios: Array[Vector2], lados: int, tono := Color.WHITE, caudal := false) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var anillos := _anillos(centros,radios,lados)
	for i in centros.size()-1:
		for j in lados:
			var a := anillos[i][j]
			var b := anillos[i][(j+1)%lados]
			var c := anillos[i+1][(j+1)%lados]
			var d := anillos[i+1][j]
			var matiz := tono
			if caudal:
				matiz = perfil.placa if j > lados/2 else perfil.roca
			var uv0 := Vector2(float(j)/lados,float(i)/(centros.size()-1))
			var uv1 := Vector2(float(j+1)/lados,float(i+1)/(centros.size()-1))
			triangulo(st,a,b,c,matiz,uv0,Vector2(uv1.x,uv0.y),uv1)
			triangulo(st,a,c,d,matiz,uv0,uv1,Vector2(uv0.x,uv1.y))
	for extremo in [0,centros.size()-1]:
		var normal := (centros[0]-centros[1]).normalized() if extremo == 0 else (centros[-1]-centros[-2]).normalized()
		for j in lados:
			_cara(st,centros[extremo],anillos[extremo][j],anillos[extremo][(j+1)%lados],normal,tono,Vector2(0,1 if extremo > 0 else 0))
	return st.commit()

func _cola_bastion(padre: Node3D) -> void:
	var longitud: float = perfil.largo_cola
	var grosor: float = perfil.grosor_cola
	var centros: Array[Vector3] = [Vector3(0,.91,0),Vector3(0,.69,.025),Vector3(.015,.46,.10),Vector3(.055,.29,.26),Vector3(.13,.23,.46),Vector3(.27,.22,.65),Vector3(.43,.28,.78),Vector3(.54,.40,.83),Vector3(.58,.56,.80),Vector3(.55,.72,.71),Vector3(.47,.84,.59),Vector3(.39,.91,.48)]
	var radios: Array[Vector2] = []
	var factores := [1.0,1.06,1.0,.9,.77,.64,.5,.39,.29,.20,.115,.018]
	for i in centros.size():
		centros[i].x *= longitud
		centros[i].z *= longitud
		radios.append(Vector2(grosor*factores[i],grosor*.80*factores[i]))
	var piel := _piel(centros,radios,16,perfil.roca,true)
	var detalle := SurfaceTool.new()
	detalle.begin(Mesh.PRIMITIVE_TRIANGLES)
	var anillos := _anillos(centros,radios,16)
	# Los detalles de cola comparten UV y deformación con la piel; no forman apéndices inferiores.
	for i in range(1,centros.size()-1):
		var tangente := (centros[i+1]-centros[i-1]).normalized()
		var derecha := (anillos[i][0]-centros[i]).normalized()
		var arriba := derecha.cross(tangente).normalized()
		for j in 8:
			var angulo := TAU*(j+.5*(i%2))/8.0
			var normal := derecha*cos(angulo)+arriba*sin(angulo)
			var posicion := centros[i]+derecha*cos(angulo)*radios[i].x+arriba*sin(angulo)*radios[i].y
			var base := Basis(derecha*cos(angulo+PI*.5)+arriba*sin(angulo+PI*.5),-tangente,-normal)
			_escama_en(detalle,posicion,base,maxf(radios[i].x*.75,.025),.19*factores[i]+.035,perfil.placa,Vector2(0,float(i)/(centros.size()-1)))
	for i in range(3,centros.size()-2):
		var a := centros[i]+Vector3(0,radios[i].y*.85,0)
		var b := centros[i+1]+Vector3(0,radios[i+1].y*.85,0)
		var alto := (.09 if perfil.diseno == 0 else .17)*sin(PI*i/centros.size())
		var puntos: Array[Vector3] = [a,b,(a+b)*.5+Vector3(0,alto,.035)]
		_lamina(detalle,puntos,Vector3.RIGHT,.008,perfil.membrana,Vector2(0,float(i)/(centros.size()-1)))
	var extra := detalle.commit()
	piel.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,extra.surface_get_arrays(0))
	malla("Cola",padre,piel,Vector3.ZERO,Vector3.ONE,cola_mat)

func _radio_torso(y: float) -> Vector2:
	for i in alturas.size()-1:
		if y <= alturas[i+1]:
			return medidas[i].lerp(medidas[i+1],clampf((y-alturas[i])/(alturas[i+1]-alturas[i]),0,1))
	return medidas[-1]

func _torso_bastion(padre: Node3D) -> void:
	var h: float = perfil.largo_torso
	alturas = PackedFloat32Array([0,h*.12,h*.30,h*.52,h*.72,h*.83,h*.94,h])
	medidas = [Vector2(perfil.union_caudal,.235),Vector2(perfil.union_caudal*.95,.215),Vector2(perfil.cintura,.18),Vector2(perfil.pecho*.84,.22),Vector2(perfil.pecho,.255),Vector2(perfil.hombros*.91,.235),Vector2(.16,.145),Vector2(.13,.12)]
	var centros: Array[Vector3] = []
	for y in alturas:
		centros.append(Vector3(0,y,0))
	malla("TorsoContinuo",padre,_piel(centros,medidas,16),Vector3.ZERO,Vector3.ONE,piedra)
	for fila in 8:
		var y := h*(.06+fila*.103)
		var radio := _radio_torso(y)
		var columnas := 8 if perfil.diseno == 0 else 6
		for j in columnas:
			var angulo := TAU*(j+.5*(fila%2))/columnas
			var pos := Vector3(sin(angulo)*(radio.x+.002),y,-cos(angulo)*(radio.y+.003))
			var nombre := "Peto%d_%d"%[j,fila]
			_escama(nombre,padre,pos,radio.x*(.80 if perfil.diseno == 0 else 1.05),h*.17,clara,Vector3(0,-angulo,0))
	# Pectorales amplios y de bajo relieve; desaparece la camisa de rombos gigantes.
	for lado: int in [-1,1]:
		_escama("Pectoral%d"%lado,padre,Vector3(lado*perfil.pecho*.44,h*.74,-.245),perfil.pecho*.95,h*.23,piedra,Vector3(-.14,lado*.18,lado*.10))

func _aleta_cabeza(padre: Node3D, lado: int) -> void:
	var a := perfil.cabeza.x*.42
	var larga := perfil.diseno == 1
	var puntos: Array[Vector3] = [Vector3(a,-.09,.025),Vector3(a+.042,-.065,.15),Vector3(a+.065,.0,.30),Vector3(a+.040,.05,.24),Vector3(a+.095,.14,.39 if larga else .28),Vector3(a+.035,.16,.22),Vector3(a+.06,.30 if larga else .24,.36 if larga else .25),Vector3(a-.01,.14,.10),Vector3(a-.02,.045,.015)]
	for i in puntos.size():
		puntos[i].x *= lado
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_lamina(st,puntos,Vector3(lado,0,-.15),.011,Color.WHITE)
	var oreja := malla("AletaCefalica%d"%lado,padre,st.commit(),Vector3.ZERO,Vector3.ONE,cobre)
	for i in [2,4,6]:
		barra("Radio%d"%i,oreja,Vector3(lado*a,-.05,.025),puntos[i],.008,clara)

func _cabeza_bastion(torso: Node3D) -> void:
	var cabeza := nodo("Cabeza",torso,Vector3(0,perfil.largo_torso+.19,-.018))
	var tam: Vector3 = perfil.cabeza
	var centros: Array[Vector3] = [Vector3(0,-tam.y*.46,-.018),Vector3(0,-tam.y*.24,-.015),Vector3(0,tam.y*.08,.015),Vector3(0,tam.y*.34,.035),Vector3(0,tam.y*.49,.045)]
	var radios: Array[Vector2] = [Vector2(tam.x*.27,tam.z*.31),Vector2(tam.x*.46,tam.z*.48),Vector2(tam.x*.5,tam.z*.47),Vector2(tam.x*.40,tam.z*.4),Vector2(tam.x*.18,tam.z*.25)]
	malla("RostroPetreo",cabeza,_piel(centros,radios,12),Vector3.ZERO,Vector3.ONE,clara)
	var ojos := nodo("Ojos",cabeza)
	for lado: int in [-1,1]:
		var x := lado*tam.x*.26
		_escama("ArcoOrbital%d"%lado,cabeza,Vector3(x,tam.y*.15,-tam.z*.437),tam.x*.46,tam.y*.11,piedra,Vector3(0,lado*.2,-lado*.025))
		var globo := caja("Ojo%d"%lado,ojos,Vector3(x,tam.y*.055,-tam.z*.462),Vector3(tam.x*.19,.014,.018),ojo)
		globo.rotation.z = lado*.05
		_escama("Pomulo%d"%lado,cabeza,Vector3(lado*tam.x*.33,-tam.y*.06,-tam.z*.38),tam.x*.39,tam.y*.29,clara,Vector3(0,lado*.40,lado*.08))
		_aleta_cabeza(cabeza,lado)
		for i in 3:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var x_cresta := lado*(.018+i*.038)
			var atras := .04+i*.055
			var puntos: Array[Vector3] = [Vector3(x_cresta,.08,-.09+atras),Vector3(x_cresta,.22,-.03+atras),Vector3(x_cresta,.31 if i == 0 else .27,.19+atras),Vector3(x_cresta,.18,.33+atras),Vector3(x_cresta,-.01,.13+atras)]
			_lamina(st,puntos,Vector3.RIGHT,.016,Color.WHITE)
			malla("LaminaCraneal%d_%d"%[lado,i],cabeza,st.commit(),Vector3.ZERO,Vector3.ONE,piedra)

	# Puente nasal corto y boca casi coplanar: no hay hocico de caja.
	_escama("PuenteNasal",cabeza,Vector3(0,-.005,-tam.z*.49),.063,.13,piedra)
	caja("Boca",cabeza,Vector3(0,-tam.y*.255,-tam.z*.466),Vector3(tam.x*.43,.007,.012),oscura)

func _abanico(padre: Node3D, nombre: String, raiz: Vector3, puntas: Array[Vector3], lado: int, mat: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in puntas.size()-1:
		var curva := puntas[i].lerp(puntas[i+1],.5).lerp(raiz,.075)
		var puntos: Array[Vector3] = [raiz,puntas[i],curva,puntas[i+1]]
		_lamina(st,puntos,Vector3(lado*.85,0,-.35),.008,Color.WHITE)
	var aleta := malla(nombre,padre,st.commit(),Vector3.ZERO,Vector3.ONE,mat)
	for i in puntas.size():
		barra("Nervadura%d"%i,aleta,raiz,puntas[i],.009 if perfil.femenina else .012,clara)

func _ornamentos(torso: Node3D) -> void:
	var h: float = perfil.largo_torso
	var medida: Vector2 = perfil.ornamento
	for lado: int in [-1,1]:
		var raiz := Vector3(lado*perfil.hombros*.63,h*.70,.12)
		if perfil.diseno == 0 and perfil.femenina:
			var extremo := raiz+Vector3(lado*medida.x*.23,medida.y,.28)
			barra("CoralPrincipal%d"%lado,torso,raiz,extremo,.018,cobre)
			for i in 6:
				var desde := raiz.lerp(extremo,.18+i*.13)
				var hasta := desde+Vector3(lado*medida.x*(.70-i*.06),.12-i*.01,.12+.025*(i%2))
				barra("RamaCoral%d_%d"%[lado,i],torso,desde,hasta,.011,cobre)
				barra("Bifurcacion%d_%d"%[lado,i],torso,desde.lerp(hasta,.58),hasta+Vector3(-lado*.035,.09,.035),.006,clara)
		elif perfil.diseno == 0:
			for i in 3:
				var base := raiz+Vector3(lado*.035*i,-i*.09,0)
				var puntas: Array[Vector3] = [base+Vector3(lado*medida.x*.90,.01,.10),base+Vector3(lado*medida.x,.16,.20),base+Vector3(lado*medida.x*.70,medida.y*(1.0-i*.14),.32),base+Vector3(lado*.08,medida.y*.55,.10)]
				_abanico(torso,"EscudoDorsal%d_%d"%[lado,i],base,puntas,lado,clara)
		else:
			var puntas: Array[Vector3] = []
			for i in 6:
				var t := i/5.0
				var extension := medida.x*sin(PI*(.17+t*.70))
				puntas.append(raiz+Vector3(lado*extension,medida.y*(-.12+t*1.12),.18+.23*sin(t*PI)))
			_abanico(torso,"MembranaDorsal%d"%lado,raiz,puntas,lado,cobre)

func _brazos_bastion(torso: Node3D) -> void:
	for lado: int in [-1,1]:
		var brazo := nodo("BrazoIzquierdo" if lado < 0 else "BrazoDerecho",torso,Vector3(lado*perfil.hombros,perfil.largo_torso*.83,0))
		var largo: float = perfil.largo_brazo
		var r: float = perfil.brazo
		var centros: Array[Vector3] = [Vector3(0,.08,0),Vector3(lado*.035,-largo*.11,0),Vector3(lado*.06,-largo*.36,-.015),Vector3(lado*.06,-largo*.49,-.04),Vector3(lado*.045,-largo*.67,-.065),Vector3(lado*.035,-largo*.83,-.065)]
		var radios: Array[Vector2] = [Vector2(r*.80,r*.8),Vector2(r*1.18,r),Vector2(r*.88,r*.85),Vector2(r*.72,r*.74),Vector2(r*.92,r*.79),Vector2(r*.52,r*.52)]
		malla("BrazoContinuo",brazo,_piel(centros,radios,12),Vector3.ZERO,Vector3.ONE,piedra)
		for fila in 5:
			_escama("EscamaBrazo%d"%fila,brazo,Vector3(lado*.05,-fila*largo*.16,-r*.89),r*1.9,largo*.22,clara,Vector3(0,lado*.12,-lado*.07))
		var mano := nodo("Mano",brazo,Vector3(lado*.035,-largo*.90,-.068))
		malla("Palma",mano,_piel([Vector3(0,.08,0),Vector3(0,0,0),Vector3(0,-.075,-.012)],[Vector2(r*.51,r*.40),Vector2(r*.59,r*.38),Vector2(r*.50,r*.27)],10),Vector3.ZERO,Vector3.ONE,piedra)
		for dedo in 4:
			var x := (dedo-1.5)*r*.28
			var longitud := .115-absf(dedo-1.5)*.018
			malla("Dedo%d"%dedo,mano,_piel([Vector3(x,-.057,-.015),Vector3(x,-.11,-.021),Vector3(x,-.057-longitud,-.038)],[Vector2(r*.14,r*.14),Vector2(r*.12,r*.12),Vector2(.006,.006)],8),Vector3.ZERO,Vector3.ONE,clara)
		barra("Pulgar",mano,Vector3(-lado*r*.48,.013,-.02),Vector3(-lado*r*.85,-.065,-.065),r*.18,piedra)
		if perfil.diseno == 1:
			var raiz := Vector3(lado*r*.4,-largo*.41,.03)
			var puntas: Array[Vector3] = [raiz+Vector3(lado*.18,-.25,.10),raiz+Vector3(lado*.27,-.06,.16),raiz+Vector3(lado*.20,.16,.1)]
			_abanico(brazo,"MembranaAntebrazo",raiz,puntas,lado,cobre)

func _construir() -> void:
	for id: String in VARIANTES:
		perfil = load("res://personajes/modelos/klaimyr/perfiles/%s.tres"%id) as PerfilVisual
		if perfil == null:
			quit(1)
			return
		_paleta()
		figura = Node3D.new()
		figura.name = "Klaimyr"+id.to_pascal_case()
		figura.set_script(load("res://jugador/figura_klaimyr.gd"))
		figura.set_meta("variante",id)
		figura.set_meta("revision_visual",2)
		figura.set_meta("referencia","Bastiones · diseño 4" if perfil.diseno == 1 else "Bastiones · diseño 1")
		var inclinacion := nodo("Inclinacion",figura)
		var giro := nodo("Giro",inclinacion)
		_cola_bastion(nodo("Falda",giro))
		var torso := nodo("Torso",giro,Vector3(0,.68,0))
		_torso_bastion(torso)
		_cabeza_bastion(torso)
		_ornamentos(torso)
		_brazos_bastion(torso)
		nodo("CapaBaja",nodo("CapaMedia",nodo("Capa",torso)))
		var escena := PackedScene.new()
		var resultado := escena.pack(figura)
		if resultado == OK:
			resultado = ResourceSaver.save(escena,"res://personajes/modelos/klaimyr/%s.tscn"%id)
		print("KLAIMYR_REVISION_2: ",id," = ",resultado)
		figura.free()
		if resultado != OK:
			quit(resultado)
			return
	quit()
