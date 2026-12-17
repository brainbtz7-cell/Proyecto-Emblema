extends RefCounted
## Piezas compartidas: ajusta la malla a los solares y conserva las colisiones jugables existentes.
const RUTA := "res://mundo/albor/modelos/preparados/"
static var _escenas: Dictionary={}
static var _mallas: Dictionary={}
const MEDIDAS := {
	"fachada_civica":{"tamano":Vector3(14,5.4,10),"piso":.55,"frente":2.5,"fondo":-3.7,"semiancho":5.2},
	"vivienda_pescadores":{"tamano":Vector3(9,4.7,6),"piso":.775,"frente":.85,"fondo":-2.3,"semiancho":3.65},
	"cobertizo_trabajo":{"tamano":Vector3(6,3.4,4),"piso":.3},
	"roca_talud":{"tamano":Vector3(8,3,3),"piso":0.0},
}

static func crear(id: String) -> Node3D:
	if not _escenas.has(id):_escenas[id]=load(RUTA+id+".scn")
	var modelo:=(_escenas[id] as PackedScene).instantiate() as Node3D
	modelo.name=id.to_pascal_case()+"Meshy"
	modelo.set_meta("modulo_meshy_albor",id)
	return modelo

static func edificio(id: String,planta: Vector2,altura: float,piso := .23,porche := 3.8) -> Node3D:
	var modelo:=crear(id)
	var datos: Dictionary=MEDIDAS[id]
	var medida: Vector3=datos.tamano
	var clave: String="%s_%s_%s_%s_%s"%[id,planta,altura,piso,porche]
	for pieza: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
		var llave:=clave+"_"+str(pieza.mesh.get_instance_id())
		if not _mallas.has(llave):
			var malla:=ArrayMesh.new()
			for superficie in pieza.mesh.get_surface_count():
				var arrays:=pieza.mesh.surface_get_arrays(superficie)
				var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
				var normales: PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
				var tangentes: PackedFloat32Array=arrays[Mesh.ARRAY_TANGENT] if arrays[Mesh.ARRAY_TANGENT]!=null else PackedFloat32Array()
				for i in vertices.size():
					var p:=vertices[i]
					var ancho: float=datos.semiancho
					var fx: float=planta.x*.5/ancho if absf(p.x)<=ancho else .55/(medida.x*.5-ancho)
					var nuevo_x:=p.x*fx if absf(p.x)<=ancho else signf(p.x)*(planta.x*.5+(absf(p.x)-ancho)*fx)
					var fy:=altura/medida.y
					var fz: float
					var nuevo_z: float
					# Separa cuerpo, porche y aleros para que el acceso coincida con el portón físico.
					if p.z<float(datos.fondo):
						fz=.65;nuevo_z=-planta.y*.5+(p.z-float(datos.fondo))*fz
					elif p.z<=float(datos.frente):
						fz=planta.y/(float(datos.frente)-float(datos.fondo));nuevo_z=-planta.y*.5+(p.z-float(datos.fondo))*fz
					else:
						fz=porche/(medida.z*.5-float(datos.frente));nuevo_z=planta.y*.5+(p.z-float(datos.frente))*fz
					vertices[i]=Vector3(nuevo_x,(p.y-float(datos.piso))*fy+piso,nuevo_z)
					if not normales.is_empty():normales[i]=(normales[i]/Vector3(fx,fy,fz)).normalized()
					if not tangentes.is_empty():
						var t:=(Vector3(tangentes[i*4],tangentes[i*4+1],tangentes[i*4+2])*Vector3(fx,fy,fz)).normalized()
						tangentes[i*4]=t.x;tangentes[i*4+1]=t.y;tangentes[i*4+2]=t.z
				arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_NORMAL]=normales;arrays[Mesh.ARRAY_TANGENT]=tangentes if not tangentes.is_empty() else null
				malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
				malla.surface_set_material(superficie,pieza.mesh.surface_get_material(superficie))
			_mallas[llave]=malla
		pieza.mesh=_mallas[llave]
	return modelo
