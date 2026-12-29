extends RefCounted
## Escenas remalladas en Meshy. La colisión del terreno conserva el recorrido original.
const PARED := preload("res://mundo/riscabruna/modulos_cantera/pared.scn")
const TECHO := preload("res://mundo/riscabruna/modulos_cantera/techo.scn")
const SUELO := preload("res://mundo/riscabruna/modulos_cantera/suelo.scn")
const COLOR_SUELO := preload("res://mundo/riscabruna/modulos_cantera/color.res")
const NORMAL_SUELO := preload("res://mundo/riscabruna/modulos_cantera/normalgl.res")
const RUGOSIDAD_SUELO := preload("res://mundo/riscabruna/modulos_cantera/roughness.res")
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")

const PASO_DE_FRENTES := 13.0
const CENTROS_DE_BOVEDA := [-32.0, -16.0, 0.0, 16.0, 32.0]
## Los módulos se solapan en longitud para que la luz no se filtre por las juntas.
const PROFUNDIDAD_DE_BOVEDA := 20.3

static func material_del_camino() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://mundo/riscabruna/suelo_de_cantera.gdshader")
	material.set_shader_parameter("tierra", COLOR_SUELO)
	material.set_shader_parameter("normal_tierra", NORMAL_SUELO)
	material.set_shader_parameter("rugosidad_tierra", RUGOSIDAD_SUELO)
	return material

static func instalar(sector: Node3D, terreno: Terreno, tramo: int) -> void:
	var piezas := Node3D.new()
	piezas.name = "FormacionesDeCantera"
	sector.add_child(piezas)
	for lado: int in [-1, 1]:
		for i in 6:
			var x := -32.5 + i * PASO_DE_FRENTES
			var z := lado * (16.8 + .35 * sin(i * 1.7 + tramo))
			var alto := 7.5 + tramo * .9 + .4 * cos(i * 1.3)
			var frente := piezas.to_global(Vector3(x, 0, z - lado * 2))
			var y := terreno.altura_en(frente.x, frente.z) - sector.global_position.y - .55
			var giro := (PI if lado > 0 else 0.0) + .035 * cos(i + lado)
			var posicion := Vector3(x, y, z)
			_colocar(piezas, PARED, "Pared", posicion, Vector3(14.5, alto, 4.7), giro, 86.0)
			PIEZAS.colision(piezas, "ApoyoDePared", posicion + Vector3(0, alto * .45, 0), Vector3(13.7, alto * .91, 3.4), Vector3(0, giro, 0))
		for i in 5:
			var x := -24.0 + i * 11.4 + lado * 2.3
			var z := lado * (5.0 + 1.35 * sin(i * 1.8 + tramo))
			var p := piezas.to_global(Vector3(x, 0, z))
			var apoyo := terreno.altura_en(p.x, p.z) - sector.global_position.y
			_colocar(piezas, SUELO, "Grava", Vector3(x, apoyo - .15, z),
				Vector3(5.0 + .9 * cos(i), .184, 3.8), .4 + i * .83 + lado, 40.0)
	_instalar_boveda(piezas, tramo)

static func _instalar_boveda(padre: Node3D, tramo: int) -> void:
	var altura := 16.1 - tramo * .92
	for i in CENTROS_DE_BOVEDA.size():
		var x: float = CENTROS_DE_BOVEDA[i]
		var alto := altura + .24 * cos(i * 1.73 + tramo)
		var ranura_lateral := .18 * sin(i * 1.85 + tramo)
		_colocar(padre, TECHO, "Boveda", Vector3(x, .83, ranura_lateral),
			Vector3(33.2, alto, PROFUNDIDAD_DE_BOVEDA), PI * .5, 92.0)
	var longitud: float = CENTROS_DE_BOVEDA.back() - CENTROS_DE_BOVEDA.front() + PROFUNDIDAD_DE_BOVEDA
	# Una sola colisión alta evita cascos repetidos por encima del paso.
	PIEZAS.colision(padre, "CascoDeLaBoveda", Vector3(0, altura * .7 + .83, 0),
		Vector3(longitud, 1.1, 10.8))


static func instalar_bancada(padre: Node3D, posicion: Vector3, medidas: Vector3, giro: float) -> void:
	_colocar(padre, PARED, "FrenteEstratificado", posicion, medidas, giro, 60.0)
	var centro := posicion + Vector3(0, medidas.y * .43, .22)
	PIEZAS.colision(padre, "CuerpoDeBancada", centro, medidas * Vector3(.89, .86, .79), Vector3(0, giro, 0))

static func _colocar(padre: Node3D, plantilla: PackedScene, nombre: String, centro: Vector3, medidas: Vector3, giro: float, alcance: float) -> void:
	var modelo := plantilla.instantiate() as Node3D
	modelo.name = nombre + str(padre.get_child_count())
	var caja: AABB = modelo.get_meta("caja_meshy")
	modelo.scale = medidas / caja.size
	modelo.rotation.y = giro
	var pie := Vector3(caja.get_center().x, caja.position.y, caja.get_center().z)
	modelo.position = centro - modelo.basis * pie
	for malla: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		malla.visibility_range_end = alcance
		malla.visibility_range_end_margin = 6
		malla.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	padre.add_child(modelo)
