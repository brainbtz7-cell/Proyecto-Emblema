class_name KitDomador
extends KitDeClase
## Núcleo documentado del Domador; las órdenes de otras especies siguen pendientes.
## Precisión del látigo; la respuesta depende de que este golpe acierte.
@export var precision := 4
## Caras del dado del látigo.
@export var caras := 6
## Daño fijo provisional antes del modificador de Agilidad.
@export var dano_fijo := 4
## Turnos propios de enfriamiento de Marca de Rastreo.
@export var cd_marca := 2
## Turnos propios durante los que el objetivo permanece Rastreado.
@export var duracion_rastreo := 2
## Parte del daño efectivo del látigo que aporta Acoso; no vuelve a aplicar el ritmo de nivel.
@export_range(0.0,1.0,.05) var factor_acoso := .5
## Nivel que habilita la primera cacería de clase.
@export var nivel_primera_caceria := 2
## Identidad del único ejemplar especial que entrega el primer Vínculo.
@export var clave_primera_caceria: StringName = &"uscita_especial_bajios"
## Orientación legible del lugar fijo de la primera cacería.
@export var lugar_primera_caceria := "Claro al sur del sendero central de los Bajíos, antes de Junco."

func nombre_variante() -> String:return "Domador de bestias"
func atributo_ofensivo() -> String:return "agilidad"
func insignia() -> String:return "marca_rastreo"
func nombres() -> Dictionary:
	return {"marca_rastreo":"Marca de Rastreo","vinculo_persecucion":"Vínculo de Persecución"}
func arma() -> Dictionary:
	return {"id":"whip","displayName":"Látigo","hands":1,"accuracy":precision,"damageDice":{"count":1,"sides":caras},"flatDamage":dano_fijo}
func habilidad(id: String,slot: int) -> Dictionary:
	return {"id":id,"label":nombres()[id],"slot":slot,"actionType":"attack","cooldownOwnTurns":cd_marca,"descripcion":descripcion(id)}
func descripcion(id: String) -> String:
	if id=="vinculo_persecucion":
		return "Marca de Rastreo acertada provoca Acoso inmediato: %d %% del daño efectivo del látigo. Una respuesta por turno, sin tirada, turno ni Salud propios. No responde al fallar ni al usar el básico."%roundi(factor_acoso*100)
	return "Golpe de látigo que, al acertar, deja Rastreado durante %d turnos propios. Con Vínculo de Persecución, el compañero responde con Acoso dentro de la misma acción. CD %d. Sin turno de preparación."%[duracion_rastreo,cd_marca]
