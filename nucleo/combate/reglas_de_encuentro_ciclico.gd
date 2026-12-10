class_name ReglasDeEncuentroCiclico
extends Resource
## Perfil opcional: solo los rivales que lo equipan usan ciclos, mecanismo y obstáculo.
## Acciones rivales máximas; después de la última se permite la respuesta del protagonista.
@export_range(3,30) var rondas_maximas := 15
## La tercera acción ejecuta la carga y activa el mecanismo del guía.
@export_range(2,8) var periodo := 3
## Inmovilizaciones en las que se ofrece la resolución no letal.
@export var oportunidades_de_piedad: Array[int] = [4]
## Factores de daño sobre el arma del perfil. Requieren calibración al configurar un jefe.
@export var factor_hostigamiento := 1.0
@export var factor_carga := 1.0
## La obstrucción puede evitarse con ataques mágicos a distancia, no con todo ataque por defecto.
@export var magia_ignora_obstaculo := true

func crear() -> Dictionary:
	return {"rondas_maximas":rondas_maximas,"periodo":periodo,"oportunidades_de_piedad":oportunidades_de_piedad.duplicate(),"factor_hostigamiento":factor_hostigamiento,"factor_carga":factor_carga,"magia_ignora_obstaculo":magia_ignora_obstaculo}
