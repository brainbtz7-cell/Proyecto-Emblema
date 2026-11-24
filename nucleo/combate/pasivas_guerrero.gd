class_name PasivasGuerrero
extends Resource
## Reglas de nivel 3. Las magnitudes se editan aquí y no se guardan como estado de combate.
@export_range(1, 10, 1) var furia_maxima := 2
@export_range(0, 20, 1) var dano_por_furia := 1
@export_range(.05, .95, .05) var umbral_piel := .5
@export_range(0, 20, 1) var defensa_piel := 1
@export_range(0, 20, 1) var defensa_linea := 1
## Penetración provisional aprobada; solo resta armadura, nunca Defensa base.
@export_range(0, 20, 1) var penetracion_presion := 1
@export_range(0, 10, 1) var enfriamiento_presion := 1
## Bono único aprobado: otro fallo renueva la disponibilidad, no suma otra copia.
@export_range(0, 20, 1) var ataque_linea := 1

const NOMBRES := {
	"furia_ascendente": "Furia Ascendente",
	"piel_de_guerra": "Piel de Guerra",
	"presion_de_palanca": "Presión de Palanca",
	"linea_inmovil": "Línea Inmóvil",
}
const ALTERNATIVAS := {
	"barbaro": ["furia_ascendente", "piel_de_guerra"],
	"especialista": ["presion_de_palanca", "linea_inmovil"],
}

func valida(estilo: String, id: String) -> bool:
	return id in ALTERNATIVAS.get(estilo, [])

func definicion(id: String) -> Dictionary:
	return {"id": id, "label": str(NOMBRES.get(id, "")), "descripcion": descripcion(id)}

func descripcion(id: String) -> String:
	match id:
		"furia_ascendente":
			return "Cada básico acertado suma 1 Furia (máximo %d). Cada acumulación añade +%d daño al siguiente básico. Un básico fallado pierde toda la Furia." % [furia_maxima,dano_por_furia]
		"piel_de_guerra":
			return "Una vez por combate, al recibir daño y quedar por debajo del %d %% de vida, ganás +%d Defensa para el resto del encuentro y Ventaja en tu siguiente básico." % [roundi(umbral_piel*100),defensa_piel]
		"presion_de_palanca":
			return "Si tu básico anterior acertó, el siguiente obtiene Ventaja y %d penetración de armadura. Al activarse, se enfría durante %d turno propio." % [penetracion_presion,enfriamiento_presion]
		"linea_inmovil":
			return "+%d Defensa. Cuando el enemigo falla un ataque, tu siguiente intento básico obtiene +%d Ataque. Este bono no se acumula." % [defensa_linea,ataque_linea]
	return ""
