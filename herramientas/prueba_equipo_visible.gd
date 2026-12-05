extends SceneTree
## Equipo real, copias independientes, encuadre y deformación sin abrir ventanas.
var total := 0
var fallos := 0

func _initialize() -> void:
	call_deferred("correr")

func verificar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("EQUIPO_VISIBLE: ",texto," = ",valor)

func cuadros(n := 4) -> void:
	for i in n:await process_frame

func mallas(figura: FiguraPortavoz,id: String) -> Array[MeshInstance3D]:
	var salida: Array[MeshInstance3D] = []
	if not figura.equipo_visible.montadas.has(id):return salida
	for m: MeshInstance3D in figura.equipo_visible.montadas[id].find_children("*","MeshInstance3D",true,false):salida.append(m)
	return salida

func puntos_deformados(malla: MeshInstance3D,rig: Skeleton3D) -> PackedVector3Array:
	var puntos := PackedVector3Array()
	for s in malla.mesh.get_surface_count():
		var arrays := malla.mesh.surface_get_arrays(s)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var huesos: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var pesos: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var por_vertice := pesos.size()/vertices.size()
		for v in vertices.size():
			var p := Vector3.ZERO
			for k in por_vertice:
				var w := pesos[v*por_vertice+k]
				if w <= 0:continue
				var enlace := huesos[v*por_vertice+k]
				var indice := rig.find_bone(malla.skin.get_bind_name(enlace))
				p += (rig.get_bone_global_pose(indice)*malla.skin.get_bind_pose(enlace)*vertices[v])*w
			puntos.append(rig.global_transform*p)
	return puntos

func centro(puntos: PackedVector3Array) -> Vector3:
	var suma := Vector3.ZERO
	for p in puntos:suma += p
	return suma/maxi(1,puntos.size())

func revisar(figura: FiguraPortavoz,id: String) -> void:
	var piezas := mallas(figura,id)
	verificar(not piezas.is_empty(),"mallas presentes: "+id)
	for m in piezas:
		verificar(m.get_node(m.skeleton)==figura.esqueleto,"pieza usa el rig de su figura: "+id)
		var enlaces := true
		for i in m.skin.get_bind_count():
			if figura.esqueleto.find_bone(m.skin.get_bind_name(i))<0:enlaces = false
		verificar(enlaces,"todos los enlaces encuentran su hueso: "+id)
		var ps := puntos_deformados(m,figura.esqueleto)
		var finitos := not ps.is_empty()
		for p in ps:
			if not p.is_finite() or p.distance_to(figura.global_position)>3.5:finitos = false
		verificar(finitos,"deformación finita a escala del personaje: "+id)
		var c := centro(ps)-figura.global_position
		print("CENTRO ",id," ",c," transform=",m.transform)
		if id=="casco_sencillo":verificar(c.y>1.5 and c.y<2.3,"arnés situado en cabeza y nuca")
		elif id=="tutorial_piece":verificar(c.y>.75 and c.y<1.55,"peto a la altura del torso")

func correr() -> void:
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "res://.godot/equipo_visual_%d.json"%OS.get_process_id()
	root.get_node("Encargos").desde_diccionario({})
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var jugador := load("res://jugador/jugador.tscn").instantiate() as CharacterBody3D
	mundo.add_child(jugador)
	jugador.set_physics_process(false)
	await cuadros()
	var figura := jugador.get_node("Modelo") as FiguraPortavoz
	verificar(figura.equipo_visible.montadas.keys()==["tutorial_piece"],"inicio muestra sólo el torso realmente equipado")
	var tirante: MeshInstance3D = figura.esqueleto.find_children("Equipo_Tahalí diagonal","MeshInstance3D",true,false)[0]
	verificar(not tirante.visible,"peto sustituye el tirante base por su versión ajustada")
	var hebilla: MeshInstance3D = figura.esqueleto.find_children("Equipo_Hebilla circular pecho","MeshInstance3D",true,false)[0]
	verificar(not hebilla.visible,"peto sustituye la hebilla base superpuesta")
	verificar(not jugador.equipo.equipar("no_existe",2) and figura.equipo_visible.montadas.size()==1,"objeto inválido no cambia la apariencia")
	for id: String in ["brazales_sencillos","protector_cola","casco_sencillo"]:
		jugador.equipo.recibir(id)
		verificar(not figura.equipo_visible.montadas.has(id),"recibir no viste automáticamente: "+id)
		verificar(jugador.equipo.equipar(id,2),"equipar pieza obtenida: "+id)
		verificar(figura.equipo_visible.montadas.has(id),"señal actualiza exploración: "+id)
	await cuadros()
	verificar(jugador.equipo.defensa_total()==4,"conjunto conserva +4 por las reglas existentes")
	for id: String in jugador.equipo.equipados.values():revisar(figura,id)
	var estado: Dictionary = jugador.a_diccionario()
	var inventario: Control = root.get_node("Interfaz").inventario
	inventario.actualizar(jugador)
	await cuadros()
	var retrato := inventario.retrato.modelo as FiguraPortavoz
	verificar(retrato!=figura and retrato.equipo_visible.montadas.size()==4,"inventario muestra las cuatro piezas en su copia")
	var tirante_retrato: MeshInstance3D = retrato.esqueleto.find_children("Equipo_Tahalí diagonal","MeshInstance3D",true,false)[0]
	var sin_torso := EquipoJugador.new()
	sin_torso.retirar("torso")
	retrato.mostrar_equipo(sin_torso)
	verificar(tirante_retrato.visible and not tirante.visible,"quitar peto en una copia restituye sólo su tirante")
	var hebilla_retrato: MeshInstance3D = retrato.esqueleto.find_children("Equipo_Hebilla circular pecho","MeshInstance3D",true,false)[0]
	verificar(hebilla_retrato.visible and not hebilla.visible,"quitar peto restituye sólo la hebilla de esa copia")
	retrato.mostrar_equipo(jugador.equipo)
	var vendas := figura.esqueleto.find_children("Equipo_Venda tejida muneca*","MeshInstance3D",true,false)
	verificar(vendas.size()==2 and vendas.all(func(v: MeshInstance3D) -> bool: return not v.visible),"brazales sustituyen las dos vendas superpuestas")
	for id: String in jugador.equipo.equipados.values():
		var original := mallas(figura,id)[0]
		var copia := mallas(retrato,id)[0]
		verificar(copia.get_node(copia.skeleton)==retrato.esqueleto and copia.skin!=original.skin,"piel y rig independientes del retrato: "+id)
	inventario._ranura = "brazos"
	inventario._retirar()
	await cuadros()
	verificar(not figura.equipo_visible.montadas.has("brazales_sencillos") and not retrato.equipo_visible.montadas.has("brazales_sencillos"),"Quitar actualiza mundo y retrato sin reabrir")
	verificar(vendas.all(func(v: MeshInstance3D) -> bool: return v.visible),"quitar brazales restituye las vendas originales")
	verificar(jugador.equipo.propiedad.brazales_sencillos==1,"quitar conserva propiedad")
	inventario._id_elegido = "brazales_sencillos"
	inventario._equipar()
	await cuadros()
	verificar(figura.equipo_visible.montadas.size()==4 and retrato.equipo_visible.montadas.size()==4,"Equipar restituye ambas vistas")
	var rival := load("res://fauna/modelos/aprobados/uscita.tscn").instantiate() as Node3D
	mundo.add_child(rival)
	rival.position = Vector3(3,0,0)
	var arena := ArenaDeCombate.new()
	root.add_child(arena)
	arena.presentar(figura,rival,"war_spear")
	await cuadros()
	var duelo := arena.modelo_propio as FiguraPortavoz
	verificar(duelo.equipo_visible.montadas.size()==4 and duelo.esqueleto!=figura.esqueleto,"arena recibe conjunto y esqueleto propios")
	var brazo := mallas(duelo,"brazales_sencillos")[0]
	verificar(brazo.get_node(brazo.skeleton)==duelo.esqueleto,"brazales del duelo no apuntan a exploración")
	jugador.equipo.retirar("cola")
	verificar(duelo.equipo_visible.montadas.has("protector_cola") and not figura.equipo_visible.montadas.has("protector_cola"),"copias conservan su estado independiente")
	arena.limpiar()
	arena.queue_free()
	jugador.desde_diccionario(estado)
	await cuadros()
	verificar(figura.equipo_visible.montadas.size()==4 and jugador.equipo.propiedad.size()==4,"restaurar guardado restaura apariencia sin premios extra")
	figura.set_process(false)
	var casco := mallas(figura,"casco_sencillo")[0]
	var antes := centro(puntos_deformados(casco,figura.esqueleto))
	var cabeza := figura.esqueleto.find_bone("Cabeza")
	var reposo := figura.esqueleto.get_bone_pose_rotation(cabeza)
	figura.esqueleto.set_bone_pose_rotation(cabeza,reposo*Quaternion(Vector3.UP,.5))
	var despues := centro(puntos_deformados(casco,figura.esqueleto))
	verificar(antes.distance_to(despues)>.01,"casco sigue la rotación real de la cabeza")
	figura.esqueleto.set_bone_pose_rotation(cabeza,reposo)
	var brazos := mallas(figura,"brazales_sencillos")[0]
	var brazo_antes := centro(puntos_deformados(brazos,figura.esqueleto))
	var antebrazo := figura.esqueleto.find_bone("AntebrazoDerecho")
	var giro := figura.esqueleto.get_bone_pose_rotation(antebrazo)
	figura.esqueleto.set_bone_pose_rotation(antebrazo,giro*Quaternion(Vector3.RIGHT,.6))
	verificar(brazo_antes.distance_to(centro(puntos_deformados(brazos,figura.esqueleto)))>.01,"brazales se deforman con el brazo")
	figura.esqueleto.set_bone_pose_rotation(antebrazo,giro)
	var cola := mallas(figura,"protector_cola")[0]
	var cola_antes := puntos_deformados(cola,figura.esqueleto)
	var tramo := figura.esqueleto.find_bone("Cola2")
	var giro_cola := figura.esqueleto.get_bone_pose_rotation(tramo)
	figura.esqueleto.set_bone_pose_rotation(tramo,giro_cola*Quaternion(Vector3.UP,.4))
	var cola_despues := puntos_deformados(cola,figura.esqueleto)
	var desplazamiento := 0.0
	for i in cola_antes.size():desplazamiento = maxf(desplazamiento,cola_antes[i].distance_to(cola_despues[i]))
	verificar(desplazamiento>.005,"protector acompaña la articulación de cola")
	figura.esqueleto.set_bone_pose_rotation(tramo,giro_cola)
	var arma: ArmaDelGuerrero
	for hijo in figura.get_node("Inclinacion/Giro/Torso").get_children():
		if hijo is ArmaDelGuerrero:arma = hijo
	for id_arma: String in ArmaDelGuerrero.ARMAS:
		arma.free()
		arma = ArmaDelGuerrero.new()
		arma.instalar(figura,id_arma)
		var valida := true
		for pose: int in [ArmaDelGuerrero.Postura.GUARDIA,ArmaDelGuerrero.Postura.ESTOCADA_BAJA,ArmaDelGuerrero.Postura.ALZAR,ArmaDelGuerrero.Postura.CAIMAN]:
			arma.colocar(pose)
			figura._process(.016)
			for id_pieza: String in jugador.equipo.equipados.values():
				for p in puntos_deformados(mallas(figura,id_pieza)[0],figura.esqueleto):
					if not p.is_finite() or p.distance_to(figura.global_position)>3.5:valida = false
		verificar(valida,"conjunto estable en las cuatro poses de "+id_arma)
	figura.nadando = true
	figura._process(.016)
	verificar(figura.equipo_visible.montadas.size()==4,"nadar mantiene las cuatro piezas")
	for ranura: String in EquipoJugador.RANURAS:jugador.equipo.retirar(ranura)
	verificar(figura.equipo_visible.get_child_count()==0 and figura.equipo_visible.montadas.is_empty(),"retirar todo libera montajes y deja el modelo base")
	verificar(tirante.visible and vendas.all(func(v: MeshInstance3D) -> bool: return v.visible),"retirar todo devuelve la ropa base completa")
	verificar(hebilla.visible,"retirar todo devuelve la hebilla original")
	verificar(figura.find_children("*","CollisionObject3D",true,false).is_empty(),"equipo no añade colisiones")
	inventario.retrato.limpiar()
	mundo.queue_free()
	await cuadros()
	print("EQUIPO_VISIBLE_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
