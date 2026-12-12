extends "res://herramientas/medir_balance_acto_1.gd"
## Entrada compatible para el banco antiguo; ahora valida técnicas y usa equipo/pasivas reales.
func correr() -> void:
	var argumentos := OS.get_cmdline_user_args()
	var jefe: FichaRival=load("res://nucleo/combate/serrabeak_prueba.tres")
	for id: String in BANCO.VARIANTES:
		for plan in ["ofensivo","piedad"]:
			medir(id,3,jefe,4,BANCO.TECNICAS[id],BANCO.PASIVAS[id],plan,100)
	if not argumentos.is_empty():
		var archivo := FileAccess.open(argumentos[0],FileAccess.WRITE)
		archivo.store_string(JSON.stringify(resultados,"  "))
	quit()
