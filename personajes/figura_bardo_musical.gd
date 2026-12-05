extends FiguraHabitante
## Solo la copia musical: sentado sobre el tronco, manos apoyadas y rasgueo.
@export var descenso_sentado := .34
@export var ritmo_rasgueo := 3.0
@export var amplitud_rasgueo := .025
@export var ajuste_mano_izquierda := Vector3(-.07,.05,-.03)
@export var giro_muneca_izquierda := -1.05

func _ready() -> void:
	super()
	caminar_al_moverse = false
	ajustar_relieve = false
	position.y -= descenso_sentado

func _process(delta: float) -> void:
	super(delta)
	if esqueleto == null or not _puede_animarse():return
	for sufijo: String in ["Derecho","Izquierdo"]:
		_girar("Muslo"+sufijo,Vector3.RIGHT,1.32)
		_girar("Pierna"+sufijo,Vector3.RIGHT,-1.38)
		_girar("Pie"+sufijo,Vector3.RIGHT,.06)
		var apoyo := esqueleto.to_global(esqueleto.get_bone_global_pose(_huesos["ApoyoMano"+sufijo]).origin)
		if sufijo == "Derecho":apoyo += global_basis*Vector3(0,sin(_tiempo*TAU*ritmo_rasgueo)*amplitud_rasgueo,0)
		else:apoyo += global_basis*ajuste_mano_izquierda
		IKDeDosHuesos.resolver(esqueleto,_reposos,_huesos["Brazo"+sufijo],_huesos["Antebrazo"+sufijo],_huesos["Mano"+sufijo],apoyo,global_basis*Vector3.FORWARD)
	_girar("ManoIzquierdo",Vector3.FORWARD,giro_muneca_izquierda)
	_girar("Cabeza",Vector3.RIGHT,.035*sin(_tiempo*2.4))
