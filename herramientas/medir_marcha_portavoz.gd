extends SceneTree
func _initialize() -> void:correr.call_deferred()
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	var mundo:=Node3D.new();root.add_child(mundo);current_scene=mundo
	var figura: FiguraPortavozMeshy=load("res://jugador/modelos/portavoz_meshy.tscn").instantiate();mundo.add_child(figura);figura.set_process(false)
	for clip: StringName in [figura.perfil.caminar,figura.perfil.correr]:
		var a:=figura.animador.get_animation(clip)
		figura.animador.play(clip,0);figura.animador.advance(0)
		var registros: Array[Dictionary]=[]
		for n in 121:
			var t:=a.length*float(n)/120;figura.animador.seek(t,true)
			var p:={"t":t}
			for lado: String in ["Derecho","Izquierdo"]:
				p[lado]=figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(figura._huesos["Pie"+lado]).origin)
			registros.append(p)
		for lado: String in ["Derecho","Izquierdo"]:
			var minimo:=INF
			for p: Dictionary in registros:minimo=minf(minimo,p[lado].y)
			var velocidades: Array[float]=[]
			for n in range(1,registros.size()-1):
				var p: Vector3=registros[n][lado];var previo: Vector3=registros[n-1][lado];var posterior: Vector3=registros[n+1][lado]
				if p.y>minimo+.08:continue
				var v:=(posterior-previo)/float(registros[n+1].t-registros[n-1].t)
				if v.z>.1:velocidades.append(v.z)
			velocidades.sort()
			print("MEDICION ",clip," ",lado," duracion=",a.length," muestras=",velocidades.size()," mediana_apoyo=",velocidades[velocidades.size()/2] if not velocidades.is_empty() else 0.0)
	figura.activar_nado_horizontal();figura.nadando=true
	for i in 180:figura.animar(1.0/60,Vector3(0,0,-7.8),7.8,false,Vector3.FORWARD,1);figura._process(1.0/60)
	print("CINTURA_NADO ",figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(figura._huesos.Pelvis).origin)," ORIGEN ",figura.global_position)
	figura.nadando=false
	for i in 180:figura.animar(1.0/60,Vector3.ZERO,5.5,true,Vector3.ZERO,0);figura._process(1.0/60)
	print("CINTURA_REPOSO ",figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(figura._huesos.Pelvis).origin))
	mundo.queue_free();for i in 5:await process_frame
	print("MEDICION_PROLOGO_FINAL");quit.call_deferred()
