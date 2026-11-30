extends CriaturaDePrueba
## Reparte los visuales sin cambiar apariciones, interacciones ni claves de guardado.
## Alterna diseños en los asaltantes comunes. Desactivar para personajes únicos.
@export var alternar_disenos := true
## Reparto editable sin cambiar apariciones, misiones ni guardado.
@export var catalogo_visual: CatalogoVariantesKlaimyr = preload("res://personajes/modelos/klaimyr/asaltantes_variados.tres")
## Muestra el arma que empuña la variante, conservando los números de su ficha.
@export var mostrar_arma_del_modelo := true

func _ready() -> void:
	if alternar_disenos and catalogo_visual:
		var clave := clave_de_experiencia if not clave_de_experiencia.is_empty() else String(clave_de_derrota_unica)
		if not clave.is_empty():
			var visual := catalogo_visual.visual_para(clave)
			if visual:modelo_visual = visual
	super._ready()
	if ficha_de_combate != null and mostrar_arma_del_modelo:
		# Cada aparición recibe su copia: renombrar el arma no modifica el perfil compartido.
		ficha_de_combate = ficha_de_combate.duplicate() as FichaRival
		if _modelo is FiguraKlaimyrArmado:
			var tridente := (_modelo as FiguraKlaimyrArmado).arma_visual == FiguraKlaimyrArmado.ArmaVisual.TRIDENTE
			ficha_de_combate.id_arma = "klaimyr_tridente" if tridente else "klaimyr_espada"
			ficha_de_combate.arma = "Tridente" if tridente else "Espada"
		elif _modelo is FiguraBandidoRobusto:
			ficha_de_combate.id_arma = "klaimyr_punos"
			ficha_de_combate.arma = "Puños"
