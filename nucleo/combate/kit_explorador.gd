extends KitDeClase
## Catálogo común: los niveles habilitan desafíos y las victorias enseñan sus premios.
## Objetivos editables; las rutas de escena no cargan modelos al consultar progreso.
@export var definiciones_de_caceria: Array[Resource]=[]
## Premio que abre las cacerías posteriores de esta variante.
@export var recompensa_inicial := "vinculo_persecucion"
## Cuando se habilita, cada desafío debe recibirse del Maestro tras cumplir su hito.
@export var asignacion_por_maestro := false
var clave_primera_caceria: StringName:
	get:return primera_caceria().clave if primera_caceria()!=null else &""
var nivel_primera_caceria: int:
	get:return primera_caceria().nivel_minimo if primera_caceria()!=null else 2
var lugar_primera_caceria: String:
	get:return primera_caceria().lugar if primera_caceria()!=null else ""

func primera_caceria() -> Resource:
	for ficha: Resource in definiciones_de_caceria:
		if str(ficha.recompensa)==recompensa_inicial:return ficha
	return null
func tecnicas_caceria() -> Array:return []
func pasivas_caceria() -> Array:return [recompensa_inicial]
