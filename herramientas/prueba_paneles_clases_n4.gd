extends SceneTree
## Usa los controles reales con un actor mínimo; no carga escenas de aventura ni modelos.
class JugadorDeEnsayo extends Node3D:
	var estilo_de_pelea: EstiloDelGuerrero
	var nivel_de_prueba := 4
const REGLAS := preload("res://nucleo/combate/reglas_especialista.tres")
var comprobaciones := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	comprobaciones+=1
	if not valor:fallos+=1
	print("PANELES_N4: ",texto," = ",valor)
func buscar(nodo: Node,texto: String) -> Button:
	for hijo in nodo.get_children():
		if hijo is Button and hijo.text==texto:return hijo
		var encontrado:=buscar(hijo,texto)
		if encontrado!=null:return encontrado
	return null
func correr() -> void:
	root.get_node("Guardado").automatico=false
	var interfaz:=root.get_node("Interfaz")
	var actor:=JugadorDeEnsayo.new()
	actor.estilo_de_pelea=EstiloDelPicaro.new()
	root.add_child(actor)
	var panel: PanelHabilidadesMuro=load("res://interfaz/panel_habilidades_muro.gd").new()
	root.add_child(panel)
	panel.aprendida.connect(func() -> void:panel.actualizar(actor))
	panel.actualizar(actor)
	var boton:=buscar(panel,"Contrarréplica")
	verificar(boton!=null and not boton.disabled and boton.tooltip_text.contains("Parry"),"Duelista muestra alternativas y ayudas en el panel real")
	boton.pressed.emit()
	verificar(actor.estilo_de_pelea.elecciones.is_empty() and panel._confirmacion.visible,"seleccionar requiere confirmar")
	panel._cancelar()
	verificar(actor.estilo_de_pelea.elecciones.is_empty(),"cancelar no aprende ni gasta elección")
	buscar(panel,"Contrarréplica").pressed.emit();panel._confirmar()
	verificar(actor.estilo_de_pelea.elecciones.get("2","")=="contrarreplica" and buscar(panel,"Estocada precisa").disabled,"confirmar equipa una técnica y bloquea alternativas")
	buscar(panel,"Ojo entrenado").pressed.emit();panel._confirmar()
	buscar(panel,"Corte de precisión").pressed.emit();panel._confirmar()
	verificar(actor.estilo_de_pelea.pasiva=="ojo_entrenado" and actor.estilo_de_pelea.elecciones["4"]=="corte_precision","pasiva N3 y técnica N4 usan los controles compartidos")
	var datos:=REGLAS.leer();actor.estilo_de_pelea.aplicar_al_duelo(datos,4)
	var combate: Control=interfaz.combate
	combate.motor=MotorDeCombate.new(REGLAS,datos)
	combate._actualizar()
	verificar(combate._habilidades[0].text=="Parry" and combate._habilidades[1].text=="Contrarréplica","HUD conserva las técnicas sin agregar su requisito al nombre")
	combate.motor.fase=MotorDeCombate.Fase.JUGADOR
	combate._preparar(2)
	verificar(combate._aviso_accion.visible and "Parry" in combate._aviso_accion.text,"el requisito aparece al intentar Contrarréplica")
	verificar(combate._habilidades[2].text=="Corte de precisión" and combate._habilidades[2].tooltip_text.contains("Probabilidad de acierto"),"técnica N4 muestra nombre y porcentaje real")
	verificar(combate._postura.text.contains("Lecturas") and combate._guardia_duelo.visible,"Lecturas y Guardia siguen fuera de casillas")
	actor.estilo_de_pelea=EstiloDelGuerrero.new()
	panel.actualizar(actor)
	verificar(buscar(panel,"Compás del Cazador")!=null and buscar(panel,"Martillo de la Manada")==null,"Guerrero ofrece solo sus técnicas de estilo")
	buscar(panel,"Compás del Cazador").pressed.emit();panel._confirmar()
	buscar(panel,"Fuerza").pressed.emit();panel._confirmar()
	verificar(actor.estilo_de_pelea.tecnica_n4()=="compas_cazador" and actor.estilo_de_pelea.atributo_n4()=="fuerza","Guerrero confirma técnica y atributo en Habilidades")
	verificar(buscar(panel,"Fijar al Rival").disabled and buscar(panel,"Agilidad").disabled,"no reemplaza elecciones confirmadas")
	actor.estilo_de_pelea.equipar_postura("buey",4)
	datos=REGLAS.leer();actor.estilo_de_pelea.aplicar_al_duelo(datos,4)
	datos.enemy.attributes.agilidad=1
	combate.motor=MotorDeCombate.new(REGLAS,datos)
	combate._actualizar()
	verificar(combate._postura.text.contains("Buey") and combate._guardia_duelo.text.contains("Escorpión"),"HUD muestra Buey y cambio gratuito al otro modo")
	combate._cambiar_guardia_duelo()
	verificar(combate.motor.jugador.postura_actual=="escorpion" and combate._guardia_duelo.disabled,"control real cambia postura una vez sin modelos")
	actor.nivel_de_prueba=3;panel.actualizar(actor)
	verificar(buscar(panel,"Compás del Cazador").disabled,"panel bloquea N4 antes del nivel")
	actor.estilo_de_pelea=EstiloDelGuerrero.new("barbaro");actor.nivel_de_prueba=4;panel.actualizar(actor)
	verificar(buscar(panel,"Martillo de la Manada")!=null and buscar(panel,"Compás del Cazador")==null,"Bárbaro recibe abanico propio")
	panel.free();actor.free()
	print("PANELES_N4_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
