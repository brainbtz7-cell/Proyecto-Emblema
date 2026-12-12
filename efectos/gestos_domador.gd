class_name GestosDomador
extends Node
## Latigazo visual; las tiradas y los daños ya fueron resueltos por el motor.
func atacar(arma: ArmaDelGuerrero,actor: Node3D,rival: Node3D,dano: int,gestos: GestosDeCombate) -> void:
	arma.colocar(ArmaDelGuerrero.Postura.CARGA,.16)
	await get_tree().create_timer(.16).timeout
	arma.colocar(ArmaDelGuerrero.Postura.ESTOCADA,.12)
	if is_instance_valid(arma.latigo):
		var salida := create_tween()
		salida.tween_property(arma.latigo,"tension",1.0,.12)
		await salida.finished
	gestos.impacto_del_arma(actor,rival,dano)
	await get_tree().create_timer(.12).timeout
	arma.colocar(arma.reposo(),.22)
	if is_instance_valid(arma.latigo):
		var regreso := create_tween()
		regreso.tween_property(arma.latigo,"tension",0.0,.22)
		await regreso.finished

func acosar(actor: Node3D,rival: Node3D,dano: int,gestos: GestosDeCombate) -> void:
	# Señal abstracta hasta definir la especie; no crea otra unidad de combate.
	await gestos.alistar(rival,0,"Acoso",Color("dfba71"))
	gestos.impacto_del_arma(actor,rival,dano)
	await get_tree().create_timer(.16).timeout
