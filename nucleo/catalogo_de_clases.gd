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
		"asedio":{"nombre":"Asedio","descripcion":"Vara y escudo. Aura automática desde el inicio de la pelea; acumula cargas y decide entre conservar sus bonos o gastarlas en magia, barreras y curación."},
	},
	"Pícaro": {
		"duelista":{"nombre":"Duelista","descripcion":"Espada corta y daga. Parry y Lecturas, Guardias gratuitas y Contrarréplica condicional. Elegí técnicas y pasiva hasta nivel 4 en I → Habilidades."},
		"asesino":{"nombre":"Asesino","descripcion":"Dos dagas y Agilidad. Camuflaje gratuito antes del ataque, artimañas, Veneno, Sangrado y Ceguera. Elegí técnicas y pasiva en I → Habilidades; kit implementado hasta nivel 4."},
	},
	"Explorador": {
		"domador":{"nombre":"Domador de bestias","descripcion":"Látigo y Agilidad. Whiskerwolf te acompaña al explorar y nadar. Rastreo es certero, hace daño reducido y marca tres turnos; no se repite mientras siga la marca. Tras la cacería del Uscita, el compañero responde a Rastreo y al básico, que renueva la marca. Las otras cacerías especiales desbloquean órdenes de Tambaleo, Ceguera y Sangrado. Progreso en Tab → Diario; técnicas aprendidas en I → Habilidades."},
		"cazador":{"nombre":"Cazador","descripcion":"Arco y Agilidad. Disparo de Acecho golpea y prepara En la mira para la siguiente flecha. Las cacerías especiales enseñan Pulso del cazador, penetración, repliegue defensivo y Sangrado. Progreso en Tab → Diario; técnicas aprendidas en I → Habilidades."},
	},
}

static func valida(clase: String, subclase: String) -> bool:
	return CLASES.has(clase) and CLASES[clase].has(subclase)

static func crear(clase: String, subclase: String) -> EstiloDelGuerrero:
	if not valida(clase,subclase):return null
	if clase=="Clérigo":return EstiloDelClerigo.new(subclase)
	if clase=="Pícaro":return EstiloDelPicaro.new(subclase)
	if clase=="Explorador":return EstiloDelExplorador.new(subclase)
	return EstiloDelGuerrero.new(subclase)

static func restaurar(datos: Dictionary) -> EstiloDelGuerrero:
	var clase:=str(datos.get("clase","Guerrero"))
	var estilo:=crear(clase,str(datos.get("estilo","especialista" if clase=="Guerrero" else "duelista" if clase=="Pícaro" else "domador" if clase=="Explorador" else "muro")))
	if estilo==null:estilo=EstiloDelGuerrero.new()
	estilo.restaurar(datos)
	return estilo
