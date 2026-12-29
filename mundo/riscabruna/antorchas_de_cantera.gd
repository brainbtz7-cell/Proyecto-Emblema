extends RefCounted
## Las sujeciones se miden contra las formas de la bóveda y los frentes de roca.
const MODELO := preload("res://mundo/riscabruna/modulos_cantera/antorcha_de_pared.scn")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")
const POSICIONES := [
	[
		Vector3(-29.00, 2.68, -12.28),
		Vector3(-16.00, 2.68, -11.98),
		Vector3(-3.00, 2.68, -12.08),
		Vector3(10.00, 2.68, -14.82),
		Vector3(23.00, 2.68, -15.32),
		Vector3(-23.00, 2.68, 15.78),
		Vector3(-10.00, 2.68, 14.98),
		Vector3(4.00, 2.68, 13.96),
		Vector3(17.00, 2.68, 12.33),
		Vector3(30.00, 2.68, 12.36),
	],
	[
		Vector3(-29.00, 2.68, -12.13),
		Vector3(-16.00, 2.68, -12.09),
		Vector3(-3.00, 2.68, -12.06),
		Vector3(10.00, 2.68, -15.57),
		Vector3(23.00, 2.68, -15.76),
		Vector3(-23.00, 2.68, 15.74),
		Vector3(-10.00, 4.78, 14.12),
		Vector3(4.00, 4.55, 12.55),
		Vector3(17.00, 2.68, 12.47),
		Vector3(30.00, 2.68, 12.31),
	],
	[
		Vector3(-29.00, 2.68, -12.12),
		Vector3(-16.00, 2.68, -12.26),
		Vector3(-3.00, 2.68, -11.80),
		Vector3(10.00, 2.68, -15.75),
		Vector3(23.00, 2.68, -15.63),
		Vector3(-23.00, 2.68, 15.34),
		Vector3(-10.00, 2.68, 15.07),
		Vector3(4.00, 2.68, 13.73),
		Vector3(17.00, 2.68, 12.55),
		Vector3(30.00, 2.68, 11.95),
	],
]

static func instalar(sector: Node3D, tramo: int) -> void:
	var soporte := Node3D.new()
	soporte.name = "AntorchasLaterales"
	sector.add_child(soporte)
	var taller := TALLER.new()
	var hierro := StandardMaterial3D.new()
	hierro.albedo_color = Color("514238")
	hierro.roughness = .77
	hierro.metallic = .34
	for anclaje: Vector3 in POSICIONES[tramo]:
		var hacia_el_paso := Vector3(0, 0, -signf(anclaje.z))
		var vuelo := .57 if anclaje.y > 4.0 else .40
		var antorcha := MODELO.instantiate() as Node3D
		antorcha.name = "Antorcha" + str(soporte.get_child_count() + 1)
		antorcha.scale = Vector3.ONE * .54
		antorcha.position = anclaje + hacia_el_paso * vuelo - Vector3.UP * .44
		soporte.add_child(antorcha)
		var malla := antorcha.get_child(0) as MeshInstance3D
		malla.visibility_range_end = 46.0
		malla.visibility_range_end_margin = 5.0
		malla.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		malla.lod_bias = .65
		malla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		var centro_de_placa := anclaje - hacia_el_paso * .05 - Vector3.UP * .15
		var asiento := centro_de_placa + hacia_el_paso * (vuelo + .02) - Vector3.UP * .06
		taller.bloque(centro_de_placa, Vector3(.22, .36, .25), hierro)
		taller.viga(centro_de_placa, asiento, .085, hierro)
		taller.viga(centro_de_placa - Vector3.UP * .12, asiento, .064, hierro)
		taller.bloque(asiento, Vector3(.155, .105, .155), hierro)

		var luz := OmniLight3D.new()
		luz.name = "LuzDeAntorcha"
		luz.position = antorcha.position + Vector3.UP * .82 + hacia_el_paso * .16
		luz.light_color = Color("ffc388")
		luz.light_energy = 2.1
		luz.light_specular = .38
		luz.omni_range = 19.5
		luz.omni_attenuation = 1.5
		luz.distance_fade_enabled = true
		luz.distance_fade_begin = 28.0
		luz.distance_fade_length = 17.0
		luz.shadow_enabled = false
		luz.add_to_group("luz_local_de_cantera")
		soporte.add_child(luz, true)
	taller.terminar(soporte, "Herrajes")
