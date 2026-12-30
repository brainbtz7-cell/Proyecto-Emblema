extends Node3D
## El veto afecta solo a las entradas. Salir de la ciudad siempre sigue siendo posible.
const TESTIGO := preload("res://encargos/puerto_albor_testigo_silenciado.tres")
const LUZ := preload("res://encargos/puerto_albor_echa_luz.tres")
const AMENAZA := "Tienes prohibido el ingreso a Puerto Albor. Tienes suerte que no te parta la cara. ¡Vete ya!"
## Figura provisional del guardia, con el acabado aprobado de los habitantes costeros.
@export var figura_guardia: PackedScene=preload("res://personajes/modelos/habitantes/animados/civil_gris.tscn")
var permiso_concedido:=false
var guardias: Array[Node3D]=[]
var entradas: Array[Node3D]=[]
var _lista:=false
var _bote: Node3D
var _muelle: Node3D

func _ready() -> void:
	add_to_group("persistentes")
	Encargos.cambiado.connect(actualizar)
	_preparar.call_deferred()

func _preparar() -> void:
	var albor:=get_parent()
	while not albor.preparada:await get_tree().process_frame
	var mundo:=albor.get_parent()
	for nombre: String in ["EntradaAPuertoAlbor","EntradaAAlborDesdePraderas"]:
		var entrada: Node3D=mundo.get_node(nombre)
		entradas.append(entrada)
		entrada.permiso_de_acceso=puede_ingresar
		var guardia: Node3D=preload("res://personajes/aldeano.tscn").instantiate()
		guardia.set_script(preload("res://personajes/personaje_de_intriga.gd"))
		guardia.name="GuardiaDelVeto"+str(guardias.size())
		guardia.nombre="Guardia de Puerto Albor"
		guardia.modelo_visual=figura_guardia
		add_child(guardia)
		FiguraHabitante.asignar_oficio(guardia,&"guardia",guardia.nombre)
		var sitio: Vector3=entrada.global_position+Vector3(-3,0,1.5)
		sitio.y=mundo.get_node("Terreno").altura_en(sitio.x,sitio.z)+.05
		guardia.global_position=sitio
		guardias.append(guardia)
	# Si se continúa desde el Cayo tras la expulsión, el bote desembarca fuera del veto.
	_bote=mundo.get_node("BoteAAlbor")
	_muelle=_bote.destino
	_lista=true
	actualizar()

func expulsado() -> bool:
	return Encargos.contado(TESTIGO,&"acusacion") or Encargos.estado_de(TESTIGO)>=Encargos.Estado.CUMPLIDO

func viene_con_el_jefe() -> bool:
	return Encargos.contado(LUZ,&"jefe")

func puede_ingresar() -> bool:
	return not expulsado() or Encargos.entregado(LUZ.id) or (viene_con_el_jefe() and permiso_concedido)

func conceder_paso() -> bool:
	if not viene_con_el_jefe():return false
	permiso_concedido=true
	actualizar()
	Guardado.solicitar_guardado()
	return true

func actualizar() -> void:
	if not _lista:return
	var cerrado:=not puede_ingresar()
	for entrada: Node3D in entradas:entrada._actualizar()
	for guardia: Node3D in guardias:guardia.habilitar(cerrado,_hablar,cerrado)
	_bote.destino=get_parent().get_parent().get_node("RetornoDeAlbor") if cerrado else _muelle

func _hablar(_jugador: Jugador) -> void:
	if viene_con_el_jefe():
		await Interfaz.dialogo.decir("Jefe pesquero","Viene conmigo. Reconozco la letra de la nota y responderé por él. Vamos a hablar con los habitantes de Albor.")
		await Interfaz.dialogo.decir("Guardia de Puerto Albor","Si el jefe pesquero vino a responder por vos, pasen. En el portón los esperan los vecinos. Digan primero lo de la nota. En cuanto se corre un rumor acá, cuesta que alguien escuche el resto.")
		conceder_paso()
	else:await Interfaz.dialogo.decir("Guardia de Puerto Albor",AMENAZA)
	Interfaz.dialogo.cerrar()

func a_diccionario() -> Dictionary:
	return {"permiso_concedido":permiso_concedido}

func desde_diccionario(datos: Dictionary) -> void:
	permiso_concedido=bool(datos.get("permiso_concedido",false))
	actualizar()
