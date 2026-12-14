extends Resource
## Azar local de las partículas y los pulsos; no modifica el de la aventura.
@export var semilla := 13122026
## Frecuencia máxima de actualización de la animación. La imagen conserva su resolución.
@export_range(10,60,1) var cuadros_por_segundo := 30
## Tinte del pequeño resplandor interior.
@export var presencia := Color("7ba6bd")
## Aporte máximo de luz local sobre la ilustración; sin destello global.
@export_range(0,.12,.001) var luz_destello := .055
## Posición normalizada del brillo ya presente en la imagen aprobada.
@export var centro_luz := Vector2(.510,.578)
## Alcance elíptico de la luz en coordenadas de imagen.
@export var radio_luz := Vector2(.055,.065)
## Fracción del brillo pintado que se apaga entre pulsos; solo afecta el foco interior.
@export_range(0,1,.01) var apagado_luz := .90
## Espera breve para que el primer encendido se perciba al abrir el menú.
@export_range(0,5,.1) var espera_inicial := .4
## Intervalo irregular entre pulsos.
@export var intervalo_pulsos := Vector2(6.0,9.0)
## Duración de la subida y bajada suave del resplandor.
@export var duracion_pulso := 4.2
## Desplazamiento máximo relativo del agua sobre la imagen, sin movimiento de cámara.
@export_range(0,.002,.0001) var distorsion := .00055
## Cantidad acotada de motas lentas; sin simulación de física.
@export_range(0,48,1) var particulas := 24
## Distancia relativa recorrida por segundo por el sedimento.
@export_range(0,.01,.0001) var velocidad_sedimento := .002
## Opacidad de las motas, deliberadamente baja.
@export_range(0,.2,.01) var opacidad_sedimento := .08
## Burbujas visibles que ascienden con un pequeño vaivén, sin física.
@export_range(0,32,1) var burbujas := 14
## Radio de las burbujas en píxeles para una ventana de 720 de alto.
@export var radio_burbujas := Vector2(2.5,5.5)
## Alturas de pantalla recorridas por segundo.
@export_range(0,.1,.001) var velocidad_burbujas := .035
## Opacidad del contorno transparente, sin brillo aditivo.
@export_range(0,.7,.01) var opacidad_burbujas := .32
## Permite dejar fija la imagen sin modificar la navegación del menú.
@export var animado := true
