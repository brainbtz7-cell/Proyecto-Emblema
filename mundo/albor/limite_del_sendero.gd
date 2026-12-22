extends Node3D
## Cerco de todo el perímetro, con aberturas solo para Sendero, Praderas y muelle.
var albor: Node3D
## La maqueta exterior solo deja abierto el acceso que tiene transición real.
var solo_sellos_exteriores:=false
const LIMITES=preload("res://mundo/albor/limites_de_albor.tres")
## Alineación del acceso oeste y paso libre, en metros de juego.
@export var x:=-40.0
@export var centro:=-135.0
@export var ancho:=5.0
func _ready() -> void:
	var norte:=LIMITES.abertura_norte(albor.distribucion)
	if solo_sellos_exteriores:
		_segmento(Vector2(norte.x,-169),Vector2(norte.y,-169))
		_segmento(Vector2(21,-147),Vector2(21,-138))
		return
	var mitad: float=ancho/(2*albor.distribucion.separacion.y)
	_segmento(Vector2(x,-169),Vector2(x,centro-mitad))
	_segmento(Vector2(x,centro+mitad),Vector2(x,-117))
	_segmento(Vector2(x,-169),Vector2(norte.x,-169))
	_segmento(Vector2(norte.y,-169),Vector2(21,-169))
	_segmento(Vector2(21,-169),Vector2(21,-147))
	_segmento(Vector2(21,-138),Vector2(21,-125))
	_segmento(Vector2(x,-117),Vector2(0,-117))
	for i in 7:
		var a:=i*3.0;var b:=(i+1)*3.0
		_segmento(Vector2(a,preload("res://mundo/albor/geografia_compartida.gd").sur(a)),Vector2(b,preload("res://mundo/albor/geografia_compartida.gd").sur(b)))
func _segmento(a: Vector2,b: Vector2) -> void:
	var taller:=preload("res://mundo/mallas_de_entorno.gd").new()
	var madera:=StandardMaterial3D.new();madera.albedo_color=Color("8b7956")
	madera.albedo_texture=preload("res://mundo/junco_muestra/texturas/madera_color.png");madera.roughness=.94
	var piezas:=maxi(1,ceili(a.distance_to(b)*1.16/2.4))
	var anterior:=Vector3.ZERO
	for i in piezas+1:
		var q:=a.lerp(b,float(i)/piezas)
		var y: float=albor.get("_terreno").altura_en(q.x,q.y)
		var punto: Vector3=albor.distribuir(Vector3(q.x,y,q.y))
		taller.bloque(punto+Vector3.UP*.7,Vector3(.15,1.4,.15),madera)
		if i>0:
			for altura in [.4,1.05]:taller.viga(anterior+Vector3.UP*altura,punto+Vector3.UP*altura,.085,madera)
			var cuerpo:=StaticBody3D.new();cuerpo.add_to_group("sin_superficie_de_apoyo")
			cuerpo.name="CierrePerimetral"
			cuerpo.position=anterior.lerp(punto,.5)+Vector3.UP*4
			var direccion:=punto-anterior;direccion.y=0
			cuerpo.basis=Basis.looking_at(direccion.normalized())
			var forma:=CollisionShape3D.new();var caja:=BoxShape3D.new();caja.size=Vector3(.28,14,direccion.length()+.08)
			forma.shape=caja;cuerpo.add_child(forma);add_child(cuerpo)
		anterior=punto
	taller.terminar(self,"CercoCostero")
