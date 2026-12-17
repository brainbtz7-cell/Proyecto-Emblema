extends SceneTree
var total:=0
var fallos:=0
var minimo:=INF
var cruces:=0
var traslados:=0
var espacio: Script
func _initialize() -> void:correr.call_deferred()
func verificar(v: bool,texto: String) -> void:
	total+=1
	if not v:fallos+=1
	print("CRUCES_CUBIERTAS ",texto," = ",v)
func actor(p: Vector3,mundo: Node3D) -> CharacterBody3D:
	var a:=CharacterBody3D.new();a.collision_layer=0;a.position=p
	var modelo:=Node3D.new();modelo.name="Modelo";a.add_child(modelo);mundo.add_child(a)
	return a
func correr() -> void:
	root.get_node("Guardado").automatico=false
	root.get_node("Interfaz").establecer_en_menu_principal(false)
	espacio=load("res://personajes/espacio_de_acompanantes.gd")
	var mundo:=Node3D.new();root.add_child(mundo)
	var piso:=StaticBody3D.new();mundo.add_child(piso)
	var forma:=CollisionShape3D.new();var caja:=BoxShape3D.new();caja.size=Vector3(100,.2,100);forma.shape=caja;forma.position.y=-.1;piso.add_child(forma)
	var jugador:=actor(Vector3.ZERO,mundo)
	var lobo:=actor(Vector3(-1,0,1),mundo);lobo.add_to_group("acompanantes_domador")
	var a:=actor(Vector3(1,0,2.6),mundo)
	var b:=actor(Vector3(-1,0,4),mundo)
	var sa: RefCounted=load("res://personajes/seguimiento_de_personaje.gd").new()
	var sb: RefCounted=load("res://personajes/seguimiento_de_personaje.gd").new();sb.retiro=Vector3(1.4,0,1.7)
	a.add_to_group("seguidores_visibles");b.add_to_group("seguidores_visibles")
	sa.activo=true;sa.ultima=jugador.position
	sb.activo=true;sb.ultima=jugador.position
	await physics_frame;await physics_frame
	for destino: Vector3 in [Vector3(12,0,0),Vector3(12,0,-10),Vector3(-8,0,-10),Vector3(-8,0,0)]:
		for cuadro in 500:
			var hacia:=destino-jugador.position;hacia.y=0
			if hacia.length()<.15:break
			jugador.velocity=hacia.normalized()*3
			jugador.move_and_slide()
			var antes:=lobo.position
			var d:=jugador.position-lobo.position;d.y=0
			var v: Vector3=espacio.guiar(lobo,d.normalized()*minf(6,maxf(0,d.length()-1.65)*5),1.0/60)
			lobo.position+=v/60
			espacio.registrar(lobo,antes,1.0/60)
			var previo_a:=a.position;var previo_b:=b.position
			sa.avanzar(a,jugador,1.0/60);sb.avanzar(b,jugador,1.0/60)
			if a.position.distance_to(previo_a)>1 or b.position.distance_to(previo_b)>1:traslados+=1
			for pareja: Array in [[a,lobo],[b,lobo],[a,b]]:
				var distancia: float=Vector2(pareja[0].position.x-pareja[1].position.x,pareja[0].position.z-pareja[1].position.z).length()
				var limite: float=espacio.radio(pareja[0])+espacio.radio(pareja[1])
				minimo=minf(minimo,distancia-limite)
				if distancia<limite-.02:cruces+=1
			await physics_frame
		verificar(a.position.distance_to(jugador.position)<7 and b.position.distance_to(jugador.position)<9,"el grupo mantiene el recorrido hasta "+str(destino))
	jugador.velocity=Vector3.ZERO;jugador.move_and_slide()
	verificar(traslados==0,"el recorrido se completa sin reunir a nadie por teletransporte")
	verificar(cruces==0,"sin penetraciones de los radios visuales durante rectas, giros y regreso")
	print("CRUCES_MARGEN_MINIMO ",minimo," cuadros_con_cruce=",cruces)
	var catalogo: Script=load("res://mundo/albor/modelos/catalogo_meshy.gd")
	for id: String in ["fachada_civica","vivienda_pescadores","cobertizo_trabajo"]:
		var modelo: Node3D=catalogo.crear(id)
		for pieza: MeshInstance3D in modelo.find_children("RespaldoDePaja*","MeshInstance3D",true,false):
			var datos:=pieza.mesh.surface_get_arrays(0)
			var vertices: PackedVector3Array=datos[Mesh.ARRAY_VERTEX]
			var planos:=PackedVector2Array();var area:=0.0
			for p: Vector3 in vertices:planos.append(Vector2(p.x,p.z))
			var contorno:=Geometry2D.convex_hull(planos)
			var hull:=0.0
			for i in contorno.size()-1:hull+=contorno[i].cross(contorno[i+1])*.5
			var indices: PackedInt32Array=datos[Mesh.ARRAY_INDEX]
			for i in range(0,indices.size(),3):area+=absf((planos[indices[i+1]]-planos[indices[i]]).cross(planos[indices[i+2]]-planos[indices[i]]))*.5
			verificar(area>absf(hull)*.65 and area<=absf(hull)+.02,"cubierta continua sin expandirse fuera del contorno: "+id)
		modelo.free()
	var plano_prueba:=PackedVector2Array()
	for i in 13:
		for j in 13:
			var p:=Vector2(i,j)*.25
			if p.x>2 and p.y>2:continue
			if p.x>.5 and p.x<1.5 and p.y>.5 and p.y<1.5:continue
			plano_prueba.append(p)
	var caras_prueba: Array[Vector3i]=catalogo._caras_del_respaldo(plano_prueba)
	var centro_cerrado:=false;var esquina_abierta:=true
	for cara: Vector3i in caras_prueba:
		var triangulo:=PackedVector2Array([plano_prueba[cara.x],plano_prueba[cara.y],plano_prueba[cara.z]])
		if Geometry2D.is_point_in_polygon(Vector2(1.01,1.03),triangulo):centro_cerrado=true
		if Geometry2D.is_point_in_polygon(Vector2(2.7,2.7),triangulo):esquina_abierta=false
	verificar(centro_cerrado,"se cierra un hueco interior grande de la cubierta")
	verificar(esquina_abierta,"se conserva el recorte exterior, sin añadir una esquina de techo")
	print("CRUCES_CUBIERTAS_FINAL controles=",total," fallos=",fallos)
	quit(fallos)
