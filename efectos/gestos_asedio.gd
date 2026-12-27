class_name GestosAsedio
extends Node
## Efectos originales de prueba; no cambian cuerpos, cámara ni reglas del combate.
var aura_visual: MeshInstance3D

func actualizar_aura(modelo: Node3D, activa: bool, cargas: int) -> void:
	if not is_instance_valid(modelo):return
	if not is_instance_valid(aura_visual) or aura_visual.get_parent()!=modelo:
		aura_visual=MeshInstance3D.new()
		aura_visual.name="AuraDeAsedio"
		var aro:=TorusMesh.new()
		aro.inner_radius=.55
		aro.outer_radius=.59
		aro.rings=32
		aro.ring_segments=8
		aura_visual.mesh=aro
		aura_visual.material_override=_material(Color(.35,.78,.95,.5))
		modelo.add_child(aura_visual)
		aura_visual.position.y=.04
	aura_visual.visible=activa
	aura_visual.scale=Vector3.ONE*(1+.08*cargas)

func lanzar(escenario: Node3D, propio: Node3D, rival: Node3D, golpe: Dictionary, gestos: GestosDeCombate, cetro: ArmaDelGuerrero = null) -> void:
	var tipo:=str(golpe.get("tipo","magico"))
	if tipo=="proteccion":
		await pulso(escenario,propio.global_position+Vector3.UP*.7,Color("81b4db"))
		return
	if tipo=="curacion":
		await pulso(escenario,propio.global_position+Vector3.UP*.8,Color("8bd7ac"))
		return
	if tipo=="aura":
		await pulso(escenario,rival.global_position+Vector3.UP*.2,Color("72bede"))
		await gestos.impacto_del_arma(propio,rival,int(golpe.dano))
		return
	if is_instance_valid(cetro) and propio.has_method("animar_accion_equipo"):propio.animar_accion_equipo(cetro.id,.55)
	var orbe:=MeshInstance3D.new()
	if is_instance_valid(cetro):
		cetro.colocar(ArmaDelGuerrero.Postura.INSIGNIA,.12)
		await get_tree().create_timer(.12).timeout
	var esfera:=SphereMesh.new()
	esfera.radius=.12
	esfera.height=.24
	orbe.mesh=esfera
	orbe.material_override=_material(Color("a5dce6"))
	escenario.add_child(orbe)
	orbe.global_position=cetro.get_node("SalidaMagica").global_position if is_instance_valid(cetro) else propio.global_position+Vector3.UP*1.1
	var viaje:=create_tween()
	viaje.tween_property(orbe,"global_position",rival.global_position+Vector3.UP*.7,.28)
	await viaje.finished
	orbe.queue_free()
	if is_instance_valid(cetro):cetro.colocar(cetro.reposo(),.12)
	if tipo=="sello":
		await pulso(escenario,rival.global_position+Vector3.UP*.7,Color("c396d4"))
		return
	await gestos.impacto_del_arma(propio,rival,int(golpe.dano))

func pulso(escenario: Node3D, punto: Vector3, color: Color) -> void:
	var efecto:=MeshInstance3D.new()
	var esfera:=SphereMesh.new()
	esfera.radius=.3
	esfera.height=.6
	efecto.mesh=esfera
	efecto.material_override=_material(Color(color,.35))
	escenario.add_child(efecto)
	efecto.global_position=punto
	var animacion:=create_tween()
	animacion.tween_property(efecto,"scale",Vector3.ONE*2,.22)
	await animacion.finished
	efecto.queue_free()

func _material(color: Color) -> StandardMaterial3D:
	var material:=StandardMaterial3D.new()
	material.albedo_color=color
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	return material
