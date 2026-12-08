class_name CombateAsesino
extends RefCounted
## Estado del encuentro: Camuflaje no se guarda ni modifica el sigilo de exploración.
var kit: KitAsesino=preload("res://nucleo/combate/kit_asesino_prueba.tres")
var camuflado:=false
var proteccion:=false

static func corresponde(actor) -> bool:return actor.datos.get("class","")=="Pícaro" and actor.datos.get("variant","")=="Asesino"
func pasiva(actor,id: String) -> bool:
	for p: Dictionary in actor.datos.get("passives",[]):
		if p.get("id")==id:return true
	return false
func iniciar_turno(actor) -> void:
	camuflado=false
	consumir_proteccion(actor)
func proteger(actor) -> void:
	if proteccion:return
	proteccion=true
	actor.ventaja_defensa+=1
func consumir_proteccion(actor) -> void:
	if proteccion:actor.ventaja_defensa-=1
	proteccion=false
func activar(actor) -> void:
	camuflado=true
	proteger(actor)
func precision(actor) -> int:return kit.precision_camuflaje_n2 if camuflado and int(actor.datos.level)>=2 else 0
func bonus(actor) -> float:
	if not camuflado:return 0
	return (kit.bonus_camuflaje_n4 if int(actor.datos.level)>=4 else kit.bonus_camuflaje)+(kit.bonus_paciencia if pasiva(actor,"paciencia_letal") else 0)
func factor(actor,rival,id: String) -> float:
	var resultado:=float(kit.factores.get(id,1.0))+bonus(actor)
	if id=="punalada_oportuna" and (camuflado or rival.veneno_restante>0 or rival.sangrado_restante>0 or rival.ceguera_siguiente):resultado+=kit.bonus_oportuna
	if id=="eviscerar" and (rival.veneno_restante>0 or rival.sangrado_restante>0):resultado+=kit.bonus_eviscerar
	return resultado
func aplicar_estado(actor,rival,id: String) -> bool:
	if id in rival.datos.get("inmunidades",[]):return false
	match id:
		"veneno":rival.veneno_restante=kit.duracion_veneno;rival.veneno_dano=kit.veneno
		"sangrado":
			rival.sangrado_restante=kit.duracion_sangrado
			rival.sangrado_dano=kit.sangrado_profundo if pasiva(actor,"heridas_profundas") else kit.sangrado
		"ceguera":rival.ceguera_siguiente=true
	return true
func despues_ataque(actor,rival,impacto: bool,id: String) -> Array[String]:
	var salia_de_camuflaje:=camuflado
	camuflado=false # Se gasta al intentar, también si falló.
	var estados: Array[String]=[]
	if id=="paso_humo":proteger(actor)
	if not impacto:return estados
	var pedidos: Array[String]=[]
	match id:
		"filo_envenenado":pedidos.append("veneno")
		"corte_arterial":pedidos.append("sangrado")
		"polvo_cegador":pedidos.append("ceguera")
		"doble_incision":
			pedidos.append("sangrado")
			if salia_de_camuflaje:pedidos.append("veneno")
		"humo_asfixiante":pedidos.append_array(["veneno","ceguera"])
	if salia_de_camuflaje and pasiva(actor,"heridas_profundas") and not "sangrado" in pedidos:pedidos.append("sangrado")
	for estado: String in pedidos:
		if aplicar_estado(actor,rival,estado):estados.append(estado.capitalize())
		else:estados.append("Inmune a "+estado)
	return estados
func resumen() -> String:
	return ("Camuflaje listo · Elegí ataque este turno" if camuflado else "Camuflaje sin preparar")+(" · Ventaja defensiva" if proteccion else "")
