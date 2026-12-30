extends FiguraKlaimyrArmado
## El tridente se monta en el hueso de equipo y el gesto existente resuelve ambas manos.

func _ready() -> void:
	super._ready()
	activar_equipo_del_duelo()

func activar_equipo_del_duelo() -> void:
	if esqueleto == null or not _huesos.has("Arma") or esqueleto.has_node("TridenteDelAspirante"):
		return
	var enlace := BoneAttachment3D.new()
	enlace.name = "TridenteDelAspirante"
	enlace.bone_name = "Arma"
	esqueleto.add_child(enlace)
	var catalogo: Resource = load("res://objetos/modelos/armas/catalogo_meshy.tres")
	catalogo.instanciar("tridente", enlace)
	var arma := enlace.get_node("ModeloMeshy") as Node3D
	arma.scale *= .96
