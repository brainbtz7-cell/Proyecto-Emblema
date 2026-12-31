extends Node
## Vida cotidiana del día de prueba; los oficios reutilizan figuras diferenciadas.
const RECIBIDOS := preload("res://mundo/kharzun/recursos_recibidos.gd")
const MOTIVACIONES: Array[String]=["Quiero servir a mi pueblo.","Quiero demostrar que estoy preparado.","Todavía estoy intentando entenderlo."]

var ciudad: Node3D
var ajustes: Resource
var automatico:=true
var ocupado:=false
var motivacion:=""
var tramo:=0
var vecino: Node3D
var trabajador: Node3D
var guardia: Node3D
var caja: Node3D
var banco: Node3D
var _intento_reconocimiento:=false
var _cuadros:=0
func _ready() -> void:
	add_to_group("persistentes")
	vecino=ciudad._puesto("Vecino de la posada",ajustes.vecino,"Conversar");vecino.usado.connect(_vecino)
	trabajador=ciudad._puesto("Trabajador del taller",ajustes.trabajador,"Conversar");trabajador.usado.connect(_trabajador)
	guardia=ciudad._puesto("Guardia del distrito",ajustes.guardia,"Conversar");guardia.usado.connect(_guardia)
	if RECIBIDOS.disponible("posadera"):
		var posadera: Node3D = ciudad._puesto("Posadera",Vector3(-78.1,0,13.8),"")
		posadera.habilitar(false)
		posadera.mirar_hacia(Vector3(-73,0,15.8))
	vecino.mirar_hacia(Vector3(-72,0,17))
	trabajador.mirar_hacia(Vector3(0,-100,1.6))
	guardia.mirar_hacia(Vector3(-26,0,44))
	caja=_objeto("Caja de herramientas",ajustes.caja,Vector3(1.1,.65,.8),Color("735333"),_ayudar)
	banco=_objeto("Banco de preparación",ajustes.banco,Vector3(1.2,.8,2.3),Color("725336"),_preparar)
	var mesa := RECIBIDOS.colocar("mesa_ayudante", banco, "MesaDelAyudante", Vector3.ZERO, Vector3(1.24,1.02,2.3), 0.0, true)
	if mesa != null:
		banco.get_child(0).free()
	if ajustes.mostrar_equipo_en_banco:_mostrar_equipo()
	ciudad.estado.cambiado.connect(actualizar);actualizar()
func _mostrar_equipo() -> void:
	var id: String=ciudad.jugador.estilo_de_pelea.arma
	var nombres: Dictionary={"war_spear":"lanza","trident":"tridente","greatsword":"mandoble","war_axe":"hacha","mace_shield":"maza","scepter_shield":"vara","shortsword_dagger":"espada_corta","dual_daggers":"daga","whip":"mango_latigo","bow":"arco"}
	var catalogo: Resource=load("res://objetos/modelos/armas/catalogo_meshy.tres")
	if not catalogo.modelos.has(nombres.get(id,"")):return
	var soporte:=Node3D.new();soporte.name="EquipoDePractica";banco.add_child(soporte);soporte.rotation.z=-PI*.5
	catalogo.instanciar(nombres[id],soporte)
	# Ajuste al tablero, nunca al cuerpo o a los huesos del protagonista.
	var limites:=AABB();var primero:=true
	for malla: MeshInstance3D in soporte.find_children("*","MeshInstance3D",true,false):
		var caja_malla:=malla.get_aabb()
		for i in 8:
			var punto:=banco.to_local(malla.to_global(caja_malla.get_endpoint(i)))
			if primero:limites=AABB(punto,Vector3.ZERO);primero=false
			else:limites=limites.expand(punto)
	if primero:return
	var factor:=minf(1.0,minf(1.05/maxf(.01,limites.size.x),.72/maxf(.01,limites.size.z)))
	var mesa := banco.get_node_or_null("MesaDelAyudante")
	var altura := .86 if mesa == null else float(mesa.get_meta("medidas").y)+.06
	soporte.scale=Vector3.ONE*factor;soporte.position=-limites.get_center()*factor+Vector3.UP*(altura+limites.size.y*factor*.5)
	if id=="whip":
		for radio: float in [.18,.25]:
			var cuerda:=MeshInstance3D.new();cuerda.name="CuerdaRecogida";var anillo:=TorusMesh.new();anillo.inner_radius=radio-.015;anillo.outer_radius=radio+.015;anillo.rings=24;anillo.ring_segments=8;cuerda.mesh=anillo
			var cuero:=StandardMaterial3D.new();cuero.albedo_color=Color("382519");cuero.roughness=.88;cuerda.material_override=cuero;cuerda.position=Vector3(0,altura,.45);banco.add_child(cuerda)

func activa() -> bool:return ajustes!=null and ajustes.habilitada
func _objeto(titulo: String,p: Vector3,tamano: Vector3,color: Color,accion: Callable) -> Node3D:
	var objeto:=Node3D.new();objeto.name=titulo.validate_node_name();objeto.position=p;ciudad.add_child(objeto)
	var m:=MeshInstance3D.new();var forma:=BoxMesh.new();forma.size=tamano;m.mesh=forma;m.position.y=tamano.y*.5
	var material:=StandardMaterial3D.new();material.albedo_color=color;m.material_override=material;objeto.add_child(m)
	var zona:=Interactuable.new();zona.name="Interactuable";zona.accion=titulo
	var col:=CollisionShape3D.new();var esfera:=SphereShape3D.new();esfera.radius=1.5;col.shape=esfera;col.position.y=.8;zona.add_child(col);zona.usado.connect(accion);objeto.add_child(zona)
	var rotulo:=Label3D.new();rotulo.name="Rotulo";rotulo.text=titulo;rotulo.position.y=1.7;rotulo.billboard=BaseMaterial3D.BILLBOARD_ENABLED;rotulo.font=preload("res://interfaz/fuentes/cormorant_garamond.ttf");rotulo.font_size=32;rotulo.pixel_size=.008;objeto.add_child(rotulo)
	var marca:=preload("res://mundo/kharzun/puesto_kharzun.gd").crear_marca_dialogo(2.15)
	objeto.add_child(marca)
	return objeto
func _physics_process(delta: float) -> void:
	_cuadros=mini(6,_cuadros+1)
	if not activa() or _cuadros<5 or Guardado._restaurando or not ciudad.preparados:return
	if automatico and ciudad.estado.origen.paso=="segunda_vision" and not ciudad.estado.origen.hitos.has("reconocimiento") and not _intento_reconocimiento and not Interfaz.ocupada():
		_intento_reconocimiento=true;reconocer.call_deferred()
	if not _exterior() or ocupado or Interfaz.ocupada():
		if not ciudad.continuacion._despidiendo:ciudad.duelos[2].velocidad_narrativa=Vector3.ZERO
		return
	var v: Node3D=ciudad.duelos[2]
	if tramo>=ajustes.ruta_veterano.size():v.velocidad_narrativa=Vector3.ZERO;return
	if ciudad.jugador.global_position.distance_to(v.global_position)>ajustes.distancia_de_espera:v.velocidad_narrativa=Vector3.ZERO;return
	var destino: Vector3=ajustes.ruta_veterano[tramo]
	var previo:=v.position
	v.mirar_hacia(destino,true)
	v.position=v.position.move_toward(destino,ajustes.velocidad_veterano*delta)
	v.velocidad_narrativa=(v.position-previo)/maxf(.001,delta)
	if v.position.distance_to(destino)<.03:
		v.position=destino
		tramo+=1
func _exterior() -> bool:
	return activa() and ciudad.estado.origen.paso=="armamento" and ciudad.estado.origen.hitos.has("veterano_intro") and not ciudad.estado.origen.hitos.has("duelo_1")
func colocar_veterano() -> bool:
	if not _exterior():return false
	var v: Node3D=ciudad.duelos[2];v.show();v.habilitar(not ocupado);v.zona.accion="Hablar con el Veterano"
	v.indicar_dialogo(&"")
	if v.position.y< -30 or tramo==0:v.position=ajustes.ruta_veterano[0]
	return true
func usar_veterano() -> bool:
	if not activa():return false
	if ciudad.estado.origen.paso=="segunda_vision" and not ciudad.estado.origen.hitos.has("reconocimiento"):reconocer();return true
	if not _exterior():return false
	_conversar_veterano();return true
func _iniciar(interlocutor: Node3D=null) -> bool:
	if ocupado or ciudad.combatiendo or Interfaz.ocupada():return false
	ocupado=true;ciudad.conversando=true;Interfaz.en_secuencia=true
	if is_instance_valid(interlocutor):
		ciudad.jugador.encarar(interlocutor.global_position)
		if interlocutor.has_method("mirar_hacia"):interlocutor.mirar_hacia(ciudad.jugador.global_position,true)
		if interlocutor.has_method("atender_dialogo") and interlocutor.atender_dialogo():Guardado.guardar()
	return true
func _fin() -> void:
	Interfaz.dialogo.cerrar();ocupado=false;ciudad.conversando=false;Interfaz.en_secuencia=false;actualizar();ciudad._actualizar()
func _decir(nombre: String,texto: String) -> void:
	await Interfaz.dialogo.decir(nombre,texto.replace("{nombre}",Guardado.nombre_protagonista))
## La elección forma parte de la primera charla y se guarda al confirmar su hito.
func elegir_motivacion() -> void:
	if not motivacion.is_empty():return
	var elegida: int=await Interfaz.dialogo.preguntar("Veterano de Guerra","Antes de entrar en la forja, dime: ¿qué esperas de este día?",MOTIVACIONES,2)
	if elegida>=0 and elegida<MOTIVACIONES.size():motivacion=MOTIVACIONES[elegida]
	await _decir("Veterano de Guerra","Cuando salgas, te esperaré en la calle. Vamos juntos a la forja. Si te quedas atrás, haré una pausa.")

func _conversar_veterano() -> void:
	if not _iniciar(ciudad.duelos[2]):return
	var rumbo: Vector3=ajustes.ruta_veterano[tramo] if tramo<ajustes.ruta_veterano.size() else Vector3(-45,0,39)
	ciudad.duelos[2].indicar_camino(ciudad.to_global(rumbo))
	await _decir("Veterano de Guerra","El forjador nos espera." if tramo<ajustes.ruta_veterano.size() else "Aquí es. Entra y habla con el forjador.")
	_fin()
func _vecino(_actor: Jugador) -> void:
	if not _iniciar(vecino):return
	await _decir("Vecino de la posada","Bien hecho, {nombre}. Te vi entrar al coliseo. Que sepas luchar no significa que debas resolverlo todo a golpes." if ciudad.estado.origen.paso=="segunda_vision" else "¡{nombre}! Hoy es tu prueba, ¿verdad? Mucha suerte. El trabajador de la forja anda buscando una mano con las herramientas.")
	_fin()
func _trabajador(_actor: Jugador) -> void:
	if not _iniciar(trabajador):return
	await _decir("Trabajador del taller","Gracias. El forjador ya tiene lo necesario para revisar tu equipo." if ciudad.estado.origen.hitos.has("ayuda_taller") else "¿Puedes asegurar esa caja de herramientas junto a mí? Con el cierre bien sujeto podremos llevarla al banco de preparación.")
	_fin()
func _guardia(_actor: Jugador) -> void:
	if not _iniciar(guardia):return
	await _decir("Guardia del distrito","Hay una orden de búsqueda. No puedo comentarte más." if ciudad.estado.origen.paso in ["posada","huida"] else "Hoy se celebran las pruebas en el coliseo. Los aspirantes te hablarán fuera, pero combatiréis dentro de la arena.")
	_fin()
func _ayudar(_actor: Jugador) -> void:
	if not ciudad.estado.origen.hitos.has("encargo_forja") or ciudad.estado.origen.hitos.has("ayuda_taller") or not _iniciar():return
	await _decir("Trabajador del taller","Eso es. Sujeta el cierre… ya está. Dejaré las herramientas en la cámara seca; allí puedes revisar tu equipo con el forjador.")
	ciudad.confirmar_accion("ayuda_taller");_fin()
func _preparar(_actor: Jugador) -> void:
	if not ciudad.estado.origen.hitos.has("ayuda_taller") or ciudad.estado.origen.hitos.has("equipo_preparado") or not _iniciar():return
	var arma: String=ciudad.jugador.estilo_de_pelea.nombre_de_arma(ciudad.jugador.estilo_de_pelea.arma)
	await _decir("Forjador","Antes de confiar en un arma, tienes que conocerla. Si algo cede aquí, lo arreglamos. Allí fuera puede que no tengas esa oportunidad.")
	await _decir("Forjador","Revisamos %s sobre el banco: sujeciones firmes, empuñadura y equilibrio. Prueba el movimiento despacio. No buscamos fuerza; buscamos que nada ceda. Ahora sí: los dos aspirantes te esperan."%arma)
	ciudad.confirmar_accion("equipo_preparado");_fin()
func hablar_forjador() -> void:
	if not _iniciar(ciudad.forjador):return
	var h: Dictionary=ciudad.estado.origen.hitos
	if not h.has("encargo_forja"):
		await _decir("Forjador","Primero prepararemos tu equipo de práctica. Ayuda al trabajador con la caja del recibidor y vuelve a este banco. Después, los dos aspirantes te entregarán los materiales para terminarlo.")
		ciudad.confirmar_accion("encargo_forja")
	elif ciudad.estado.origen.paso=="armamento" and h.has_all(["duelo_0","duelo_1"]):
		await _decir("Forjador","Has vuelto con ambos materiales. Ajustaré las uniones y terminaré el arma. Ya sabes cómo cuidarla; ahora podrás ponerla a prueba con el Veterano.")
		ciudad.confirmar_accion("forjar")
	else:await _decir("Forjador",objetivo())
	_fin()
func reconocer() -> void:
	if ciudad.estado.origen.paso!="segunda_vision" or ciudad.estado.origen.hitos.has("reconocimiento") or not _iniciar(ciudad.duelos[2]):return
	await _decir("Veterano de Guerra","Bien. Ya has demostrado que puedes luchar. Lo que hagas con esa fuerza también hablará de ti.")
	await _decir("Veterano de Guerra","Tómate un momento. Los vecinos querrán saber cómo te ha ido.")
	ciudad.confirmar_accion("reconocimiento");_fin()
func permite_vision() -> bool:
	return not activa() or (ciudad.estado.origen.hitos.has("reconocimiento") and ciudad.jugador.global_position.distance_to(Vector3(64,0,18))>ajustes.radio_salida_vision)
func objetivo() -> String:
	var h: Dictionary=ciudad.estado.origen.hitos
	if ciudad.estado.origen.paso=="segunda_vision":return "Hablá con el Veterano." if not h.has("reconocimiento") else "Tomate un momento y salí del coliseo. Podés hablar con el vecino."
	if ciudad.estado.origen.paso!="armamento":return ciudad.estado.objetivo()
	if not h.has("encargo_forja"):
		return "Seguí al Veterano de Guerra hasta la forja." if h.has("veterano_intro") else "Hablá con el Veterano de Guerra."
	if not h.has("ayuda_taller") and not h.has("duelo_0"):return "Ayudá al trabajador con la caja, dentro de la forja."
	if not h.has("equipo_preparado") and not h.has("duelo_0"):return "Revisá tu equipo en el banco de la cámara seca de la forja."
	return ciudad.estado.objetivo()
func destino() -> Dictionary:
	if ciudad.en_habitacion(ciudad.jugador.global_position):return {}
	var h: Dictionary=ciudad.estado.origen.hitos
	var p:=Vector3.ZERO;var nombre:=""
	if ciudad.estado.origen.paso=="armamento":
		if h.has("encargo_forja") and not h.has("duelo_0"):
			if not h.has("ayuda_taller"):
				var adentro: bool=ciudad.en_camara_seca(ciudad.jugador.global_position)
				p=ajustes.caja if adentro else Vector3(-45,0,39)
				nombre="Caja de herramientas" if adentro else "Forja"
			elif not h.has("equipo_preparado"):
				p=ajustes.banco if ciudad.en_camara_seca(ciudad.jugador.global_position) else Vector3(-45,0,39);nombre="Banco de preparación"
	return {} if nombre.is_empty() else {"posicion":Vector2(p.x,p.z),"nombre":nombre}
func actualizar() -> void:
	if not is_instance_valid(caja):return
	var h: Dictionary=ciudad.estado.origen.hitos
	caja.get_node("Interactuable").disponible=ciudad.estado.origen.paso=="armamento" and h.has("encargo_forja") and not h.has("ayuda_taller")
	caja.get_node("Rotulo").visible=caja.get_node("Interactuable").disponible
	banco.get_node("Interactuable").disponible=ciudad.estado.origen.paso=="armamento" and h.has("ayuda_taller") and not h.has("equipo_preparado")
	banco.get_node("Rotulo").visible=banco.get_node("Interactuable").disponible
	for objeto: Node3D in [caja,banco]:
		objeto.get_node("GloboDeDialogo").visible=objeto.get_node("Interactuable").disponible
	var tras_prueba: bool=ciudad.estado.origen.paso=="segunda_vision"
	if tras_prueba:vecino.position=Vector3(42,0,22)
	vecino.indicar_dialogo(&"resultado_de_la_prueba" if tras_prueba else &"saludo")
	trabajador.indicar_dialogo(&"herramientas" if h.has("encargo_forja") and not h.has("ayuda_taller") else &"")
	guardia.indicar_dialogo(&"saludo" if ciudad.estado.origen.paso=="armamento" else &"")
func a_diccionario() -> Dictionary:return {"version":1,"motivacion":motivacion,"tramo":tramo}
func desde_diccionario(datos: Dictionary) -> void:
	if datos.get("version")!=1 or not datos.get("motivacion") is String:return
	if datos.motivacion!="" and not datos.motivacion in MOTIVACIONES:return
	motivacion=datos.motivacion;tramo=clampi(int(datos.get("tramo",0)),0,ajustes.ruta_veterano.size());actualizar()
	if _exterior():ciudad.duelos[2].position=ajustes.ruta_veterano[maxi(0,tramo-1)];ciudad.duelos[2].velocidad_narrativa=Vector3.ZERO
func _exit_tree() -> void:
	if ocupado and is_instance_valid(Interfaz):Interfaz.dialogo.cerrar();Interfaz.en_secuencia=false
