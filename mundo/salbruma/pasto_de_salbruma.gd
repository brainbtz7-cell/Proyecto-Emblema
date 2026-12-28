@tool
extends Node3D
## Reparte matas cortas y altas en grupos para dibujarlas por lotes.

const TRAZADO := preload("res://mundo/salbruma/trazado_salbruma.gd")
const SHADER := preload("res://mundo/costa/pasto_definido.gdshader")

const DISTRIBUCION := preload("res://mundo/salbruma/distribucion_de_pasto.gd")
const RUTA_CACHE := "user://distribucion_pasto_salbruma.bin"

const LADO_DEL_LOTE := 18.0
const ALCANCE_DEL_RELLENO := 43.0
const ALCANCE_DE_LAS_MATAS := 91.0

@export var terreno: TerrenoSalbruma
## Siembra precalculada de esta escena para acelerar también el primer ingreso.
@export var distribucion_preparada: Resource
@export var region := Rect2(-155, -130, 278, 203)
@export var semilla := 48
## Un paso menor rellena más las praderas. Se planta una mata por celda.
@export_range(0.30, 1.5, 0.01) var paso_de_siembra := 0.44
## Edificios transitables donde no debe asomar pasto por el suelo interior.
@export var despejar_edificios: Array[NodePath] = []
## Vecinos con un pequeño espacio de trabajo visible y libre de matas.
@export var despejar_habitantes: Array[NodePath] = []
## Desvíos de exploración que deben seguir legibles entre las matas.
@export var despejar_recorridos: Array[NodePath] = []
## Radio del claro alrededor de cada puesto, en metros.
@export var radio_de_trabajo := 3.0
## La ambientación propia de Albor reemplaza el pasto anterior solo dentro del pueblo.
@export var despejar_albor := true
## Césped bajo y disperso al este de Bajíos; crece gradualmente hacia el oeste.
@export_range(0,1) var densidad_en_arena := .12
@export var comienzo_de_pradera_x := -32.0
@export var final_de_pradera_x := 38.0

var _malla_baja: ArrayMesh
var _malla_alta: ArrayMesh
var _edificios: Array[Node3D] = []
var _puestos: Array[Vector2] = []
var _recorridos: Array[Dictionary] = []
var _lotes: Array = []
var _firma: String


func _ready() -> void:
	if terreno:
		terreno.generado.connect(_repartir)
		_repartir()


func _repartir() -> void:
	var inicio_medicion := Time.get_ticks_usec()
	_recorridos.clear()
	for ruta: NodePath in despejar_recorridos:
		var recorrido := get_node_or_null(ruta) as Node3D
		if recorrido and recorrido.has_method("limites_del_desvio"):
			_recorridos.append({"nodo":recorrido,"limites":recorrido.limites_del_desvio()})
	_puestos.clear()
	for ruta: NodePath in despejar_habitantes:
		var habitante := get_node_or_null(ruta) as Node3D
		if habitante:
			var lugar := to_local(habitante.global_position)
			_puestos.append(Vector2(lugar.x,lugar.z))
	_edificios.clear()
	for ruta: NodePath in despejar_edificios:
		var edificio := get_node_or_null(ruta) as Node3D
		if edificio:_edificios.append(edificio)
	for hijo in get_children():
		remove_child(hijo)
		hijo.queue_free()
	_malla_baja = _malla_de_mata(0.36, 6, 17, Color("85964e"))
	_malla_alta = _malla_de_mata(0.82, 6, 31, Color("768b47"))

	_lotes = []
	_firma = ""
	var origen := "generador"
	if not Engine.is_editor_hint():
		_firma = _firma_de_siembra()
		if distribucion_preparada != null:
			_lotes = DISTRIBUCION.leer(distribucion_preparada.contenido, _firma)
		if not _lotes.is_empty():
			origen = "preparada"
		else:
			_lotes = DISTRIBUCION.leer_archivo(RUTA_CACHE, _firma)
			if not _lotes.is_empty():
				origen = "guardada"

	if _lotes.is_empty():
		_sembrar()
		if not _firma.is_empty():
			DISTRIBUCION.guardar_archivo(RUTA_CACHE, DISTRIBUCION.codificar(_firma, _lotes))
	else:
		for lote: Dictionary in _lotes:
			_instanciar_lote(lote)
	set_meta("origen_de_siembra", origen)
	set_meta("siembra_ms", (Time.get_ticks_usec() - inicio_medicion) / 1000.0)


func _firma_de_siembra() -> String:
	var edificios: Array = []
	for edificio: Node3D in _edificios:
		edificios.append([edificio.global_transform, edificio.planta])
	var recorridos: Array = []
	for recorrido: Dictionary in _recorridos:
		var nodo: Node3D = recorrido.nodo
		if not "desvio" in nodo or not "ancho_del_desvio" in nodo:
			return ""
		recorridos.append([
			recorrido.limites, nodo.global_transform, nodo.desvio, nodo.ancho_del_desvio,
			_huellas_de_scripts(nodo.get_script()),
		])
	# Se firma el relieve y la máscara que realmente consulta la siembra.
	var firma := HashingContext.new()
	firma.start(HashingContext.HASH_SHA256)
	firma.update(terreno._alturas.to_byte_array())
	firma.update(terreno._mascara)
	firma.update(var_to_bytes([
		Engine.get_version_info().hex, global_transform, terreno.global_position,
		terreno.tamano, terreno.celdas, region, semilla, paso_de_siembra,
		densidad_en_arena, comienzo_de_pradera_x, final_de_pradera_x,
		radio_de_trabajo, despejar_albor, edificios, _puestos, recorridos,
		_huellas_de_scripts(get_script()), _huellas_de_scripts(terreno.get_script()),
		_huellas_de_scripts(TRAZADO),
	]))
	return firma.finish().hex_encode()


func _huellas_de_scripts(guion: Script) -> Array[String]:
	var huellas: Array[String] = []
	while guion:
		huellas.append(guion.source_code.replace("\r\n", "\n").sha256_text())
		guion = guion.get_base_script()
	return huellas


## Exporta la siembra exacta como recurso de la escena mediante el comprobador.
func guardar_distribucion_preparada(ruta: String) -> Error:
	if _lotes.is_empty() or _firma.is_empty():
		return ERR_UNCONFIGURED
	var recurso := DISTRIBUCION.new()
	recurso.contenido = DISTRIBUCION.codificar(_firma, _lotes)
	return ResourceSaver.save(recurso, ruta, ResourceSaver.FLAG_COMPRESS)


func _sembrar() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var manchones := FastNoiseLite.new()
	manchones.seed = semilla
	manchones.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	manchones.frequency = 0.088
	for j in ceili(region.size.y / LADO_DEL_LOTE):
		for i in ceili(region.size.x / LADO_DEL_LOTE):
			var inicio := region.position + Vector2(i, j) * LADO_DEL_LOTE
			var extension := (region.end - inicio).min(Vector2.ONE * LADO_DEL_LOTE)
			_plantar_lote(Rect2(inicio, extension), azar, manchones)


func _plantar_lote(lote: Rect2, azar: RandomNumberGenerator, manchones: FastNoiseLite) -> void:
	var centro := lote.get_center()
	var bajas: Array[Transform3D] = []
	var altas: Array[Transform3D] = []
	var relleno_bajo: Array[Transform3D] = []
	var relleno_alto: Array[Transform3D] = []
	var celdas := Vector2i(ceili(lote.size.x / paso_de_siembra), ceili(lote.size.y / paso_de_siembra))
	var paso := lote.size / Vector2(celdas)
	for j in celdas.y:
		for i in celdas.x:
			var offset := Vector2(azar.randf_range(0.10, 0.90), azar.randf_range(0.10, 0.90))
			var punto := lote.position + (Vector2(i, j) + offset) * paso
			var h := terreno.altura_en(punto.x, punto.y)
			if h < 0.16 or h > 17.0 or terreno.cobertura_de_camino(punto) > 0.16:
				continue
			var pendiente := absf(terreno.altura_en(punto.x + 0.8, punto.y) - h) + absf(terreno.altura_en(punto.x, punto.y + 0.8) - h)
			var costa := TRAZADO.peso_costero(punto, h)
			if azar.randf() < costa * .94:
				continue
			if pendiente > 0.72:
				continue

			var dentro_de_junco := ((punto - TRAZADO.PUERTO) / Vector2(28, 16)).length() < 1.0
			var mancha := 0.5 + 0.5 * manchones.get_noise_2dv(punto)
			if dentro_de_junco and azar.randf() > 0.14:
				continue
			var alto_en_la_orilla := h < 1.58 and TRAZADO.peso_de_marisma(punto) > .5
			var probabilidad_alta := lerpf(0.48, 0.89, mancha) if alto_en_la_orilla else smoothstep(0.40, 0.66, mancha) * 0.76
			# Mantenemos la cobertura del suelo y dejamos ver a los lagartos bajos.
			probabilidad_alta *= lerpf(1.0, 0.43, TRAZADO.peso_de_marisma(punto))
			probabilidad_alta *= lerpf(0.15,1.0,smoothstep(10.0,19.0,punto.distance_to(TRAZADO.CALETA)))
			var es_alta := not dentro_de_junco and azar.randf() < probabilidad_alta
			var base := i % 2 == 0 and j % 2 == 0
			var grupo := altas if es_alta else bajas
			if not base:
				grupo = relleno_alto if es_alta else relleno_bajo
			var giro := Basis.from_euler(Vector3(0, azar.randf_range(0, TAU), 0))
			var escala := azar.randf_range(0.70, 1.21)
			var posicion := Vector3(punto.x - centro.x, h - 0.034, punto.y - centro.y)
			grupo.append(Transform3D(giro.scaled(Vector3.ONE * escala), posicion))
	_dibujar_lote(centro, bajas, false, azar, ALCANCE_DE_LAS_MATAS)
	_dibujar_lote(centro, altas, true, azar, ALCANCE_DE_LAS_MATAS)
	_dibujar_lote(centro, relleno_bajo, false, azar, ALCANCE_DEL_RELLENO)
	_dibujar_lote(centro, relleno_alto, true, azar, ALCANCE_DEL_RELLENO)


func _dibujar_lote(centro: Vector2, matas: Array[Transform3D], alta: bool, azar: RandomNumberGenerator, alcance: float) -> void:
	if matas.is_empty():
		return
	var conservadas: Array[Transform3D] = []
	var tonos: Array[float] = []
	for mata: Transform3D in matas:
		# Consume las mismas muestras incluso al despejar, conservando el reparto exterior.
		var tono := azar.randf()
		var lugar := mata.origin+Vector3(centro.x,0,centro.y)
		var p := Vector2(lugar.x,lugar.z)
		if p.x> -80 and p.x<112 and absf(p.y-30)<30:
			var oeste := 1.0-smoothstep(comienzo_de_pradera_x,final_de_pradera_x,p.x)
			var muestra := fposmod(sin(p.dot(Vector2(12.9898,78.233)))*43758.5453,1.0)
			if muestra>lerpf(densidad_en_arena,1.0,oeste):continue
		if despejar_albor and Rect2(-42,-165,76,46).has_point(Vector2(lugar.x,lugar.z)):continue
		if _dentro_de_edificio(mata.origin+Vector3(centro.x,0,centro.y)) or _en_puesto(mata.origin+Vector3(centro.x,0,centro.y)) or _en_recorrido(mata.origin+Vector3(centro.x,0,centro.y)):continue
		conservadas.append(mata)
		tonos.append(tono)
	if conservadas.is_empty():return
	var datos := {
		"centro": centro, "matrices": conservadas, "tonos": tonos,
		"alta": alta, "alcance": alcance,
	}
	_lotes.append(datos)
	_instanciar_lote(datos)


func _instanciar_lote(datos: Dictionary) -> void:
	var conservadas: Array = datos.matrices
	var tonos: Array = datos.tonos
	var centro: Vector2 = datos.centro
	var alcance: float = datos.alcance
	var grupo := MultiMesh.new()
	grupo.transform_format = MultiMesh.TRANSFORM_3D
	grupo.use_custom_data = true
	grupo.mesh = _malla_alta if datos.alta else _malla_baja
	grupo.instance_count = conservadas.size()
	for i in conservadas.size():
		grupo.set_instance_transform(i, conservadas[i])
		grupo.set_instance_custom_data(i, Color(tonos[i], 0, 0, 1))
	var lote := MultiMeshInstance3D.new()
	lote.multimesh = grupo
	lote.position = Vector3(centro.x, 0, centro.y)
	# Conserva la siembra para las vistas contiguas, sin leer de vuelta los datos de la GPU.
	lote.set_meta("posiciones_originales",conservadas)
	lote.set_meta("tonos_originales",tonos)
	lote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lote.extra_cull_margin = 1.0
	lote.visibility_range_end = alcance + LADO_DEL_LOTE
	add_child(lote)
	lote.set_instance_shader_parameter(&"alcance", alcance)

func _en_recorrido(punto: Vector3) -> bool:
	for recorrido: Dictionary in _recorridos:
		if recorrido.limites.has_point(Vector2(punto.x,punto.z)) and recorrido.nodo.despeja_pasto_en(punto):return true
	return false

func _en_puesto(punto: Vector3) -> bool:
	var plano := Vector2(punto.x,punto.z)
	for centro in _puestos:
		if plano.distance_squared_to(centro)<radio_de_trabajo*radio_de_trabajo:return true
	return false

func _dentro_de_edificio(punto: Vector3) -> bool:
	for edificio: Node3D in _edificios:
		if not is_instance_valid(edificio):continue
		var p := edificio.to_local(punto)
		var mitad: Vector2 = edificio.planta*.5+Vector2.ONE*.40
		if absf(p.x)<mitad.x and absf(p.z)<mitad.y:return true
	return false


func _malla_de_mata(altura: float, hojas: int, semilla_de_malla: int, tono: Color) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normales := PackedVector3Array()
	var uv := PackedVector2Array()
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla_de_malla
	for hoja in hojas:
		var direccion := Vector3.FORWARD.rotated(Vector3.UP, TAU * float(hoja) / float(hojas))
		var lado := Vector3.UP.cross(direccion)
		var alto := altura * azar.randf_range(0.58, 1.10)
		var ancho := azar.randf_range(0.041, 0.073) * sqrt(altura / 0.36)
		var raiz := direccion * azar.randf_range(0.045, 0.17)
		var medio := raiz + Vector3.UP * alto * 0.52 + direccion * alto * 0.28
		var punta := raiz + Vector3.UP * alto + direccion * alto * 0.59
		var base_a := raiz - lado * ancho
		var base_b := raiz + lado * ancho
		var medio_a := medio - lado * ancho * 0.72
		var medio_b := medio + lado * ancho * 0.72
		vertices.append_array(PackedVector3Array([
			base_a, medio_a, base_b, medio_a, medio_b, base_b, medio_a, punta, medio_b,
		]))
		for y in [0.0, 0.52, 0.0, 0.52, 0.52, 0.0, 0.52, 1.0, 0.52]:
			uv.append(Vector2(0, y))
			normales.append(Vector3.UP)

	var datos := []
	datos.resize(Mesh.ARRAY_MAX)
	datos[Mesh.ARRAY_VERTEX] = vertices
	datos[Mesh.ARRAY_NORMAL] = normales
	datos[Mesh.ARRAY_TEX_UV] = uv
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter(&"color_hoja", tono)
	malla.surface_set_material(0, material)
	return malla
