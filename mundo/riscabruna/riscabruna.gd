extends Node3D
## La ciudad utiliza el mismo protagonista, fundido, regiones físicas y guardado que la costa.
const PASO := preload("res://mundo/paso_con_fundido.gd")
const CADENA_ALBOR := preload("res://encargos/cadenas/puerto_albor.tres")
const MONTANA := preload("res://encargos/la_voz_misterios_de_la_montana.tres")
const SECTORES := ["PuertaDeCarga","PlazaDeTalleres","BarrioDeCanteros","CaminoMinero"]
const CANTERAS := preload("res://mundo/riscabruna/canteras.gd")
const GALERIAS := preload("res://mundo/riscabruna/galerias_de_rescate.gd")
const RESCATE := preload("res://encargos/riscabruna_ecos.tres")
const REMANENTE := preload("res://encargos/riscabruna_remanente.tres")
const NIDAL := preload("res://encargos/riscabruna_nidal.tres")
const VERDAD := preload("res://encargos/riscabruna_verdad.tres")
const PROFUNDO := preload("res://mundo/riscabruna/sector_minero_profundo.gd")
## Punto de paso en el extremo transitable ya existente; no cambia el trazado de la costa.
@export var acceso_desde_paso := Vector2(-156,-174)
## Entrada de retorno, separada del disparador para evitar viajes en bucle.
@export var retorno_al_paso := Vector2(-149,-173)
var etapas: Array[Node3D] = []
var entradas_este: Array[Marker3D] = []
var entradas_oeste: Array[Marker3D] = []
var acceso: BoteDeViaje
var acceso_gruta: BoteDeViaje
var retorno_gruta: BoteDeViaje
var _jugador: Node3D
var _reloj := 0.0

func _ready() -> void:
	var mundo := get_parent()
	_jugador = mundo.get_node("Jugador") as Node3D
	for nombre: String in SECTORES:
		var etapa := get_node(nombre) as Node3D
		etapas.append(etapa)
		entradas_este.append(_entrada(etapa,"EntradaEste",Vector3(26,1.4,0),PI*.5))
		entradas_oeste.append(_entrada(etapa,"EntradaOeste",Vector3(-26,1.4,0),-PI*.5))
		etapa.set_meta("etapa_final",nombre==SECTORES[-1])
	var terreno := mundo.get_node("Terreno") as Terreno
	var regreso := _entrada(self,"RegresoAlPaso",Vector3(retorno_al_paso.x,terreno.altura_en(retorno_al_paso.x,retorno_al_paso.y)+.15,retorno_al_paso.y),-PI*.5)
	acceso = _paso(self,"AccesoDesdeElPaso",Vector3(acceso_desde_paso.x,terreno.altura_en(acceso_desde_paso.x,acceso_desde_paso.y)+.05,acceso_desde_paso.y),PI*.5,entradas_este[0],"Riscabruna",true)
	acceso.cadena_requerida = CADENA_ALBOR
	acceso.call("_actualizar")
	for i in etapas.size():
		_paso(etapas[i],"PasoEste",Vector3(32,1.25,0),-PI*.5,regreso if i==0 else entradas_oeste[i-1],"Paso de los Vientos",i==0)
		if i<etapas.size()-1:
			_paso(etapas[i],"PasoOeste",Vector3(-32,1.25,0),PI*.5,entradas_este[i+1],"",false)
	# La visita de Albor sigue disponible antes; solo el pasaje del fondo espera sus siete entregas.
	var gruta := TrazadoSalbruma.GRUTA
	var piso_gruta := terreno.altura_en(gruta.x,gruta.y)
	var regreso_gruta := _entrada(self,"RegresoAlFondoDeGruta",Vector3(gruta.x,piso_gruta+.15,gruta.y-6.5),PI)
	var llegada_gruta := _entrada(etapas[0],"EntradaDesdeGruta",Vector3(-2,1.4,-5),PI)
	acceso_gruta = _paso(self,"PasoDelFondoDeGruta",Vector3(gruta.x,piso_gruta,gruta.y-9.8),0,llegada_gruta,"Riscabruna",true)
	acceso_gruta.cadena_requerida = CADENA_ALBOR
	acceso_gruta.call("_actualizar")
	retorno_gruta = _paso(etapas[0],"RegresoPorLaGruta",Vector3(-2,1.25,-10),0,regreso_gruta,"Sendero de los Faros",true)
	retorno_gruta.cadena_requerida = CADENA_ALBOR
	retorno_gruta.call("_actualizar")
	etapas[0].call("boca_de_gruta",Vector3(-2,1.25,-11.5))
	etapas[0].set_meta("puntos_del_plano",[{"posicion":Vector2(-2,-10),"nombre":"Gruta Olvidada"}])
	_conectar_canteras()

func _conectar_canteras() -> void:
	var anterior: Node3D = etapas.back()
	anterior.set_meta("etapa_final",false)
	for i in CANTERAS.NOMBRES.size():
		var sector := CANTERAS.new()
		sector.name = ["BordesClausurados","TerrazasRotas","FrenteProfundo"][i]
		sector.tramo = i
		sector.position = anterior.position + Vector3.LEFT * 360
		add_child(sector)
		var entrada := _entrada(sector,"EntradaEste",Vector3(26,1.4,0),PI*.5)
		var regreso := _entrada(anterior,"RetornoDeCanteras",Vector3(-26,1.4,0),-PI*.5)
		_paso(anterior,"HaciaCanteras",Vector3(-32,1.25,0),PI*.5,entrada,"Canteras Escalonadas",i==0)
		_paso(sector,"RegresoEste",Vector3(32,1.25,0),-PI*.5,regreso,"Riscabruna",i==0)
		anterior = sector
	_conectar_galerias(anterior)

func _conectar_galerias(anterior: Node3D) -> void:
	anterior.set_meta("etapa_final",false)
	for i in 2:
		var sector := GALERIAS.new()
		sector.name = "GaleriasDeRescate" if i else "BocaDeMina"
		sector.rescates = i==1
		sector.continuidad = i==1
		sector.position = anterior.position+Vector3.LEFT*360
		add_child(sector)
		var entrada := _entrada(sector,"EntradaEste",Vector3(26,1.4,0),PI*.5)
		var regreso := _entrada(anterior,"RetornoDeGalerias",Vector3(-26,1.4,0),-PI*.5)
		var paso := _paso(anterior,"HaciaGalerias",Vector3(-32,1.25,0),PI*.5,entrada,"Galerías Sin Luz",i==0)
		paso.habilitado_por = RESCATE
		paso.call("_actualizar")
		_paso(sector,"RegresoEste",Vector3(32,1.25,0),-PI*.5,regreso,"Canteras Escalonadas",i==0)
		anterior = sector
	_conectar_investigacion(anterior)

func _conectar_investigacion(anterior: Node3D) -> void:
	var crisis := preload("res://mundo/riscabruna/crisis_minera.gd").new()
	crisis.name = "CrisisMinera"
	add_child(crisis)
	var jefe := get_node("BarrioDeCanteros/Jefe") as DadorDeEncargos
	jefe.encargos = jefe.encargos.duplicate()
	jefe.encargos.append_array([REMANENTE,NIDAL,VERDAD])
	jefe.call("_actualizar")
	var rescate_entregado := CadenaDeEncargos.new()
	rescate_entregado.nombre = "Rescate de obreros"
	rescate_entregado.encargos = [&"riscabruna_ecos"]
	for i in 3:
		anterior.set_meta("etapa_final",false)
		var sector := PROFUNDO.new()
		sector.name = ["CamaraDelRemanente","VetaHerida","NidalHerido"][i]
		sector.frente = i
		sector.position = anterior.position+Vector3.LEFT*360
		add_child(sector)
		var entrada := _entrada(sector,"EntradaEste",Vector3(26,1.4,0),PI*.5)
		var regreso := _entrada(anterior,"RetornoDeInvestigacion",Vector3(-26,1.4,0),-PI*.5)
		var titulo := "Nidal Herido" if i==2 else ""
		var paso := _paso(anterior,"HaciaInvestigacion",Vector3(-32,1.25,0),PI*.5,entrada,titulo,i==2)
		if i==0:paso.cadena_requerida = rescate_entregado
		else:paso.habilitado_por = REMANENTE if i==1 else NIDAL
		paso.call("_actualizar")
		_paso(sector,"RegresoEste",Vector3(32,1.25,0),-PI*.5,regreso,"Galerías Sin Luz",i==2)
		if i==0:
			var habitante := preload("res://personajes/aldeano.tscn").instantiate()
			habitante.set_script(preload("res://personajes/portavoz_del_remanente.gd"))
			habitante.name = "Remanente"
			habitante.set("nombre","Remanente caprino")
			habitante.set("modelo_visual",preload("res://personajes/modelos/caprinos/minero.tscn"))
			habitante.set("crisis",crisis)
			habitante.get("encargos").append(REMANENTE)
			habitante.position = Vector3(2,1.25,4)
			sector.add_child(habitante)
		anterior = sector

func _physics_process(delta: float) -> void:
	_reloj -= delta
	if _reloj>0: return
	_reloj = .25
	# Solo constata el objetivo ya existente de llegar a la ciudad; no cierra el arco de la cumbre.
	if is_instance_valid(_jugador) and not etapas.is_empty() and etapas[0].contiene(_jugador.global_position) and Encargos.estado_de(MONTANA)==Encargos.Estado.ACTIVO:
		Encargos.contar(MONTANA.clave_de_conteo,&"llegada_a_riscabruna")

func _entrada(padre: Node3D,nombre: String,punto: Vector3,giro: float) -> Marker3D:
	var entrada := Marker3D.new()
	entrada.name = nombre
	entrada.position = punto
	entrada.rotation.y = giro
	padre.add_child(entrada)
	return entrada

func _paso(padre: Node3D,nombre: String,punto: Vector3,giro: float,destino: Node3D,titulo: String,rotulo: bool) -> BoteDeViaje:
	var paso := PASO.new() as BoteDeViaje
	paso.name = nombre
	paso.destino = destino
	paso.efecto_de_travesia = &"paso_roca"
	paso.set("nombre_destino",titulo)
	paso.set("mostrar_rotulo",rotulo)
	paso.position = punto
	paso.rotation.y = giro
	var zona := Interactuable.new()
	zona.name = "Interactuable"
	paso.add_child(zona)
	padre.add_child(paso)
	return paso
