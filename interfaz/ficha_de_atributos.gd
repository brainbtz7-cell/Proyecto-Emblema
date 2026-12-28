extends RefCounted
## La Ficha de Tab y la inspección de combate comparten la descripción de cada atributo.

static func preparar(jugador: Node, arbol: SceneTree) -> RefCounted:
	var reglas: ReglasDeCombate=load("res://nucleo/combate/reglas_especialista.tres")
	var datos:=reglas.leer()
	jugador.configurar_duelo(datos)
	datos.player["bonos_companero"]=CancionesDelBardo.bonos_en(arbol)
	return MotorDeCombate.Combatiente.new(datos.player,reglas)

static func descripcion(id: String, actor: RefCounted) -> String:
	var texto: String = {
		"fuerza":"Atributo físico que usan los estilos de Fuerza en el ataque.",
		"agilidad":"Determina la Iniciativa y sirve como atributo ofensivo de los estilos ágiles.",
		"arcana":"Atributo de los estilos que canalizan ataques mágicos.",
		"resonancia":"Puede ser el atributo ofensivo de un estilo que use Resonancia.",
		"elocuencia":"Se reserva para interacciones de diálogo. Este estilo no la usa para atacar.",
		"ataque":"Se suma a la tirada de acierto contra la Defensa del objetivo.",
		"defensa":"Dificulta que te acierten. Incluye entrenamiento, equipo y efectos activos.",
		"iniciativa":"Determina quién actúa primero al comenzar el combate.",
		"vida":"PV actuales y máximos. Si los actuales llegan a cero, caés derrotado.",
	}.get(id,"Valor que el origen y el equipo aportan a la ficha.")
	if id==str(actor.datos.get("offensiveAttribute","")):
		var estilo:=str(actor.datos.get("variant",""))
		texto+=(" Atributo principal de %s: aumenta acierto y bonificación de daño."%estilo) if not estilo.is_empty() else " Aumenta el acierto y la bonificación de daño de este combatiente."
	return texto

static func filas(actor: RefCounted) -> Array[Dictionary]:
	var resultado: Array[Dictionary]=[]
	for id: String in actor.datos.attributes:
		resultado.append({"id":id,"titulo":id.capitalize(),"valor":str(actor.atributo(id))})
	resultado.append({"id":"ataque","titulo":"Ataque","valor":str(actor.ataque())})
	resultado.append({"id":"defensa","titulo":"Defensa","valor":str(actor.defensa())})
	resultado.append({"id":"iniciativa","titulo":"Iniciativa","valor":str(actor.iniciativa())})
	resultado.append({"id":"vida","titulo":"Vida","valor":"%d / %d"%[actor.pv,actor.datos.hpMax]})
	return resultado
