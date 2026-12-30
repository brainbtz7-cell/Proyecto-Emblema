extends Node3D
## Acceso propio al camino montañoso: conserva los requisitos y viajes de Albor.
const PIEZAS := preload("res://mundo/edificios/interior_de_taberna.gd")
const ROCAS := preload("res://mundo/costa/catalogo_rocas_recibidas.gd")
const LIMITES=preload("res://mundo/albor/limites_de_albor.tres")
const CADENA := preload("res://encargos/cadenas/puerto_albor.tres")
## Extremo del sendero en las coordenadas de diseño del pueblo.
@export var extremo := Vector2(-11,-187)
## Altura final y ancho del sendero, independientes de las casas.
@export var altura_final := 3.5
@export var ancho: float=LIMITES.ancho_ramal
var guardia: Node3D
var bloqueo: StaticBody3D
var valla: MeshInstance3D
var albor: Node3D
var inicio: Vector3
var final: Vector3

func _ready() -> void:
	albor=get_parent()
	var nativo: Terreno=albor.get("_terreno")
	inicio=albor.convertir(Vector3(-11,nativo.altura_en(-11,-158),-158))
	final=albor.convertir(Vector3(extremo.x,altura_final,extremo.y-3))
	var piso:=Node3D.new();piso.name="CaminoFirme"
	var superficie:=SurfaceTool.new();superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	# La franja sigue la terraza física y termina en bordes suaves, sin una tabla inclinada.
	for j in 32:
		for i in 8:
			var puntos: Array[Vector3]=[]
			for paso: Vector2i in [Vector2i(i,j),Vector2i(i+1,j),Vector2i(i,j+1),Vector2i(i+1,j+1)]:
				var z:=lerpf(-158,extremo.y-3,paso.y/32.0)
				var x: float=-11+lerpf(-ancho*.5,ancho*.5,paso.x/8.0)/albor.distribucion.separacion.x
				puntos.append(albor.distribuir(Vector3(x,nativo.altura_en(x,z)+.015,z)))
			for indice in [0,1,2,1,3,2]:
				var p:=puntos[indice];superficie.set_uv(Vector2(p.x,p.z)*.24);superficie.add_vertex(p)
	superficie.generate_normals();superficie.generate_tangents()
	var vista:=MeshInstance3D.new();vista.mesh=superficie.commit();vista.visible=false
	var mat:=ShaderMaterial.new();mat.shader=preload("res://mundo/albor/suelo_del_ramal.gdshader")
	mat.set_shader_parameter("textura",preload("res://mundo/junco_muestra/texturas/suelo_color.png"))
	mat.set_shader_parameter("desfase",Vector2(albor.desplazamiento.x,albor.desplazamiento.z))
	mat.set_shader_parameter("centro_x",inicio.x)
	vista.material_override=mat;vista.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	piso.add_child(vista);add_child(piso)
	var largo:=inicio.distance_to(final)
	for lado in [-1,1]:
		for i in 12:
			var p := inicio.lerp(final,i/11.0)+Vector3(lado*(ancho*.5+1),-.1,0)
			var roca := ROCAS.crear(Vector3(2.64, 1.35, 3.08), i % 2, false)
			roca.position=albor.to_local(p)
			roca.rotation.y=i*.71
			add_child(roca)
		var cierre := StaticBody3D.new()
		cierre.add_to_group("sin_superficie_de_apoyo")
		cierre.position=albor.to_local(inicio.lerp(final,.5))+Vector3(lado*(ancho*.5+LIMITES.separacion_lateral),4,0)
		var solido := CollisionShape3D.new()
		var pared := BoxShape3D.new()
		pared.size=Vector3(LIMITES.grosor_lateral,14,largo+3)
		solido.shape=pared
		cierre.add_child(solido)
		add_child(cierre)
	# Despeja los adornos anteriores del borde norte, sin mover casas ni vecinos.
	var vegetacion: Node3D=albor.get_node("VegetacionDeBorde")
	for planta: Node3D in vegetacion.get_children():
		var p := planta.global_position
		if absf(p.x-inicio.x)<ancho*.5+1.4 and p.z<inicio.z+3 and p.z>final.z-2:
			p.x=inicio.x+(-1 if p.x<inicio.x else 1)*(ancho*.5+4)
			planta.global_position=p
	var paso: Node3D=albor.get_node("SalidaAPraderas")
	LIMITES.ajustar_transicion(paso,ancho+2)
	paso.position=albor.to_local(punto_en(extremo.y))
	albor.get_node("EntradaDesdePraderas").position=albor.to_local(punto_en(extremo.y+5))+Vector3.UP*.18
	var mundo := albor.get_parent()
	var entrada: Node3D=mundo.get_node("EntradaAAlborDesdePraderas")
	LIMITES.ajustar_transicion(entrada,6.0)
	entrada.position=Vector3(-56,nativo.altura_en(-56,-166),-166)
	mundo.get_node("RetornoDeAlborAPraderas").position=Vector3(-62,nativo.altura_en(-62,-166)+.18,-166)
	guardia=preload("res://personajes/aldeano.tscn").instantiate()
	guardia.name="GuardiaDelPaso"
	guardia.nombre="Guardia de Praderas"
	guardia.modelo_visual=preload("res://personajes/modelos/habitantes/animados/civil_gris.tscn")
	guardia.girar_al_hablar=false
	guardia.position=albor.to_local(punto_en(-177))
	add_child(guardia)
	FiguraHabitante.asignar_oficio(guardia,&"guardia",guardia.nombre)
	guardia.get_node("Modelo").rotation.y=PI
	bloqueo=StaticBody3D.new()
	bloqueo.name="PasoCustodiado"
	bloqueo.position=albor.to_local(punto_en(-179))+Vector3.UP*4
	bloqueo.add_to_group("sin_superficie_de_apoyo")
	var forma_cierre := CollisionShape3D.new()
	var caja_cierre := BoxShape3D.new()
	caja_cierre.size=Vector3(ancho+2,10,.6)
	forma_cierre.shape=caja_cierre
	bloqueo.add_child(forma_cierre)
	add_child(bloqueo)
	valla=MeshInstance3D.new()
	var barrera := BoxMesh.new()
	barrera.size=Vector3(ancho,.12,.12)
	valla.mesh=barrera
	valla.position=albor.to_local(punto_en(-179))+Vector3.UP*.9
	var madera := StandardMaterial3D.new()
	madera.albedo_color=Color("826748")
	valla.material_override=madera
	add_child(valla)
	_crear_fondo()
	_senal_de_ruta()
	Encargos.cambiado.connect(actualizar)
	actualizar()
	var plano: Array=albor.get_meta("puntos_del_plano",[])
	for punto: Dictionary in plano:
		if str(punto.nombre).contains("Praderas"):
			var local: Vector3=albor.to_local(punto_en(extremo.y))-albor.distribuir(Vector3(0,0,-142))
			punto.posicion=Vector2(local.x,local.z)
	albor.set_meta("plano_rect",Rect2(Vector2(-56,-63),Vector2(104,96)))

func punto_en(z: float) -> Vector3:
	var punto: Vector3=albor.convertir(Vector3(-11,0,z))
	punto.y=albor.get("_terreno").altura_en(-11,z)
	return punto

func _senal_de_ruta() -> void:
	var senal:=Node3D.new()
	senal.name="SenalAPraderas"
	senal.position=albor.to_local(punto_en(-164))+Vector3(2.7,0,0)
	add_child(senal)
	var madera:=StandardMaterial3D.new()
	madera.albedo_color=Color("795c3f")
	for pieza: Vector4 in [Vector4(.14,1.8,.14,.9),Vector4(2.3,.65,.12,1.55)]:
		var visual:=MeshInstance3D.new()
		var caja:=BoxMesh.new()
		caja.size=Vector3(pieza.x,pieza.y,pieza.z)
		visual.mesh=caja
		visual.position.y=pieza.w
		visual.material_override=madera
		senal.add_child(visual)
	var texto:=Label3D.new()
	texto.text="PRADERAS DE PIEDRA\nHacia Riscabruna"
	texto.font_size=32
	texto.pixel_size=.003
	texto.position=Vector3(0,1.55,.075)
	texto.modulate=Color("eee0b8")
	texto.outline_size=2
	senal.add_child(texto)

func actualizar() -> void:
	var abierto := Encargos.cadena_completa(CADENA)
	(bloqueo.get_child(0) as CollisionShape3D).set_deferred("disabled",abierto)
	valla.visible=not abierto
	albor.get_node("SalidaAPraderas")._cerco.visible=false
	guardia.position=albor.to_local(punto_en(-177))+Vector3(2.7 if abierto else 0,0,0)
	guardia.orientacion_al_tablon="El camino a Praderas y Riscabruna está abierto. Seguí por este sendero." if abierto else "El paso hacia Praderas de Piedra sigue cerrado. Completá los encargos de Albor antes de partir hacia Riscabruna. El tablón de la plaza te indica lo pendiente."

func _crear_fondo() -> void:
	# Vista no visitable tras el fundido: praderas secas, no otra isla en el río.
	var fondo := Node3D.new()
	fondo.name="VistaDePraderasSinInteracciones"
	fondo.position=albor.to_local(final)
	add_child(fondo)
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 24:
		for i in 32:
			var puntos: Array[Vector3]=[]
			for paso: Vector2i in [Vector2i(i,j),Vector2i(i+1,j),Vector2i(i,j+1),Vector2i(i+1,j+1)]:
				var x := -96+paso.x*6.0
				var z := 12-paso.y*6.0
				var y := _altura_fondo(x,z)
				puntos.append(Vector3(x,y,z))
			for indice in [0,2,1,1,2,3]:
				superficie.set_uv(Vector2(puntos[indice].x,puntos[indice].z)*.13)
				superficie.add_vertex(puntos[indice])
	superficie.generate_normals()
	var visual := MeshInstance3D.new()
	visual.mesh=superficie.commit()
	var mat := ShaderMaterial.new()
	mat.shader=preload("res://mundo/albor/fondo_de_praderas.gdshader")
	mat.set_shader_parameter("textura",preload("res://mundo/junco_muestra/texturas/suelo_color.png"))
	mat.set_shader_parameter("desfase",Vector2(albor.desplazamiento.x,albor.desplazamiento.z))
	visual.material_override=mat
	fondo.add_child(visual)
	for i in 14:
		var x := (-1 if i%2 else 1)*(10+(i%4)*4)
		var z := -8-i*6
		var arbol := preload("res://mundo/junco_muestra/modelos/ArbolCostero.glb").instantiate() as Node3D
		arbol.position=Vector3(x,_altura_fondo(x,z),z)
		arbol.scale=Vector3.ONE*(1.1+(i%3)*.1)
		arbol.rotation.y=i*.83
		fondo.add_child(arbol)

func _altura_fondo(x: float,z: float) -> float:
	var p: Vector3=albor.distribucion.invertir(albor.to_local(final)+Vector3(x,0,z))
	var continuo: float=albor.get("_terreno").altura_en(p.x,p.z)-final.y+.02
	var avance:=maxf(-z,0)
	var horizonte:=minf(avance*.075,7)+smoothstep(8,35,absf(x))*4+sin(x*.16)*sin(z*.11)*minf(avance*.025,1.4)
	return lerpf(continuo,horizonte,smoothstep(-10,22,-z))
