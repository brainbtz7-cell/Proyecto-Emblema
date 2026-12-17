extends Node3D
## Cerco continuo con una única abertura coincidente con el fundido al Sendero.
var albor: Node3D
@export var x:=-40.0
@export var centro:=-135.0
@export var ancho:=5.0
func _ready() -> void:
	var mitad: float=ancho/(2*albor.distribucion.separacion.y)
	_tramo(-169,centro-mitad);_tramo(centro+mitad,-117)
func _tramo(a: float,b: float) -> void:
	var taller:=preload("res://mundo/mallas_de_entorno.gd").new()
	var madera:=StandardMaterial3D.new();madera.albedo_color=Color("8b7956")
	madera.albedo_texture=preload("res://mundo/junco_muestra/texturas/madera_color.png");madera.roughness=.94
	var longitud: float=(b-a)*albor.distribucion.separacion.y
	var piezas:=maxi(1,ceili(longitud/2.4))
	var anterior:=Vector3.ZERO;var bajo:=INF;var alto:=-INF
	for i in piezas+1:
		var z:=lerpf(a,b,float(i)/piezas)
		var y: float=albor.get("_terreno").altura_en(x,z)
		bajo=minf(bajo,y);alto=maxf(alto,y)
		var p: Vector3=albor.distribuir(Vector3(x,y,z))
		taller.bloque(p+Vector3.UP*.7,Vector3(.15,1.4,.15),madera)
		if i>0:
			for altura in [.4,1.05]:taller.viga(anterior+Vector3.UP*altura,p+Vector3.UP*altura,.085,madera)
		anterior=p
	taller.terminar(self,"CercoCostero")
	var cuerpo:=StaticBody3D.new();cuerpo.add_to_group("sin_superficie_de_apoyo")
	cuerpo.name="CierreLateral"
	cuerpo.position=albor.distribuir(Vector3(x,(bajo+alto)*.5+4,(a+b)*.5))
	var forma:=CollisionShape3D.new();var caja:=BoxShape3D.new();caja.size=Vector3(.28,14,longitud+.08)
	forma.shape=caja;cuerpo.add_child(forma);add_child(cuerpo)
