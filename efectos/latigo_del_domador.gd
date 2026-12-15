class_name LatigoDelDomador
extends Node3D
## Geometría original provisional: mango y correa articulada, sin colisión propia.
var segmentos: Array[MeshInstance3D]=[]
var tension := 0.0:
	set(valor):
		tension=clampf(valor,0,1)
		_actualizar()

func _ready() -> void:
	var mango := MeshInstance3D.new()
	mango.name = "MangoTemporal"
	var forma := CylinderMesh.new()
	forma.height=.28
	forma.top_radius=.025
	forma.bottom_radius=.032
	forma.radial_segments=10
	mango.mesh=forma
	mango.material_override=_material(Color("64442e"))
	add_child(mango)
	for i in 16:
		var pieza := MeshInstance3D.new()
		pieza.name="Correa%02d"%i
		var seccion := CylinderMesh.new()
		seccion.height=1
		seccion.top_radius=lerpf(.016,.006,float(i)/16)
		seccion.bottom_radius=seccion.top_radius
		seccion.radial_segments=6
		pieza.mesh=seccion
		pieza.material_override=_material(Color("70452b"))
		add_child(pieza)
		segmentos.append(pieza)
	_actualizar()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color=color
	material.roughness=.95
	return material

func _punto(t: float) -> Vector3:
	var reposo := Vector3(sin(t*PI)*.17,.16-t*.66,-sin(t*PI)*.20)
	var extendido := Vector3(sin(t*PI)*.13,.16+sin(t*PI)*.28,-t*1.80)
	return reposo.lerp(extendido,tension)

func _actualizar() -> void:
	for i in segmentos.size():
		var inicio := _punto(float(i)/segmentos.size())
		var fin := _punto(float(i+1)/segmentos.size())
		segmentos[i].position=(inicio+fin)*.5
		segmentos[i].quaternion=Quaternion(Vector3.UP,inicio.direction_to(fin))
		segmentos[i].scale.y=inicio.distance_to(fin)
