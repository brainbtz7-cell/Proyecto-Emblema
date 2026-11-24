@tool
extends StaticBody3D
## Tres siluetas originales con mallas compartidas y la colisión histórica.
## -1 elige por posición; 0 abierta, 1 inclinada, 2 compacta.
@export_range(-1,2,1) var silueta := -1:
	set(valor):
		silueta = valor
		if is_node_ready():_reconstruir()
static var _modelos: Dictionary[int,Dictionary] = {}
const FOLLAJE := preload("res://shaders/follaje.gdshader")
const CORTEZA := preload("res://shaders/material_costero.gdshader")
const TALLER := preload("res://mundo/mallas_de_entorno.gd")

func _ready() -> void:
	_reconstruir()

func _reconstruir() -> void:
	var tinte := Color.WHITE
	for hijo in $Modelo/Copa.get_children():
		if hijo is GeometryInstance3D:
			var anterior: Variant = hijo.get_instance_shader_parameter("tinte")
			if anterior is Color:tinte = anterior
		$Modelo/Copa.remove_child(hijo)
		hijo.queue_free()
	for hijo in $Modelo.get_children():
		if hijo.name!="Copa":
			$Modelo.remove_child(hijo)
			hijo.queue_free()
	var perfil := silueta if silueta>=0 else absi(roundi(position.x*3.7+position.z*6.1))%3
	if not _modelos.has(perfil):_modelos[perfil] = _crear(perfil)
	var datos: Dictionary = _modelos[perfil]
	var tronco := MeshInstance3D.new()
	tronco.name = "TroncoYRamas"
	tronco.mesh = datos.tronco
	tronco.material_override = datos.corteza
	$Modelo.add_child(tronco)
	var copa := MeshInstance3D.new()
	copa.name = "Hojas"
	copa.mesh = datos.copa
	copa.material_override = datos.hojas
	$Modelo/Copa.add_child(copa)
	copa.set_instance_shader_parameter("tinte",tinte)
	set_meta("silueta_costera",perfil)

static func _crear(perfil: int) -> Dictionary:
	var corteza := ShaderMaterial.new()
	corteza.shader = CORTEZA
	corteza.set_shader_parameter("color",Color("705746"))
	corteza.set_shader_parameter("veta_vertical",true)
	corteza.set_shader_parameter("intensidad",.15)
	var hojas := ShaderMaterial.new()
	hojas.shader = FOLLAJE
	hojas.set_shader_parameter("color",Color("59794b"))
	hojas.set_shader_parameter("color_claro",Color("8b9c58"))
	hojas.set_shader_parameter("color_oscuro",Color("365c48"))
	hojas.set_shader_parameter("texel",.21)
	var tronco := TALLER.new()
	var inclinacion: float = [-.08,.22,.04][perfil]
	_tubo(tronco,PackedVector3Array([Vector3(0,-.10,0),Vector3(.04,.45,.025),Vector3(-.03,1.2,0),Vector3(.12,1.95,.04),Vector3(.19+inclinacion,2.65,.03),Vector3(.28+inclinacion,3.30,.08)]),[.245,.22,.18,.145,.105,.035],corteza)
	for i in 5:
		var angulo := i*TAU/5+.25
		var direccion := Vector3(cos(angulo),0,sin(angulo))
		_tubo(tronco,PackedVector3Array([Vector3(0,.28,0),direccion*.24+Vector3(0,.08,0),direccion*.43+Vector3(0,-.06,0)]),[.115,.075,.012],corteza)
	var puntas := PackedVector3Array([Vector3(-.84,2.94,.20),Vector3(.96,3.03,-.06),Vector3(.18,3.10,-.91),Vector3(-.22,3.15,.90),Vector3(.45,3.81,.17)])
	for i in puntas.size():
		var inicio := Vector3(.04,1.72+i*.16,.02)
		var punta := puntas[i]+Vector3(inclinacion,0,0)
		_tubo(tronco,PackedVector3Array([inicio,inicio.lerp(punta,.55)+Vector3(0,.15,0),punta]),[.09-i*.009,.065-i*.007,.018],corteza)
	var masas := [
		[Vector3(.13,3.39,.02),Vector3(1.06,.86,.94)],
		[Vector3(-.86,3.00,.17),Vector3(.80,.64,.74)],
		[Vector3(.96,3.10,-.06),Vector3(.78,.68,.76)],
		[Vector3(.15,3.10,-.85),Vector3(.87,.63,.72)],
		[Vector3(-.18,3.12,.84),Vector3(.83,.66,.75)],
		[Vector3(.30,4.01,.04),Vector3(.65,.47,.63)],
		[Vector3(-.69,3.65,-.35),Vector3(.73,.59,.68)],
		[Vector3(.76,3.67,.37),Vector3(.70,.58,.64)],
		[Vector3(-.72,3.12,-.73),Vector3(.56,.48,.53)],
		[Vector3(.62,2.94,.80),Vector3(.60,.49,.58)]]
	var copa := TALLER.new()
	for i in masas.size():
		var centro: Vector3 = masas[i][0]
		var escala: Vector3 = masas[i][1]
		if centro.y<3.2:
			centro.y += .18
			escala.y *= .82
		centro.x += inclinacion*(centro.y-1.8)
		if perfil==2:
			centro.x *= .88
			centro.z *= .88
			escala *= Vector3(.95,1.03,.95)
		copa.agregar(_lobulo(i+perfil*11),Transform3D(Basis.IDENTITY.scaled(escala),centro),hojas)
	var contenedor := Node3D.new()
	var cortezas: Array[MeshInstance3D] = tronco.terminar(contenedor)
	var follajes: Array[MeshInstance3D] = copa.terminar(contenedor)
	var datos := {"tronco":cortezas[0].mesh,"copa":follajes[0].mesh,"corteza":corteza,"hojas":hojas}
	contenedor.free()
	return datos

static func _tubo(taller: RefCounted,puntos: PackedVector3Array,radios: Array,material: Material) -> void:
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	var lados := 9
	for i in puntos.size():
		var direccion := (puntos[mini(i+1,puntos.size()-1)]-puntos[maxi(0,i-1)]).normalized()
		var referencia := Vector3.RIGHT if absf(direccion.x)<.9 else Vector3.FORWARD
		var a := direccion.cross(referencia).normalized()
		var b := direccion.cross(a).normalized()
		for j in lados:
			var angulo := j*TAU/lados
			vertices.append(puntos[i]+(a*cos(angulo)+b*sin(angulo))*float(radios[i]))
	for i in puntos.size()-1:
		for j in lados:
			var a := i*lados+j
			var b := i*lados+(j+1)%lados
			indices.append_array(PackedInt32Array([a,a+lados,b,b,a+lados,b+lados]))
	taller.superficie(vertices,indices,material)

static func _lobulo(semilla: int) -> ArrayMesh:
	var esfera := SphereMesh.new()
	esfera.radius = 1
	esfera.height = 2
	esfera.radial_segments = 13
	esfera.rings = 8
	var datos := esfera.surface_get_arrays(0)
	var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
	for i in vertices.size():
		var p := vertices[i]
		vertices[i] *= 1+.07*sin(p.x*8+semilla)*sin(p.z*7-semilla*.7)+.035*cos(p.y*9+semilla)
	datos[Mesh.ARRAY_VERTEX] = vertices
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,datos)
	return malla
