extends "res://nucleo/combate/kit_explorador.gd"
## Kit aprobado: flechas inmediatas y seguimiento consumido por el próximo intento.
## Precisión del arco antes de estados y ajustes compartidos de nivel.
@export var precision := 4
## Caras del dado básico del arco.
@export var caras := 6
## Daño fijo, antes del modificador de Agilidad.
@export var dano_fijo := 4
## Bonificación de Ataque de Disparo de Acecho.
@export var precision_acecho := 2
## Bonificación al disparo que consume En la mira.
@export var precision_mira := 1
## Ventana de En la mira: turno actual y siguiente.
@export var duracion_mira := 2
## Aumento proporcional del daño del próximo disparo marcado con Pulso.
@export var bonus_pulso := .25
## Factores de daño directo sobre el básico.
@export var factores := {"disparo_acecho":1.0,"flecha_perforante":1.0,"disparo_repliegue":.75,"flecha_desgarradora":1.0}
## Turnos propios completos de espera por técnica.
@export var enfriamientos := {"disparo_acecho":2,"flecha_perforante":2,"disparo_repliegue":2,"flecha_desgarradora":3}
## Armadura ignorada por Flecha perforante, sin reducir otra Defensa.
@export var penetracion := 2
## Ventaja defensiva frente al próximo ataque rival de Repliegue.
@export var ventaja_repliegue := 1
## Daño de Sangrado por activación, sin crítico ni factor de nivel.
@export var sangrado := 1
## Activaciones rivales de Sangrado; renovar no acumula.
@export var duracion_sangrado := 2
## Nombres de ensayo compartidos por inventario, avisos y combate.
@export var rotulos := {"disparo_acecho":"Disparo de Acecho","pulso_cazador":"Pulso del cazador","flecha_perforante":"Flecha perforante","disparo_repliegue":"Disparo de repliegue","flecha_desgarradora":"Flecha desgarradora"}

func nombre_variante() -> String:return "Cazador"
func atributo_ofensivo() -> String:return "agilidad"
func insignia() -> String:return "disparo_acecho"
func nombres() -> Dictionary:return rotulos
func tecnicas_caceria() -> Array:return ["flecha_perforante","disparo_repliegue","flecha_desgarradora"]
func arma() -> Dictionary:
	return {"id":"bow","displayName":"Arco","hands":2,"accuracy":precision,"damageDice":{"count":1,"sides":caras},"flatDamage":dano_fijo,"alcance":"distancia"}
func habilidad(id: String,slot: int) -> Dictionary:
	return {"id":id,"label":str(rotulos[id]),"slot":slot,"actionType":"attack","cooldownOwnTurns":int(enfriamientos[id]),"descripcion":descripcion(id)}
func descripcion(id: String) -> String:
	match id:
		"disparo_acecho":return "Disparo inmediato de %.2f B con Ataque +%d. Acertar deja En la mira durante %d turnos propios, incluido el actual. El próximo intento obtiene Ataque +%d y consume la marca incluso al fallar. CD %d. Una principal, sin preparación."%[float(factores[id]),precision_acecho,duracion_mira,precision_mira,enfriamientos[id]]
		"pulso_cazador":return "Pasiva aprendida cazando al Uscita especial. El disparo que consume En la mira aumenta su daño un %d %%. No ocupa una casilla ni agrega otro golpe."%roundi(bonus_pulso*100)
		"flecha_perforante":return "Disparo inmediato de %.2f B; ignora hasta %d puntos de armadura. No requiere En la mira, pero aprovecha su precisión y Pulso si están disponibles. CD %d."%[float(factores[id]),penetracion,enfriamientos[id]]
		"disparo_repliegue":return "Disparo inmediato de %.2f B. Acierte o no, obtiene Ventaja defensiva frente al próximo intento rival, hasta tu siguiente turno. No requiere En la mira. CD %d."%[float(factores[id]),enfriamientos[id]]
		"flecha_desgarradora":return "Disparo inmediato de %.2f B; al acertar aplica Sangrado de %d PV durante %d activaciones rivales. Renovable, sin acumular; respeta inmunidades. No requiere En la mira. CD %d."%[float(factores[id]),sangrado,duracion_sangrado,enfriamientos[id]]
	return ""
