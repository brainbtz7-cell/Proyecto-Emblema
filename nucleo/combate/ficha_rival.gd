class_name FichaRival
extends Resource
## Datos editables de un rival. Separados de los atributos del protagonista.
## Nombre mostrado en el encuentro.
@export var nombre := "Escarión"
## Disposición mostrada en la ficha; la agresión en exploración sigue a cargo de la criatura.
@export_enum("neutral", "hostile") var disposicion := "neutral"
## Conserva la retirada gratuita de los encuentros anteriores que la permitían.
@export var permite_retirada := false
## Excluye al jefe del ajuste de duración de enemigos ordinarios.
@export var es_jefe := false
## Estados rechazados explícitamente. No se asignan inmunidades a todos los jefes.
@export var inmunidades: PackedStringArray = []
## Nivel usado para el entrenamiento de ataque y defensa.
@export_range(1, 10) var nivel := 2
## PV al comenzar cada encuentro.
@export_range(1, 100) var salud := 18
## Fuerza del rival, usada ofensivamente cuando la ficha la selecciona.
@export var fuerza := 12
## Decide quién actúa primero.
@export var agilidad := 6
## Arcana disponible para perfiles con ataque mágico.
@export var arcana := 0
## Resonancia disponible para perfiles con ataque mágico.
@export var resonancia := 0
## Atributo de la tirada ofensiva y del modificador de daño.
@export_enum("fuerza", "agilidad", "arcana", "resonancia") var atributo_ofensivo := "fuerza"
## Permite distinguir hechizos de golpes físicos sin otro motor de combate.
@export_enum("fisico", "magico") var tipo_de_dano := "fisico"
## Atributo sin uso ofensivo en estos perfiles.
@export var elocuencia := 0
## Defensa antes de entrenamiento, armadura y Guardia.
@export var defensa_base := 10
## Piso de acierto inicial del jugador, antes de estados o Guardia. Cero conserva las tiradas normales.
@export_range(0.0, .95, .01) var acierto_base_minimo_jugador := 0.0
## Bonificación de Ataque del arma.
@export var precision := 0
## Protección sumada a Defensa, no reducción de daño.
@export_range(0, 10) var armadura := 2
## Identificador de la protección, independiente de su valor.
@export var id_proteccion := "proteccion_natural"
## Nombre de la protección mostrado en la ficha.
@export var nombre_proteccion := "Protección natural"
## Caras del único dado de daño del rival.
@export_range(2, 12) var dado_dano := 4
## Daño adicional al dado y al modificador del atributo ofensivo.
@export var dano_fijo := 0
## Identificador del arma, independiente de su modelo visual y estadísticas.
@export var id_arma := "natural"
## Nombre del arma o ataque mostrado en la ficha.
@export var arma := "Golpe corporal"
## Entradas válidas: guardia, golpe, carga, embestida. Cada una consume un turno rival. Una carga da Ventaja a la embestida posterior.
@export var patron: Array[String] = ["guardia", "golpe", "carga", "embestida"]

## Mecánica contextual opcional; no altera los encuentros ordinarios.
@export var encuentro_ciclico: ReglasDeEncuentroCiclico

func crear() -> Dictionary:
	var placas: Array = []
	if armadura > 0:
		placas.append({"id":id_proteccion,"slot":"body","displayName":nombre_proteccion,"defense":armadura})
	return {
		"id": nombre, "species":nombre, "level":nivel, "disposition":disposicion,
		"es_jefe":es_jefe, "encuentro_ciclico":encuentro_ciclico.crear() if encuentro_ciclico else {},
		"hpMax":salud, "hpInitial":salud,
		"acierto_base_minimo_jugador":acierto_base_minimo_jugador,
		"attributes":{"fuerza":fuerza,"agilidad":agilidad,"arcana":arcana,"resonancia":resonancia,"elocuencia":elocuencia},
		"offensiveAttribute":atributo_ofensivo,"defenseBase":defensa_base,"armor":placas,
		"weapon":{"id":id_arma,"displayName":arma,"accuracy":precision,
			"damageDice":{"count":1,"sides":dado_dano},"flatDamage":dano_fijo,"tipo":tipo_de_dano},
		"abilities":[],"passives":[],"patron":patron.duplicate(),"inmunidades":inmunidades.duplicate(),
	}
