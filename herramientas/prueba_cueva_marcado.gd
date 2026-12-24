extends SceneTree
const REGLAS=preload("res://nucleo/combate/reglas_especialista.tres")
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("CUEVA: ",texto," = ",ok)
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	var ficha: FichaRival=load("res://mundo/kharzun/cueva/marcado_prueba.tres")
	verificar(ficha!=null and ficha.rondas_narrativas==3,"ficha narrativa editable disponible")
	if ficha==null:print("CUEVA_FINAL controles=",controles," fallos=1");quit(1);return
	for clase: String in CatalogoDeClases.CLASES:
		for variante: String in CatalogoDeClases.CLASES[clase]:
			for rapido in [true,false]:
				var datos:=REGLAS.leer();CatalogoDeClases.crear(clase,variante).aplicar_al_duelo(datos,1)
				datos.enemy=ficha.crear();datos.player.hpInitial=1;datos.player.hpMax=maxi(1,int(datos.player.hpMax));datos.player.attributes.agilidad=30 if rapido else 1;datos.enemy.attributes.agilidad=1 if rapido else 30
				datos.player.weapon.flatDamage=1000;datos.enemy.weapon.flatDamage=1000
				var m: MotorDeCombate=ficha.crear_motor(REGLAS,datos);m.tirar=func(caras: int)->int:return caras
				m.jugador.sangrado_restante=3;m.jugador.sangrado_dano=1000;m.rival.veneno_restante=3;m.rival.veneno_dano=1000
				var acciones:=0
				while not m.terminado() and acciones<14:
					if m.fase==MotorDeCombate.Fase.JUGADOR:
						if m.puede_atacar():m.atacar()
						else:m.cubrirse()
					elif m.fase==MotorDeCombate.Fase.RIVAL:m.responder()
					m.avanzar();acciones+=1
				verificar(m.fase==MotorDeCombate.Fase.DERROTA and m.ronda==4 and m.jugador.turno==3 and m.rival.turno==3,"tres rondas completas: %s rápido=%s"%[variante,rapido])
				verificar(m.jugador.pv>=1 and m.rival.pv>=1 and m.jugador.sangrado_restante==0 and m.rival.veneno_restante==0,"sin baja prematura, pasivos cerrados: "+variante)
				verificar(not m.atacar() and not m.responder() and not m.avanzar(),"no hay cuarta acción tras la derrota: "+variante)
	var ciudad:=Node3D.new();ciudad.name="EnsayoCueva";root.add_child(ciudad);current_scene=ciudad
	var recinto: Node3D=load("res://mundo/kharzun/cueva/recinto.gd").new();recinto.ajustes=load("res://mundo/kharzun/cueva/ajustes_cueva.gd").new();ciudad.add_child(recinto)
	verificar(recinto.contorno.size()>30 and recinto.has_node("Terreno/LechoDeArena") and recinto.has_node("BovedaDeRoca"),"tres recintos unidos con suelo y techo físicos")
	for i in 4:await physics_frame
	var espacio:=ciudad.get_world_3d().direct_space_state
	var puntos: Array=recinto.plano.ruta_tentativa_metros
	var apoyos:=true;var libre:=true
	var forma:=CapsuleShape3D.new();forma.radius=.42;forma.height=2.0
	for i in range(puntos.size()-1):
		var a:=Vector2(puntos[i][0],puntos[i][1]);var b:=Vector2(puntos[i+1][0],puntos[i+1][1])
		for j in 12:
			var p:=a.lerp(b,j/11.0);var mundial: Vector3=recinto.to_global(Vector3(p.x,0,p.y))
			var golpe:=espacio.intersect_ray(PhysicsRayQueryParameters3D.create(mundial+Vector3.UP*2,mundial-Vector3.UP*1,1))
			apoyos=apoyos and not golpe.is_empty() and absf(golpe.position.y-recinto.global_position.y)<.03
			var consulta:=PhysicsShapeQueryParameters3D.new();consulta.shape=forma;consulta.transform=Transform3D(Basis.IDENTITY,mundial+Vector3.UP*1.08);consulta.collision_mask=1
			libre=libre and espacio.intersect_shape(consulta).is_empty()
	verificar(apoyos,"ruta completa con apoyo físico continuo")
	verificar(libre,"ancho y altura permiten pasar una cápsula del protagonista")
	var arriba: Vector3=recinto.to_global(Vector3(24,2,2));var techo:=espacio.intersect_ray(PhysicsRayQueryParameters3D.create(arriba,arriba+Vector3.UP*15,129))
	verificar(not techo.is_empty(),"bóveda cierra el recinto hacia arriba")
	var paredes_cerradas:=true
	for direccion: Vector3 in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
		var pared:=espacio.intersect_ray(PhysicsRayQueryParameters3D.create(arriba,arriba+direccion*50,129))
		paredes_cerradas=paredes_cerradas and not pared.is_empty()
	verificar(paredes_cerradas,"paredes bloquean los cuatro lados desde dentro")
	var estado: Node=load("res://mundo/kharzun/estado_bloque.gd").new();ciudad.add_child(estado)
	verificar(not estado.aplicar("derrota_marcado") and not estado.aplicar("salvacion_marca"),"no adelanta la cueva ni la salvación")
	for accion: String in ["encargo_forja","duelo_0","duelo_1","forjar","coliseo","segunda_vision","marca_reconocida","encargo_antico"]:estado.aplicar(accion)
	verificar(estado.aplicar("derrota_marcado") and estado.origen.paso=="salvacion" and not estado.aplicar("derrota_marcado"),"derrota única antes de la salvación")
	verificar(estado.aplicar("salvacion_marca") and estado.origen.paso=="posada" and not estado.aplicar("salvacion_marca"),"despertar único; no completa huida u origen")
	verificar(not estado.origen.hitos.has("huida") and not estado.origen.hitos.has("completado"),"denuncia y expulsión permanecen pendientes")
	current_scene=null;ciudad.queue_free();await process_frame;await process_frame
	print("CUEVA_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)
