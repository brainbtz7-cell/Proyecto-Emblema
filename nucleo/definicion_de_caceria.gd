extends Resource
## Objetivo único y recompensa de una cacería. La escena es una ruta para no cargar modelos en el motor.
## Identidad persistente del ejemplar, compartida con su escena de fauna.
@export var clave: StringName
## ID de especie del registro del Explorador.
@export var especie := ""
## Título que aparece en el Diario.
@export var titulo := ""
## Nivel que permite aceptar el desafío al descubrir la especie.
@export var nivel_minimo := 2
## Cacería anterior necesaria. Vacía para la primera.
@export var requisito: StringName
## Habilidad o pasiva que enseña la victoria.
@export var recompensa := ""
## Lugar de búsqueda descrito al jugador.
@export_multiline var lugar := ""
## Región relativa a la raíz de Salbruma; sus coordenadas locales aíslan las etapas.
@export var region := NodePath(".")
## Posición local X/Z fija dentro de esa región.
@export var sitio := Vector2.ZERO
## Escena original reutilizada y modificada por este ejemplar.
@export_file("*.tscn") var escena := ""
