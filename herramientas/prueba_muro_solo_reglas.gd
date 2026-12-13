extends "res://herramientas/prueba_clerigo_muro.gd"
## Regresión breve del motor; omite menú, aventura, fauna y animaciones de la prueba histórica.
func correr() -> void:
	probar_motor()
	print("MURO_REGLAS_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
