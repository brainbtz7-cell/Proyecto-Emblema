extends "res://mundo/kharzun/jugador_de_kharzun.gd"
func _ready() -> void:
	set_physics_process(false);add_to_group("persistentes");add_to_group("protagonista")
	nivel_de_prueba=1;progreso.restaurar({"nivel":1,"porcentaje":0},1);pv_actuales=salud_maxima()-2;_ultimo_lugar_seguro=global_position
func _physics_process(_delta: float) -> void:pass
func _actualizar_arma_visible() -> void:pass
func _recuperar_recompensas_de_encargos() -> void:pass
