extends SceneTree
## Contrasta las muestras rápidas contra la nube completa anterior, sobre el mismo rig.
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func correr() -> void:
	Sonido.silencio=true
	root.get_node("Guardado").automatico=false
	var mundo:=Node3D.new()
	root.add_child(mundo)
	current_scene=mundo
	for especie: String in ["uscita","escarion"]:
		var figura: Node3D=load("res://fauna/modelos/aprobados/"+especie+".tscn").instantiate()
		mundo.add_child(figura)
		figura.set_process(false)
		var referencia:=preload("res://fauna/apoyo_patas_meshy.gd").new()
		referencia.preparar(figura.visual,figura.esqueleto,figura.plantas,figura.altura_region_apoyo,false)
		var error_maximo:=0.0
		var penetracion:=INF
		for v: float in [0.0,1.4,4.0]:
			figura.animar_movimiento(.025,Vector3(0,0,-v),1.5,true)
			for i in 80:
				figura._process(.025)
				var denso: Vector3=referencia.punto_mas_bajo()
				var rapido: Vector3=figura.apoyo.punto_mas_bajo()
				error_maximo=maxf(error_maximo,absf(denso.y-rapido.y))
				penetracion=minf(penetracion,denso.y)
			if especie=="uscita" and v==0:
				var maximo_pata:=-INF
				for pata in 4:
					var parcial:=preload("res://fauna/apoyo_patas_meshy.gd").new()
					for g: Dictionary in referencia.grupos:
						var copia_grupo:=g.duplicate()
						copia_grupo.puntos=g.puntos.filter(func(p: Dictionary) -> bool:return p.planta==pata)
						parcial.grupos.append(copia_grupo)
					maximo_pata=maxf(maximo_pata,parcial.punto_mas_bajo().y)
				if maximo_pata>.012:fallos+=1
				print("REPOSO_CUATRO_APOYOS uscita maximo_m=",maximo_pata," correcto=",maximo_pata<.012)
		var correcto:=error_maximo<.003 and penetracion>-.003
		if not correcto:fallos+=1
		print("APOYO_REDUCIDO ",especie," error_max_m=",error_maximo," suelo_min_m=",penetracion," correcto=",correcto)
		var copia: Node3D=load("res://fauna/modelos/aprobados/"+especie+".tscn").instantiate()
		mundo.add_child(copia)
		var compartida:=is_same(copia.apoyo.grupos[0].puntos,figura.apoyo.grupos[0].puntos)
		if not compartida:fallos+=1
		print("APOYO_CACHE ",especie," reutiliza_datos_sin_compartir_esqueleto=",compartida and copia.esqueleto!=figura.esqueleto)
		var camara:=Camera3D.new()
		mundo.add_child(camara)
		camara.position=Vector3(0,0,200)
		camara.current=true
		figura.restaurar_pose()
		figura._desfase_visual=.5
		var tiempo: float=figura._tiempo
		for i in 12:figura._process(1.0/60)
		var espera: bool=is_equal_approx(figura._tiempo,tiempo)
		camara.position=Vector3(0,1,3)
		figura._process(1.0/60)
		var recupera: bool=absf(figura._tiempo-tiempo-13.0/60)<.001
		if not espera or not recupera:fallos+=1
		print("RITMO_DISTANCIA ",especie," espera_lejos=",espera," recupera_tiempo_al_acercarse=",recupera)
		camara.queue_free()
		copia.queue_free()
		figura.queue_free()
		await process_frame
	for especie: String in ["krabchio","desgarracarnes"]:
		var figura: Node3D=load("res://fauna/modelos/aprobados/"+especie+".tscn").instantiate()
		mundo.add_child(figura)
		figura.set_process(false)
		figura.animar_movimiento(.016,Vector3.FORWARD,1.5,true)
		figura._process(.016)
		var correcto: bool=figura._fase>0.0
		for i in figura.esqueleto.get_bone_count():correcto=correcto and figura.esqueleto.get_bone_global_pose(i).origin.is_finite()
		if not correcto:fallos+=1
		print("OTRA_FAUNA ",especie," marcha_y_articulaciones_validas=",correcto)
		figura.queue_free()
		await process_frame
	mundo.queue_free()
	await process_frame
	print("APOYO_REDUCIDO_FINAL: ",fallos==0)
	quit(fallos)
