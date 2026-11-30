extends CriaturaDePrueba
## Selecciona únicamente el visual; conserva las reglas e interacciones de la criatura.
## Alterna diseños en los asaltantes comunes. Desactivar para personajes únicos.
@export var alternar_disenos := true
## Reparto editable sin cambiar apariciones, misiones ni guardado.
@export var catalogo_visual: CatalogoVariantesKlaimyr = preload("res://personajes/modelos/klaimyr/asaltantes_variados.tres")

func _ready() -> void:
	if alternar_disenos and catalogo_visual:
		var clave := clave_de_experiencia if not clave_de_experiencia.is_empty() else String(clave_de_derrota_unica)
		if not clave.is_empty():
			var visual := catalogo_visual.visual_para(clave)
			if visual:modelo_visual = visual
	super._ready()
