extends EquipoVisiblePortavoz
## Las piezas y bonificaciones siguen en EquipoJugador; aquí sólo cambia la apariencia.
const CARPETA := "res://objetos/modelos/armaduras/meshy/"
func _montar(pieza: PiezaArmadura) -> Node3D:
	var ruta := CARPETA+pieza.id+".glb"
	if not ResourceLoader.exists(ruta):
		return super._montar(pieza)
	var adaptada := pieza.duplicate() as PiezaArmadura
	adaptada.visual_portavoz = load(ruta) as PackedScene
	return super._montar(adaptada)
