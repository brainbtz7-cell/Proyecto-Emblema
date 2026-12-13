class_name KitAsedio
extends KitDeClerigo
## Valores de ensayo del Asedio; la generación y los bonos de cargas siguen la ficha v16.
## Precisión del ataque de cetro, que usa Resonancia.
@export var precision_cetro := 4
## Caras del dado de daño del cetro.
@export var caras_cetro := 4
## Daño añadido al dado y al modificador de Resonancia.
@export var dano_fijo_cetro := 0
## Daño automático del aura por carga conservada.
@export var aura_por_carga := 2
## Daño añadido al aura completa por la primera pasiva.
@export var aura_pasiva := 1
## Fracción del daño mágico efectivo que roba la segunda pasiva.
@export var robo_de_vida := .25
## Daño de la técnica de nivel 2, antes de Ventajas de nivel.
@export var dano_descarga := 10
## Salud máxima recuperada por Transfusión Arcana.
@export var curacion_inicial := .20
## CD de las técnicas de daño, escudo y sello de nivel 2.
@export var cd_tecnica_inicial := 2
## CD de la curación de nivel 2.
@export var cd_curacion_inicial := 3
## Daño de Detonación por carga gastada.
@export var detonacion_por_carga := 6
## Incremento del daño del aura mientras el rival está Vulnerable.
@export var vulnerabilidad := .50
## PV de barrera por carga gastada.
@export var barrera_por_carga := 4
## Fracción de Salud curada por cada carga de Transfusión Profunda.
@export var curacion_profunda_por_carga := .12

const ACTIVAS := {2:["descarga_asedio","guardia_carga","transfusion_arcana","sello_debilitante"],4:["detonacion_asedio","bastion_resonante","transfusion_profunda","sello_ruina"]}
const PASIVAS := ["aura_intensificada","vampirismo_resonante"]
const NOMBRES := {"aura_asedio":"Aura de Asedio","descarga_asedio":"Descarga de Asedio","guardia_carga":"Guardia de Carga","transfusion_arcana":"Transfusión Arcana","sello_debilitante":"Sello Debilitante","detonacion_asedio":"Detonación de Asedio","bastion_resonante":"Bastión Resonante","transfusion_profunda":"Transfusión Profunda","sello_ruina":"Sello de Ruina","aura_intensificada":"Aura intensificada","vampirismo_resonante":"Vampirismo resonante"}

func activas() -> Dictionary:return ACTIVAS
func pasivas() -> Array:return PASIVAS
func nombres() -> Dictionary:return NOMBRES
func insignia() -> String:return "aura_asedio"
func insignia_automatica() -> bool:return true
func nombre_variante() -> String:return "Asedio"
func atributo_ofensivo() -> String:return "resonancia"
func arma() -> Dictionary:
	return {"id":"scepter_shield","displayName":"Cetro y escudo","hands":1,"accuracy":precision_cetro,"damageDice":{"count":1,"sides":caras_cetro},"flatDamage":dano_fijo_cetro,"tipo":"magico"}

func habilidad(id: String, slot: int) -> Dictionary:
	var minimo:=int({"descarga_asedio":2,"guardia_carga":1,"transfusion_arcana":1,"sello_debilitante":1,"detonacion_asedio":2,"bastion_resonante":2,"transfusion_profunda":2,"sello_ruina":2}.get(id,0))
	var maximo:=int({"detonacion_asedio":4,"bastion_resonante":3,"transfusion_profunda":4,"sello_ruina":3}.get(id,minimo))
	var cd:=int({"aura_asedio":0,"transfusion_arcana":cd_curacion_inicial,"detonacion_asedio":3,"bastion_resonante":3,"transfusion_profunda":4,"sello_ruina":4}.get(id,cd_tecnica_inicial))
	var tipo:="attack" if id in ["descarga_asedio","detonacion_asedio"] else "heal" if id in ["transfusion_arcana","transfusion_profunda"] else "defend"
	return {"id":id,"label":NOMBRES[id],"slot":slot,"actionType":tipo,"cooldownOwnTurns":cd,"descripcion":descripcion(id),"coste_minimo":minimo,"coste_maximo":maximo,"coste_elegido":minimo}

func descripcion(id: String) -> String:
	match id:
		"aura_asedio":return "Aura permanente: se activa sola al entrar en combate, sin gastar acción ni casilla activa. Al cierre de la ronda, después de ambas acciones, inflige %d de daño por carga conservada, sin tirada. Los pasivos se ordenan por Iniciativa del causante y una baja cancela los pendientes. Ganás una carga al inicio de cada turno propio; máximo igual a tu nivel. Las cargas impares suman Ataque y las pares Defensa."%aura_por_carga
		"descarga_asedio":return "2 cargas. Descarga mágica de %d de daño, con tirada de Ataque. CD %d turnos."%[dano_descarga,cd_tecnica_inicial]
		"guardia_carga":return "1 carga. Ventaja defensiva hasta tu próximo turno. Si falla un ataque rival, recuperás una carga. CD %d turnos."%cd_tecnica_inicial
		"transfusion_arcana":return "1 carga. Recupera %d %% de tu Salud máxima; no se gasta con Salud completa. CD %d turnos."%[roundi(curacion_inicial*100),cd_curacion_inicial]
		"sello_debilitante":return "1 carga. El próximo ataque rival tiene Desventaja. CD %d turnos."%cd_tecnica_inicial
		"aura_intensificada":return "El aura completa inflige +%d de daño mientras conserve al menos una carga."%aura_pasiva
		"vampirismo_resonante":return "Recupera %d %% del daño mágico efectivo que causás, incluido el aura. Se acumulan las fracciones hasta recuperar un PV."%roundi(robo_de_vida*100)
		"detonacion_asedio":return "2–4 cargas a elección. %d de daño mágico por carga, con tirada. Con 4 cargas aplica Vulnerable hasta el cierre de tu próxima ronda, incluido su pulso de aura. CD 3 turnos."%detonacion_por_carga
		"bastion_resonante":return "2–3 cargas a elección. Barrera de %d PV por carga hasta tu próximo turno. Con 3 añade Ventaja defensiva. Absorber por completo un ataque recupera una carga. CD 3 turnos."%barrera_por_carga
		"transfusion_profunda":return "2–4 cargas a elección. Cura %d %% de tu Salud máxima por carga. Con 4 elimina un estado negativo. CD 4 turnos."%roundi(curacion_profunda_por_carga*100)
		"sello_ruina":return "2–3 cargas a elección. Reduce en 1 la Defensa rival durante 2 turnos; con 3 dura 3. Su próximo ataque tiene Desventaja. No acumula consigo mismo. CD 4 turnos."
	return ""

func resumen_coste(id: String, gasto: int, factor_dano := 1.0) -> String:
	match id:
		"detonacion_asedio":return "%d daño mágico%s"%[roundi(gasto*detonacion_por_carga*factor_dano)," · Vulnerable" if gasto==4 else ""]
		"bastion_resonante":return "%d PV de barrera%s"%[gasto*barrera_por_carga," · Ventaja defensiva" if gasto==3 else ""]
		"transfusion_profunda":return "%d %% de Salud%s"%[roundi(curacion_profunda_por_carga*gasto*100)," · Limpia un estado" if gasto==4 else ""]
		"sello_ruina":return "Defensa -1 durante %d turnos"%(3 if gasto==3 else 2)
	return ""
