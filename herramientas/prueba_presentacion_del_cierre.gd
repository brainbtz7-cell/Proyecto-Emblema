extends SceneTree
## Presentador real, receptores mínimos y sin animación/renderizado de modelos.
class GestosMinimos extends GestosDeCombate:
	var trazas: Array[String]=[]
	var pv_visibles: Array[String]=[]
	var panel: Control
	func golpear(_actor: Node3D,_blanco: Node3D,_dano: int,_defendido: bool,_impacto: Callable,_fuerza := 1.0) -> void:trazas.append("directos")
	func dano_pasivo(_blanco: Node3D,_dano: int,_nombre: String,tipo: String) -> void:
		trazas.append(tipo)
		pv_visibles.append(panel._pv_rival.text)
const REGLAS := preload("res://nucleo/combate/reglas_especialista.tres")
var comprobaciones := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	comprobaciones+=1
	if not valor:fallos+=1
	print("CIERRE_UI: ",texto," = ",valor)
func correr() -> void:
	root.get_node("Guardado").automatico=false
	var datos:=REGLAS.leer()
	EstiloDelGuerrero.new().aplicar_al_duelo(datos,3)
	datos.rules.ajustar_ritmo=false
	datos.player.attributes.agilidad=20;datos.enemy.attributes.agilidad=1
	datos.enemy.hpMax=1000;datos.enemy.hpInitial=1000
	var m:=MotorDeCombate.new(REGLAS,datos,func(_caras: int) -> int:return 1)
	m.rival.sangrado_restante=1;m.rival.sangrado_dano=1
	m.rival.veneno_restante=1;m.rival.veneno_dano=2
	m.atacar();m.avanzar();m.responder()
	var panel: Control=root.get_node("Interfaz").combate
	panel.motor=m
	verificar(panel._hay_pasivos(0) and not panel._hay_pasivos(m.historial.size()),"presentador detecta dónde están los pasivos")
	var propio:=Node3D.new();var rival:=Node3D.new()
	root.add_child(propio);root.add_child(rival)
	panel.arena.modelo_propio=propio;panel.arena.modelo_rival=rival
	var originales: GestosDeCombate=panel._gestos
	var gestos:=GestosMinimos.new();gestos.panel=panel;root.add_child(gestos)
	panel._gestos=gestos
	await panel._mostrar_eventos_muro(0)
	verificar(gestos.trazas==["directos","directos","sangrado","veneno"],"dos acciones directas y luego dos estados, sin nuevos ataques")
	verificar(gestos.pv_visibles.size()==2 and gestos.pv_visibles[0].contains("999 / 1000") and gestos.pv_visibles[1].contains("997 / 1000"),"PV y texto avanzan por cada efecto en orden")
	verificar(panel._resultado.text.contains("Veneno") and panel._pv_rival.text.contains("997 / 1000"),"HUD termina en el resultado real del cierre")
	panel._gestos=originales
	panel.arena.modelo_propio=null;panel.arena.modelo_rival=null
	gestos.free();propio.free();rival.free()
	var retorno: Control=load("res://herramientas/dobles/retorno_de_combate.gd").new();root.add_child(retorno)
	retorno.motor=m;retorno.motor.fase=MotorDeCombate.Fase.VICTORIA
	retorno._ficha=PopupPanel.new();retorno.add_child(retorno._ficha)
	retorno.pausa_de_victoria=.01
	retorno._programar_retorno()
	retorno._ocupado=true
	await create_timer(.04).timeout
	verificar(retorno.cierres==0,"victoria espera también si la presentación empieza después de la señal")
	retorno._ocupado=false
	await process_frame;await process_frame
	verificar(retorno.cierres==1,"retorno automático se realiza una vez al terminar los efectos")
	retorno.free()
	print("CIERRE_UI_FINAL: ",comprobaciones," comprobaciones; ",fallos," fallos")
	quit(1 if fallos>0 else 0)
