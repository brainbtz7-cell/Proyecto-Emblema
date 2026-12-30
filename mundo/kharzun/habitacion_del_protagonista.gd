extends RefCounted
## Habitación inicial inundada, asociada a la posada existente de Kharzun.
const OBRA=preload("res://mundo/kharzun/construccion_kharzun.gd")
const RECIBIDOS := preload("res://mundo/kharzun/recursos_recibidos.gd")
const TALLER=preload("res://mundo/mallas_de_entorno.gd")
static func construir(ciudad: Node3D,m: Dictionary) -> Node3D:
	var sala:=Node3D.new();sala.name="HabitacionDelProtagonista";sala.position=Vector3(0,-50,0);ciudad.add_child(sala)
	OBRA.bloque(sala,"Piso",Vector3(0,-.2,0),Vector3(14,.4,12),m.clara)
	for lado in [-1.0,1.0]:
		OBRA.bloque(sala,"MuroLateral",Vector3(lado*7,3.5,0),Vector3(.5,7,12),m.arcilla).get_child(0).collision_layer=129
		OBRA.bloque(sala,"MuroDeAcceso",Vector3(lado*4.3,3.5,6),Vector3(5.4,7,.5),m.arcilla).get_child(0).collision_layer=129
		OBRA.bloque(sala,"Jamba",Vector3(lado*1.85,2.2,5.8),Vector3(.5,4.4,.65),m.piedra)
	OBRA.bloque(sala,"Dintel",Vector3(0,5.5,6),Vector3(3.2,3,.5),m.piedra).get_child(0).collision_layer=129
	OBRA.bloque(sala,"Puerta",Vector3(0,1.9,6.15),Vector3(3.2,3.8,.16),m.oscura).get_child(0).collision_layer=129
	OBRA.bloque(sala,"MuroDeCabecera",Vector3(0,3.5,-6),Vector3(14,7,.5),m.arcilla).get_child(0).collision_layer=129
	OBRA.bloque(sala,"Techo",Vector3(0,7.1,0),Vector3(14,.4,12),m.piedra).get_child(0).collision_layer=129
	var cama := RECIBIDOS.colocar("cama", sala, "CamaRecibida", Vector3(-4.3,0,-1), Vector3(2.5,1.5,4.1), 0.0, true)
	if cama == null:
		OBRA.bloque(sala,"LechoDePiedra",Vector3(-4.3,.45,-1),Vector3(2.5,.9,4.4),m.piedra)
		OBRA.bloque(sala,"Esterilla",Vector3(-4.3,.94,-1),Vector3(2.35,.08,4.15),m.oscura,false)
		_vestir_lecho(sala,m)
	var mesa := RECIBIDOS.colocar("mesa_habitacion", sala, "MesaRecibida", Vector3(4.4,0,-3.3), Vector3(2.1,1.3,1.35), 0.0, true)
	if mesa == null:
		OBRA.bloque(sala,"Mesa",Vector3(4.4,.7,-3.3),Vector3(2,1.4,1.25),m.oscura)
		_detalle_de_la_mesa(sala,m)
	var silla := RECIBIDOS.colocar("silla", sala, "SillaRecibida", Vector3(4.4,0,-1.85), Vector3(1.25,1.8,1.0), PI, true)
	if silla == null:
		OBRA.bloque(sala,"Banco",Vector3(4.4,.5,-1.7),Vector3(1.7,1,.65),m.piedra)
	OBRA.bloque(sala,"Nicho",Vector3(2,3.5,-5.73),Vector3(2.4,2.5,.08),m.oscura,false)
	for x in [1.2,2,2.8]:OBRA.bloque(sala,"Celosia",Vector3(x,3.5,-5.65),Vector3(.1,2.5,.12),m.piedra,false)
	var luz:=OmniLight3D.new();luz.name="ClaridadFiltrada";luz.position=Vector3(0,5,0);luz.omni_range=16;luz.light_energy=1.1;luz.light_color=Color("cbb38b");sala.add_child(luz)
	return sala

static func _vestir_lecho(sala: Node3D,m: Dictionary) -> void:
	var tejido:=StandardMaterial3D.new()
	tejido.albedo_color=Color("715947")
	tejido.roughness=.94
	var costura:=StandardMaterial3D.new()
	costura.albedo_color=Color("aa9874")
	costura.roughness=1
	var lote:=TALLER.new()
	lote.bloque(Vector3(-4.3,1.005,-.67),Vector3(2.3,.08,3.05),tejido)
	lote.bloque(Vector3(-3.13,.87,-.55),Vector3(.075,.29,2.8),tejido)
	for z: float in [-1.95,.78]:
		lote.bloque(Vector3(-4.3,1.052,z),Vector3(2.31,.02,.10),costura)
	for lado: float in [-1,1]:
		lote.bloque(Vector3(-4.3+lado*1.18,.99,-.65),Vector3(.05,.05,3.15),costura)
	var almohada:=SphereMesh.new()
	almohada.radial_segments=16
	almohada.rings=6
	lote.agregar(almohada,Transform3D(Basis.from_scale(Vector3(1.75,.23,.65)),Vector3(-4.3,1.05,-2.63)),m.clara)
	lote.bloque(Vector3(-4.3,1.08,-3.08),Vector3(2.4,.46,.26),m.piedra)
	lote.terminar(sala,"TextilesDelLecho")

static func _detalle_de_la_mesa(sala: Node3D,m: Dictionary) -> void:
	var lote:=TALLER.new()
	lote.bloque(Vector3(4.4,1.45,-3.3),Vector3(2.08,.13,1.33),m.piedra)
	for x: float in [3.6,5.2]:
		lote.bloque(Vector3(x,.67,-2.66),Vector3(.16,1.32,.14),m.clara)
	var jarra:=CylinderMesh.new()
	jarra.top_radius=.11
	jarra.bottom_radius=.21
	jarra.height=.39
	jarra.radial_segments=12
	lote.agregar(jarra,Transform3D(Basis.IDENTITY,Vector3(4.9,1.72,-3.42)),m.arcilla)
	var cuello:=TorusMesh.new()
	cuello.inner_radius=.07
	cuello.outer_radius=.12
	cuello.rings=12
	cuello.ring_segments=5
	lote.agregar(cuello,Transform3D(Basis.IDENTITY,Vector3(4.9,1.92,-3.42)),m.clara)
	lote.bloque(Vector3(4.13,1.55,-3.32),Vector3(.52,.07,.48),m.clara)
	lote.terminar(sala,"AjuarDeLaHabitacion")
