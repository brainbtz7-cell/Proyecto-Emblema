extends RefCounted
## Fondo original sin NPC, premios o interacciones: el camino sigue al otro lado del acceso.
const BIBLIOTECA := "res://mundo/junco_muestra/modelos/"
static func _prop(grupo: Node3D,nombre: String,p: Vector2,terreno: Terreno,escala: float,giro: float) -> void:
	var altura := terreno.altura_en(p.x,p.y)
	var modelo: Node3D
	if nombre == "ArbolCostero":
		modelo = preload("res://mundo/costa/palmeras_de_playa.gd").crear(roundi(giro * 5.0), escala, false)
	elif nombre == "Roca":
		modelo = preload("res://mundo/costa/catalogo_rocas_recibidas.gd").crear(Vector3(2.2, .9, 2.2) * escala, roundi(giro * 5.0) % 2, false)
	else:
		modelo = (load(BIBLIOTECA+nombre+".glb") as PackedScene).instantiate() as Node3D
		modelo.scale = Vector3.ONE * escala
	grupo.add_child(modelo)
	modelo.global_position = Vector3(p.x,altura-.03,p.y)
	modelo.rotation.y = giro
static func _grupo(padre: Node3D,nombre: String) -> Node3D:
	var grupo := Node3D.new()
	grupo.name = nombre
	padre.add_child(grupo)
	return grupo
static func ambientar_junco(pueblo: Node3D,terreno: Terreno) -> void:
	var bajios := _grupo(pueblo,"VistaDeBajios")
	var ribera := _grupo(pueblo,"RiberaOpuesta")
	var azar := RandomNumberGenerator.new()
	azar.seed = 412207
	# Espera el acabado de los modelos del continente antes de copiar su decoración real.
	for i in 8:await pueblo.get_tree().physics_frame
	preload("res://mundo/pueblos/vista_de_bajios.gd").crear(bajios,terreno,pueblo.get_parent())
	for i in 18:
		var p := Vector2(azar.randf_range(223,252),azar.randf_range(728,1072))
		_prop(ribera,"ArbolCostero",p,terreno,azar.randf_range(1.4,2.0),azar.randf()*TAU)
	for i in 85:
		var p := Vector2(azar.randf_range(216,235),azar.randf_range(704,1096))
		_prop(ribera,"Juncal" if i%3 else "Roca",p,terreno,azar.randf_range(.8,1.6),azar.randf()*TAU)
static func ambientar_albor(pueblo: Node3D,terreno: Terreno) -> void:
	var fondo := _grupo(pueblo,"ContinuidadDelSenderoYRibera")
	var azar := RandomNumberGenerator.new()
	azar.seed = 412208
	var trazado := preload("res://mundo/salbruma/trazado_salbruma.gd")
	for i in 180:
		var p := Vector2(azar.randf_range(-105,99),azar.randf_range(-186,-75))
		if Rect2(-48,-170,88,55).has_point(p):continue
		var q: Vector3=pueblo.distribucion.invertir(Vector3(p.x,0,p.y))
		if absf(q.x+11)<5.5 and q.z< -156 and q.z> -195:continue
		if trazado.distancia_a_camino(p)<5:continue
		var mundial := p+Vector2(0,1500)
		var altura := terreno.altura_en(mundial.x,mundial.y)
		if altura<.15:continue
		var nombre := "ArbolCostero" if i%12==0 else ("Juncal" if i%3 else "Roca")
		_prop(fondo,nombre,mundial,terreno,azar.randf_range(.8,1.4),azar.randf()*TAU)
