extends RefCounted
## Habitación inicial inundada, asociada a la posada existente de Kharzun.
const OBRA=preload("res://mundo/kharzun/construccion_kharzun.gd")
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
	OBRA.bloque(sala,"LechoDePiedra",Vector3(-4.3,.45,-1),Vector3(2.5,.9,4.4),m.piedra)
	OBRA.bloque(sala,"Esterilla",Vector3(-4.3,.94,-1),Vector3(2.35,.08,4.15),m.oscura,false)
	OBRA.bloque(sala,"ApoyoDeCabeza",Vector3(-4.3,1.08,-2.65),Vector3(1.9,.22,.65),m.clara,false)
	OBRA.bloque(sala,"Mesa",Vector3(4.4,.7,-3.3),Vector3(2,1.4,1.25),m.oscura)
	OBRA.bloque(sala,"Banco",Vector3(4.4,.5,-1.7),Vector3(1.7,1,.65),m.piedra)
	OBRA.bloque(sala,"Nicho",Vector3(2,3.5,-5.73),Vector3(2.4,2.5,.08),m.oscura,false)
	for x in [1.2,2,2.8]:OBRA.bloque(sala,"Celosia",Vector3(x,3.5,-5.65),Vector3(.1,2.5,.12),m.piedra,false)
	var luz:=OmniLight3D.new();luz.name="ClaridadFiltrada";luz.position=Vector3(0,5,0);luz.omni_range=16;luz.light_energy=1.1;luz.light_color=Color("cbb38b");sala.add_child(luz)
	return sala
