extends Node3D
## El patio cívico conserva su acceso y recibe el exterior de paja aprobado.
var intriga: Node3D
var distribucion: Resource
var terreno: Terreno
var techo: Node3D
var interior: Node3D
var medio := Vector2.ZERO
var _jugador: Node3D
var _dentro := false

func _ready() -> void:
	medio = intriga.MEDIO_PATIO*distribucion.separacion
	var centro: Vector2 = intriga.patio
	var cima := -INF
	for x: float in [-intriga.MEDIO_PATIO.x,intriga.MEDIO_PATIO.x]:
		for z: float in [-intriga.MEDIO_PATIO.y,intriga.MEDIO_PATIO.y]:
			cima = maxf(cima,terreno.altura_en(centro.x+x,centro.y+z)+intriga.ALTO_DEL_MURO)
	position = distribucion.distribuir(Vector3(centro.x,cima-3.465,centro.y))
	var suelo: float=cima-intriga.ALTO_DEL_MURO+distribucion.elevacion_civica-position.y
	techo = preload("res://mundo/albor/modelos/catalogo_meshy.gd").edificio("fachada_civica",Vector2(medio.y*2,medio.x*2),6.2,suelo,3.0)
	techo.name = "ExteriorCivicoMeshy"
	techo.rotation.y=PI/2
	add_child(techo)
	_pavimento(cima-intriga.ALTO_DEL_MURO+distribucion.elevacion_civica)
	interior=preload("res://mundo/albor/interior_habitable.gd").new()
	interior.name="InteriorCivicoActualizado"
	interior.planta=Vector2(medio.y*2,medio.x*2)
	interior.rotation.y=PI/2
	interior.suelo=suelo;interior.altura=2.75;interior.alto_acceso=2.65
	interior.ancho_acceso=intriga.ANCHO_DEL_PORTON*distribucion.separacion.y
	interior.civico=true;interior.seguir_jugador=false;interior.modelo=techo
	interior.material_paredes=preload("res://mundo/albor/revoque_marfil.tres")
	add_child(interior)
	add_to_group("interiores")
	_muros_interiores(false)

func _muros_interiores(activos: bool) -> void:
	for cuerpo: Node in intriga.get_children():
		if not str(cuerpo.name).begins_with("Muro"):continue
		for vista: MeshInstance3D in cuerpo.find_children("*","MeshInstance3D",true,false):vista.visible=false
	for ruta: String in ["PavimentoCivico","RampaDelPorton"]:
		for vista: MeshInstance3D in get_node(ruta).find_children("*","MeshInstance3D",true,false):vista.visible=activos if ruta=="RampaDelPorton" else false
	if interior:interior.mostrar(activos)

func _pavimento(cota: float) -> void:
	var base:=StaticBody3D.new()
	base.name="PavimentoCivico"
	var bajo:=INF
	for x: float in [-intriga.MEDIO_PATIO.x,intriga.MEDIO_PATIO.x]:
		for z: float in [-intriga.MEDIO_PATIO.y,intriga.MEDIO_PATIO.y]:bajo=minf(bajo,terreno.altura_en(intriga.patio.x+x,intriga.patio.y+z))
	var espesor:=maxf(.2,cota-bajo+.1)
	base.position.y=cota-position.y-espesor*.5
	var forma:=CollisionShape3D.new()
	var caja:=BoxShape3D.new()
	caja.size=Vector3(medio.x*2-.3,espesor,medio.y*2-.3)
	forma.shape=caja
	base.add_child(forma)
	var malla:=MeshInstance3D.new()
	var bloque:=BoxMesh.new()
	bloque.size=caja.size
	malla.mesh=bloque
	var piedra:=StandardMaterial3D.new()
	piedra.albedo_color=Color("b6aa8a")
	piedra.albedo_texture=preload("res://mundo/junco_muestra/texturas/piedra_color.png")
	piedra.uv1_triplanar=true
	piedra.roughness=.93
	malla.material_override=piedra
	base.add_child(malla)
	add_child(base)
	var rampa:=StaticBody3D.new()
	rampa.name="RampaDelPorton"
	var solido:=ConvexPolygonShape3D.new()
	var puntos:=PackedVector3Array()
	for z in [-1.8,1.8]:
		for x in [medio.x-.5,medio.x+3.0]:
			var nativo: Vector3=distribucion.invertir(position+Vector3(x,0,z))
			var alto: float=(cota if x<medio.x else terreno.altura_en(nativo.x,nativo.z)+.01)-position.y
			puntos.append(Vector3(x,alto,z))
			puntos.append(Vector3(x,alto-.16,z))
	solido.points=puntos
	var colision:=CollisionShape3D.new()
	colision.shape=solido
	rampa.add_child(colision)
	var visual:=MeshInstance3D.new()
	var superficie:=SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	for indice in [0,4,2,2,4,6]:superficie.add_vertex(puntos[indice])
	superficie.generate_normals()
	visual.mesh=superficie.commit()
	visual.material_override=piedra
	rampa.add_child(visual)
	add_child(rampa)

func contiene(p: Vector3) -> bool:
	var q := to_local(p)
	return absf(q.x)<medio.x-.4 and absf(q.z)<medio.y-.4 and absf(q.y)<8

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_jugador):_jugador = get_tree().get_first_node_in_group("protagonista") as Node3D
	if _jugador==null:return
	var dentro := contiene(_jugador.global_position)
	if dentro==_dentro:return
	_dentro = dentro
	techo.visible = not dentro
	_muros_interiores(dentro)
	if dentro:_jugador.get_node("Camara").entrar_en_edificio(self,13.0,-35.0)
	else:_jugador.get_node("Camara").salir_de_edificio(self)

func _exit_tree() -> void:
	if is_instance_valid(_jugador):_jugador.get_node("Camara").salir_de_edificio(self)
