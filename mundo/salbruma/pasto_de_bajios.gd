extends RefCounted
## Un pase local sobre la siembra precalculada. Los lotes existentes conservan su distribución.
const TRAZADO := preload("res://mundo/salbruma/trazado_salbruma.gd")
const ZONA := Rect2(-34,10,83,39)
const PASO := 2.65
const LADO_DEL_LOTE := 8.0
const ALCANCE_EXTRA := 7.0

static func aplicar(pasto: Node3D) -> void:
	var refuerzo_existente := false
	for lote in pasto.get_children():
		if not lote is MultiMeshInstance3D:
			continue
		if lote.has_meta("refuerzo_de_bajios"):
			refuerzo_existente = true
		elif not lote.has_meta("alcance_ampliado"):
			lote.visibility_range_end += ALCANCE_EXTRA
			lote.set_meta("alcance_ampliado",true)
	if refuerzo_existente:
		return
	var azar := RandomNumberGenerator.new()
	azar.seed = 63201
	var manchas := FastNoiseLite.new()
	manchas.seed = 63201
	manchas.frequency = .105
	var terreno: Node3D = pasto.terreno
	var lotes: Dictionary[Vector2i,Array] = {}
	for z in ceili(ZONA.size.y/PASO):
		for x in ceili(ZONA.size.x/PASO):
			var punto := ZONA.position+(Vector2(x,z)+Vector2(azar.randf_range(.18,.82),azar.randf_range(.18,.82)))*PASO
			var coordenada := (punto-ZONA.get_center())/(ZONA.size*.5)
			var borde := 1.0-smoothstep(.65,1.09,coordenada.length())
			var densidad := smoothstep(-.32,.46,manchas.get_noise_2dv(punto))*borde
			if azar.randf()>.84*densidad or TRAZADO.distancia_a_camino(punto)<3.45:
				continue
			if terreno.cobertura_de_camino(punto)>.10 or punto.distance_to(TRAZADO.COFRE_BAJIOS)<4.0:
				continue
			var h: float = terreno.altura_en(punto.x,punto.y)
			if h<.22 or h>6.5:
				continue
			var lugar := Vector3(punto.x,h-.034,punto.y)
			if pasto._en_recorrido(lugar):
				continue
			var pendiente: float = absf(terreno.altura_en(punto.x+.8,punto.y)-h)+absf(terreno.altura_en(punto.x,punto.y+.8)-h)
			if pendiente>.52:
				continue
			var celda := Vector2i((punto/LADO_DEL_LOTE).floor())
			var centro := (Vector2(celda)+Vector2.ONE*.5)*LADO_DEL_LOTE
			var giro := Basis(Vector3.UP,azar.randf_range(0,TAU)).scaled(Vector3.ONE*azar.randf_range(.62,.96))
			if not lotes.has(celda):
				lotes[celda] = []
			lotes[celda].append(Transform3D(giro,lugar-Vector3(centro.x,0,centro.y)))
	for celda in lotes:
		var matrices := lotes[celda]
		var tonos: Array[float] = []
		for _mata in matrices:
			tonos.append(azar.randf())
		pasto._instanciar_lote({
			"centro":(Vector2(celda)+Vector2.ONE*.5)*LADO_DEL_LOTE,
			"matrices":matrices,"tonos":tonos,"alta":false,"alcance":22.0,
		})
		pasto.get_child(-1).set_meta("refuerzo_de_bajios",true)
