extends Resource
## Semilla del decorado original; nunca usa ni modifica el azar de la aventura.
@export var semilla := 13122026
## Altura máxima del fondo: resolución independiente del mundo y de la interfaz.
@export_range(240,1080,30) var alto_maximo := 648
## Frecuencia máxima de actualización del decorado.
@export_range(10,60,1) var cuadros_por_segundo := 30
## Color del agua y niebla submarina.
@export var agua := Color("09252e")
## Color base de la roca húmeda.
@export var roca := Color("344d54")
## Color tenue de la presencia dentro de la cueva.
@export var presencia := Color("91bdcf")
## Intensidad estable del punto de luz interior.
@export var luz_base := .18
## Aumento máximo del relampagueo interior, sin destello global de pantalla.
@export var luz_destello := .85
## Intervalo irregular entre pulsos.
@export var intervalo_pulsos := Vector2(5.0,10.0)
## Duración del pulso suave; su subida y bajada son continuas.
@export var duracion_pulso := 1.8
## Desplazamiento máximo de la cámara al mover el mouse, en metros.
@export var paralaje := .12
## Movimiento ambiental muy lento de cámara, en metros.
@export var deriva := .035
## Cantidad pequeña de partículas suspendidas; no usa simulación de física.
@export_range(0,96,1) var particulas := 36
## Permite pausar el decorado sin modificar la navegación del menú.
@export var animado := true
