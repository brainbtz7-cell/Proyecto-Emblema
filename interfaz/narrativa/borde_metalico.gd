extends Resource
## Filete original de bronce envejecido, construido una vez por tamaño de página.
@export_range(3,9,.5) var ancho := 5.0
@export_range(12,32,1) var paso_entramado := 18.0
@export var sombra := Color("100e0b")
@export var fondo := Color("30271b")
@export var metal := Color("67502f")
@export var relieve := Color("8d744a")
@export var brillo := Color("af9563")

func _franja(herramienta: SurfaceTool,a: Vector2,b: Vector2,grosor: float,color: Color) -> void:
	if a.is_equal_approx(b):return
	var normal: Vector2=(b-a).normalized().orthogonal()*grosor*.5
	var puntos: Array[Vector2]=[a-normal,b-normal,b+normal,a-normal,b+normal,a+normal]
	for punto: Vector2 in puntos:
		herramienta.set_color(color);herramienta.add_vertex(Vector3(punto.x,punto.y,0))

func crear_malla(bordes: Array,tamano: Vector2) -> ArrayMesh:
	if bordes.is_empty() or tamano.x<=0 or tamano.y<=0:return null
	var escala:=tamano.y/720.0
	var grosor:=ancho*escala
	var paso:=paso_entramado*escala
	var herramienta:=SurfaceTool.new();herramienta.begin(Mesh.PRIMITIVE_TRIANGLES)
	for borde: Array in bordes:
		var a:=Vector2(float(borde[0][0])/1600*tamano.x,float(borde[0][1])/1400*tamano.y)
		var b:=Vector2(float(borde[1][0])/1600*tamano.x,float(borde[1][1])/1400*tamano.y)
		var largo:=a.distance_to(b)
		if largo<.01:continue
		var direccion: Vector2=(b-a)/largo
		var normal: Vector2=direccion.orthogonal()
		_franja(herramienta,a,b,grosor+2*escala,sombra)
		_franja(herramienta,a,b,grosor,fondo)
		_franja(herramienta,a-normal*grosor*.4,b-normal*grosor*.4,.7*escala,relieve)
		_franja(herramienta,a+normal*grosor*.4,b+normal*grosor*.4,.7*escala,metal)
		for i in ceili(largo/paso):
			var inicio:=i*paso;var fin:=minf(largo,inicio+paso)
			var p0:=a+direccion*inicio
			var p1:=a+direccion*fin
			_franja(herramienta,p0-normal*grosor*.28,p1+normal*grosor*.28,grosor*.22,metal)
			_franja(herramienta,p0+normal*grosor*.28,p1-normal*grosor*.28,grosor*.18,relieve)
			if i%4==0:
				var centro:=p0.lerp(p1,.5)
				_franja(herramienta,centro-direccion*escala,centro+direccion*escala,.65*escala,brillo)
	return herramienta.commit()
