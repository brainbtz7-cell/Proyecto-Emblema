extends Resource
## Ampliación aprobada del prólogo; desactivar conserva la ruta de pruebas anterior.
@export var habilitada := true
@export var mostrar_equipo_en_banco:=true
@export var velocidad_veterano := 3.2
@export var distancia_de_espera := 6.0
@export var radio_salida_vision := 12.0
@export var experiencia: Dictionary[String,float] = {"equipo_preparado":10.0,"duelo_0":15.0,"duelo_1":15.0,"forjar":15.0,"coliseo":25.0,"huida_kharzun":20.0}
@export var vecino := Vector3(-75,0,16.5)
## Puesto de trabajo en el recibidor de la cámara seca.
@export var trabajador := Vector3(-4.1,-100,2.8)
@export var guardia := Vector3(-26,0,38)
## Caja entre el acceso y el banco, dentro de la forja.
@export var caja := Vector3(-2.75,-100,2.7)
@export var banco := Vector3(-2.5,-100,-1.0)
## De la posada al costado de la puerta, rodeando la esquina oeste de la forja.
@export var ruta_veterano: Array[Vector3] = [Vector3(-72,0,16),Vector3(-56.8,0,41.75),Vector3(-46.5,0,41.75),Vector3(-45,0,41.15)]
