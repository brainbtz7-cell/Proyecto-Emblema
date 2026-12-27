extends SceneTree
## Comprobaciones enfocadas sin ventanas, mundo completo ni simulaciones numerosas.
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("AJUSTES_ORIGEN: ",texto," = ",ok)
func cuadros(n:=4) -> void:
	for i in n:await process_frame
func correr() -> void:
	var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://ajustes_origen.json";guardado.reiniciar_progreso();Sonido.silencio=true
	for fila: Array in [["aspirante_1",14],["aspirante_2",16],["veterano",22]]:
		var ficha: FichaRival=load("res://mundo/kharzun/"+fila[0]+".tres")
		verificar(ficha.nivel==1 and ficha.salud==fila[1],"PV de instrucción reducidos: "+fila[0])
	var veterano: FichaRival=load("res://mundo/kharzun/veterano.tres")
	verificar(veterano.dado_dano==4 and veterano.dano_fijo==0 and veterano.fuerza==12,"Veterano usa d4+1 en lugar de d6+1, conservando su precisión")
	var ajustes: Resource=load("res://mundo/kharzun/ajustes_kharzun.tres")
	verificar(ajustes.altura_superficie==23 and ajustes.color_agua==Color("594b37"),"superficie cinco metros más alta, misma agua parda")
	var textos: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://mundo/kharzun/cierre/dialogos.json"))
	verificar(textos.intro.size()==17 and textos.intro[13].texto.contains("Iniciativa"),"tutorial del Veterano después de las trece líneas de la cámara")
	verificar(textos.intro[14].texto.contains("Defender") and textos.intro[15].texto.contains("cursor"),"enseña ataque, defensa, probabilidades y descripciones")
	var ciudad: Node3D=load("res://herramientas/dobles/kharzun_cierre_acotado.tscn").instantiate();root.add_child(ciudad);current_scene=ciudad;await cuadros(12)
	var cierre: Node=ciudad.continuacion
	cierre.desde_diccionario({"version":1,"dialogo":"intro","linea":15,"pagina":0,"mostradas":0,"finalizado":false})
	verificar(cierre.dialogo_actual=="intro" and cierre.linea==15,"guardado recupera una línea nueva del tutorial")
	cierre.desde_diccionario({"version":1,"dialogo":"intro","linea":3,"pagina":0,"mostradas":0,"finalizado":false})
	verificar(cierre.linea==3,"guardado anterior sigue recuperando sus líneas originales")
	cierre.desde_diccionario({"version":1,"dialogo":"intro","linea":99,"pagina":0,"mostradas":0,"finalizado":false})
	verificar(cierre.linea==3,"líneas fuera del diálogo se rechazan")
	ciudad.queue_free();current_scene=null;await cuadros()
	var mundo:=Node3D.new();root.add_child(mundo);current_scene=mundo
	var jugador: CharacterBody3D=load("res://jugador/jugador.tscn").instantiate();mundo.add_child(jugador);jugador.set_physics_process(false)
	verificar(jugador.velocidad==3.0 and is_equal_approx(jugador.velocidad*jugador.ritmo_de_carrera,7.81),"marcha natural y velocidad de correr conservada")
	verificar(jugador.velocidad_de_nado==3.2 and ajustes.velocidad_nado==7.8,"velocidades de nado de superficie y Kharzun conservadas")
	var f: FiguraPortavozMeshy=jugador.modelo;f.set_process(false);jugador.camara.set_process(false)
	for dato: Vector2 in [Vector2(3.0,0),Vector2(7.81,1)]:
		for i in 90:f.animar(1.0/60,Vector3(0,0,-dato.x),3.0,true,Vector3.ZERO,dato.y);f._process(1.0/60)
		var referencia: float=f.perfil.velocidad_de_marcha if dato.y==0 else f.perfil.velocidad_de_carrera
		verificar(absf(f.animador.get_playing_speed()*referencia-dato.x)<.05,"reloj acompasa distancia física: "+str(dato.x))
		verificar(f._clip==(f.perfil.caminar if dato.y==0 else f.perfil.correr),"clip correcto a velocidad "+str(dato.x))
	# Medición independiente del desplazamiento de pies de los clips, no solo de los parámetros.
	for dato: Vector2 in [Vector2(3.0,0),Vector2(7.81,1)]:
		var clip: StringName=f.perfil.caminar if dato.y==0 else f.perfil.correr
		var referencia: float=f.perfil.velocidad_de_marcha if dato.y==0 else f.perfil.velocidad_de_carrera
		var velocidad_apoyo:=medir_apoyo(f,clip)*minf(1.8,dato.x/referencia)
		verificar(absf(velocidad_apoyo-dato.x)/dato.x<.10,"pie apoyado acompasa la distancia real, deslizamiento medio menor al 10 %: "+str(dato.x))
	var mira_pie: Vector3=jugador.camara._punto_de_mira()
	f.activar_nado_horizontal();jugador.camara.ancla_visual=f;f.nadando=true
	for i in 180:f.animar(1.0/60,Vector3(0,0,-7.8),7.8,false,Vector3.ZERO,1);f._process(1.0/60)
	var cintura:=f.esqueleto.to_global(f.esqueleto.get_bone_global_pose(f._huesos.Pelvis).origin)
	verificar(jugador.camara._punto_de_mira().distance_to(cintura)<.01,"al nadar sigue la cintura real, también en profundidad")
	for angulo: float in [0,PI*.5,PI,PI*1.5]:
		jugador.camara.rotation.y=angulo;jugador.camara.centrar()
		verificar(jugador.camara.global_position.distance_to(cintura)<.01,"la órbita lateral conserva el ancla de cintura: "+str(angulo))
	var previa: Vector3=jugador.camara._punto_de_mira();f.nadando=false;var salto_maximo:=0.0
	for i in 180:
		f.animar(1.0/60,Vector3.ZERO,3.0,true,Vector3.ZERO,0);f._process(1.0/60)
		var actual: Vector3=jugador.camara._punto_de_mira();salto_maximo=maxf(salto_maximo,previa.distance_to(actual));previa=actual
	verificar(salto_maximo<.3,"volver a caminar recupera el ancla sin salto brusco")
	verificar(jugador.camara._punto_de_mira().distance_to(mira_pie)<.01,"recupera encuadre habitual de pie")
	var nuevo:=load("res://mundo/kharzun/jugador_de_kharzun.gd").new() as CharacterBody3D
	verificar(is_equal_approx(nuevo.velocidad,3.0),"Kharzun hereda la marcha calibrada");nuevo.free()
	mundo.queue_free();await cuadros()
	print("AJUSTES_ORIGEN_FINAL controles=",controles," fallos=",fallos);quit.call_deferred(fallos)

func medir_apoyo(f: FiguraPortavozMeshy,clip: StringName) -> float:
	var a:=f.animador.get_animation(clip)
	f.animador.play(clip,0);f.animador.advance(0)
	var muestras: Array[Vector3]=[]
	var minimo:=INF
	for n in 121:
		f.animador.seek(a.length*float(n)/120,true)
		var p:=f.esqueleto.to_global(f.esqueleto.get_bone_global_pose(f._huesos.PieDerecho).origin)
		muestras.append(p);minimo=minf(minimo,p.y)
	var velocidades: Array[float]=[]
	for n in range(1,120):
		if muestras[n].y>minimo+.08:continue
		var v:=(muestras[n+1].z-muestras[n-1].z)/(a.length/60)
		if v>.1:velocidades.append(v)
	velocidades.sort()
	return velocidades[velocidades.size()/2] if not velocidades.is_empty() else 0.0
