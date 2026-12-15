extends Node3D
## Arco original de geometría simple; la cuerda y flecha siguen la mano que tira.
## Altura visual del arco, independiente de las reglas de alcance.
@export var altura := 1.30
## Paleta de ensayo coherente con las armas actuales.
@export var madera := Color("755336")
## Color del mango y ligaduras.
@export var cuero := Color("47352b")
## Color de cuerda y emplumado.
@export var lino := Color("d9cba0")
var tension := 0.0
var punto_de_tiro := Vector3(0,0,.18)
var _cuerda_superior: MeshInstance3D
var _cuerda_inferior: MeshInstance3D
var _flecha: Node3D
var extremo_superior := Vector3(0,.65,.18)
var extremo_inferior := Vector3(0,-.65,.18)

func _ready() -> void:
	var puntos: Array[Vector3]=[Vector3(0,-.65,.18),Vector3(0,-.48,-.06),Vector3(0,-.23,-.14),Vector3.ZERO,Vector3(0,.23,-.14),Vector3(0,.48,-.06),Vector3(0,.65,.18)]
	for i in puntos.size()-1:
		var segmento:=cilindro("Pala%d"%i,.025,madera)
		add_child(segmento)
		tramo(segmento,puntos[i]*(altura/1.30),puntos[i+1]*(altura/1.30))
	var mango:=cilindro("Empunadura",.037,cuero)
	add_child(mango);tramo(mango,Vector3(0,-.10,0),Vector3(0,.10,0))
	_cuerda_superior=cilindro("CuerdaSuperior",.006,lino)
	_cuerda_inferior=cilindro("CuerdaInferior",.006,lino)
	add_child(_cuerda_superior);add_child(_cuerda_inferior)
	_flecha=crear_flecha()
	_flecha.name="FlechaPreparada"
	add_child(_flecha)
	actualizar()

func _process(_delta: float) -> void:actualizar()
func actualizar() -> void:
	if _cuerda_superior==null:return
	var centro:=punto_de_tiro if tension>.01 else extremo_superior.lerp(extremo_inferior,.5)
	tramo(_cuerda_superior,extremo_superior,centro)
	tramo(_cuerda_inferior,centro,extremo_inferior)
	_flecha.visible=tension>.01
	_flecha.position=centro
	var hacia:=Vector3(0,0,-.50)-centro
	_flecha.quaternion=Quaternion(Vector3.FORWARD,hacia.normalized())

static func cilindro(nombre: String,radio: float,color: Color) -> MeshInstance3D:
	var malla:=MeshInstance3D.new()
	malla.name=nombre
	var forma:=CylinderMesh.new()
	forma.height=1.0;forma.top_radius=radio;forma.bottom_radius=radio;forma.radial_segments=8;forma.rings=0
	malla.mesh=forma
	var material:=StandardMaterial3D.new()
	material.albedo_color=color;material.roughness=.9
	malla.material_override=material
	return malla
static func tramo(malla: MeshInstance3D,desde: Vector3,hasta: Vector3) -> void:
	var eje:=hasta-desde
	malla.position=(desde+hasta)*.5
	malla.quaternion=Quaternion(Vector3.UP,eje.normalized()) if eje.length_squared()>.00001 else Quaternion.IDENTITY
	malla.scale=Vector3(1,maxf(.001,eje.length()),1)
static func crear_flecha() -> Node3D:
	var raiz:=Node3D.new()
	var asta:=cilindro("Asta",.009,Color("9d7951"))
	raiz.add_child(asta);tramo(asta,Vector3.ZERO,Vector3(0,0,-.70))
	var punta:=cilindro("Punta",.026,Color("bdc9c1"))
	(punta.mesh as CylinderMesh).top_radius=0
	raiz.add_child(punta);tramo(punta,Vector3(0,0,-.70),Vector3(0,0,-.82))
	for i in 3:
		var pluma:=MeshInstance3D.new()
		var forma:=BoxMesh.new();forma.size=Vector3(.050,.005,.12)
		pluma.mesh=forma
		var material:=StandardMaterial3D.new();material.albedo_color=Color("cbbd97");material.roughness=1
		pluma.material_override=material
		pluma.position=Vector3(0,0,-.08)
		pluma.rotation.z=i*TAU/3
		raiz.add_child(pluma)
	return raiz
