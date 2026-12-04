@tool
extends StaticBody3D
## Casco abierto y bancos sólidos del modelo original: se puede saltar dentro sin llenar su hueco.
## Punto seguro dentro del casco, separado del mástil y los bancos.
@export var posicion_de_embarque := Vector3(-1.1,.65,0)
func _ready() -> void:
	var modelo := (preload("res://mundo/junco_muestra/modelos/BarcaCostera.glb") as PackedScene).instantiate() as Node3D
	modelo.name = "CascoVisual"
	add_child(modelo)
	var contorno: Array[Vector2] = [Vector2(-2.65,-.18),Vector2(-1.8,-.7),Vector2(1.8,-.7),Vector2(2.65,-.18),Vector2(2.65,.18),Vector2(1.8,.7),Vector2(-1.8,.7),Vector2(-2.65,.18)]
	var puntos := PackedVector3Array()
	for h in [.08,.18]:
		for p in contorno:puntos.append(Vector3(p.x,h,p.y))
	var forma := CollisionShape3D.new()
	forma.name = "FondoDelCasco"
	var fondo := ConvexPolygonShape3D.new()
	fondo.points = puntos
	forma.shape = fondo
	add_child(forma)
	# Una cubierta baja visible coincide con el apoyo físico entre los bancos.
	var taller := preload("res://mundo/mallas_de_entorno.gd").new()
	var madera := StandardMaterial3D.new()
	madera.albedo_color = Color("8e744e")
	madera.albedo_texture = preload("res://mundo/junco_muestra/texturas/madera_color.png")
	madera.uv1_triplanar = true
	madera.roughness = .9
	var vertices := PackedVector3Array()
	for i in range(1,contorno.size()-1):
		for j in [0,i,i+1]:vertices.append(Vector3(contorno[j].x,.185,contorno[j].y))
	var indices := PackedInt32Array()
	for i in vertices.size():indices.append(i)
	taller.superficie(vertices,indices,madera)
	taller.terminar(self,"TablonesDelFondo")
	for i in contorno.size():
		var a := contorno[i]
		var b := contorno[(i+1)%contorno.size()]
		var centro := (a+b)*.5
		_caja("Borda",Vector3(centro.x,.55,centro.y),Vector3(a.distance_to(b)+.06,.74,.12),-atan2(b.y-a.y,b.x-a.x))
	for x in [-1.6,-.7,.3,1.25]:_caja("Banco",Vector3(x,.57,0),Vector3(.28,.09,1.55))
	_caja("Mastil",Vector3(0,1.6,0),Vector3(.09,3,.09))
func _caja(nombre: String,p: Vector3,tamano: Vector3,giro := 0.0) -> void:
	var forma := CollisionShape3D.new()
	forma.name = nombre
	forma.position = p
	forma.rotation.y = giro
	var caja := BoxShape3D.new()
	caja.size = tamano
	forma.shape = caja
	add_child(forma,true)
func punto_de_embarque() -> Vector3:return to_global(posicion_de_embarque)
func permite_embarcar(jugador: CharacterBody3D) -> bool:
	if not jugador.is_on_floor():return false
	var p := to_local(jugador.global_position)
	if absf(p.x)>2.45 or absf(p.z)>.62 or p.y<.12 or p.y>.72:return false
	for i in jugador.get_slide_collision_count():
		if jugador.get_slide_collision(i).get_collider()==self:return true
	return false
