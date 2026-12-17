extends RefCounted
## Piezas compartidas: ajusta la malla a los solares y conserva las colisiones jugables existentes.
const RUTA := "res://mundo/albor/modelos/preparados/"
static var _escenas: Dictionary={}
static var _mallas: Dictionary={}
static var _respaldos: Dictionary={}
static var _paja: StandardMaterial3D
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
	for pieza: MeshInstance3D in modelo.find_children("RespaldoDePaja*","MeshInstance3D",true,false):
		if _paja==null:
			_paja=StandardMaterial3D.new()
			_paja.albedo_color=Color(1.0,.90,.65)
			_paja.albedo_texture=preload("res://mundo/junco_muestra/texturas/paja_color.png")
			_paja.normal_enabled=true
			_paja.normal_texture=preload("res://mundo/junco_muestra/texturas/paja_normal.png")
			_paja.uv1_triplanar=true
			_paja.uv1_scale=Vector3.ONE*1.7
			_paja.roughness=.96
			_paja.cull_mode=BaseMaterial3D.CULL_DISABLED
		var clave:=pieza.mesh.get_rid()
		if not _respaldos.has(clave):
			var superficie:=SurfaceTool.new()
			superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
			var unicos: Dictionary={}
			var puntos:=PackedVector3Array()
			var plano:=PackedVector2Array()
			for cara in pieza.mesh.get_surface_count():
				var arrays:=pieza.mesh.surface_get_arrays(cara)
				var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
				for p: Vector3 in vertices:
					var llave:=Vector2(snappedf(p.x,.0001),snappedf(p.z,.0001))
					if unicos.has(llave):continue
					unicos[llave]=puntos.size()
					plano.append(llave)
					var elevacion:=lerpf(.18,.33,smoothstep(0.0,.35,absf(p.z)))
					puntos.append(p+Vector3.UP*elevacion)
			# Cierra ranuras pequeñas sin unir los recortes abiertos de los aleros.
			var caras:=_caras_del_respaldo(plano)
			for cara: Vector3i in caras:
				var a:=puntos[cara.x]
				var b:=puntos[cara.y]
				var c:=puntos[cara.z]
				if (b-a).cross(c-a).y<0:
					var cambio:=b;b=c;c=cambio
				for p: Vector3 in [a,b,c]:
					superficie.set_uv(Vector2(p.x,p.z))
					superficie.add_vertex(p)
			superficie.generate_normals()
			superficie.generate_tangents()
			superficie.index()
			var malla:=superficie.commit()
			malla.surface_set_material(0,_paja)
			_respaldos[clave]=malla
		pieza.mesh=_respaldos[clave]
		pieza.material_override=_paja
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

## El borde exterior puede ser cóncavo. Solo se rellenan los bucles interiores del respaldo.
static func _caras_del_respaldo(plano: PackedVector2Array) -> Array[Vector3i]:
	var caras: Array[Vector3i]=[]
	var indices:=Geometry2D.triangulate_delaunay(plano)
	var bordes: Dictionary[Vector2i,bool]={}
	for i in range(0,indices.size(),3):
		var a:=indices[i];var b:=indices[i+1];var c:=indices[i+2]
		if maxf(plano[a].distance_to(plano[b]),maxf(plano[b].distance_to(plano[c]),plano[c].distance_to(plano[a])))>.9:continue
		if (plano[b]-plano[a]).cross(plano[c]-plano[a])<0:
			var cambio:=b;b=c;c=cambio
		caras.append(Vector3i(a,b,c))
		for borde: Vector2i in [Vector2i(a,b),Vector2i(b,c),Vector2i(c,a)]:
			var inverso:=Vector2i(borde.y,borde.x)
			if bordes.has(inverso):bordes.erase(inverso)
			else:bordes[borde]=true
	while not bordes.is_empty():
		var primero: Vector2i=bordes.keys()[0]
		var ciclo: Array[int]=[primero.x]
		var actual:=primero.x
		for paso in bordes.size()+1:
			var siguiente:=-1
			for borde: Vector2i in bordes:
				if borde.x==actual:siguiente=borde.y;break
			if siguiente<0:break
			bordes.erase(Vector2i(actual,siguiente))
			actual=siguiente
			if actual==ciclo[0]:break
			ciclo.append(actual)
		var area:=0.0
		var poligono:=PackedVector2Array()
		for j in ciclo.size():
			poligono.append(plano[ciclo[j]])
			area+=plano[ciclo[j]].cross(plano[ciclo[(j+1)%ciclo.size()]])*.5
		if actual!=ciclo[0] or area>=-.0001:continue
		var cierre:=Geometry2D.triangulate_polygon(poligono)
		for j in range(0,cierre.size(),3):caras.append(Vector3i(ciclo[cierre[j]],ciclo[cierre[j+1]],ciclo[cierre[j+2]]))
	return caras

static func vivienda_habitable(planta: Vector2) -> Node3D:
	var firma:=firma_habitable(planta)
	var ruta:=ruta_habitable(planta)
	if ResourceLoader.exists(ruta):
		var preparada: Resource=load(ruta)
		if preparada.firma==firma and preparada.escena!=null:
			var lista:=preparada.escena.instantiate() as Node3D
			var referencia:=crear("vivienda_pescadores")
			for pieza: MeshInstance3D in lista.find_children("*","MeshInstance3D",true,false):
				var original:=referencia.find_child(str(pieza.name),true,false) as MeshInstance3D
				if original==null:continue
				for i in pieza.mesh.get_surface_count():pieza.set_surface_override_material(i,original.get_active_material(i))
			referencia.free()
			lista.set_meta("fachada_habitable_preparada",true)
			return lista
	var modelo:=edificio("vivienda_pescadores",planta,6.5)
	preload("res://mundo/albor/apertura_de_puerta.gd").abrir(modelo,AABB(Vector3(-1.15,.27,planta.y*.5-1.1),Vector3(2.3,2.6,4.3)))
	modelo.set_meta("fachada_habitable_preparada",false)
	return modelo
static func ruta_habitable(planta: Vector2) -> String:
	return RUTA+"habitable_%.3f_%.3f.res"%[planta.x,planta.y]
static func firma_habitable(planta: Vector2) -> String:
	var huella:=preload("res://mundo/geometria_terreno_preparada.gd")
	return (str(planta)+huella.huella_fuente("res://mundo/albor/modelos/catalogo_meshy.gd")+huella.huella_fuente("res://mundo/albor/apertura_de_puerta.gd")).sha256_text()
