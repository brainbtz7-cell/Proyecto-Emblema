class_name PiezaArmadura
extends Resource
## Identificador persistente compartido por botín, tiendas y recetas.
@export var id := ""
## Nombre del objeto.
@export var nombre := ""
## Icono de inventario; no cambia la malla del personaje.
@export var icono: Texture2D
## Apariencia provisional para el rig del Portavoz; sin apariencia asignada la pieza conserva sus reglas.
@export var visual_portavoz: PackedScene
## Partes de ropa base sustituidas por esta apariencia; se restituyen al quitarla.
@export var partes_reemplazadas_portavoz := PackedStringArray()
## Descripción breve de esta pieza.
@export_multiline var descripcion := ""
## Dónde se obtiene; visible al consultar la pieza en el inventario.
@export_multiline var obtencion := ""
## Ranura provisional aprobada para el Klaimyr.
@export_enum("cabeza", "torso", "brazos", "cola") var ranura := "torso"
## Aporte a Defensa; no reduce el daño recibido.
@export_range(0, 20) var defensa := 1
## Nivel mínimo para equiparla.
@export_range(1, 10) var nivel_minimo := 1
## Un listado vacío permite cualquier clase. La clase del protagonista permanece fija.
@export var clases_permitidas: Array[String] = []

func para_combate() -> Dictionary:
	return {"id":id, "slot":"body" if ranura == "torso" else ranura, "displayName":nombre, "defense":defensa}
