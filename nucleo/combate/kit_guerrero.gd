class_name KitGuerrero
extends Resource
## Magnitudes de prueba del kit de nivel 2, ajustables desde el Inspector.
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

const NOMBRES := {
	"escorpion": "Postura Escorpión",
	"rompeguardia": "Golpe Rompeguardia",
	"furia_encadenada": "Furia Encadenada",
	"segundo_aliento": "Segundo Aliento",
	"punta_palanca": "Punta de Palanca",
	"guardia_asta": "Guardia de Asta",
	"contencion": "Estocada de Contención",
}
const ALTERNATIVAS := {
	"barbaro": ["rompeguardia", "furia_encadenada", "segundo_aliento"],
	"especialista": ["punta_palanca", "guardia_asta", "contencion"],
}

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
	opcion["ataque_inmediato"] = unir_refuerzos_ofensivos and id in ["specialist_signature", "rompeguardia", "furia_encadenada", "punta_palanca"]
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
	return ""
