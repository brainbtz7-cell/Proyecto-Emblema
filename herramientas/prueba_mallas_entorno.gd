extends SceneTree
## Detecta superficies invertidas o inválidas antes de revisar el render.
var fallos := 0
var total := 0
func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool,texto: String) -> void:
	total += 1
	print("MALLAS: ",texto," = ",valor)
	if not valor:fallos += 1
func correr() -> void:
	for perfil in 3:
		var arbol: Node3D = load("res://mundo/arbol.tscn").instantiate()
		arbol.silueta = perfil
		root.add_child(arbol)
		var tronco: MeshInstance3D = arbol.get_node("Modelo/TroncoYRamas")
		var datos := tronco.mesh.surface_get_arrays(0)
		var puntos: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
		var normales: PackedVector3Array = datos[Mesh.ARRAY_NORMAL]
		var exterior := true
		for i in 6:
			exterior = exterior and Vector3(puntos[i].x,0,puntos[i].z).normalized().dot(Vector3(normales[i].x,0,normales[i].z))>.65
		verificar(exterior,"corteza con normales hacia fuera · silueta %d"%perfil)
		for pieza: MeshInstance3D in arbol.find_children("*","MeshInstance3D",true,false):
			datos = pieza.mesh.surface_get_arrays(0)
			var finita := true
			for punto: Vector3 in datos[Mesh.ARRAY_VERTEX]:finita = finita and punto.is_finite()
			for normal: Vector3 in datos[Mesh.ARRAY_NORMAL]:finita = finita and normal.is_finite() and normal.length()>.1
			verificar(finita,"geometría y normales válidas · %d/%s"%[perfil,pieza.name])
		var forma: CylinderShape3D = arbol.get_node("Colision").shape
		verificar(is_equal_approx(forma.radius,.25) and is_equal_approx(forma.height,2.6) and arbol.collision_layer==16,"colisión de árbol conservada · %d"%perfil)
		var hojas: MeshInstance3D = arbol.get_node("Modelo/Copa/Hojas")
		verificar(hojas.material_override.shader==preload("res://shaders/follaje.gdshader"),"conserva viento y ventana de visibilidad · %d"%perfil)
		arbol.silueta = (perfil+1)%3
		verificar(arbol.find_children("*","MeshInstance3D",true,false).size()==2,"cambiar silueta no duplica geometría · %d"%perfil)
		arbol.free()
	var taller := preload("res://mundo/mallas_de_entorno.gd").new()
	preload("res://mundo/casa_costera.gd")._tejas(taller,6,5,3,4.62,{"tejado":StandardMaterial3D.new()})
	var soporte := Node3D.new()
	var piezas: Array[MeshInstance3D] = taller.terminar(soporte)
	var datos := piezas[0].mesh.surface_get_arrays(0)
	var hacia_arriba := true
	for normal: Vector3 in datos[Mesh.ARRAY_NORMAL]:hacia_arriba = hacia_arriba and normal.y>.1
	verificar(hacia_arriba,"ambas pendientes de tejas miran hacia el exterior")
	soporte.free()
	print("MALLAS_ENTORNO_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
