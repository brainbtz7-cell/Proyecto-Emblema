extends Node3D
## Cada tramo usa su propio suelo y comparte las entradas y el fundido de Riscabruna.
const RELIEVE := preload("res://mundo/riscabruna/terreno_de_riscabruna.gd")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
const NOMBRES := ["Bordes clausurados", "Terrazas activas y rotas", "Frente profundo"]
@export_range(0, 2) var tramo := 0
## Cada etapa aporta dos ejemplares. Las bajas se conservan hasta descansar.
@export var cantidad_desgarracarnes := 2

func contiene(punto: Vector3) -> bool:
	var local := to_local(punto)
	return absf(local.x) < 50 and absf(local.z) < 50

func _ready() -> void:
	add_to_group("regiones_de_ambiente")
	set_meta("nombre_escenario", "Canteras Escalonadas · " + str(NOMBRES[tramo]))
	set_meta("sentido_del_recorrido", -1)
	set_meta("etapa_final", tramo == 2)
	set_meta("color_plano", Color("a99a85"))
	preload("res://mundo/perfil_visual_regional.gd").registrar.call_deferred(self,contiene,preload("res://mundo/junco/ambiente_junco.tres"),120)
	var suelo := RELIEVE.new() as Terreno
	suelo.name = "Terreno"
	suelo.tamano = 100
	suelo.celdas = 64
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("ae9c83")
	suelo.material = material
	add_child(suelo)
	var taller := TALLER.new()
	var m := PIEZAS.materiales(Color("a49c8c"), Color("657278"))
	for lado in [-1, 1]:
		for i in 10:
			var x := -36.0 + 8 * i
			var borde := 15.0 + 1.8 * sin(i * 1.7 + tramo)
			var altura := 5.0 + 1.5 * cos(i * 1.2 + tramo)
			_roca(taller, Vector3(x, 1.25 + altura / 2, lado * borde), Vector3(8.5, altura, 5), m.piedra)
		for z in [-9, 9]:
			_roca(taller, Vector3(lado * 34, 4.25, z), Vector3(6, 6, 13.4), m.piedra)
	match tramo:
		0:
			# La cuerda cedida delimita el desprendimiento lateral.
			for i in 5:
				var p := Vector3(-14 + i * 4, 1.25, -6)
				taller.viga(p, p + Vector3.UP * 1.4, .20, m.madera)
				if i < 4:
					taller.viga(p + Vector3.UP * 1.1, p + Vector3(2,.72,0), .08, m.crema)
					taller.viga(p + Vector3(2,.72,0), p + Vector3(4,1.1,0), .08, m.crema)
		1:
			for i in 3:
				_roca(taller, Vector3(3 + i, 1.75 + i, 7 + i * 1.6), Vector3(18 - i * 2, 1 + i * 2, 2), m.piedra)
		2:
			for x in [-18, -11, -4]:
				taller.viga(Vector3(x,1.25,-7), Vector3(x,4.6,-9), .45, m.madera)
				taller.viga(Vector3(x,4.6,-9), Vector3(x+4,4.8,-9), .36, m.oscura)
	var lado_derrumbe := 1 if tramo == 1 else -1
	for i in 7:
		var p := Vector3(-10 + 2 * i, 1.9, lado_derrumbe * (8 + cos(i * 2.3)))
		_roca(taller, p, Vector3(2.2, 1.3 + .4 * sin(i), 2.4), m.piedra)
	taller.terminar(self, "FrenteDeExtraccion")
	_inspeccion(Vector3(-4,1.65,lado_derrumbe * 5.8))
	var manada := Manada.new()
	manada.name = "Desgarracarnes"
	manada.animal = preload("res://fauna/desgarracarnes.tscn")
	manada.cantidad = cantidad_desgarracarnes
	manada.position = Vector3(-16,0,8) if tramo==1 else Vector3(14,0,-8)
	manada.radio = 2.8
	manada.separacion = 2.5
	add_child(manada)

func _inspeccion(punto: Vector3) -> void:
	var zona := Interactuable.new()
	zona.name = "InspeccionDelDerrumbe"
	zona.accion = "Inspeccionar derrumbe"
	zona.position = punto
	var forma := CollisionShape3D.new()
	var alcance := SphereShape3D.new()
	alcance.radius = 1.25
	forma.shape = alcance
	zona.add_child(forma)
	add_child(zona)
	set_meta("puntos_del_plano", [{"posicion":Vector2(punto.x,punto.z),"nombre":"Derrumbe"}])
	zona.usado.connect(func(_jugador: Jugador) -> void:
		if Interfaz.ocupada(): return
		var indicios := ["La cuerda quedó floja donde cedió el borde.", "La roca caída corta los escalones de extracción.", "El desprendimiento dejó varios anclajes al descubierto."]
		Interfaz.mostrar_aviso_contextual(NOMBRES[tramo], indicios[tramo])
		Encargos.contar(&"derrumbe_de_canteras", StringName(name)))

func _roca(taller: RefCounted, punto: Vector3, tamano: Vector3, material: Material) -> void:
	taller.bloque(punto, tamano, material)
	PIEZAS.colision(self, "Piedra", punto, tamano)
