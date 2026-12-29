extends Node3D
## Relieve y escenografía propios: no modifica los materiales ni la cámara de la costa.
const RELIEVE := preload("res://mundo/cumbre/terreno_de_cumbre.gd")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
const ROCA := preload("res://mundo/junco_muestra/modelos/Roca.glb")
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
## El tramo previo sube por tres pasos asistidos; la meseta aloja el encuentro y la Tableta.
@export var ascenso := false
var terreno: Terreno
var puentes: Array[Node3D] = []
var consultas: Array[Interactuable] = []
var tableta: MeshInstance3D
var luz_tableta: OmniLight3D
signal preparar_paso(indice: int)
var _ultimo_apoyo := Vector3(-29,2,0)
signal leer_tableta

func contiene(punto: Vector3) -> bool:
	var p := to_local(punto)
	return absf(p.x)<50 and absf(p.z)<50

func _ready() -> void:
	add_to_group("regiones_de_ambiente")
	if ascenso:add_to_group("persistentes")
	set_meta("nombre_escenario","Ascenso a la Cumbre" if ascenso else "Cumbre · La Tableta")
	set_meta("sentido_del_recorrido",1)
	set_meta("etapa_final",not ascenso)
	set_meta("color_plano",Color("87918f"))
	terreno=RELIEVE.new()
	terreno.name="Terreno"
	terreno.set("ascenso",ascenso)
	terreno.tamano=100
	terreno.celdas=200
	var material := StandardMaterial3D.new()
	material.albedo_color=Color("92988e")
	material.roughness=1
	terreno.material=material
	add_child(terreno)
	preload("res://mundo/perfil_visual_regional.gd").registrar.call_deferred(self,contiene,preload("res://mundo/junco/ambiente_junco.tres"),100)
	var taller := TALLER.new()
	var m := PIEZAS.materiales(Color("92988e"),Color("695944"))
	for lado in [-1,1]:
		for i in 11:
			var x := -34+i*6.8
			var y: float=terreno.call("altura_del_camino",x)
			var roca := Vector3(x,y+2.0,lado*(10.2+sin(i*1.7)))
			_bloque(taller,roca,Vector3(7.5,5+i%3,3.8),m.piedra)
			if i%2==0:_bloque(taller,roca+Vector3(1,2.2,.3),Vector3(4,1.4,3.6),m.crema)
	# El cierre técnico sigue las rocas, por encima del salto; nunca cruza el sendero.
	for lado in [-1,1]:PIEZAS.colision(self,"ResguardoDelRisco",Vector3(0,16,lado*12),Vector3(94,40,1))
	if ascenso:_crear_pasos(taller,m)
	else:_crear_meseta(taller,m)
	taller.terminar(self,"RiscoYAnclajes")

func _bloque(_taller: RefCounted,p: Vector3,tamano: Vector3,_mat: Material) -> void:
	var vista := ROCA.instantiate() as Node3D
	vista.name="Risco"
	vista.position=p-Vector3.UP*(tamano.y*.5-tamano.y*.23)
	vista.scale=Vector3(tamano.x*.52,tamano.y/ .85,tamano.z*.52)
	vista.rotation.y=sin(p.x*1.7)*.25
	add_child(vista)
	PIEZAS.colision(self,"Roca",p,tamano*.8)

func _crear_pasos(taller: RefCounted,m: Dictionary) -> void:
	var plano: Array[Dictionary]=[]
	for i in 3:
		var x: float=RELIEVE.CORTES[i]
		var h: float=terreno.call("altura_del_camino",x)
		for extremo in [-1,1]:
			var y: float=terreno.call("altura_del_camino",x+extremo*4.1)
			for lado in [-1,1]:
				taller.viga(Vector3(x+extremo*4.1,y,lado*2),Vector3(x+extremo*4.1,y+1.8,lado*2),.2,m.madera)
				taller.bloque(Vector3(x+extremo*4.1,y+.12,0),Vector3(.5,.18,3.9),m.oscura)
		var puente := Node3D.new()
		puente.name="PasoDeCuerda%d"%(i+1)
		puente.position=Vector3(x,h,0)
		add_child(puente)
		var piezas := TALLER.new()
		for j in 26:
			var dx := -4.3+j*.344
			var dy: float=dx*14.0/62
			piezas.bloque(Vector3(dx,dy,0),Vector3(.30,.12,3.5),m.madera)
		for lado in [-1,1]:
			for altura in [.45,1.4]:piezas.viga(Vector3(-4.4,-4.4*14/62+altura,lado*1.9),Vector3(4.4,4.4*14/62+altura,lado*1.9),.075,m.crema)
		piezas.terminar(puente,"Pasarela")
		var cuerpo := StaticBody3D.new()
		cuerpo.name="Piso"
		var forma := CollisionShape3D.new()
		var caja := BoxShape3D.new()
		caja.size=Vector3(9,.18,3.6)
		forma.shape=caja
		forma.rotation.z=atan(14.0/62)
		cuerpo.add_child(forma)
		puente.add_child(cuerpo)
		puentes.append(puente)
		var punto := Vector3(x-5.4,terreno.call("altura_del_camino",x-5.4),-2.4)
		var zona := _interaccion(punto,"Pedir ayuda con el anclaje")
		zona.usado.connect(func(_jugador: Jugador) -> void:preparar_paso.emit(i))
		consultas.append(zona)
		plano.append({"posicion":Vector2(punto.x,punto.z),"nombre":"Paso de cuerda %d"%(i+1)})
	set_meta("puntos_del_plano",plano)
	for i in 3:mostrar_paso(i,false)

func mostrar_paso(indice: int,listo: bool) -> void:
	var puente := puentes[indice]
	puente.visible=listo
	(puente.get_node("Piso").get_child(0) as CollisionShape3D).set_deferred("disabled",not listo)
	consultas[indice].disponible=not listo

func _crear_meseta(taller: RefCounted,m: Dictionary) -> void:
	# La Tableta está incrustada, sin inventar una inscripción que el canon aún no define.
	_bloque(taller,Vector3(29,6,-6.5),Vector3(12,12,5),m.piedra)
	tableta=MeshInstance3D.new()
	tableta.name="TabletaInamovible"
	var piedra := BoxMesh.new()
	piedra.size=Vector3(7.2,8,.65)
	tableta.mesh=piedra
	tableta.position=Vector3(27.5,5.3,-3.7)
	var mat := StandardMaterial3D.new()
	mat.albedo_color=Color("d5ceb5")
	mat.roughness=.85
	tableta.material_override=mat
	add_child(tableta)
	luz_tableta=OmniLight3D.new()
	luz_tableta.position=Vector3(27.5,4,-1)
	luz_tableta.light_color = preload("res://efectos/voz/identidad_de_la_voz.tres").color_nucleo
	luz_tableta.light_energy=0
	luz_tableta.omni_range=18
	add_child(luz_tableta)
	var zona := _interaccion(Vector3(27.5,1.25,0),"Acercarse a la Tableta")
	zona.name="LecturaDeLaTableta"
	zona.usado.connect(func(_jugador: Jugador) -> void:leer_tableta.emit())
	# El guía opera el mecanismo desde un resguardo lateral, fuera de la arena.
	taller.bloque(Vector3(-8,1.65,-7),Vector3(3,.8,2),m.madera)
	for lado in [-1,1]:taller.viga(Vector3(-8+lado*1.4,1.25,-7),Vector3(-8+lado*1.4,3.7,-7),.23,m.madera)
	taller.viga(Vector3(-9.4,3.7,-7),Vector3(-6.6,3.7,-7),.18,m.oscura)
	var cuerda := MeshInstance3D.new()
	cuerda.name="CuerdaDelMecanismo"
	var cable := BoxMesh.new()
	cable.size=Vector3(.08,.08,6)
	cuerda.mesh=cable
	cuerda.material_override=m.crema
	cuerda.position=Vector3(-4,2,-3.5)
	cuerda.rotation.y=PI/3
	cuerda.visible=false
	add_child(cuerda)
	set_meta("puntos_del_plano",[{"posicion":Vector2(0,0),"nombre":"Meseta de Serrabeak"},{"posicion":Vector2(27.5,0),"nombre":"Tableta"}])

func _interaccion(p: Vector3,accion: String) -> Interactuable:
	var zona := Interactuable.new()
	zona.position=p
	zona.accion=accion
	zona.prioridad=4
	var forma := CollisionShape3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius=2.5
	forma.shape=esfera
	forma.position.y=1
	zona.add_child(forma)
	add_child(zona)
	return zona

func _physics_process(_delta: float) -> void:
	if not ascenso:return
	var jugador := get_tree().get_first_node_in_group("protagonista") as CharacterBody3D
	if jugador==null or not contiene(jugador.global_position):return
	var local := to_local(jugador.global_position)
	if jugador.is_on_floor() and local.y>0:_ultimo_apoyo=local+Vector3.UP*.1
	if local.y < -2:
		# Recuperación técnica de una caída: sin daño ni penalización inventada.
		jugador.call("teletransportar",to_global(_ultimo_apoyo))

func a_diccionario() -> Dictionary:
	var pasos: Array[int]=[]
	for i in puentes.size():
		if puentes[i].visible:pasos.append(i)
	return {"pasos_instalados":pasos}

func desde_diccionario(datos: Dictionary) -> void:
	var pasos: Array[int]=[]
	var valores: Variant=datos.get("pasos_instalados",[])
	if valores is Array:
		for valor: Variant in valores:
			if (valor is int or valor is float) and is_finite(float(valor)) and int(valor)==valor and int(valor)>=0 and int(valor)<puentes.size():pasos.append(int(valor))
	for i in puentes.size():mostrar_paso(i,pasos.has(i))
