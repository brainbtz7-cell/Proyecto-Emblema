extends Node3D
## Dos distritos urbanos con los habitantes, encargos y servicios de la aventura.
const PASO := preload("res://mundo/paso_con_fundido.gd")
const CADENA_ALBOR := preload("res://encargos/cadenas/puerto_albor.tres")
const MONTANA := preload("res://encargos/la_voz_misterios_de_la_montana.tres")
const DISTRITO := preload("res://mundo/riscabruna_ciudad/distrito_urbano.gd")
const CONEXIONES := preload("res://mundo/riscabruna_ciudad/conexiones_urbanas.gd")
## Orígenes históricos usados únicamente para migrar partidas anteriores.
const ORIGENES_ANTERIORES := [-700.0,-1060.0,-1420.0,-1780.0]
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
## Misma urbanización, preparada sin recalcular sus miles de adoquines al abrir.
@export var urbanizacion_preparada: Resource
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
	var datos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://mundo/riscabruna_ciudad/distribucion.json"))
	for i in 2:
		var distrito := DISTRITO.new()
		distrito.name = "CargaYOficios" if i==0 else "CanterosYAnclajes"
		distrito.identificador = "A" if i==0 else "B"
		distrito.datos = datos
		distrito.en_aventura = true
		distrito.geometria_preparada=urbanizacion_preparada
		distrito.position = Vector3(-700,0,-600) if i==0 else Vector3(-1420,6,-600)
		add_child(distrito)
		etapas.append(distrito)
		var ambiente := preload("res://mundo/junco/ambiente_junco.tres").duplicate(true) as Environment
		ambiente.fog_density = .0005
		ambiente.fog_light_color = Color("b7c3b8")
		preload("res://mundo/perfil_visual_regional.gd").registrar.call_deferred(distrito,distrito.contiene,ambiente,240.0)
	var a: Node3D = etapas[0]
	var b: Node3D = etapas[1]
	entradas_este.append(_entrada(a,"EntradaDesdeElPaso",Vector3(128,1.45,0),PI*.5))
	entradas_este.append(_entrada(b,"EntradaDesdeCarga",Vector3(-16,1.45,-10),-PI*.5))
	entradas_oeste.append(_entrada(a,"RetornoDesdeDistritoAlto",Vector3(15,1.45,0),-PI*.5))
	entradas_oeste.append(_entrada(b,"RetornoDesdeCanteras",Vector3(-134,1.45,-10),-PI*.5))
	CONEXIONES.tunel(a,Vector3(3,1.25,0),false)
	CONEXIONES.tunel(b,Vector3(-3,1.25,-10),true)
	_paso(a,"PasoOeste",Vector3(3,1.25,7),0,entradas_este[1],"",false)
	_paso(b,"PasoEste",Vector3(-3,1.25,-3),0,entradas_oeste[0],"",false)
	var terreno := mundo.get_node("Terreno") as Terreno
	var regreso := _entrada(self,"RegresoAlPaso",Vector3(retorno_al_paso.x,terreno.altura_en(retorno_al_paso.x,retorno_al_paso.y)+.15,retorno_al_paso.y),-PI*.5)
	acceso = _paso(self,"AccesoDesdeElPaso",Vector3(acceso_desde_paso.x,terreno.altura_en(acceso_desde_paso.x,acceso_desde_paso.y)+.05,acceso_desde_paso.y),PI*.5,entradas_este[0],"Riscabruna",true)
	acceso.cadena_requerida = CADENA_ALBOR
	acceso.call("_actualizar")
	_paso(a,"PasoEste",Vector3(140,1.25,0),-PI*.5,regreso,"Paso de los Vientos",true)
	var gruta := TrazadoSalbruma.GRUTA
	var piso_gruta := terreno.altura_en(gruta.x,gruta.y)
	var regreso_gruta := _entrada(self,"RegresoAlFondoDeGruta",Vector3(gruta.x,piso_gruta+.15,gruta.y-6.5),PI)
	var llegada_gruta := _entrada(a,"EntradaDesdeGruta",Vector3(129,1.45,36),PI*.5)
	acceso_gruta = _paso(self,"PasoDelFondoDeGruta",Vector3(gruta.x,piso_gruta,gruta.y-9.8),0,llegada_gruta,"Riscabruna",true)
	acceso_gruta.cadena_requerida = CADENA_ALBOR
	acceso_gruta.call("_actualizar")
	retorno_gruta = _paso(a,"RegresoPorLaGruta",Vector3(137,1.25,36),-PI*.5,regreso_gruta,"Gruta Olvidada",true)
	retorno_gruta.cadena_requerida = CADENA_ALBOR
	retorno_gruta.call("_actualizar")
	a.set_meta("puntos_del_plano",[{"posicion":Vector2(137,36),"nombre":"Gruta Olvidada"},{"posicion":Vector2(63,58),"nombre":"Canteras"},{"posicion":Vector2(3,7),"nombre":"Distrito alto"}])
	b.set_meta("puntos_del_plano",[{"posicion":Vector2(-140,-10),"nombre":"Canteras"},{"posicion":Vector2(-3,-3),"nombre":"Carga y Oficios"}])
	_trasladar_habitantes()
	for distrito: Node3D in etapas:
		var tablero := preload("res://personajes/tablon_de_junco.tscn").instantiate()
		tablero.name = "TablonDeEncargos"
		tablero.cadena = preload("res://encargos/cadenas/riscabruna.tres")
		tablero.position = Vector3(77,1.25,-8) if distrito==etapas[0] else Vector3(-75,1.25,-10)
		distrito.add_child(tablero)

	_conectar_canteras()
	var reconstruccion := preload("res://mundo/riscabruna/reconstruccion_de_la_ciudad.gd").new()
	reconstruccion.name = "Reconstruccion"
	add_child(reconstruccion)
	var cierre := preload("res://mundo/cumbre/cierre_del_acto.gd").new()
	cierre.name="CierreDelActo"
	add_child(cierre)

func _trasladar_habitantes() -> void:
	var edificios: Dictionary = etapas[0].edificios
	for dato: Array in [["PuertaDeCarga/Minero","A01"],["PlazaDeTalleres/Herrero","A06"],["PlazaDeTalleres/Mercader","A05"],["CaminoMinero/Artesano","A07"]]:
		var habitante := get_node(dato[0]) as Node3D
		var casa: Node3D = edificios[dato[1]]
		habitante.global_transform = casa.global_transform
		habitante.global_position = casa.to_global(Vector3(0,.39,-1.4))
		habitante.get_node("Modelo").rotation.y = PI
	var jefe := get_node("BarrioDeCanteros/Jefe") as Node3D
	var registro: Node3D = edificios.A02
	jefe.global_transform = registro.global_transform
	jefe.global_position = registro.to_global(Vector3(-2,.39,registro.d/2+1.2))
	jefe.get_node("Modelo").rotation.y = PI
	var aldeana := get_node("BarrioDeCanteros/Aldeana") as Node3D
	var vivienda: Node3D = edificios.A11
	aldeana.global_transform = vivienda.global_transform
	aldeana.global_position = vivienda.to_global(Vector3(0,.1,vivienda.d/2+1.3))
	aldeana.get_node("Modelo").rotation.y = PI
	var herreria := get_node("PlazaDeTalleres/Herreria")
	herreria.set_physics_process(false)
	for pieza: Node in herreria.get_children():pieza.free()
	var adaptador := preload("res://mundo/riscabruna_ciudad/servicio_en_edificio.gd").new()
	adaptador.name = "ServicioDeTaberna"
	add_child(adaptador)
	adaptador.configurar(get_node("PlazaDeTalleres/Taberna"),edificios.A03,etapas[0].terreno)

## Solo las cuatro regiones urbanas antiguas cambian de ubicación; la mina no se mueve.
func adaptar_posicion_anterior(p: Vector2) -> Vector2:
	var destinos: Array[Vector2] = [Vector2(128,0),Vector2(46,0),Vector2(86,-17),Vector2(63,52)]
	for i in ORIGENES_ANTERIORES.size():
		if p.distance_to(Vector2(ORIGENES_ANTERIORES[i],-600))<85:
			return Vector2(etapas[0].global_position.x,etapas[0].global_position.z)+destinos[i]
	return p

func _conectar_canteras() -> void:
	var anterior: Node3D = etapas[0]
	for i in CANTERAS.NOMBRES.size():
		var sector := CANTERAS.new()
		sector.name = ["BordesClausurados","TerrazasRotas","FrenteProfundo"][i]
		sector.tramo = i
		# Mantiene posiciones y rutas persistentes de todos los frentes de la mina.
		sector.position = Vector3(-2140-360*i,0,-600)
		add_child(sector)
		var entrada := _entrada(sector,"EntradaEste",Vector3(26,1.4,0),PI*.5)
		var regreso := _entrada(anterior,"RetornoDeCanteras",Vector3(63,1.45,52) if i==0 else Vector3(-26,1.4,0),0 if i==0 else -PI*.5)
		_paso(anterior,"HaciaCanteras",Vector3(63,1.25,58) if i==0 else Vector3(-32,1.25,0),0 if i==0 else PI*.5,entrada,"Canteras Escalonadas",i==0)
		_paso(sector,"RegresoEste",Vector3(32,1.25,0),-PI*.5,regreso,"Riscabruna",i==0)
		if i==0:
			var atajo := _entrada(sector,"EntradaDesdeDistritoAlto",Vector3(20,1.4,2),PI)
			_paso(etapas[1],"HaciaCanteras",Vector3(-140,1.25,-10),PI*.5,atajo,"Canteras Escalonadas",true)
			_paso(sector,"RegresoAlDistritoAlto",Vector3(20,1.25,7),0,entradas_oeste[1],"Riscabruna",true)
			var puntos: Array = sector.get_meta("puntos_del_plano", [])
			puntos.append({"posicion": Vector2(20, 7), "nombre": "Distrito alto de Riscabruna"})
			sector.set_meta("puntos_del_plano", puntos)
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
	# Este hito es la llegada a Riscabruna; el llamado a la Tableta es otra misión.
	if Encargos.estado_de(MONTANA)==Encargos.Estado.CUMPLIDO:
		Encargos.entregar(MONTANA)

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
