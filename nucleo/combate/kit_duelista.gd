class_name KitDuelista
extends KitDeClase
## Núcleo de Pícaro v16. Las cifras sin definir son calibración de ensayo.
## Precisión de espada corta y daga; una sola tirada por acción.
@export var precision := 4
## Caras del dado del ataque básico.
@export var caras := 6
## Daño adicional del arma, antes del modificador de Agilidad.
@export var dano_fijo := 7
## Defensa temporal del Parry, pendiente de revisión jugando.
@export var defensa_parry := 4
## Fracción del daño básico al adoptar Guardia cerrada.
@export_range(.1,1,.05) var factor_cerrada := .75
## Turnos propios completos que deben pasar antes de repetir Parry; cero permite usarlo cada turno.
@export var cd_parry := 0
## Tope de Lecturas fijado por la ficha.
@export var maximo_lecturas := 3
## Enfoque inicial del ensayo; no se guarda como un recurso acumulado de combate.
@export_enum("apertura","cerrada") var guardia_inicial := "apertura"
## Convención provisional: un fallo automático no es un ataque detenido por la Defensa.
@export var lectura_con_uno_natural := false

func nombre_variante() -> String:return "Duelista"
func atributo_ofensivo() -> String:return "agilidad"
func insignia() -> String:return "parry"
func nombres() -> Dictionary:return {"parry":"Parry"}
func arma() -> Dictionary:
	return {"id":"shortsword_dagger","displayName":"Espada corta y daga","hands":2,"accuracy":precision,"damageDice":{"count":1,"sides":caras},"flatDamage":dano_fijo}
func habilidad(id: String, slot: int) -> Dictionary:
	return {"id":id,"label":"Parry","slot":slot,"actionType":"defend","cooldownOwnTurns":cd_parry,"descripcion":descripcion(id)}
func descripcion(_id: String) -> String:
	return "Acción principal. +%d Defensa hasta tu próximo turno. Un ataque rival detenido concede una Lectura, hasta %d. Las Lecturas duran toda la pelea. Guardia cerrada: +1 Defensa por Lectura y básico al %d %%; Guardia de apertura: +1 Ataque por Lectura y daño completo. Cambiá de Guardia gratis una vez al inicio del turno. No contraataca automáticamente."%[defensa_parry,maximo_lecturas,roundi(factor_cerrada*100)]
