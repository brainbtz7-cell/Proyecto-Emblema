extends Resource
## Figura provisional, reemplazable cuando se apruebe el diseño propio de Antico.
@export var modelo: PackedScene
## Calzada apartada del patio y de la arena, dentro de la ciudad existente.
@export var posicion := Vector3(33,0,-9)
@export var nombre := "Antico"
@export var titulo := "Antico · Consejero de Nazarak"
## Reconocimiento posterior a la admisión; no revela lo que sabe El Marcado.
@export var reconocimiento := PackedStringArray([
	"Un momento... Esa marca. La vi durante tu prueba.",
	"Soy Antico, consejero del rey Nazarak. Este asunto requiere discreción."
])
## El protagonista recibe esta versión; la falsedad permanece fuera del diálogo.
@export var encargo := PackedStringArray([
	"Se perdió el contacto con una patrulla cerca de la cueva prohibida."
])
@export_multiline var propuesta := "Busca sus rastros y averigua qué ocurrió. Tendrás que ir solo. ¿Puedes encargarte?"
@export var respuesta_aceptar := "Buscaré la patrulla."
@export var respuesta_prepararse := "Necesito prepararme."
@export_multiline var recordatorio := "Busca el rastro de la patrulla cerca de la cueva prohibida. Recuerda: tendrás que ir solo."
@export_multiline var objetivo_consejero := "Hablá con Antico, el consejero, en la calzada al noroeste del coliseo."
@export_multiline var objetivo_patrulla := "Buscá rastros de la patrulla cerca de la cueva prohibida."
## El destino construido convive con la salida temporal de pruebas de Antico.
@export_multiline var aviso_continuacion := "Entrá en la cueva siguiendo la brújula. Antico conserva la salida de prueba a Salbruma."
@export var titulo_encargo := "La patrulla desaparecida"
@export_multiline var confirmacion := "Encargo de Antico guardado."
