extends Resource
## Azar local de las partículas y los pulsos; no modifica el de la aventura.
@export var semilla := 13122026
## Frecuencia máxima de actualización de la animación. La imagen conserva su resolución.
@export_range(10,60,1) var cuadros_por_segundo := 30
## Tinte del pequeño resplandor interior.
@export var presencia := Color("7ba6bd")
## Aporte máximo de luz local sobre la ilustración; sin destello global.
@export_range(0,.04,.001) var luz_destello := .016
## Posición normalizada del brillo ya presente en la imagen aprobada.
@export var centro_luz := Vector2(.510,.578)
## Alcance elíptico de la luz en coordenadas de imagen.
@export var radio_luz := Vector2(.028,.035)
## Intervalo irregular entre pulsos.
@export var intervalo_pulsos := Vector2(7.0,13.0)
## Duración de la subida y bajada suave del resplandor.
@export var duracion_pulso := 3.2
## Desplazamiento máximo relativo del agua sobre la imagen, sin movimiento de cámara.
@export_range(0,.002,.0001) var distorsion := .00055
## Cantidad acotada de motas lentas; sin simulación de física.
@export_range(0,48,1) var particulas := 24
## Distancia relativa recorrida por segundo por el sedimento.
@export_range(0,.01,.0001) var velocidad_sedimento := .002
## Opacidad de las motas, deliberadamente baja.
@export_range(0,.2,.01) var opacidad_sedimento := .08
## Permite dejar fija la imagen sin modificar la navegación del menú.
@export var animado := true
