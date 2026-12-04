extends RefCounted
## Detalle visual original sobre los volúmenes existentes; no cambia coberturas ni rayos de sigilo.
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
static func material(color: Color,textura: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.albedo_texture = load("res://mundo/junco_muestra/texturas/"+textura+"_color.png")
	mat.normal_enabled = true
	mat.normal_texture = load("res://mundo/junco_muestra/texturas/"+textura+"_normal.png")
	mat.normal_scale = .45
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE*.55
	mat.roughness = .9
	return mat
static func mamposteria(taller: RefCounted,p: Vector3,tamano: Vector3,mat: Material) -> void:
	# Juntas dentro de la caja física anterior: la pared conserva la misma silueta y altura.
	var filas := ceili(tamano.y/.55)
	var columnas := ceili(tamano.x/1.35)
	var ancho := tamano.x/columnas
	var alto := tamano.y/filas
	for j in filas:
		for i in columnas:
			var centro := p+Vector3(-tamano.x*.5+(i+.5)*ancho,-tamano.y*.5+(j+.5)*alto,0)
			taller.bloque(centro,Vector3(ancho-.025,alto-.025,tamano.z),mat)
static func decorar(padre: Node3D,piedra: Material,madera: Material) -> void:
	var taller := TALLER.new()
	var oscuro := material(Color("758073"),"piedra")
	var losa := material(Color("9aa399"),"piedra")
	losa.uv1_scale = Vector3.ONE*.18
	losa.normal_scale = .28
	var hierro := StandardMaterial3D.new()
	hierro.albedo_color = Color("343e40")
	hierro.metallic = .7
	hierro.roughness = .58
	for z in 15:
		for x in 25:
			var p := Vector3(-24+x*2,1.255,-14+z*2)
			taller.bloque(p,Vector3(1.97,.025,1.97),oscuro if (z==0 or z==14) and (x*3+z)%5==0 else losa)
	# Cornisas y zócalos se mantienen dentro del grosor de los muros.
	for lado in [-1,1]:
		taller.bloque(Vector3(0,4.39,lado*15.5),Vector3(52,.12,1.1),oscuro)
		taller.bloque(Vector3(0,1.48,lado*15.5),Vector3(52,.45,1.1),oscuro)
	# Cautiverio reconocible; viga sobre la altura de paso, sin cerrar el patio del combate.
	taller.bloque(Vector3(18,3.98,-8.5),Vector3(9.6,.25,.65),madera)
	for x in [14.0,22.0]:
		taller.bloque(Vector3(x,3.5,-8.1),Vector3(.16,.8,.12),hierro)
	# Banderines y soportes junto a las paredes, alejados de las rutas y puntos de entrada.
	var tela := StandardMaterial3D.new()
	tela.albedo_color = Color("7e4333")
	tela.roughness = 1
	for x in [-18,0,18]:
		taller.bloque(Vector3(x,3.4,-14.9),Vector3(.12,1.8,.12),madera)
		taller.bloque(Vector3(x,3.1,-14.82),Vector3(1.3,1.3,.04),tela)
		taller.bloque(Vector3(x,3.5,-14.78),Vector3(.08,.6,.015),hierro)
	taller.terminar(padre,"PiedraTalladaYHerrajes")
	_torres(padre,piedra,oscuro)
	var muelle := (preload("res://mundo/junco_muestra/modelos/Muelle.glb") as PackedScene).instantiate() as Node3D
	muelle.name = "MuelleDeDesembarco"
	muelle.position = Vector3(-27.5,1.05,6.5)
	muelle.scale = Vector3(.65,1,.75)
	padre.add_child(muelle)
	var apoyo := StaticBody3D.new()
	apoyo.name = "ApoyoDelMuelle"
	apoyo.position = Vector3(-27.5,1.3,6.5)
	var forma := CollisionShape3D.new()
	var volumen := BoxShape3D.new()
	volumen.size = Vector3(6.5,.18,2.1)
	forma.shape = volumen
	apoyo.add_child(forma)
	padre.add_child(apoyo)
	var rampa := StaticBody3D.new()
	rampa.name = "RampaDelMuelle"
	rampa.position = Vector3(-23.9,1.27,6.5)
	rampa.rotation.z = -atan(.14/1.6)
	var forma_rampa := CollisionShape3D.new()
	var caja_rampa := BoxShape3D.new()
	caja_rampa.size = Vector3(1.6,.1,2.1)
	forma_rampa.shape = caja_rampa
	rampa.add_child(forma_rampa)
	var tablones := MeshInstance3D.new()
	var malla_rampa := BoxMesh.new()
	malla_rampa.size = caja_rampa.size
	tablones.mesh = malla_rampa
	tablones.material_override = madera
	rampa.add_child(tablones)
	padre.add_child(rampa)
	var barca := (preload("res://mundo/junco_muestra/modelos/BarcaCostera.glb") as PackedScene).instantiate() as Node3D
	barca.name = "BarcaDeDesembarco"
	barca.position = Vector3(-33,.1,6.5)
	barca.rotation.y = PI/2
	padre.add_child(barca)
	for p in [Vector3(-20,1.28,-11),Vector3(20,1.28,12)]:
		var cargas := (preload("res://mundo/junco_muestra/modelos/Cargas.glb") as PackedScene).instantiate() as Node3D
		cargas.position = p
		cargas.scale = Vector3.ONE*.7
		padre.add_child(cargas)

static func _torres(padre: Node3D,piedra: Material,oscuro: Material) -> void:
	var taller := TALLER.new()
	for x in [-25.5,25.5]:
		for z in [-15.5,15.5]:
			var torre := CylinderMesh.new()
			torre.top_radius = 1.25
			torre.bottom_radius = 1.45
			torre.height = 5.0
			torre.radial_segments = 12
			taller.agregar(torre,Transform3D(Basis.IDENTITY,Vector3(x,3.75,z)),piedra)
			for y in [1.55,5.95]:
				var cornisa := CylinderMesh.new()
				cornisa.top_radius = 1.5
				cornisa.bottom_radius = 1.5
				cornisa.height = .24
				cornisa.radial_segments = 12
				taller.agregar(cornisa,Transform3D(Basis.IDENTITY,Vector3(x,y,z)),oscuro)
			for i in 6:
				var angulo := i*TAU/6
				taller.bloque(Vector3(x+cos(angulo)*1.14,6.5,z+sin(angulo)*1.14),Vector3(.65,.7,.65),piedra,Vector3(0,-angulo,0))
			var cuerpo := StaticBody3D.new()
			cuerpo.name = "TorreDeRibera_%d_%d"%[x,z]
			cuerpo.position = Vector3(x,3.75,z)
			var forma := CollisionShape3D.new()
			var cilindro := CylinderShape3D.new()
			cilindro.radius = 1.35
			cilindro.height = 5
			forma.shape = cilindro
			cuerpo.add_child(forma)
			padre.add_child(cuerpo)
	taller.terminar(padre,"TorresDeRibera")
