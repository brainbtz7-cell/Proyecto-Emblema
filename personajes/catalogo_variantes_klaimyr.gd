class_name CatalogoVariantesKlaimyr
extends Resource
## Reparto visual estable: el mismo punto conserva su diseño al continuar o descansar.
## Lista de presentación por punto, independiente de estadísticas y azar del juego.
@export var disenos: Array[PackedScene] = []

func visual_para(clave: String) -> PackedScene:
	if disenos.is_empty():return null
	var ultimo := clave.get_slice(":",clave.get_slice_count(":")-1)
	var indice := int(ultimo) if ultimo.is_valid_int() else clave.hash()
	return disenos[posmod(indice,disenos.size())]
