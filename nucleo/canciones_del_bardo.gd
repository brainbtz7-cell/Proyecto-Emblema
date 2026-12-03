class_name CancionesDelBardo
extends Resource
## Una canción equipada fuera del combate. Magnitudes provisionales aprobadas por el creador.
@export var nombre_iniciativa := "Canción de Iniciativa"
@export var nombre_ataque := "Canción de Ataque"
## Se suma únicamente a la iniciativa; no aumenta Agilidad ni sus otros efectos.
@export_range(0,10,1) var bono_iniciativa := 1
## Se suma a las tiradas ofensivas; no aumenta el daño.
@export_range(0,10,1) var bono_ataque := 1

func nombre_de(id: StringName) -> String:
	return nombre_ataque if id==&"ataque" else nombre_iniciativa

func bonos_de(id: StringName) -> Dictionary:
	return {"nombre":nombre_de(id),"ataque":bono_ataque if id==&"ataque" else 0,"iniciativa":bono_iniciativa if id==&"iniciativa" else 0}

func descripcion_de(id: StringName) -> String:
	return "+%d a la tirada de Ataque; sin daño adicional."%bono_ataque if id==&"ataque" else "+%d a Iniciativa; sin modificar Agilidad."%bono_iniciativa

## Copia al comenzar cada duelo: cambiar la canción nunca altera un turno en curso.
static func bonos_en(arbol: SceneTree) -> Dictionary:
	for companero: Node in arbol.get_nodes_in_group("acompanantes"):
		if companero.has_method("bonos_de_cancion"):
			var bonos: Dictionary = companero.bonos_de_cancion()
			if not bonos.is_empty(): return bonos.duplicate(true)
	return {}

static func resumen(bonos: Dictionary) -> String:
	if bonos.is_empty(): return ""
	var efecto := "+%d Ataque"%int(bonos.get("ataque",0)) if int(bonos.get("ataque",0))>0 else "+%d Iniciativa"%int(bonos.get("iniciativa",0))
	return "%s · %s"%[bonos.get("nombre","Bardo"),efecto]
