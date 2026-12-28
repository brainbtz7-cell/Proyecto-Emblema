extends Resource
## Módulos Meshy recibidos, optimizados y reversibles desde el Inspector.
@export var modulos_recibidos: Resource = preload("res://mundo/kharzun/modulos/ajustes.tres")
## Materiales de piedra/arcilla y cantos modelados en Blender, reversibles.
@export var acabado_definido := true
## Huella aprobada a partir del plano V2, comparable con los recintos de Riscabruna.
@export var recinto := Rect2(-130,-56,260,112)
## La distancia de niebla mantiene legibles las fachadas bajo el agua parda.
@export var color_agua := Color("594b37")
@export_range(.001,.04,.001) var densidad_agua := .009
@export var color_piedra := Color("897354")
@export var color_arena := Color("b59c70")
@export var color_arcilla := Color("815338")
@export_group("Habitacion inicial")
## Punto inicial de partidas sin una posición previa guardada; junto al lecho.
@export var aparicion_habitacion := Vector3(-1.6,-49.95,1.5)
## Llegada exterior frente a la posada, conectada con las calles existentes.
@export var salida_habitacion := Vector3(-72,.05,13.5)
@export_group("Ambiente submarino")
## Altura exterior de la lámina vista desde abajo; queda por encima de las cubiertas.
@export_range(14,40,1) var altura_superficie := 23.0
## Presupuesto local de burbujas; valores moderados para no tapar al personaje.
@export_range(8,64,1) var burbujas_cercanas := 28
@export_range(4,20,1) var burbujas_por_foco := 10
## Balanceo de las hojas en metros y velocidad de la corriente visual.
@export_range(.05,.5,.01) var amplitud_corriente := .26
@export_range(.2,1.2,.05) var velocidad_corriente := .65
@export_range(.6,1.4,.05) var escala_algas := 1.0
@export_group("Camara y luz")
## Permite mirar la superficie desde abajo sin cambiar el ángulo inicial.
@export_range(15,60,1) var mirada_hacia_superficie := 40.0
@export_range(2,6,.1) var espacio_minimo_camara_exterior := 5.0
@export_range(6,13,.1) var distancia_camara_exterior := 10.0
@export_range(-60,-10,1) var inclinacion_camara_exterior := -22.0
@export_range(40,70,1) var apertura_camara_exterior := 48.0
@export_range(3,7,.1) var distancia_camara_interior := 5.0
@export_range(-60,-20,1) var inclinacion_camara_interior := -35.0
@export_range(40,70,1) var apertura_camara_interior := 60.0
@export_range(.1,1,.05) var luz_ambiente := .42
@export_range(.1,2,.05) var luz_filtrada := .85
@export_group("Nado")
## Nado de desplazamiento al esprintar; valores iniciales reemplazables.
@export_range(.2,1.4,.05) var altura_nado := .7
@export_range(5,10,.1) var velocidad_nado := 7.8
@export_range(1,12,.5) var respuesta_nado := 5.0
@export var aspirante_1: Resource = preload("res://mundo/kharzun/aspirante_1.tres")
@export var aspirante_2: Resource = preload("res://mundo/kharzun/aspirante_2.tres")
@export var veterano: Resource = preload("res://mundo/kharzun/veterano.tres")

## Diálogos de admisión provisionales; no anticipan la segunda visión ni a Antico.
@export_multiline var saludo_forjador := "Acercate a la fragua. Puedo hacerte tu %s cuando me traigas los dos materiales de práctica. Ganá los dos duelos del patio con el equipo de instrucción y volvé. Acá voy a estar."
@export_multiline var antes_de_forjar := "Bien hecho, trajiste los dos. Dejá que yo me ocupe de tu %s. Ya vas a tenerlo a tiempo para la prueba de ingreso."
@export_multiline var arma_terminada := "Tu %s está listo. Andá al coliseo, que el veterano ya te espera. Y acordate de respirar antes de empezar."
@export_multiline var aviso_duelo := "Es una prueba de instrucción. Comenzarás con la vida completa y no recibirás experiencia adicional. Si perdés, podés reintentar."
@export_multiline var aviso_coliseo := "La prueba de ingreso es individual y sin acompañantes. Empezarás con la vida completa. ¿Estás listo?"
