class_name CatalogoDeClases
extends RefCounted
## Solo opciones jugables; futuros estilos se agregan cuando sus reglas estén integradas.
const CLASES := {
	"Guerrero": {
		"especialista":{"nombre":"Especialista","descripcion":"Lanza o tridente. Empujes perforantes, defensa reactiva y posturas. Comenzás con una lanza de guerra."},
		"barbaro":{"nombre":"Bárbaro","descripcion":"Mandoble o hacha de guerra. Cortes contundentes, interrupciones y posturas. Comenzás con un mandoble."},
	},
	"Clérigo": {
		"muro":{"nombre":"Muro","descripcion":"Maza y escudo grande. Resiste y prepara Represalia durante tres turnos para descargar el daño acumulado."},
		"asedio":{"nombre":"Asedio","descripcion":"Cetro y escudo. Invoca un aura, acumula cargas y decide entre conservar sus bonos o gastarlas en magia, barreras y curación."},
	},
}

static func valida(clase: String, subclase: String) -> bool:
	return CLASES.has(clase) and CLASES[clase].has(subclase)

static func crear(clase: String, subclase: String) -> EstiloDelGuerrero:
	if not valida(clase,subclase):return null
	return EstiloDelClerigo.new(subclase) if clase=="Clérigo" else EstiloDelGuerrero.new(subclase)
