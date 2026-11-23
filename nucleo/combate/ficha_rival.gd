class_name FichaRival
extends Resource
## Datos provisionales de una especie. Separados de los atributos del protagonista.
## Nombre mostrado en el encuentro.
@export var nombre := "Escarión"
## Nivel usado para el entrenamiento de ataque y defensa.
@export_range(1, 10) var nivel := 2
## PV al comenzar cada encuentro.
@export_range(1, 100) var salud := 18
## Atributo ofensivo; también determina el modificador de daño.
@export var fuerza := 12
## Decide quién actúa primero.
@export var agilidad := 6
## Atributo sin uso ofensivo en estos dos perfiles.
@export var arcana := 0
## Atributo sin uso ofensivo en estos dos perfiles.
@export var resonancia := 0
## Atributo sin uso ofensivo en estos dos perfiles.
@export var elocuencia := 0
## Defensa antes de entrenamiento, armadura y Guardia.
@export var defensa_base := 10
## Bonificación de Ataque del arma natural.
@export var precision := 0
## Protección natural sumada a Defensa, no reducción de daño.
@export_range(0, 10) var armadura := 2
## Caras del único dado de daño del animal.
@export_range(2, 12) var dado_dano := 4
## Daño adicional al dado y al modificador de Fuerza.
@export var dano_fijo := 0
## Nombre del ataque natural mostrado en la ficha.
@export var arma := "Golpe corporal"
## Entradas válidas: guardia, golpe, carga, embestida. Cada una consume un turno rival. Una carga da Ventaja a la embestida posterior.
@export var patron: Array[String] = ["guardia", "golpe", "carga", "embestida"]

func crear() -> Dictionary:
	var placas: Array = []
	if armadura > 0:
		placas.append({"id":"proteccion_natural","slot":"body","displayName":"Protección natural","defense":armadura})
	return {
		"id": nombre, "species":nombre, "level":nivel, "disposition":"neutral",
		"hpMax":salud, "hpInitial":salud,
		"attributes":{"fuerza":fuerza,"agilidad":agilidad,"arcana":arcana,"resonancia":resonancia,"elocuencia":elocuencia},
		"offensiveAttribute":"fuerza","defenseBase":defensa_base,"armor":placas,
		"weapon":{"id":"natural","displayName":arma,"accuracy":precision,
			"damageDice":{"count":1,"sides":dado_dano},"flatDamage":dano_fijo},
		"abilities":[],"passives":[],"patron":patron.duplicate(),
	}
