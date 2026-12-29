extends Node3D
## Cada tramo usa su propio suelo y comparte las entradas y el fundido de Riscabruna.
const RELIEVE := preload("res://mundo/riscabruna/terreno_de_riscabruna.gd")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
const ROCAS := preload("res://mundo/costa/catalogo_rocas_recibidas.gd")
const MODULOS := preload("res://mundo/riscabruna/modulos_canteras.gd")
const ANTORCHAS := preload("res://mundo/riscabruna/antorchas_de_cantera.gd")
# Las bancadas se abren en el centro, donde el derrumbe cortó el frente.
const CORTES_DE_TERRAZA := [
	[Vector2(-11.8, 4.8), Vector2(-7.55, 4.5), Vector2(-3.7, 3.6), Vector2(3.8, 3.8)],
	[Vector2(-10.8, 5.0), Vector2(-6.45, 4.2), Vector2(3.7, 4.0)],
	[Vector2(-9.5, 5.8), Vector2(-4.8, 4.0), Vector2(2.9, 4.6)],
]
const NOMBRES := ["Bordes clausurados", "Terrazas activas y rotas", "Frente profundo"]
@export_range(0, 2) var tramo := 0
## Dos ejemplares por etapa, con el sistema de reaparición propio de la fauna.
@export var cantidad_desgarracarnes := 2

var _suelo: Terreno

func contiene(punto: Vector3) -> bool:
	var local := to_local(punto)
	return absf(local.x) < 50 and absf(local.z) < 50

func _ready() -> void:
	add_to_group("regiones_de_ambiente")
	set_meta("nombre_escenario", "Canteras Escalonadas · " + NOMBRES[tramo])
	set_meta("sentido_del_recorrido", -1)
	set_meta("etapa_final", tramo == 2)
	set_meta("color_plano", Color("a99a85"))
	preload("res://mundo/perfil_visual_regional.gd").registrar.call_deferred(self, contiene, preload("res://mundo/junco/ambiente_junco.tres"), 120)
	_suelo = RELIEVE.new()
	_suelo.name = "Terreno"
	_suelo.tamano = 100
	_suelo.celdas = 64
	_suelo.material = MODULOS.material_del_camino()
	add_child(_suelo)

	MODULOS.instalar(self, _suelo, tramo)
	ANTORCHAS.instalar(self, tramo)
	_rematar_extremos()
	var taller := TALLER.new()
	var m := PIEZAS.materiales(Color("a49c8c"), Color("657278"))
	var lado_derrumbe := 1 if tramo == 1 else -1
	match tramo:
		0: _marcar_borde_cedido(taller, m)
		1: _formar_terrazas(taller, m)
		2: _apuntalar_frente(taller, m)
	_repartir_derrumbe(lado_derrumbe)
	taller.terminar(self, "FrenteDeExtraccion")
	_inspeccion(Vector3(-4, 1.65, lado_derrumbe * 5.8))

	var manada := Manada.new()
	manada.name = "Desgarracarnes"
	manada.animal = preload("res://fauna/desgarracarnes.tscn")
	manada.cantidad = cantidad_desgarracarnes
	manada.position = Vector3(-16, 0, 8) if tramo == 1 else Vector3(14, 0, -8)
	manada.radio = 2.8
	manada.separacion = 2.5
	add_child(manada)

func _rematar_extremos() -> void:
	for lado: int in [-1, 1]:
		for z: float in [-10.1, 10.1]:
			_colocar_roca(Vector2(lado * 36.5, z), Vector3(6.4, 4.7 + tramo, 12), 0, .12 * lado, .52, true, true)

func _marcar_borde_cedido(taller: MallasDeEntorno, m: Dictionary) -> void:
	for i in 5:
		var p := Vector3(-14 + i * 4, 1.25, -6.9)
		var cima := p + Vector3(.15 * i, 1.25 if i != 2 else .45, -.1 * i)
		taller.viga(p, cima, .19, m.madera)
		if i > 0:
			var anterior := p + Vector3(-4 + (i - 1) * .15, 1.25 if i != 3 else .45, -.1 * (i - 1))
			var comba := anterior.lerp(cima, .5) - Vector3.UP * .31
			taller.viga(anterior, comba, .055, m.crema)
			taller.viga(comba, cima, .055, m.crema)

func _formar_terrazas(taller: MallasDeEntorno, m: Dictionary) -> void:
	var bancadas := Node3D.new()
	bancadas.name = "BancadasDeExtraccion"
	add_child(bancadas)
	for nivel in CORTES_DE_TERRAZA.size():
		for corte: Vector2 in CORTES_DE_TERRAZA[nivel]:
			var z := 9.7 + nivel * 1.82 + .17 * cos(corte.x)
			var frente := to_global(Vector3(corte.x, 0, z - 1.05))
			var y := _suelo.altura_en(frente.x, frente.z) - global_position.y - .30
			var alto := 1.42 + nivel * .62 + .14 * sin(corte.x)
			var posicion := Vector3(corte.x, y, z)
			var medidas := Vector3(corte.y, alto, 2.28 + nivel * .16)
			MODULOS.instalar_bancada(bancadas, posicion, medidas, PI + .075 * sin(corte.x + nivel))

	# Restos apoyados de la escalera de servicio junto al corte.
	taller.viga(Vector3(4.0, 1.3, 7.65), Vector3(4.75, 1.65, 8.8), .17, m.oscura)
	taller.viga(Vector3(5.12, 1.3, 7.35), Vector3(5.5, 1.6, 8.53), .17, m.oscura)
	for i in 3:
		var p := Vector3(4.56 + i * .20, 1.39 + i * .095, 7.66 + i * .43)
		taller.bloque(p, Vector3(1.28, .12, .35), m.madera, Vector3(-.15, -.16 + i * .04, 0))

func _apuntalar_frente(taller: MallasDeEntorno, m: Dictionary) -> void:
	for x in [-19.0, -13.0, -7.0]:
		var a := Vector3(x, 1.25, -9.5)
		var b := Vector3(x + .15, 4.45, -12.0)
		taller.viga(a, b, .36, m.madera)
		taller.viga(b, b + Vector3(5, .08, 0), .29, m.oscura)
		taller.viga(a + Vector3(1.14, 0, -.58), b - Vector3(0, .48, 0), .18, m.madera)
		var argolla := Vector3(x + 1.8, 2.20, -8.7)
		taller.viga(argolla, argolla + Vector3(.44, .2, -.34), .11, m.oscura)
		taller.viga(argolla, argolla - Vector3(.23, .18, 0), .085, m.oscura)

func _repartir_derrumbe(lado: int) -> void:
	for i in 7:
		var x := -10.7 + 2.02 * i
		var z := lado * (8.5 + .65 * cos(i * 2.3 + tramo))
		var ancho := 1.75 + .56 * sin(i * 2.1 + tramo)
		var alto := .85 + .42 * cos(i * 1.8 + tramo)
		_colocar_roca(Vector2(x, z), Vector3(ancho, alto, 1.85), (tramo + i) % 2, i * .93, .10, true)
		if i % 2 == 0:
			_colocar_roca(Vector2(x + .5, z - lado * 1.1), Vector3(.56, .27, .48), 0, i * .77, .055, false)

func _colocar_roca(punto: Vector2, tamano: Vector3, variante: int, giro: float, entierro: float, solida: bool, talud := false) -> void:
	var mundo := to_global(Vector3(punto.x, 0, punto.y))
	var piso := _suelo.altura_en(mundo.x, mundo.z) - global_position.y
	if talud:
		# Los pies de los taludes siguen el lado bajo de la ladera.
		var frente := mundo + Vector3(0, 0, -signf(punto.y) * tamano.z * .36)
		piso = minf(piso, _suelo.altura_en(frente.x, frente.z) - global_position.y)
	var roca := ROCAS.crear(tamano, variante, solida)
	roca.position = Vector3(punto.x, piso - entierro, punto.y)
	roca.rotation.y = giro
	if talud:
		roca.set("alcance_visual", 83.0)
	add_child(roca)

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
	set_meta("puntos_del_plano", [{"posicion": Vector2(punto.x, punto.z), "nombre": "Derrumbe"}])
	zona.usado.connect(func(_jugador: Jugador) -> void:
		if Interfaz.ocupada(): return
		var indicios := ["La cuerda quedó floja donde cedió el borde.", "La roca caída corta los escalones de extracción.", "El desprendimiento dejó varios anclajes al descubierto."]
		Interfaz.mostrar_aviso_contextual(NOMBRES[tramo], indicios[tramo])
		Encargos.contar(&"derrumbe_de_canteras", StringName(name)))
