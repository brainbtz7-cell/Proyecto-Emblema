extends Marker3D
## Colocación manual de un centinela; las rutas están expresadas en el espacio del recinto.
@export var escena: PackedScene = preload("res://personajes/centinela_de_sigilo.tscn")
## Puntos de ida y vuelta; vacío deja al guardia vigilando desde este marcador.
@export var ruta: Array[Vector3] = []
