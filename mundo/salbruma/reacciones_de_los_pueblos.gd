extends Node
## Saludos y reacciones de los vecinos según los encargos entregados.
@export var saludos: Dictionary = {
	"Guardia": "Si vas al muelle, pasá por el medio. Contra el borde se juntan las sogas. La semana pasada me enredé yo y todavía no me dejan olvidarlo.",
	"JefePesquero": "Acercate. Desde acá veo qué botes vuelven y quién baja de cada uno. Si precisás algo, hablamos mientras llegan.",
	"HabitanteDeAlbor": "¿Venís de Junco? Yo iba seguido a su muelle. Últimamente basta con decirlo en voz alta para que se den vuelta a mirarte.",
	"Barquero": "Apoyá el pie en el medio de la tabla si subís. Te lo digo porque la orilla está húmeda y porque ya me caí dos veces ahí mismo.",
	"Pescadora": "¿Me sostenés esa punta un segundo? La red se me vuelve a enredar apenas miro al río. Gracias. ¿Vos también vivís cerca del agua?",
}

@export var reacciones: Dictionary = {
	"Pescador": [
		{"encargo": "puerto_junco_pescador_cuero", "texto": "Hoy alcancé a ver a los del muelle probándose las protecciones. Se las prestaban unos a otros para ver a quién le iban mejor. Gracias por traer el cuero."},
		{"encargo": "puerto_junco_pescador_lomos", "texto": "Los lomos ya están repartidos. Una vecina me guardó un plato para cuando vuelva de pescar. Si querés seguir ayudando, dejé el siguiente pedido en el tablón."},
	],
	"Guardia": [
		{"encargo": "puerto_junco_ultima_marea", "texto": "Lo vi bajar del bote. Me estaba aguantando las ganas de correr al muelle y al final corrimos todos. Gracias por traerlo de vuelta."},
		{"encargo": "puerto_junco_jefe_defensas", "texto": "Anoche hice la ronda y me oí los pasos por primera vez en días. Con las empalizadas levantadas, podemos cubrir el muelle sin abandonar la entrada."},
	],
	"JefePesquero": [
		{"encargo": "puerto_albor_rostro_del_engano", "texto": "Cuando vuelva a Albor voy a pasar por su muelle. Ahí conocí al hombre que escribió la nota. Gracias por ayudarnos a volver a hablar con sus vecinos."},
		{"encargo": "puerto_junco_ultima_marea", "texto": "Cuando volví, alguien había dejado pescado caliente en mi mesa. Me contaron todo lo que hiciste mientras yo faltaba. Sentate un rato, que acá siempre hay sitio para vos."},
	],
	"HabitanteDeAlbor": [
		{"encargo": "puerto_albor_rostro_del_engano", "texto": "Cuando el Profeta te señaló, bajé la vista. Tendría que haberte preguntado qué había pasado. Perdón. Si tenés tiempo, me gustaría escucharte ahora."},
	],
	"Barquero": [
		{"encargo": "puerto_albor_rostro_del_engano", "texto": "Hoy amarró un bote de Junco. El que venía al timón se quedó un buen rato sin saber si bajar. Le sostuve la cuerda hasta que se animó."},
	],
	"Pescadora": [
		{"encargo": "puerto_albor_rostro_del_engano", "texto": "La próxima vez que alguien me diga de quién tengo que desconfiar, le voy a preguntar de qué lo conoce. Ahora, si ves al pescador de Junco, decile que todavía le debo un café."},
	],
}


func _ready() -> void:
	for ruta: String in saludos:
		var vecino := get_parent().get_node_or_null(ruta) as DadorDeEncargos
		if vecino != null:
			vecino.saludo_local = str(saludos[ruta])
			vecino.call_deferred("_actualizar")
	for ruta: String in reacciones:
		var vecino := get_parent().get_node_or_null(ruta) as DadorDeEncargos
		if vecino != null:
			vecino.reacciones.assign(reacciones[ruta])
			vecino.call_deferred("_actualizar")
