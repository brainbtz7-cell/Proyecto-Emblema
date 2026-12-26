extends Node3D
## ManiquÃƒÂ­ de encuentro reemplazable. Referencia: El Marcado 2 y Maestro v66 Ã‚Â§7.2.
## Figura todavÃƒÂ­a provisional; Aliento invertido aplicado a piel visible del cuello.
var torso: Node3D
func _ready() -> void:
	var anterior:=get_node_or_null("ArmaduraProvisional")
	if anterior!=null:anterior.free()
	var metal:=_material(Color("252322"));var piel:=_material(Color("a99f92"));var pelo:=_material(Color("55514b"))
	torso=Node3D.new();torso.name="ArmaduraProvisional";add_child(torso)
	_pieza(torso,Vector3(0,1.30,0),Vector3(.78,.78,.43),metal)
	for lado in [-1.0,1.0]:
		_pieza(torso,Vector3(lado*.27,.48,0),Vector3(.29,.95,.31),metal)
		_pieza(torso,Vector3(lado*.27,.1,-.12),Vector3(.31,.2,.52),metal)
		_pieza(torso,Vector3(lado*.54,1.6,0),Vector3(.4,.34,.5),metal)
		_pieza(torso,Vector3(lado*.57,1.14,.02),Vector3(.24,.65,.28),metal)
	var cuello:=_pieza(torso,Vector3(0,1.8,0),Vector3(.28,.25,.3),piel)
	preload("res://efectos/marcas/marca_aliento.gd").instalar_superficie(cuello,true)
	var cabeza:=MeshInstance3D.new();var forma:=SphereMesh.new();forma.radius=.2;forma.height=.49;cabeza.mesh=forma;cabeza.material_override=piel;cabeza.position=Vector3(0,2.1,0);torso.add_child(cabeza)
	_pieza(torso,Vector3(0,2.19,.15),Vector3(.38,.37,.12),pelo)
	_pieza(torso,Vector3(0,1.89,-.12),Vector3(.24,.22,.13),pelo)
	_pieza(torso,Vector3(0,1.82,.28),Vector3(.16,.62,.14),pelo)
func _material(color: Color) -> StandardMaterial3D:
	var m:=StandardMaterial3D.new();m.albedo_color=color;m.roughness=.76;return m
func _pieza(padre: Node3D,p: Vector3,t: Vector3,m: Material) -> MeshInstance3D:
	var pieza:=MeshInstance3D.new();var caja:=BoxMesh.new();caja.size=t;pieza.mesh=caja;pieza.position=p;pieza.material_override=m;padre.add_child(pieza);return pieza
