class_name ReglasDeCombate
extends Resource
## Convenciones del encuentro v2. Los números del JSON son datos de prueba.

@export_file("*.json") var archivo := "res://nucleo/combate/combate_jugable_config.json"
@export var entrenamiento_por_nivel := 1
@export var empate_para_defensor := true
@export var uno_falla := true
@export var veinte_critico := true
@export var empate_iniciativa_para_jugador := true
@export var guardar_preparaciones := true
@export var combinar_preparaciones := true
## Ajuste compartido de duración según nivel. Los jefes conservan su propia mecánica.
@export var ritmo: RitmoDeCombate = preload("res://nucleo/combate/ritmo_prueba.tres")

func leer() -> Dictionary:
	var datos: Variant = JSON.parse_string(FileAccess.get_file_as_string(archivo))
	assert(datos is Dictionary and datos.get("schema") == "proyecto-emblema.playable-battle.v2", "Se requieren datos v2.")
	assert(int(datos.scene.enemyCount) == 1, "El duelo de esta entrega es uno contra uno.")
	return datos.duplicate(true)
