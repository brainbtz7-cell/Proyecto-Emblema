extends FiguraHabitante
## Gestos ambientales opcionales; caminar y acompañar conservan el animador compartido.
@export_enum("Reposo","Conversación","Saludo") var gesto_social := 0

func _process(delta: float) -> void:
	super(delta)
	if esqueleto == null or not _puede_animarse():return
	if gesto_social == 1:
		_girar("BrazoIzquierdo",Vector3.RIGHT,.18)
		_girar("AntebrazoIzquierdo",Vector3.RIGHT,.35+.12*sin(_tiempo*2.1))
		_girar("Cabeza",Vector3.RIGHT,.025*sin(_tiempo*2.5))
	elif gesto_social == 2:
		_girar("BrazoIzquierdo",Vector3.RIGHT,1.2)
		_girar("AntebrazoIzquierdo",Vector3.RIGHT,.55)
		_girar("ManoIzquierdo",Vector3.UP,.2*sin(_tiempo*6))
