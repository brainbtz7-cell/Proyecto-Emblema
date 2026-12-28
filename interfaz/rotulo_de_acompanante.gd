extends RefCounted
## Rótulo compartido por el compañero en exploración y combate.

static func crear() -> Label3D:
	var rotulo := Label3D.new()
	rotulo.name = "NombreDelAcompanante"
	rotulo.position.y = 1.15
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.font = preload("res://interfaz/fuentes/cormorant_garamond.ttf")
	rotulo.font_size = 42
	rotulo.outline_size = 6
	rotulo.pixel_size = .0038
	return rotulo
