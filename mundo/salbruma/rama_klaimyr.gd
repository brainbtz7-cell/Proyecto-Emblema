extends Node3D
## Conecta Caleta, Campamento y Bastión sin duplicar cámara, combate o guardado.
const ETAPA := preload("res://mundo/salbruma/etapa_renegados.gd")
const PASO := preload("res://mundo/paso_con_fundido.gd")
const RESCATE := preload("res://encargos/puerto_junco_tablon_rescate.tres")
const MAREA := preload("res://encargos/puerto_junco_ultima_marea.tres")
## Separación técnica superior al alcance de la niebla; no son distancias del mapa regional.
@export var separacion := 360.0
@export var origen := Vector3(700,0,0)
var etapas: Array[Node3D] = []
var entradas_oeste: Array[Marker3D] = []
var entradas_este: Array[Marker3D] = []
var acceso_bastion: Node3D
var acceso_caleta: Node3D

func _ready() -> void:
	var mundo := get_parent()
	var nombres: Array = TrazadoSalbruma.NOMBRES_ETAPAS
	for i in nombres.size():
		var etapa: Node3D
		if i==0:
			etapa = mundo.get_node("CaletaRenegados")
			etapa.position = origen
			etapa.set_meta("nombre_escenario",nombres[i])
		else:
			etapa = ETAPA.new()
			etapa.name = "Etapa%02d"%(i+1)
			etapa.set("nombre_etapa",nombres[i])
			etapa.set("interior",i>=4)
			etapa.set("variante",i)
			etapa.position = origen+Vector3.RIGHT*separacion*i
			add_child(etapa)
		etapas.append(etapa)
		etapa.set_meta("etapa_final",i==nombres.size()-1)
		entradas_oeste.append(_entrada(etapa,"EntradaOeste",Vector3(-25,1.5,0),-PI*.5))
		entradas_este.append(_entrada(etapa,"EntradaEste",Vector3(25,1.5,0),PI*.5))
	var regreso := _entrada(self,"RegresoCaleta",Vector3(95,0,-51),0)
	regreso.position.y = mundo.get_node("Terreno").altura_en(95,-51)+.15
	acceso_caleta = _paso(self,"AccesoCaleta",Vector3(95,0,-57),0,entradas_oeste[0],"Caleta de las Redes Rotas",true)
	acceso_caleta.position.y = mundo.get_node("Terreno").altura_en(95,-57)
	acceso_caleta.set("habilitado_por",RESCATE)
	acceso_caleta.call("_actualizar")
	for i in etapas.size():
		var oeste: Node3D = regreso if i==0 else entradas_este[i-1]
		var cambia_oeste := i in [0,3,4]
		var titulo_oeste := "Puerto Junco" if i==0 else "Caleta de las Redes Rotas" if i==3 else "Campamento del Reflujo"
		_paso(etapas[i],"SalidaOeste",Vector3(-32,1.25,0),PI*.5,oeste,titulo_oeste,cambia_oeste)
		if i==etapas.size()-1: continue
		var cambia_este := i in [2,3]
		var titulo_este := "Campamento del Reflujo" if i==2 else "Bastión Sumergido"
		var este := _paso(etapas[i],"SalidaEste",Vector3(32,1.25,0),-PI*.5,entradas_oeste[i+1],titulo_este,cambia_este)
		if i==7:
			este.set("habilitado_por",MAREA)
			este.call("_actualizar")
		if i==3:
			acceso_bastion = este
			este.set("advertir_en",MAREA)
			este.set("secuencia_peligrosa",mundo.get_node("UltimaMarea"))
			este.set("retirada",entradas_este[i])
	var rescate := mundo.get_node("Rescate") as Node3D
	rescate.global_position = etapas[7].global_position+Vector3(0,1.25,0)
	var encuentro := mundo.get_node("UltimaMarea") as Area3D
	encuentro.global_position = etapas[8].global_position+Vector3(0,1.25,0)
	var forma := BoxShape3D.new()
	forma.size = Vector3(64,4,12)
	encuentro.get_node("Forma").shape = forma

func _entrada(padre: Node3D, nombre: String, punto: Vector3, giro: float) -> Marker3D:
	var entrada := Marker3D.new()
	entrada.name = nombre
	entrada.position = punto
	entrada.rotation.y = giro
	padre.add_child(entrada)
	return entrada

func _paso(padre: Node3D,nombre: String,punto: Vector3,giro: float,destino: Node3D,titulo: String,rotulo: bool) -> Node3D:
	var paso := PASO.new() as BoteDeViaje
	paso.name = nombre
	paso.destino = destino
	paso.set("nombre_destino",titulo)
	paso.set("mostrar_rotulo",rotulo)
	paso.position = punto
	paso.rotation.y = giro
	var zona := Interactuable.new()
	zona.name = "Interactuable"
	paso.add_child(zona)
	padre.add_child(paso)
	return paso
