extends "res://mundo/riscabruna/galerias_de_rescate.gd"
## Disposición editable de los tres frentes de investigación, con suelo y límites compartidos.
@export_enum("Remanente","Veta","Nidal") var frente := 0

func _ready() -> void:
	nombre_sector = ["Galerías Sin Luz · Cámara del remanente","Galerías Sin Luz · Veta herida","Nidal Herido"][frente]
	if frente==2:
		ambiente = preload("res://mundo/junco/ambiente_junco.tres")
		cubierta_caverna = false
	super._ready()
	var taller := TALLER.new()
	var m := PIEZAS.materiales(Color("a7a290"),Color("647683"))
	var plano: Array[Dictionary] = []
	if frente==0:
		for x in [-14,-8,-2]:
			taller.bloque(Vector3(x,1.36,-9),Vector3(2,.18,1.1),m.crema)
			taller.bloque(Vector3(x,1.52,-9.4),Vector3(.45,.25,.6),m.tela)
		for x in [8,11]:_bloque(taller,Vector3(x,1.8,9),Vector3(1.5,1.1,1.5),m.madera)
		_auxilio(m.piedra)
	elif frente==1:
		_bloque(taller,Vector3(7,2.2,-9),Vector3(1,1.9,1),m.oscura)
		taller.viga(Vector3(7,2.8,-9),Vector3(10,1.5,-7),.24,m.madera)
		_prueba("AnclajeRoto",Vector3(7,1.5,-6),"anclaje","El anclaje cedió hacia el exterior. La base conserva la dirección del tirón.")
		_prueba("ExcavacionReciente",Vector3(-10,1.5,6),"excavacion","Las marcas recientes atraviesan la roca antigua. Las sujeciones continúan hacia el nidal.")
		plano = [{"posicion":Vector2(7,-6),"nombre":"Anclaje roto"},{"posicion":Vector2(-10,6),"nombre":"Excavación reciente"}]
		for x in range(-15,1,2):taller.viga(Vector3(x,1.29,5),Vector3(x+1,1.29,6),.08,m.crema)
	else:
		for i in 18:
			var angulo := i*TAU/18
			taller.viga(Vector3(-7+cos(angulo)*3,1.4,7+sin(angulo)*2),Vector3(-7+cos(angulo+.4)*3,1.5,7+sin(angulo+.4)*2),.13,m.madera)
		for i in 6:
			var p := Vector3(7-i*1.1,1.31,-5+i*.6)
			taller.superficie(PackedVector3Array([p+Vector3(-.2,0,0),p+Vector3(0,.02,-.6),p+Vector3(.2,0,0),p+Vector3(0,0,.35)]),PackedInt32Array([0,1,2,0,2,3]),m.crema)
		_bloque(taller,Vector3(8,1.6,-6),Vector3(.6,.7,.6),m.oscura)
		_prueba("RastroDelAnclaje",Vector3(5,1.5,-4),"nidal","El rastro del anclaje arrancado termina entre plumas y sujeciones junto a la zona de cría. La herida se podrá confirmar al encontrar a Serrabeak.")
		plano = [{"posicion":Vector2(5,-4),"nombre":"Rastro del anclaje"}]
		_bloque(taller,Vector3(-34,4,0),Vector3(6,6,7),m.piedra)
	taller.terminar(self,"IndiciosYRefugio")
	set_meta("puntos_del_plano",plano)

func _prueba(nombre: String,punto: Vector3,clave: String,descripcion: String) -> void:
	var zona := Interactuable.new()
	zona.name = nombre
	zona.position = punto
	zona.accion = "Examinar indicio"
	var forma := CollisionShape3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius = 1.5
	forma.shape = esfera
	zona.add_child(forma)
	add_child(zona)
	zona.usado.connect(func(_jugador: Jugador) -> void:
		get_parent().get_node("CrisisMinera").examinar(clave,descripcion))

func _auxilio(material: Material) -> void:
	var crisis := get_parent().get_node("CrisisMinera")
	var roca := StaticBody3D.new()
	roca.name = "PasoObstruido"
	roca.position = Vector3(-8,2.15,-6.6)
	var malla := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = Vector3(4,1.8,1.4)
	malla.mesh = caja
	malla.material_override = material
	roca.add_child(malla)
	var forma := CollisionShape3D.new()
	var solido := BoxShape3D.new()
	solido.size = caja.size
	forma.shape = solido
	roca.add_child(forma)
	add_child(roca)
	var zona := Interactuable.new()
	zona.name = "AuxiliarRefugio"
	zona.position = Vector3(-8,1.5,-4.4)
	zona.accion = "Despejar el paso del refugio"
	var alcance := CollisionShape3D.new()
	var esfera := SphereShape3D.new()
	esfera.radius = 1.5
	alcance.shape = esfera
	zona.add_child(alcance)
	add_child(zona)
	var actualizar := func() -> void:
		roca.visible = not crisis.auxiliado
		forma.set_deferred("disabled",crisis.auxiliado)
		zona.disponible = Encargos.estado_de(crisis.REMANENTE)==Encargos.Estado.ACTIVO and not crisis.hostil and not crisis.auxiliado
	crisis.cambiado.connect(actualizar)
	zona.usado.connect(func(_jugador: Jugador) -> void:
		if not zona.disponible or Interfaz.ocupada():return
		crisis.auxiliar()
		Interfaz.mostrar_aviso_contextual("Paso despejado","El remanente ya puede abandonar el refugio. Examiná también las pruebas de la Veta."))
	actualizar.call_deferred()
