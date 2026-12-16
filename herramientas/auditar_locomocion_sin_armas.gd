extends SceneTree
## Muestreo acotado de poses, sin dibujar, importar ni abrir una partida.
func _initialize() -> void:correr.call_deferred()
func correr() -> void:
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var figura: FiguraPortavozMeshy = load("res://jugador/modelos/portavoz_meshy.tscn").instantiate()
	mundo.add_child(figura)
	figura.set_process(false)
	var dt := 1.0/60.0
	var anteriores: Dictionary = {}
	var resultados := {}
	var etapas := [{"id":"reposo","v":0.0,"c":0.0,"n":60},{"id":"marcha","v":5.5,"c":0.0,"n":90},{"id":"carrera","v":7.81,"c":1.0,"n":90},{"id":"umbral_carrera","v":6.0,"c":.21,"n":24},{"id":"freno","v":0.0,"c":0.0,"n":60},{"id":"ruido_reposo","v":.13,"c":0.0,"n":24}]
	for etapa: Dictionary in etapas:
		var maximo_giro := 0.0
		var maximo_humero := 0.0
		var maximo_muneca := 0.0
		var cambios := 0
		var previo_clip := figura._clip
		for i in int(etapa.n):
			var c: float = etapa.c
			if etapa.id=="umbral_carrera":c = .21 if i%2==0 else .19
			var v: float = etapa.v
			if etapa.id=="ruido_reposo":v = .13 if i%2==0 else .11
			figura.animar(dt,Vector3(0,0,-v),5.5,true,Vector3.ZERO,c)
			figura._process(dt)
			if figura._clip!=previo_clip:cambios += 1
			previo_clip = figura._clip
			for sufijo: String in ["Derecho","Izquierdo"]:
				var h := figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("Brazo"+sufijo)).origin
				var e := figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("Antebrazo"+sufijo)).origin
				maximo_humero = maxf(maximo_humero,rad_to_deg((figura.esqueleto.global_basis*(e-h)).angle_to(Vector3.DOWN)))
				for prefijo: String in ["Clavicula","Brazo","Antebrazo","Mano"]:
					var nombre := prefijo+sufijo
					var indice := figura.esqueleto.find_bone(nombre)
					var giro := figura.esqueleto.get_bone_pose_rotation(indice)
					if anteriores.has(nombre):maximo_giro = maxf(maximo_giro,rad_to_deg(giro.angle_to(anteriores[nombre])))
					anteriores[nombre] = giro
					if prefijo=="Mano":maximo_muneca = maxf(maximo_muneca,rad_to_deg(giro.angle_to(figura.esqueleto.get_bone_rest(indice).basis.get_rotation_quaternion())))
		resultados[etapa.id] = {"cambios_clip":cambios,"giro_max_por_cuadro_grados":maximo_giro,"max_humero_desde_abajo_grados":maximo_humero,"muneca_desde_enlace_grados":maximo_muneca,"clip_final":figura._clip}
	print("AUDITORIA_LOCOMOCION: ",JSON.stringify(resultados))
	mundo.queue_free()
	await process_frame
	await process_frame
	quit()
