extends Node3D
## Muros completos fuera y recorte coherente dentro; el acceso permanece abierto físicamente.
const TALLER:=preload("res://mundo/mallas_de_entorno.gd")
@export var planta:=Vector2(7,5.5)
@export var altura:=2.7
@export var ancho_acceso:=2.3
@export var alto_acceso:=2.6
@export var suelo:=.23
@export var civico:=false
@export var seguir_jugador:=true
## Acabado del cerramiento; nulo conserva la madera de las viviendas.
@export var material_paredes: Material
var modelo: Node3D
var completos: Node3D
var recortados: Node3D
var sala: Node3D
var dentro:=false
var planta_util:=Vector2.ZERO
var _jugador: Node3D
func _material(color: Color,textura: String) -> StandardMaterial3D:
	var m:=StandardMaterial3D.new();m.albedo_color=color;m.albedo_texture=load(textura)
	m.uv1_triplanar=true;m.uv1_scale=Vector3.ONE*.65;m.roughness=.92
	return m
func _ready() -> void:
	var madera:=_material(Color("b9a071"),"res://mundo/junco_muestra/texturas/madera_color.png")
	var clara:=_material(Color("e2d6b2"),"res://mundo/junco_muestra/texturas/madera_color.png")
	var piedra:=_material(Color("bdb398"),"res://mundo/junco_muestra/texturas/piedra_color.png")
	completos=Node3D.new();completos.name="CerramientoCompleto";add_child(completos)
	recortados=Node3D.new();recortados.name="MurosInterioresRecortados";add_child(recortados)
	sala=Node3D.new();sala.name="SalaActualizada";add_child(sala)
	if not civico:
		var piso:=StaticBody3D.new();var colision:=CollisionShape3D.new();var caja:=BoxShape3D.new()
		caja.size=Vector3(planta.x+.15,.2,planta.y+.15);colision.shape=caja;piso.position.y=suelo-.1;piso.add_child(colision);add_child(piso)
		var plataforma:=StaticBody3D.new();plataforma.name="PorcheTransitable"
		var volumen:=CollisionShape3D.new();var tabla:=BoxShape3D.new();tabla.size=Vector3(planta.x+.5,.16,3.8)
		volumen.shape=tabla;plataforma.position=Vector3(0,suelo-.08,planta.y*.5+1.9);plataforma.add_child(volumen);add_child(plataforma)
		var rampa:=StaticBody3D.new();rampa.name="RampaDeEntrada"
		var acceso:=CollisionShape3D.new();var solido:=ConvexPolygonShape3D.new();var puntos:=PackedVector3Array()
		for x in [-1.15,1.15]:
			for z in [planta.y*.5+3.7,planta.y*.5+5.5]:
				var y:=suelo if z<planta.y*.5+4 else 0.0
				puntos.append(Vector3(x,y,z));puntos.append(Vector3(x,y-.18,z))
		solido.points=puntos;acceso.shape=solido;rampa.add_child(acceso);add_child(rampa)
	var total:=TALLER.new();var bajos:=TALLER.new();var muebles:=TALLER.new()
	planta_util=planta if civico else planta*Vector2(.84,.92)
	var x:=planta_util.x*.5;var z:=planta_util.y*.5;var hueco:=ancho_acceso*.5
	var muros: Array[Dictionary]=[
		{"p":Vector3(-x,altura*.5,0),"s":Vector3(.22,altura,planta_util.y)},
		{"p":Vector3(x,altura*.5,0),"s":Vector3(.22,altura,planta_util.y)},
		{"p":Vector3(0,altura*.5,-z),"s":Vector3(planta_util.x,altura,.22)},
		{"p":Vector3((-x-hueco)*.5,altura*.5,z),"s":Vector3(x-hueco,altura,.22)},
		{"p":Vector3((x+hueco)*.5,altura*.5,z),"s":Vector3(x-hueco,altura,.22)},
		{"p":Vector3(0,(alto_acceso+altura)*.5,z),"s":Vector3(ancho_acceso,altura-alto_acceso,.22)}]
	for m: Dictionary in muros:
		var p: Vector3=m.p+Vector3.UP*suelo
		total.bloque(p,m.s,material_paredes if material_paredes else clara)
		var cuerpo:=StaticBody3D.new();var forma:=CollisionShape3D.new();var caja:=BoxShape3D.new();caja.size=m.s
		forma.shape=caja;cuerpo.position=p;cuerpo.add_child(forma);add_child(cuerpo)
		if m.s.y>1:
			var corto: Vector3=m.s;corto.y=.9
			bajos.bloque(Vector3(p.x,suelo+.45,p.z),corto,material_paredes if material_paredes else clara)
			bajos.bloque(Vector3(p.x,suelo+.93,p.z),Vector3(corto.x+.05,.08,corto.z+.05),material_paredes if material_paredes else madera)
	for xx in [-x,x]:
		for zz in [-z,z]:total.bloque(Vector3(xx,suelo+altura*.5,zz),Vector3(.22,altura,.22),material_paredes if material_paredes else madera)
	total.terminar(completos,"ParedesDeBambu");bajos.terminar(recortados,"EntramadoInterior")
	# Tablones definidos con variación suave; evita estirar una textura de piedra por toda la sala.
	var tablas: Array[StandardMaterial3D]=[]
	for color: Color in [Color("9c865f"),Color("a48f68"),Color("96815d")]:
		var tabla:=StandardMaterial3D.new();tabla.albedo_color=color;tabla.roughness=.93;tablas.append(tabla)
	var cantidad:=ceili((planta_util.y-.2)/.28)
	for i in cantidad:
		var z_tabla:=-z+.1+(i+.5)*(planta_util.y-.2)/cantidad
		muebles.bloque(Vector3(0,suelo+.015,z_tabla),Vector3(planta_util.x-.2,.03,(planta_util.y-.2)/cantidad-.012),tablas[i%3])
	# Muebles laterales dejan libre el recorrido desde la puerta y las posiciones de los NPC.
	var lateral:=x-1.1
	muebles.bloque(Vector3(-lateral,suelo+.82,-z+1),Vector3(1.4,.12,1.3),madera)
	for dx in [-.5,.5]:muebles.bloque(Vector3(-lateral+dx,suelo+.4,-z+1),Vector3(.09,.8,1.05),madera)
	if civico:
		muebles.bloque(Vector3(2.7,suelo+.98,0),Vector3(2.8,.14,1.4),madera)
		for dx in [-1,1]:
			for dz in [-.48,.48]:muebles.bloque(Vector3(2.7+dx,suelo+.47,dz),Vector3(.12,.94,.12),madera)
		var papel:=StandardMaterial3D.new();papel.albedo_color=Color("e2d4aa");papel.roughness=.96
		muebles.bloque(Vector3(2.7,suelo+1.065,0),Vector3(1.4,.025,1.0),papel)
		for zz in [-.42,.42]:
			var rollo:=CylinderMesh.new();rollo.top_radius=.065;rollo.bottom_radius=.065;rollo.height=1.5
			muebles.agregar(rollo,Transform3D(Basis(Vector3.FORWARD,PI/2),Vector3(2.7,suelo+1.12,zz)),papel)
		muebles.bloque(Vector3(-lateral,suelo+.91,-z+1),Vector3(.95,.025,.85),clara)
		for y in [.6,1.3,2.0]:muebles.bloque(Vector3(lateral,suelo+y,-z+.35),Vector3(1.6,.1,.5),madera)
		for i in 6:muebles.bloque(Vector3(lateral-.6+i*.24,suelo+1.48,-z+.35),Vector3(.16,.3,.3),clara if i%2 else piedra)
	else:
		muebles.bloque(Vector3(lateral,suelo+.35,-z+1.2),Vector3(1.1,.5,1.9),madera)
		muebles.bloque(Vector3(lateral,suelo+.67,-z+1.2),Vector3(1.04,.15,1.8),clara)
	muebles.terminar(sala,"MobiliarioCostero")
	mostrar(false)
func mostrar(valor: bool) -> void:
	dentro=valor;completos.visible=not valor;recortados.visible=valor;sala.visible=valor
	if is_instance_valid(modelo):modelo.visible=not valor
func contiene(p: Vector3) -> bool:
	var q:=to_local(p)
	return absf(q.x)<planta_util.x*.5-.1 and absf(q.z)<planta_util.y*.5-.1 and q.y>suelo-.5 and q.y<suelo+altura+1
func _physics_process(_delta: float) -> void:
	if not seguir_jugador:return
	if not is_instance_valid(_jugador):_jugador=get_tree().get_first_node_in_group("protagonista") as Node3D
	if _jugador==null:return
	var ahora:=contiene(_jugador.global_position)
	if ahora==dentro:return
	mostrar(ahora)
	if ahora:_jugador.get_node("Camara").entrar_en_edificio(self,11,-35)
	else:_jugador.get_node("Camara").salir_de_edificio(self)
func _exit_tree() -> void:
	if is_instance_valid(_jugador):_jugador.get_node("Camara").salir_de_edificio(self)
