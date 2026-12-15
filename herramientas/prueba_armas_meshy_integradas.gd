extends SceneTree
## Ensayo del catálogo real y de las acciones completas, sin cargar la aventura.
class ImpactosDeArmas extends GestosDeCombate:
	var impactos := 0
	func impacto_del_arma(_actor: Node3D,_rival: Node3D,_dano: int) -> void:impactos += 1
class SeguimientoDeEquipo extends Node:
	var figura: FiguraPortavozMeshy
	var arma: ArmaDelGuerrero
	var altura := INF
	var agarre := 0.0
	var pecho := INF
	var extension := 1.0
	var muestras: Dictionary = {}
	func _process(_delta: float) -> void:
		var torax := figura.esqueleto.to_global(figura.esqueleto.get_bone_global_pose(figura.esqueleto.find_bone("Torax")).origin)
		for malla: MeshInstance3D in arma.find_children("*","MeshInstance3D",true,false):
			if malla.mesh == null or not malla.is_visible_in_tree():continue
			for i in 8:altura = minf(altura,malla.to_global(malla.get_aabb().get_endpoint(i)).y-figura.global_position.y)
			if not muestras.has(malla):
				var puntos: Array[Vector3] = []
				for superficie in malla.mesh.get_surface_count():
					var vertices: PackedVector3Array = malla.mesh.surface_get_arrays(superficie)[Mesh.ARRAY_VERTEX]
					for i in range(0,vertices.size(),maxi(1,vertices.size()/120)):puntos.append(vertices[i])
				muestras[malla] = puntos
			for punto: Vector3 in muestras[malla]:pecho = minf(pecho,malla.to_global(punto).distance_to(torax))
		for sufijo: String in ["Derecho","Izquierdo"]:
			var proxy := figura.get_node("Inclinacion/Giro/Torso/Brazo"+sufijo+"/Mano") as Node3D
			agarre = maxf(agarre,proxy.global_position.distance_to(figura.punto_de_agarre(sufijo)))
			var hueso := figura.esqueleto.find_bone("Antebrazo"+sufijo)
			extension = maxf(extension,figura.esqueleto.get_bone_pose_position(hueso).length()/figura.esqueleto.get_bone_rest(hueso).origin.length())

var total := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("ARMAS: ",texto," = ",valor)
func correr() -> void:
	Sonido.silencio = true
	root.get_node("Guardado").automatico = false
	root.get_node("Interfaz").establecer_en_menu_principal(true)
	var mundo := Node3D.new()
	root.add_child(mundo)
	current_scene = mundo
	var figura: FiguraPortavozMeshy = load("res://jugador/modelos/portavoz_klaimyr.tscn").instantiate()
	mundo.add_child(figura)
	var rival := Node3D.new()
	rival.position = Vector3(0,0,-2.5)
	mundo.add_child(rival)
	var gestos := ImpactosDeArmas.new()
	mundo.add_child(gestos)
	var arma: ArmaDelGuerrero
	for id: String in ["war_spear","trident","greatsword","war_axe","mace_shield","scepter_shield","shortsword_dagger","dual_daggers","whip","bow"]:
		var filtro := ""
		for argumento in OS.get_cmdline_user_args():
			if argumento.begins_with("--arma="):filtro = argumento.trim_prefix("--arma=")
		if not filtro.is_empty() and filtro != id:continue
		if is_instance_valid(arma):arma.free()
		arma = ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		figura._process(0)
		verificar(arma.has_meta("modelo_meshy"),"modelo real montado: "+id)
		if arma.con_escudo():verificar(arma._escudo.has_node("ModeloMeshy"),"escudo compartido montado: "+id)
		if arma.doble():verificar(arma._daga.has_node("ModeloMeshy"),"daga secundaria montada: "+id)
		if id == "bow":
			var modelo := arma.arco.get_node("ModeloMeshy")
			for extremo: String in ["Superior","Inferior"]:
				var punto := modelo.find_child("Anclaje"+extremo,true,false) as Node3D
				verificar(punto != null and arma.arco.to_global(arma.arco.get("extremo_"+extremo.to_lower())).distance_to(punto.global_position)<.001,"cuerda anclada a pala "+extremo)
		var monitor := SeguimientoDeEquipo.new()
		monitor.figura = figura;monitor.arma = arma;monitor.process_priority = 50
		mundo.add_child(monitor)
		gestos.impactos = 0
		var contacto := func() -> void:gestos.impactos += 1
		var origen := figura.position
		if id in ["greatsword","war_axe","mace_shield"]:
			await gestos.corte(arma,figura,rival,false,true,contacto)
		elif id in ["war_spear","trident"]:
			await gestos.estocada(arma,figura,rival,1,true,false,contacto)
		elif arma.doble():
			var duelo := GestosDuelista.new()
			mundo.add_child(duelo)
			await duelo.atacar(arma,figura,rival,1,gestos)
			duelo.free()
		elif id == "whip":
			var domador := GestosDomador.new()
			mundo.add_child(domador)
			await domador.atacar(arma,figura,rival,1,gestos)
			domador.free()
		elif id == "bow":
			var cazador: Node = load("res://efectos/gestos_cazador.gd").new()
			mundo.add_child(cazador)
			await cazador.disparar(arma,figura,rival,1,gestos)
			cazador.free()
		else:
			var asedio := GestosAsedio.new()
			mundo.add_child(asedio)
			await asedio.lanzar(mundo,figura,rival,{"tipo":"magico","dano":1},gestos,arma)
			asedio.free()
		await create_timer(.12).timeout
		verificar(gestos.impactos == 1 and figura.position.distance_to(origen)<.001,"una acción, un impacto y retorno: "+id)
		verificar(monitor.altura > .02,"geometría sobre apoyo: "+id+" mínimo="+str(monitor.altura))
		verificar(monitor.agarre < .015,"palmas conservan agarre completo: "+id+" error="+str(monitor.agarre))
		verificar(monitor.pecho > .16,"hojas y astas fuera del centro del pecho: "+id+" distancia="+str(monitor.pecho))
		verificar(monitor.extension < 1.15,"brazos conservan proporciones durante acción: "+id+" extensión="+str(monitor.extension))
		if id in ["greatsword","war_axe"]:
			monitor.altura = INF;monitor.pecho = INF;monitor.agarre = 0;monitor.extension = 1.0
			gestos.impactos = 0
			await gestos.corte(arma,figura,rival,false,false,contacto)
			await create_timer(.12).timeout
			verificar(monitor.altura>.02 and monitor.pecho>.16,"corte normal y recuperación libres de apoyo/pecho: "+id+" altura="+str(monitor.altura)+" pecho="+str(monitor.pecho))
			verificar(monitor.agarre<.015 and monitor.extension<1.15 and gestos.impactos==1,"corte normal mantiene palmas y proporciones: "+id+" extensión="+str(monitor.extension))
		monitor.free()
	mundo.queue_free()
	for i in 3:await process_frame
	print("ARMAS_FINAL: ",total," controles; ",fallos," fallos")
	quit(0 if fallos == 0 else 1)
