class_name KitGuerrero
extends Resource
## Magnitudes de prueba del kit N2–4, ajustables desde el Inspector.
## Los refuerzos sin alternativa defensiva atacan al activarse.
@export var unir_refuerzos_ofensivos := true
## Daño fijo del Especialista, antes del modificador de Fuerza.
@export var dano_fijo_especialista := 1
## Daño fijo del Bárbaro, compartido por sus armas de ensayo.
@export var dano_fijo_barbaro := 1
@export var curacion := 6
@export var penetracion := 1
@export var bono_punta := 2
@export var sangrado := 1
@export var duracion_sangrado := 2
@export var insignia_dano := 2
@export var insignia_cd := 2
## Nombres aprobados; compartidos por botones, fichas y selección de habilidades.
@export var nombre_insignia_especialista := "Estocada"
@export var nombre_insignia_barbaro := "Tajo descendente"
## Cólera añade penetración por modificador de Fuerza y por cada dos niveles.
@export var colera_por_fuerza := 1
@export var colera_por_dos_niveles := 1
## Buey Bárbaro: Defensa base y reducción proporcional en Cólera.
@export var defensa_buey := 1
@export_range(0,1,.05) var resistencia_buey := .25
## Buey Especialista: mitigación base única y por impacto/turno con Maestría.
@export var mitigacion_buey := 1
@export var mitigacion_maestria := 2
## Respuesta de Maestría: proporción del golpe completo y acierto garantizado de prueba, sin crítico forzado.
@export var factor_respuesta_buey := .50
@export var respuesta_buey_certera := true
## Magnitudes de técnicas N4; el resto de enfriamientos proviene de la ficha.
@export var defensa_martillo := 2
@export var precision_cambio := 2
@export var dano_cambio := 2
@export var dano_replica := 3
@export var precision_compas := 2
@export var reduccion_quebranto := 1
@export var duracion_quebranto := 2

const NOMBRES := {
	"escorpion": "Postura Escorpión",
	"rompeguardia": "Golpe Rompeguardia",
	"furia_encadenada": "Furia Encadenada",
	"segundo_aliento": "Segundo Aliento",
	"punta_palanca": "Punta de Palanca",
	"guardia_asta": "Guardia de Asta",
	"contencion": "Estocada de Contención",
	"buey":"Postura Buey",
	"martillo_manada":"Martillo de la Manada",
	"cambio_presa":"Cambio de Presa",
	"replica_salvaje":"Réplica Salvaje",
	"compas_cazador":"Compás del Cazador",
	"fijar_rival":"Fijar al Rival",
	"quebranto_asta":"Quebranto de Asta",
}
const ALTERNATIVAS := {
	"barbaro": ["rompeguardia", "furia_encadenada", "segundo_aliento"],
	"especialista": ["punta_palanca", "guardia_asta", "contencion"],
}
const ALTERNATIVAS_N4 := {"barbaro":["martillo_manada","cambio_presa","replica_salvaje"],"especialista":["compas_cazador","fijar_rival","quebranto_asta"]}

func habilidad(id: String, slot: int) -> Dictionary:
	var nombre := nombre_insignia_especialista if id == "specialist_signature" else nombre_insignia_barbaro if id == "barbarian_signature" else str(NOMBRES.get(id, id.capitalize()))
	var opcion := {"id": id, "label": nombre,
		"slot": slot, "actionType": "preparation", "cooldownOwnTurns": 2, "nextBasic": {}}
	match id:
		"specialist_signature":
			opcion.nextBasic = {"flatDamage": insignia_dano}
			opcion.cooldownOwnTurns = insignia_cd
		"barbarian_signature":
			opcion.actionType = "main"
			opcion.cooldownOwnTurns = insignia_cd
			opcion.nextBasic = {"flatDamage": insignia_dano, "interrupt": 1}
		"escorpion":
			opcion.actionType = "posture"
			opcion.cooldownOwnTurns = 0
		"rompeguardia":
			opcion.nextBasic = {"breakGuard": 1}
		"furia_encadenada":
			opcion.nextBasic = {"chain": 1}
		"segundo_aliento":
			opcion.actionType = "heal"
			opcion.cooldownOwnTurns = 3
		"punta_palanca":
			opcion.nextBasic = {"attackBonus": bono_punta, "penetration": penetracion}
		"guardia_asta":
			opcion.actionType = "defend"
			opcion.cooldownOwnTurns = 3
		"contencion":
			opcion.actionType = "attack"
			opcion.cooldownOwnTurns = 3
		"martillo_manada":
			opcion["unico_por_combate"]=true
			opcion.nextBasic={"critical":1,"derribo":1}
		"cambio_presa":opcion.nextBasic={"attackBonus":precision_cambio,"flatDamage":dano_cambio}
		"replica_salvaje":opcion.nextBasic={"flatDamage":dano_replica}
		"compas_cazador":opcion.nextBasic={"attackBonus":precision_compas,"ignoreDisadvantage":1}
		"fijar_rival":
			opcion.nextBasic={"denyGuard":1}
			opcion.cooldownOwnTurns=3
		"quebranto_asta":
			opcion.nextBasic={"quebranto":1}
			opcion.cooldownOwnTurns=3
	opcion["ataque_inmediato"] = unir_refuerzos_ofensivos and id in ["specialist_signature", "rompeguardia", "furia_encadenada", "punta_palanca","cambio_presa","replica_salvaje","compas_cazador","fijar_rival","quebranto_asta"]
	opcion["descripcion"] = descripcion(id)
	return opcion

func descripcion(id: String) -> String:
	match id:
		"specialist_signature":
			return ("Afianzamiento y empuje inmediato con +%d de daño." if unir_refuerzos_ofensivos else "Afianzamiento. El siguiente intento básico recibe +%d de daño.") % insignia_dano
		"barbarian_signature":
			return "Golpe inmediato. El siguiente básico recibe +%d de daño y puede interrumpir una canalización." % insignia_dano
		"rompeguardia":
			return ("Golpe inmediato." if unir_refuerzos_ofensivos else "Prepara el siguiente básico.") + " Elimina Guardia rival y obtiene Ventaja si el objetivo está defendiéndose."
		"furia_encadenada":
			return "Prepara dos básicos consecutivos. Tras acertar el primero, el segundo recibe +1 Ataque y +1 daño. Fallar termina la cadena."
		"segundo_aliento":
			return "Recupera hasta %d PV. Consume la acción principal." % curacion
		"punta_palanca":
			return (("Ataque inmediato" if unir_refuerzos_ofensivos else "Prepara el siguiente básico") + " con +%d Ataque y %d penetración de armadura.") % [bono_punta, penetracion]
		"guardia_asta":
			return "+2 Defensa hasta tu próximo turno. Si el rival falla, tu siguiente básico obtiene Ventaja."
		"contencion":
			return "Estocada rápida. Si impacta, el próximo ataque enemigo tiene Desventaja."
		"escorpion":
			return "Equipada durante toda la pelea, sin ocupar una habilidad activa. Bárbaro obtiene penetración y Cólera. Especialista abre Herida y obtiene Sangrado con Maestría. El estado avanzado empieza en el segundo turno propio."
		"buey":return "Postura equipada N4, sin casilla activa. Bárbaro: +%d Defensa; Cólera reduce daño un %d %%. Especialista: mitiga el siguiente impacto en %d; Maestría mitiga %d del primer impacto por turno enemigo y responde con %.2f B (%s). Cambio gratuito al inicio del turno, reinicia Cólera/Maestría."%[defensa_buey,roundi(resistencia_buey*100),mitigacion_buey,mitigacion_maestria,factor_respuesta_buey,"certero, sin crítico forzado" if respuesta_buey_certera else "tirada propia"]
		"martillo_manada":return "Una vez por combate. Preparación gratuita: +%d Defensa hasta tu próximo turno; el siguiente básico es crítico asegurado y Derriba (una acción anulada, salvo inmunidad). Elegí Atacar o Guardia; no concede otra principal."%defensa_martillo
		"cambio_presa":return "Requiere cambiar de postura este turno. Básico inmediato con +%d Ataque y +%d daño. CD 2."%[precision_cambio,dano_cambio]
		"replica_salvaje":return "Requiere haber recibido daño rival desde tu turno anterior. Básico inmediato con +%d daño. CD 2."%dano_replica
		"compas_cazador":return "Básico inmediato con +%d Ataque; ignora la Desventaja propia de ese intento. CD 2."%precision_compas
		"fijar_rival":return "Básico inmediato. Al acertar, el rival no puede cubrirse en su siguiente turno: realiza su ataque normal. CD 3. No anula acciones de jefe."
		"quebranto_asta":return "Básico inmediato. Al acertar, Defensa rival −%d durante %d turnos rivales, sin acumular. CD 3."%[reduccion_quebranto,duracion_quebranto]
	return ""
