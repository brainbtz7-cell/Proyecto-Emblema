extends EquipoVisiblePortavoz
## Las piezas y bonificaciones siguen en EquipoJugador; aquí sólo cambia la apariencia.
const CARPETA := "res://objetos/modelos/armaduras/meshy/"
## Catálogo visual reemplazable; los objetos conservan su ID y sus fuentes de recompensa.
@export var apariencias: Resource = preload("res://jugador/modelos/armaduras_meshy_generadas.tres")
func _montar(pieza: PiezaArmadura) -> Node3D:
	var escena: PackedScene
	if apariencias != null:
		var piezas: Dictionary = apariencias.get("piezas")
		escena = piezas.get(pieza.id) as PackedScene
	if escena == null:
		var ruta := CARPETA+pieza.id+".glb"
		if not ResourceLoader.exists(ruta):return super._montar(pieza)
		escena = load(ruta) as PackedScene
	var adaptada := pieza.duplicate() as PiezaArmadura
	adaptada.visual_portavoz = escena
	return super._montar(adaptada)
