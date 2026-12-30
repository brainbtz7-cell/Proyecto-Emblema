extends Resource
## Módulos Meshy recibidos, optimizados y reversibles desde el Inspector.
@export var modulos_recibidos: Resource = preload("res://mundo/kharzun/modulos/ajustes.tres")
## Recinto del plano aprobado; todas las cifras narrativas son de prueba y editables.
## Conserva la muestra anterior para el visor histórico.
@export var muestra_blender := false
@export var desplazamiento := Vector3(0,-130,0)
@export var acceso_ciudad := Vector3(30,0,-53)
## Asienta la bóveda sobre el suelo y deja la boca orientada hacia el camino.
@export var desfase_boveda_acceso := Vector3(0,-.12,-.2)
## Primer plano desde delante del Desconocido, en el espacio local de su figura.
@export var camara_dialogo_marcado := Vector3(.65,1.73,-2.45)
@export var mira_dialogo_marcado := Vector3(0,1.48,0)
## Punto de luz en el espacio local del modelo, alineado con el grabado del peto.
@export var posicion_luz_marca_dialogo := Vector3(0,1.67,-.42)
## Intensidad de la luz breve que deja leer el signo bajo el peto.
@export_range(.1,3.0,.05) var luz_marca_dialogo := .9
@export var retorno_ciudad := Vector3(30,.05,-50)
@export var llegada := Vector3(-27,.05,14)
@export var puesto_rival := Vector3(28,0,-3)
@export var centro_combate := Vector3(22,.05,3)
## Encuadre propio del recinto: cuerpo completo por encima de la banda de acciones.
@export var camara_combate := Vector3(0,7.2,12)
@export var mira_combate := Vector3(0,-.15,0)
@export var despertar := Vector3(-1.6,-49.95,1.5)
@export_range(7,14,.5) var altura_techo := 10.0
@export_range(4,8,.1) var distancia_camara := 6.0
@export_range(-45,-15,1) var inclinacion_camara := -28.0
## Aparición del cuadro en el que la Marca se enciende.
@export_range(.2,4,.1) var tiempo_resplandor := 1.8
## Duración del plano 3D después del cómic, en segundos.
@export_range(1.0,6.0,.1) var tiempo_plano_salvacion := 3.0
@export_range(.2,3,.1) var tiempo_fundido := 1.0
@export var color_agua := Color("46392a")
@export var tono_de_la_roca := Color("b8afa3")
@export var tono_de_la_entrada := Color("c6b9a9")
@export_range(0.0,1.0,.01) var luz_ambiente := .17
@export var modelo_marcado: PackedScene
@export var ficha: FichaRival = preload("res://mundo/kharzun/cueva/marcado_prueba.tres")
## Frase del Maestro, sin revelar su identidad ancestral ni el acuerdo con Antico.
@export_multiline var encuentro := "He visto generaciones enteras empuñar la misma espada contra mí. Ninguna aprendió de la anterior."
