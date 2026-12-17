extends SceneTree
var total:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func comprobar(valor: bool,texto: String) -> void:
	total+=1
	if not valor:fallos+=1
	print("DETALLE_VISUAL ",texto," = ",valor)
func actor(p: Vector3,mundo: Node3D) -> CharacterBody3D:
	var a:=CharacterBody3D.new()
	a.collision_layer=0
	a.position=p
	var figura:=Node3D.new();figura.name="Modelo";a.add_child(figura)
	mundo.add_child(a)
	return a
func correr() -> void:
	root.get_node("Guardado").automatico=false
	var mundo:=Node3D.new();root.add_child(mundo)
	var cuerpo:=StaticBody3D.new();mundo.add_child(cuerpo)
	var caja:=BoxShape3D.new();caja.size=Vector3(40,.2,40)
	var forma:=CollisionShape3D.new();forma.shape=caja;forma.position.y=-.1;cuerpo.add_child(forma)
	var jugador:=actor(Vector3.ZERO,mundo)
	var persona:=actor(Vector3(0,0,2.1),mundo)
	var lobo:=actor(Vector3(0,0,1.65),mundo)
	lobo.add_to_group("acompanantes_domador")
	var seguir: RefCounted=load("res://personajes/seguimiento_de_personaje.gd").new()
	seguir.activo=true;seguir.ultima=jugador.global_position
	root.get_node("Interfaz").establecer_en_menu_principal(false)
	await physics_frame;await physics_frame
	for i in 120:
		seguir.avanzar(persona,jugador,1.0/60)
		await physics_frame
	comprobar(persona.position.distance_to(lobo.position)>.92,"los compañeros recuperan espacio personal")
	var reposo:=persona.position
	for i in 120:
		seguir.avanzar(persona,jugador,1.0/60)
		await physics_frame
	comprobar(persona.position.distance_to(reposo)<.01 and not seguir.andando,"separarse no reinicia la persecución ni provoca oscilación")
	var catalogo:=preload("res://mundo/albor/modelos/catalogo_meshy.gd")
	for id: String in ["fachada_civica","vivienda_pescadores","cobertizo_trabajo"]:
		var modelo: Node3D=catalogo.crear(id)
		var respaldo:=modelo.find_children("RespaldoDePaja*","MeshInstance3D",true,false)
		comprobar(not respaldo.is_empty(),"cubierta inferior encontrada: "+id)
		for m: MeshInstance3D in respaldo:comprobar(m.material_override is StandardMaterial3D and m.material_override.albedo_texture!=null,"respaldo con textura y material de paja: "+id)
		modelo.free()
	var bardo: Node3D=load("res://personajes/modelos/profeta_y_bardo/bardo.tscn").instantiate();mundo.add_child(bardo)
	await process_frame
	bardo._process(0)
	comprobar((bardo.enlace_instrumento.get_child(0) as Node3D).position.length()>.1,"transporte del laúd acercado al cuerpo")
	bardo.interpretacion_musical=true;bardo._process(.05)
	comprobar((bardo.enlace_instrumento.get_child(0) as Node3D).position.is_zero_approx(),"montaje musical sin desplazamiento adicional")
	print("DETALLES_VISUALES_ALBOR_FINAL controles=",total," fallos=",fallos)
	quit(1 if fallos else 0)
