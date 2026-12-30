extends Node3D
## Catorce encargos sobre la ciudad existente. El estado narrativo no duplica recompensas.
signal cambiado
const ACCION := preload("res://mundo/riscabruna/accion_de_obra.gd")
const ALDEANO := preload("res://personajes/aldeano.tscn")
const IDS := ["mandamas","almacenes","cazadores","minerales","relevo","manos","union","ecos","regreso","remanente","cobros","nidal","taller","verdad"]
## Nombre propuesto por el creador; oficio conservado en los encargos.
@export var nombre := "Nehemías"
## Viñetas de ensayo separadas de la lógica de encargos y guardado.
@export_file("*.json") var archivo_de_guion := "res://mundo/riscabruna/guion_reconstruccion.json"
## Puestos: encargo, identidad, solar, nombre y texto; las posiciones se calculan desde el edificio.
@export_file("*.json") var archivo_de_puestos := "res://mundo/riscabruna/puestos_de_obra.json"
var guion: Dictionary = {}
## Regla aprobada: agredir al remanente rompe la posibilidad de compañía durante este acto.
@export var violencia_rompe_vinculo := true
var vinculo_roto := false
var unido := false
var respaldo := -1
var apertura_historica := false
var escenas: Array[String] = []
var constructor: DadorDeEncargos
var puntos: Array[Node3D] = []
var familias: Array[Node3D] = []
var cuadrilla: Array[Node3D] = []
var herramientas_de_obra: Node3D
var _consulta_raciones: Interactuable
var _ocupado := false
var _listo := false
var _reloj := 0.0
var _puesto := ""
var seguimiento:=preload("res://personajes/seguimiento_de_personaje.gd").new()
## Trabajo compartido; recados, caza, recolección y conversaciones quedan fuera.
@export var misiones_con_compania: Array[String]=["mandamas","almacenes","union","ecos","regreso","remanente","cobros"]
var acompanando := false
var _planos_base: Array[Array] = []
var _jefe_transform := Transform3D.IDENTITY
@onready var ciudad: Node3D = get_parent()
@onready var jugador: CharacterBody3D = ciudad.get_parent().get_node("Jugador")

func ficha(id: String) -> Encargo:
	return load("res://encargos/riscabruna_%s.tres"%id) as Encargo
func entregada(id: String) -> bool:
	return Encargos.estado_de(ficha(id))==Encargos.Estado.COMPLETADO

func _ready() -> void:
	guion=JSON.parse_string(FileAccess.get_file_as_string(archivo_de_guion))
	add_to_group("persistentes")
	add_to_group("companeros_narrativos")
	_jefe_transform = ciudad.get_node("BarrioDeCanteros/Jefe").global_transform
	constructor = ALDEANO.instantiate() as DadorDeEncargos
	constructor.set_script(preload("res://personajes/constructor_de_riscabruna.gd"))
	constructor.name = "Constructor"
	constructor.nombre = nombre
	constructor.modelo_visual = preload("res://personajes/modelos/caprinos/artesano.tscn")
	constructor.set("obra",self)
	constructor.encargos.assign([ficha("almacenes"),ficha("union"),ficha("regreso"),ficha("cobros")])
	constructor.set("conversacion","No puedo mover la montaña solo. Pero podemos repartir el trabajo y abrir un camino para los demás.")
	add_child(constructor)
	FiguraHabitante.asignar_oficio(constructor,&"maestro_de_obras",constructor.nombre)
	var artesano := ciudad.get_node("CaminoMinero/Artesano") as DadorDeEncargos
	artesano.encargos.append_array([ficha("manos"),ficha("taller")])
	# El servicio conserva su descanso. La consulta de raciones usa una zona separada en el porche.
	for distrito: Node3D in ciudad.etapas:_planos_base.append(distrito.get_meta("puntos_del_plano",[]).duplicate(true))
	_crear_puntos()
	_crear_familias()
	_crear_cuadrilla()
	for vecino: Node in [artesano,ciudad.get_node("BarrioDeCanteros/Jefe"),ciudad.get_node("BarrioDeCanteros/Aldeana"),ciudad.get_node("PuertaDeCarga/Minero")]:
		vecino.reacciones.assign([
			{"encargo":"riscabruna_verdad","texto":"La verdad de la mina fue presentada. Las familias y los oficios participan de la reparación; no vamos a resolverlo buscando otro culpable sin escuchar."},
			{"encargo":"riscabruna_union","texto":"El paso está abierto. Las cuadrillas pueden cruzar y las familias vuelven a encontrarse. El jefe atiende ahora en la plaza del distrito alto."},
			{"encargo":"riscabruna_minerales","texto":"El taller recibió los refuerzos. El constructor y los oficios ya preparan los apoyos del pasaje."}])
		vecino.call("_actualizar")
	ciudad.get_node("CrisisMinera").cambiado.connect(_actualizar)
	Encargos.cambiado.connect(_actualizar)
	_iniciar.call_deferred()

func _iniciar() -> void:
	await get_tree().process_frame
	# Una visita o rescate histórico conserva el acceso sin simular misiones nuevas completadas.
	var registros: Dictionary = Guardado._datos.get("escenarios",{}).get(ciudad.get_parent().scene_file_path,{})
	if not registros.has("Riscabruna/Reconstruccion"):
		for id in ["ecos","remanente","nidal","verdad"]:
			if Encargos.iniciada(ficha(id)):apertura_historica = true
		var pos: Array = registros.get("Jugador",{}).get("posicion",[])
		if pos.size()==3 and ciudad.etapas[1].contiene(Vector3(pos[0],pos[1],pos[2])):apertura_historica=true
		if apertura_historica:
			if entregada("mandamas"):escenas.append("plan")
			if entregada("verdad"):escenas.append("cierre")
	_listo = true
	_actualizar()

func abierta() -> bool:
	return apertura_historica or entregada("union")

func _actualizar() -> void:
	if not _listo:return
	if violencia_rompe_vinculo and ciudad.get_node("CrisisMinera").hostil:vinculo_roto=true
	if vinculo_roto:unido=false
	var requisito := CadenaDeEncargos.new()
	requisito.nombre = "Reapertura del paso"
	requisito.encargos = [&"riscabruna_union"]
	for paso: Node3D in [ciudad.etapas[0].get_node("PasoOeste"),ciudad.etapas[1].get_node("PasoEste"),ciudad.etapas[1].get_node("HaciaCanteras"),ciudad.get_node("BordesClausurados/RegresoAlDistritoAlto")]:
		paso.cadena_requerida = null if abierta() else requisito
		paso.call("_actualizar")
	var jefe := ciudad.get_node("BarrioDeCanteros/Jefe") as Node3D
	if not jefe.get_meta("guiando_cumbre",false):
		if abierta():
			var casa: Node3D = ciudad.etapas[1].edificios.B01
			jefe.global_transform = casa.global_transform
			jefe.global_position = casa.to_global(Vector3(-2,.1,casa.d/2+2))
		else:jefe.global_transform=_jefe_transform
	for i in familias.size():
		var presente := Encargos.estado_de(ficha("ecos"))>=Encargos.Estado.CUMPLIDO or Encargos.contado(ficha("ecos"),StringName("obrero_%d"%(i+1)))
		familias[i].global_position=ciudad.etapas[1].to_global(Vector3(-87+i*2,1.25,-17) if Encargos.iniciada(ficha("cobros")) else Vector3(-72+i*2,1.25,10))
		familias[i].visible = presente
	for obrero: Node3D in cuadrilla:obrero.visible=entregada("minerales") and entregada("manos") and not abierta()
	herramientas_de_obra.visible=entregada("minerales")
	for punto: Node3D in puntos:
		if punto.encargo==ficha("taller"):punto.visible=not entregada("taller")
	for i in 2:
		var plano: Array = _planos_base[i].duplicate(true)
		for punto: Node3D in puntos:
			if Encargos.estado_de(punto.encargo)!=Encargos.Estado.ACTIVO or Encargos.contado(punto.encargo,punto.clave):continue
			if not ciudad.etapas[i].contiene(punto.global_position):continue
			var p: Vector3=ciudad.etapas[i].to_local(punto.global_position)
			plano.append({"posicion":Vector2(p.x,p.z),"nombre":punto.titulo})
		ciudad.etapas[i].set_meta("puntos_del_plano",plano)
	cambiado.emit()

func _physics_process(delta: float) -> void:
	if not _listo or Guardado._restaurando:return
	var seguir:=debe_acompanar() and not Interfaz.combate.visible and not Interfaz.en_travesia
	if seguir:
		constructor.visible=true
		constructor.collision_layer=0
		seguimiento.retiro=Vector3(1.4,0,1.7)
		seguimiento.avanzar(constructor,jugador,delta)
		var encargo:=constructor._encargo_actual()
		var entrega_pendiente:=encargo!=null and Encargos.estado_de(encargo)==Encargos.Estado.CUMPLIDO
		if not entrega_pendiente and not puede_resolver_maniobra() and not puede_decidir_respaldo():constructor.get_node("Globo").hide()
	elif acompanando:
		seguimiento.detener(constructor)
		_puesto=""
	acompanando=seguir
	_reloj -= delta
	if _reloj>0:return
	_reloj=.25
	_colocar_constructor()
	if _consulta_raciones:
		var taberna: Node3D=ciudad.get_node("PlazaDeTalleres/Taberna")
		_consulta_raciones.disponible=taberna.en_interior and Encargos.estado_de(ficha("relevo")) in [Encargos.Estado.DISPONIBLE,Encargos.Estado.ACTIVO,Encargos.Estado.CUMPLIDO]
	if _ocupado or Interfaz.ocupada():return
	var en_ciudad: bool = ciudad.etapas.any(func(d: Node3D) -> bool:return d.contiene(jugador.global_position))
	if not en_ciudad:return
	var cerca := jugador.global_position.distance_to(constructor.global_position)<7
	if not escenas.has("aviso") and Encargos.cadena_completa(preload("res://encargos/cadenas/puerto_albor.tres")):_escena.call_deferred("aviso")
	elif cerca and not escenas.has("llegada"):_escena.call_deferred("llegada")
	elif cerca and entregada("mandamas") and not escenas.has("plan"):_escena.call_deferred("plan")
	elif cerca and entregada("almacenes") and not escenas.has("convocar"):_escena.call_deferred("convocar")
	elif cerca and entregada("verdad") and not escenas.has("cierre"):_escena.call_deferred("cierre")

func debe_acompanar() -> bool:
	if vinculo_roto:return false
	var en_ciudad: bool=ciudad.etapas.any(func(d: Node3D) -> bool:return d.contiene(jugador.global_position))
	var en_canteras:=false
	for ruta: String in ["BordesClausurados","TerrazasRotas","FrenteProfundo","BocaDeMina","GaleriasDeRescate","CamaraDelRemanente","VetaHerida"]:
		var zona:=ciudad.get_node_or_null(ruta)
		if zona!=null and zona.contiene(jugador.global_position):en_canteras=true
	if not en_ciudad and not en_canteras:return false
	if unido:return true
	for id: String in misiones_con_compania:
		if Encargos.estado_de(ficha(id))!=Encargos.Estado.ACTIVO:continue
		if id in ["mandamas","ecos","remanente"] and en_canteras:return true
		if id in ["almacenes","union","regreso","cobros"] and en_ciudad:return true
	return false

func _colocar_constructor() -> void:
	if acompanando:return
	var p: Vector3 = ciudad.etapas[0].to_global(Vector3(83,1.25,-19))
	var puesto := "registro"
	if abierta():
		p=ciudad.etapas[1].to_global(Vector3(-82,1.25,-13))
		puesto="plaza_alta"
	elif Encargos.iniciada(ficha("union")):
		p=ciudad.etapas[0].to_global(Vector3(15,1.25,2))
		puesto="maniobra"
	elif entregada("mandamas"):
		p=ciudad.etapas[0].to_global(Vector3(106,1.25,-18))
		puesto="almacen"
	if Encargos.estado_de(ficha("mandamas"))==Encargos.Estado.ACTIVO:
		for nombre_sector: String in ["BordesClausurados","TerrazasRotas","FrenteProfundo"]:
			var sector: Node3D=ciudad.get_node(nombre_sector)
			if sector.contiene(jugador.global_position):
				p=sector.get_node("InspeccionDelDerrumbe").global_position+Vector3(2,0,2)
				puesto=nombre_sector
				break
	var refugio: Node3D=ciudad.get_node("CamaraDelRemanente")
	if Encargos.iniciada(ficha("remanente")) and refugio.contiene(jugador.global_position):
		p=refugio.to_global(Vector3(4,1.25,5.5))
		puesto="refugio_del_remanente"
	if _puesto!=puesto:
		constructor.global_position=p
		constructor.get_node("Modelo").rotation.y=PI
		_puesto=puesto
	constructor.visible=not unido
	constructor.collision_layer=0 if unido else 1
	constructor.get_node("Interactuable").disponible=not unido

func _crear_puntos() -> void:
	var datos: Array=JSON.parse_string(FileAccess.get_file_as_string(archivo_de_puestos))
	for i in datos.size():
		var d: Array=datos[i]
		var distrito: Node3D=ciudad.etapas[0] if str(d[2]).begins_with("A") else ciudad.etapas[1]
		var casa: Node3D=distrito.edificios[d[2]]
		var p := casa.to_global(Vector3(-casa.w/2+2,.1,casa.d/2+2))
		# Los puestos dobles comparten edificio, pero no se superponen entre sí o con la puerta.
		p.x+=float(i%3)*1.25
		var puesto := _crear_punto(str(d[0]),str(d[1]),p,str(d[3]),str(d[4]))
		puesto.global_rotation.y=casa.global_rotation.y
	for i in 2:
		_crear_punto("union","apoyo_%d"%i,ciudad.etapas[0].to_global(Vector3(12+i*5,1.25,5)),"Revisar apoyo del pasaje","El apoyo está firme y la cuerda guía deja libre la vía. Volvé con el Maestro de obras cuando estén revisados los dos puestos.")
	# Consulta de oficio para Pan para el relevo, conservando el servicio de descanso.
	var consulta := Interactuable.new()
	consulta.name="ConsultarRaciones"
	_consulta_raciones=consulta
	consulta.accion="Hablar · la tabernera de Riscabruna"
	consulta.prioridad=3
	var forma:=CollisionShape3D.new()
	var esfera:=SphereShape3D.new()
	esfera.radius=1.5
	forma.shape=esfera
	consulta.add_child(forma)
	add_child(consulta)
	consulta.global_position=ciudad.get_node("PlazaDeTalleres/Taberna/Interactuable").global_position+Vector3(.4,0,0)
	consulta.usado.connect(func(quien: Jugador) -> void:
		if not consulta.disponible or Interfaz.ocupada():return
		var e: Encargo=ficha("relevo")
		var opcion: int=await Interfaz.dialogo.preguntar("Tabernera de Riscabruna",e.texto_de_oferta() if Encargos.puede_aceptar(e) else "Gracias por ocuparte del relevo. ¿Querés hablar de las raciones o descansar?",["Entregar raciones" if Encargos.estado_de(e)==Encargos.Estado.CUMPLIDO else "Coordinar el relevo","Descansar","Ahora no"],2)
		Interfaz.dialogo.cerrar()
		if opcion==1:
			ciudad.get_node("PlazaDeTalleres/Taberna")._descansar(quien)
			return
		if opcion!=0:return
		if Encargos.puede_aceptar(e):Encargos.aceptar(e)
		elif Encargos.estado_de(e)==Encargos.Estado.CUMPLIDO:Encargos.entregar(e)
		else:
			await Interfaz.dialogo.decir("Tabernera de Riscabruna","Las raciones están preparadas junto al registro, cuidados y el cobertizo. Si necesitás descansar, también puedo darte una habitación.")
			Interfaz.dialogo.cerrar()
		Guardado.solicitar_guardado())
	Encargos.cambiado.connect(func() -> void:consulta.disponible=Encargos.estado_de(ficha("relevo")) in [Encargos.Estado.DISPONIBLE,Encargos.Estado.ACTIVO,Encargos.Estado.CUMPLIDO])
	consulta.disponible=false

func _crear_punto(id: String,clave: String,p: Vector3,titulo: String,texto: String) -> Node3D:
	var punto := ACCION.new()
	punto.name="Puesto_%s_%s"%[id,clave]
	punto.encargo=ficha(id)
	punto.clave=StringName(clave)
	punto.titulo=titulo
	punto.texto=texto
	add_child(punto)
	punto.global_position=p
	puntos.append(punto)
	return punto

func _crear_familias() -> void:
	for i in 3:
		var vecino := preload("res://personajes/modelos/caprinos/minero.tscn").instantiate() as Node3D
		vecino.name="ObreroDeRegreso%d"%(i+1)
		add_child(vecino)
		vecino.global_position=ciudad.etapas[1].to_global(Vector3(-72+i*2,1.25,10))
		vecino.rotation.y=PI
		familias.append(vecino)

func puede_resolver_maniobra() -> bool:
	return Encargos.estado_de(ficha("union"))==Encargos.Estado.ACTIVO and Encargos.avance_de(ficha("union"))==2
func puede_decidir_respaldo() -> bool:
	return Encargos.estado_de(ficha("cobros"))==Encargos.Estado.ACTIVO and Encargos.avance_de(ficha("cobros"))==2
func puede_invitar() -> bool:
	return entregada("verdad") and respaldo==0 and not unido and not vinculo_roto and not (violencia_rompe_vinculo and ciudad.get_node("CrisisMinera").hostil)

func resolver_maniobra() -> void:
	if _ocupado or not puede_resolver_maniobra() or Interfaz.ocupada():return
	_ocupado=true
	constructor._mirar_a(jugador.global_position)
	await Interfaz.dialogo.decir(nombre,"Los apoyos están listos. No voy a pediros que carguéis con todo: cada uno conoce su tramo. «Levantémonos y edifiquemos». — Nehemías 2:18.")
	await Interfaz.dialogo.decir("La Voz","No le prometas que no habrá peligro. Permanece a su lado.")
	await Interfaz.dialogo.decir("Portavoz","Estoy aquí. Revisamos los apoyos juntos; terminemos la maniobra juntos.")
	Interfaz.dialogo.cerrar()
	Encargos.contar(ficha("union").clave_de_conteo,&"maniobra")
	_ocupado=false
	Guardado.solicitar_guardado()

func decidir_respaldo() -> void:
	if _ocupado or not puede_decidir_respaldo() or Interfaz.ocupada():return
	_ocupado=true
	constructor._mirar_a(jugador.global_position)
	await Interfaz.dialogo.decir(nombre,"«No es bueno lo que hacéis». — Nehemías 5:9. Pido revisar estos cobros con las familias presentes. No voy a aceptar que su regreso dependa de callarse.")
	await Interfaz.dialogo.decir("La Voz","Escucha también a quienes tu ciudad ha dejado de escuchar.")
	respaldo=await Interfaz.dialogo.preguntar(nombre,"Si doy este paso puedo perder apoyos. ¿Vas a sostener el reclamo conmigo? Si me pedís callar, me quedaré aquí para sostener la recuperación; no podré acompañarte durante este acto.",["Respaldarlo públicamente","Pedirle que calle por ahora"],-1)
	await Interfaz.dialogo.decir(nombre,"Entonces presentaremos los documentos y pediremos una revisión juntos." if respaldo==0 else "No abandonaré a las familias. Presentaré la verdad y me quedaré a sostener la obra.")
	Interfaz.dialogo.cerrar()
	Encargos.contar(ficha("cobros").clave_de_conteo,&"respaldo_publico")
	_ocupado=false
	cambiado.emit()
	Guardado.solicitar_guardado()

func invitar() -> void:
	if _ocupado or not puede_invitar() or Interfaz.ocupada():return
	_ocupado=true
	var opcion: int=await Interfaz.dialogo.preguntar(nombre,"Los oficios pueden continuar la obra. Quiero caminar con vos y ayudar a otros pueblos. ¿Me aceptás como compañero de viaje?",["Viajar juntos","Más adelante"],1)
	unido=opcion==0
	Interfaz.dialogo.cerrar()
	_ocupado=false
	_colocar_constructor()
	cambiado.emit()
	Guardado.solicitar_guardado()

func _escena(id: String) -> void:
	if _ocupado or escenas.has(id) or Interfaz.ocupada():return
	_ocupado=true
	var lineas: Array=guion.get(id,[]).duplicate(true)
	for linea: Array in lineas:
		if linea[0]=="constructor":linea[0]=nombre
	var bardo: Node=ciudad.get_parent().get_node_or_null("Bardo")
	if bardo!=null and bardo.unido and id=="llegada":lineas.append(["Bardo viajero","En la costa aprendimos a escuchar antes de juzgar. Acá también hay familias esperando que alguien se detenga a escucharlas."])
	if id=="cierre":lineas.append([nombre,"La verdad fue presentada. La comunidad puede continuar su trabajo." if respaldo==0 else "La verdad fue presentada. Voy a quedarme para sostener la recuperación junto a las familias."])
	if id=="llegada" and apertura_historica:lineas=[["La Voz","Todavía hay personas que necesitan ser escuchadas, aun cuando el camino ya esté abierto."],[nombre,"Conocemos tu ayuda en las minas. Quiero que los oficios y las familias participen de lo que viene. ¿Me ayudás a reunirlos?"]]
	for linea: Array in lineas:await Interfaz.dialogo.decir(str(linea[0]),str(linea[1]))
	Interfaz.dialogo.cerrar()
	escenas.append(id)
	_ocupado=false
	Guardado.solicitar_guardado()
	if id=="cierre" and puede_invitar():
		while is_inside_tree() and Interfaz.ocupada():await get_tree().process_frame
		if is_inside_tree():await invitar()

func a_diccionario() -> Dictionary:
	return {"version":1,"escenas":escenas.duplicate(),"respaldo":respaldo,"unido":unido,"vinculo_roto":vinculo_roto,"apertura_historica":apertura_historica}
func desde_diccionario(datos: Dictionary) -> void:
	escenas.clear()
	for id: Variant in datos.get("escenas",[]):
		if id in ["aviso","llegada","plan","convocar","cierre"] and not escenas.has(str(id)):escenas.append(str(id))
	respaldo=clampi(int(datos.get("respaldo",-1)),-1,1)
	vinculo_roto=datos.get("vinculo_roto",false)==true
	unido=datos.get("unido",false)==true and respaldo==0 and not vinculo_roto
	apertura_historica=datos.get("apertura_historica",false)==true
	_actualizar.call_deferred()

func _crear_cuadrilla() -> void:
	for i in 3:
		var obrero := preload("res://personajes/modelos/caprinos/minero.tscn").instantiate() as Node3D
		obrero.name="CuadrillaDelPaso%d"%i
		add_child(obrero)
		obrero.global_position=ciudad.etapas[0].to_global(Vector3(13+i*2,1.25,-3-i*.6))
		obrero.rotation.y=-PI*.5
		cuadrilla.append(obrero)
	herramientas_de_obra=Node3D.new()
	herramientas_de_obra.name="RefuerzosPreparados"
	add_child(herramientas_de_obra)
	herramientas_de_obra.global_position=ciudad.etapas[0].to_global(Vector3(22,1.25,-4))
	var t:=preload("res://mundo/mallas_de_entorno.gd").new()
	var m:=preload("res://mundo/edificios/interior_de_taberna.gd").materiales(Color("aaa58d"),Color("647683"))
	for i in 4:t.bloque(Vector3(i*.22,.22,.0),Vector3(.16,.4,2),m.madera)
	t.terminar(herramientas_de_obra,"ApoyosRecibidos")
