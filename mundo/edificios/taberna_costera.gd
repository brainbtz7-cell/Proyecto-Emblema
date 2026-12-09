class_name TabernaCostera
extends PuntoDeDescanso
## Entrada física a una casa existente. Hereda la curación y la reposición de fauna.
const CASA := preload("res://mundo/casa_costera.gd")
const INTERIOR := preload("res://mundo/edificios/interior_de_taberna.gd")

## Recurso común: cartel, acceso y encuadre de todas las tabernas costeras.
@export var identidad: IdentidadTaberna = preload("res://mundo/edificios/identidad_taberna.tres")
## Huella de la casa que se convierte en taberna, en metros.
@export var planta := Vector2(7.7,5.3)
## Altura de los muros de la casa original.
@export var altura := 3.3
## Nombre del edificio, separado del nombre de quien atiende.
@export var nombre_del_edificio := "Taberna de Puerto Junco"
## Albor utiliza los detalles comerciales de las casas del pueblo.
@export var acabado_de_albor := false
## Colores locales de fachada y cubierta.
@export var color_de_pared := Color("82978b")
@export var color_de_teja := Color("9d5542")
## Nombre cerca de la cabeza, por debajo del rótulo general de la localidad.
@export var altura_del_rotulo := 2.15
## Opcional para pueblos en recintos aislados; vacío conserva el suelo del padre.
@export var terreno_local: Terreno

## Distancia exterior opcional para galerías; cero conserva el acceso histórico.
@export var retiro_de_acceso := 0.0

## Punto de conversación ajustable al mostrador de cada edificio.
@export var posicion_de_atencion := Vector3(0,.28,-.40)

var en_interior := false
var _jugador: Node3D
var _camara: Node3D
var _exterior: Node3D
var _recorte: Node3D

func _ready() -> void:
	super._ready()
	add_to_group("tabernas")
	mostrar_nombre = false
	$Interactuable.disponible = false
	var m := INTERIOR.materiales(color_de_pared,color_de_teja)
	_exterior = Node3D.new()
	_exterior.name = "Exterior"
	add_child(_exterior)
	CASA.construir(_exterior,planta,altura,m,acabado_de_albor,true,true,identidad.ancho_acceso,identidad.alto_acceso)
	var estructura := Node3D.new()
	estructura.name = "EstructuraFisica"
	add_child(estructura)
	INTERIOR.colision(estructura,"Cimiento",Vector3(0,-.12,0),Vector3(planta.x+.22,.70,planta.y+.22))
	for muro: Dictionary in CASA.muros_con_acceso(planta,altura,identidad.ancho_acceso,identidad.alto_acceso):
		INTERIOR.colision(estructura,"Muro",muro.posicion,muro.tamano)
	INTERIOR.construir(self,planta,altura,m,identidad)
	INTERIOR.senal(self,planta,m,identidad)
	_rampa(estructura,m)
	_recorte = $MurosRecortados
	_jugador = get_tree().current_scene.get_node_or_null("Jugador")
	if _jugador:_camara = _jugador.get_node_or_null("Camara")
	tree_exiting.connect(_salir)

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_jugador):return
	var dentro := contiene(_jugador.global_position)
	if dentro==en_interior:return
	en_interior = dentro
	_exterior.visible = not dentro
	_recorte.visible = dentro
	$SenalDeTaberna.visible = not dentro
	mostrar_nombre = dentro
	$Interactuable.disponible = dentro
	if not is_instance_valid(_camara):return
	if dentro:_camara.entrar_en_edificio(self,identidad.distancia_camara,identidad.inclinacion_camara)
	else:_camara.salir_de_edificio(self)

func contiene(punto: Vector3) -> bool:
	var p := to_local(punto)
	return absf(p.x)<planta.x*.5+.08 and absf(p.z)<planta.y*.5+.08 and p.y>-.2 and p.y<3.0

func _puede_descansar(jugador: Jugador) -> bool:
	return contiene(jugador.global_position)

func punto_de_atencion() -> Vector3:
	return to_global(posicion_de_atencion)

func punto_del_rotulo() -> Vector3:
	return to_global(posicion_del_habitante+Vector3.UP*altura_del_rotulo)

func punto_de_entrada() -> Vector3:
	var retiro := retiro_de_acceso if retiro_de_acceso>0 else (4.2 if terreno_local else 2.2)
	var p := to_global(Vector3(.05,0,-planta.y*.5-retiro))
	var terreno := terreno_local if terreno_local else get_parent().get_node_or_null("Terreno")
	if terreno:p.y = terreno.altura_en(p.x,p.z)+.08
	return p

func _salir() -> void:
	if is_instance_valid(_camara):_camara.salir_de_edificio(self)

func _rampa(estructura: Node3D,m: Dictionary) -> void:
	var exterior := punto_de_entrada()
	var inicio := to_local(exterior)
	inicio.y -= .08
	# La pendiente termina antes del zócalo: un rellano evita enganchar la cápsula en su canto.
	var fin := Vector3(.05,.24,-planta.y*.5-.45)
	var delta := fin-inicio
	var giro := Vector3(-atan2(delta.y,delta.z),0,0)
	var p := inicio.lerp(fin,.5)-Vector3.UP*.055
	var tamano := Vector3(identidad.ancho_acceso+.08,.11,delta.length()+.15)
	INTERIOR.colision(estructura,"RampaDeEntrada",p,tamano,giro)
	var taller := preload("res://mundo/mallas_de_entorno.gd").new()
	taller.bloque(p,tamano,m.madera,giro)
	var rellano := Vector3(.05,.185,-planta.y*.5-.10)
	var medida_rellano := Vector3(identidad.ancho_acceso+.08,.11,.8)
	INTERIOR.colision(estructura,"Rellano",rellano,medida_rellano)
	taller.bloque(rellano,medida_rellano,m.madera)
	taller.terminar(self,"Acceso")
