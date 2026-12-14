extends SceneTree
## Controles reales y geometría mínima sin aventura, GLB, renderizado ni capturas.
class ActorMinimo extends Node3D:
	var estilo_de_pelea: EstiloDelExplorador
	var nivel_de_prueba := 3
class ImpactoMinimo extends GestosDeCombate:
	var impactos := 0
	var dano_recibido := 0
	func impacto_del_arma(_actor: Node3D,_rival: Node3D,dano: int) -> void:
		impactos+=1
		dano_recibido=dano
const REGLAS := preload("res://nucleo/combate/reglas_especialista.tres")
var comprobaciones := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	comprobaciones+=1
	if not valor:fallos+=1
	print("CAZADOR_UI: ",texto," = ",valor)
func textos(nodo: Node) -> String:
	var resultado:=""
	for hijo in nodo.get_children():
		if hijo is Label:resultado+=hijo.text+"\n"
		resultado+=textos(hijo)
	return resultado
func correr() -> void:
	var guardado:=root.get_node("Guardado")
	guardado.automatico=false
	var interfaz:=root.get_node("Interfaz")
	var menu: Control=load("res://interfaz/menu_principal.tscn").instantiate()
	root.add_child(menu)
	await menu._abrir_menu()
	menu._pedir_partida_nueva()
	var seleccion: SeleccionDeClase=menu._seleccion
	seleccion.clases.select(3);seleccion.clases.item_selected.emit(3)
	verificar(seleccion.clase_elegida()=="Explorador" and seleccion.subclases.item_count==2,"Explorador ofrece las dos variantes en el menú real")
	var indice:=-1
	for i in seleccion.subclases.item_count:
		if seleccion.subclases.get_item_metadata(i)=="cazador":indice=i
	verificar(indice>=0,"Cazador visible entre las opciones")
	seleccion.subclases.select(indice);seleccion.subclases.item_selected.emit(indice)
	verificar(seleccion.descripcion.text.contains("Arco") and seleccion.descripcion.text.contains("cacerías"),"selector explica arma y progreso")
	menu._aplicar_clase_nueva()
	var e: EstiloDelExplorador=CatalogoDeClases.crear(guardado.clase_inicial,guardado.subclase_inicial)
	verificar(e.estilo=="cazador" and e.arma=="bow","selección prepara la variante usada al crear la aventura")
	var variantes:=0
	for clase: String in CatalogoDeClases.CLASES:variantes+=CatalogoDeClases.CLASES[clase].size()
	verificar(variantes==8 and not CatalogoDeClases.valida("Mago","bombardero"),"ocho variantes jugables, sin Mago ficticio")
	menu.free()
	var actor:=ActorMinimo.new();actor.estilo_de_pelea=e
	actor.add_to_group("protagonista");root.add_child(actor)
	var panel: PanelHabilidadesMuro=load("res://interfaz/panel_habilidades_muro.gd").new()
	root.add_child(panel);panel.actualizar(actor)
	verificar(textos(panel).contains("Flecha perforante · Cacería") and not textos(panel).contains("Vínculo") and not textos(panel).contains("requieren Rastreado"),"inventario muestra premios pendientes propios del Cazador")
	var datos:=REGLAS.leer();e.aplicar_al_duelo(datos,3);datos.enemy.attributes.agilidad=1
	var combate: Control=interfaz.combate
	combate.motor=MotorDeCombate.new(REGLAS,datos);combate._actualizar()
	verificar(combate._habilidades[0].text=="Disparo de Acecho" and not combate._habilidades[1].visible,"HUD inicial ofrece solo la insignia aprendida")
	verificar(combate._habilidades[0].tooltip_text.contains("Probabilidad de acierto") and not combate._guardia_duelo.visible,"ayuda con porcentaje real, sin Guardias de otras clases")
	for ficha: Resource in e.kit.definiciones_de_caceria:
		e.cacerias.avistar(str(ficha.especie));e.cacerias.registrar_victoria(str(ficha.especie),3,str(ficha.clave))
	panel.actualizar(actor)
	verificar(textos(panel).contains("Pulso del cazador · Pasiva aprendida") and textos(panel).contains("Flecha perforante · Aprendida y equipada"),"inventario distingue pasiva y técnicas aprendidas")
	datos=REGLAS.leer();e.aplicar_al_duelo(datos,3);datos.enemy.attributes.agilidad=1
	combate.motor=MotorDeCombate.new(REGLAS,datos);combate._actualizar()
	verificar(combate._habilidades[1].text=="Flecha perforante" and combate._habilidades[2].text=="Disparo de repliegue" and combate._habilidades[3].text=="Flecha desgarradora","las tres flechas conservan nombres y casillas")
	verificar(not combate._habilidades[1].disabled and not combate._habilidades[2].disabled and not combate._habilidades[3].disabled,"no exige En la mira para usar técnicas aprendidas")
	var pausa: Control=interfaz._pausa
	pausa.show();pausa.mostrar_pagina(pausa.DIARIO)
	var diario:=textos(pausa._lista)
	verificar(diario.contains("Completadas") and diario.contains("Pulso del cazador") and diario.contains("Flecha desgarradora"),"Diario real muestra las cuatro recompensas de esta variante")
	pausa.hide()
	var hud: PanelContainer=interfaz.get_node("CompaneroDelDomadorHUD")
	interfaz._explorando=true;interfaz._en_menu_principal=false
	hud._process(0)
	verificar(hud.visible and hud.texto.text.contains("Cazador") and not hud.texto.text.contains("Compañero"),"HUD de exploración no inventa compañero del Cazador")
	panel.free();actor.free()
	# Brazos mínimos con sus puntos de mano; el modelo aprobado y sus mallas no se cargan.
	var torso:=Node3D.new();root.add_child(torso)
	var derecha:=Node3D.new();var izquierda:=Node3D.new()
	derecha.position=Vector3(.28,.5,0);izquierda.position=Vector3(-.28,.5,0)
	torso.add_child(derecha);torso.add_child(izquierda)
	var mano_r:=Node3D.new();var mano_l:=Node3D.new()
	mano_r.position=Vector3(0,-.4,0);mano_l.position=Vector3(0,-.4,0)
	derecha.add_child(mano_r);izquierda.add_child(mano_l)
	var arma:=ArmaDelGuerrero.new();arma.id="bow";arma.derecha=derecha;arma.izquierda=izquierda
	arma._mano_derecha=mano_r.position;arma._mano_izquierda=mano_l.position
	torso.add_child(arma);arma._construir();arma.colocar(arma.reposo())
	verificar(arma.arco!=null and arma.get_node_or_null("Asta")==null and not arma.pesada(),"construye arco propio, sin lanza o maza de respaldo")
	verificar(arma.global_position.distance_to(mano_l.global_position)<.001,"empuñadura del arco coincide con la mano izquierda")
	arma.colocar(ArmaDelGuerrero.Postura.CARGA);arma.arco.tension=1.0;arma.arco.actualizar()
	var flecha: Node3D=arma.arco.get_node("FlechaPreparada")
	verificar(flecha.visible and flecha.global_position.distance_to(mano_r.global_position)<.001,"al tensar, flecha y cuerda coinciden con la mano derecha")
	verificar(absf(arma.punto_derecho.x-arma.punto_izquierdo.x)<.001 and arma.punto_derecho.z>arma.punto_izquierdo.z,"agarres de tiro alineados en el eje de disparo")
	arma.arco.tension=0.0;arma.colocar(arma.reposo());arma.arco.actualizar()
	verificar(not flecha.visible,"la flecha preparada se oculta al soltar y volver a reposo")
	var blanco:=Node3D.new();root.add_child(blanco);blanco.position=Vector3(2,0,-2)
	var animador: Node=load("res://efectos/gestos_cazador.gd").new();root.add_child(animador)
	var impactos:=ImpactoMinimo.new();root.add_child(impactos)
	await animador.disparar(arma,torso,blanco,9,impactos)
	await process_frame
	verificar(impactos.impactos==1 and impactos.dano_recibido==9,"secuencia breve emite un único impacto visual con el daño ya resuelto")
	verificar(root.find_children("FlechaEnVuelo","Node3D",true,false).is_empty() and arma.arco.tension==0,"retira el proyectil y destensa el arco al terminar")
	animador.free();impactos.free();blanco.free()
	torso.free()
	print("CAZADOR_UI_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
