@tool
extends Node3D
## Puente recibido completo; colisión ligera siguiendo el tablero, sin modificar su malla.
const MODELO := preload("res://mundo/costa/recibidos/puente_1.scn")
const SUPERFICIES := preload("res://mundo/costa/superficies_costa.gd")
## Altura del arco y barandas en relación con el modelo original.
@export var escala_vertical := 8.5
## Ancho exterior: las piedras de apoyo y los postes quedan fuera del paso libre.
@export var margen_exterior := 1.5
var largo := 1.0
var ancho_libre := 2.7
var escala := Vector3.ONE
var caja := AABB()
var desfase := Vector3.ZERO
func construir(inicio: Vector3,fin: Vector3,ancho: float) -> void:
 name="PuenteCostero"
 set_meta("tramo_pasarela",[inicio,fin,ancho,true])
 var direccion:=(fin-inicio).normalized();var lateral:=direccion.cross(Vector3.UP).normalized()
 transform=Transform3D(Basis(direccion,lateral.cross(direccion),lateral),inicio.lerp(fin,.5))
 largo=inicio.distance_to(fin);ancho_libre=ancho
 var visual: Node3D=MODELO.instantiate();caja=visual.get_meta("limites_recibidos")
 escala=Vector3(largo/caja.size.x,escala_vertical,(ancho+margen_exterior)/caja.size.z)
 desfase=Vector3(-caja.get_center().x*escala.x,-caja.position.y*escala.y+.015,-caja.get_center().z*escala.z)
 visual.scale=escala;visual.position=desfase;add_child(visual)
 var cuerpo:=StaticBody3D.new();cuerpo.name="TableroYBarandas";add_child(cuerpo)
 # Tramos sólidos con solape mínimo: evitan fisuras numéricas en un puente girado.
 for i in 64:
  var x0:=-largo*.5+largo*i/64.0;var x1:=-largo*.5+largo*(i+1)/64.0
  var y0:=altura_del_tablero(x0,0);var y1:=altura_del_tablero(x1,0)
  var angulo:=atan2(y1-y0,x1-x0)
  var forma:=BoxShape3D.new();forma.size=Vector3(Vector2(x1-x0,y1-y0).length()+.025,.18,ancho)
  var colision:=CollisionShape3D.new();colision.shape=forma;colision.rotation.z=angulo
  colision.position=Vector3((x0+x1)*.5+.09*sin(angulo),(y0+y1)*.5-.09*cos(angulo),0)
  cuerpo.add_child(colision)
 for lado: float in [-1.0,1.0]:
  for i in 16:
   var x0:=lerpf(-largo*.455,largo*.455,i/16.0);var x1:=lerpf(-largo*.455,largo*.455,(i+1)/16.0)
   var pieza:=CollisionShape3D.new();var borde:=BoxShape3D.new();borde.size=Vector3(x1-x0+.02,.95,.15);pieza.shape=borde
   pieza.position=Vector3((x0+x1)*.5,altura_del_tablero((x0+x1)*.5,0)+.475,lado*(ancho*.5+.1));cuerpo.add_child(pieza)
 add_to_group("puentes_costeros_recibidos")
func altura_del_tablero(x: float,z: float) -> float:
 var local:=Vector2((x-desfase.x)/escala.x,(z-desfase.z)/escala.z)
 return SUPERFICIES.altura("puente_1",local)*escala.y+desfase.y+.012
