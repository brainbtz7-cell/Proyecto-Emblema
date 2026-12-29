extends SceneTree
## Geometría y pasos físicos reales del montaje, sin jugador, combate o render.
class CapitalAcotada extends Node3D:
	var ajustes: Resource=preload("res://mundo/kharzun/ajustes_kharzun.tres")
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(ok: bool,texto: String) -> void:
	controles+=1
	if not ok:fallos+=1
	print("MODULOS_KHARZUN: ",texto," = ",ok)
func cuadros(n:=4) -> void:
	for i in n:await physics_frame
func libre(espacio: PhysicsDirectSpaceState3D,punto: Vector3) -> bool:
	var consulta:=PhysicsShapeQueryParameters3D.new();var capsula:=CapsuleShape3D.new();capsula.height=2.4;capsula.radius=.45;consulta.shape=capsula;consulta.transform=Transform3D(Basis.IDENTITY,punto);consulta.collision_mask=1
	return espacio.intersect_shape(consulta,1).is_empty()
func correr() -> void:
	root.get_node("Guardado").automatico=false;Sonido.silencio=true
	var catalogo: Array=JSON.parse_string(FileAccess.get_file_as_string("res://mundo/kharzun/modulos/catalogo.json"))
	var suma:=0;var fuente:=0
	for ficha: Dictionary in catalogo:
		var recurso:=load(ficha.escena) as PackedScene
		verificar(recurso!=null,"escena nativa "+ficha.id)
		var modelo:=recurso.instantiate();var caras:=0;var apoyos:=0
		for m: MeshInstance3D in modelo.find_children("*","MeshInstance3D",true,false):
			for i in m.mesh.get_surface_count():
				caras+=m.mesh.surface_get_array_index_len(i)/3
				var mat:=m.mesh.surface_get_material(i) as StandardMaterial3D
				for propiedad: String in ["albedo_texture","normal_texture","roughness_texture"]:
					var textura: Texture2D=mat.get(propiedad)
					verificar(textura!=null and textura.get_width()<=2048 and textura.get_height()<=2048,"textura 2K "+ficha.id+" "+propiedad)
		for cuerpo: StaticBody3D in modelo.find_children("*","StaticBody3D",true,false):apoyos+=1
		verificar(caras<=int(ficha.triangulos_objetivo)+4 and caras>1000,"presupuesto geométrico "+ficha.id)
		verificar(apoyos>0,"colisión preparada "+ficha.id)
		verificar(FileAccess.get_file_as_bytes(ficha.escena).size()<16000000,"peso nativo acotado "+ficha.id)
		suma+=caras;fuente+=int(ficha.triangulos_fuente);modelo.free()
	verificar(suma<=102010 and fuente>6000000,"reducción global a unos 102.000 triángulos")
	var ciudad:=CapitalAcotada.new();root.add_child(ciudad)
	var ajustes_cueva: Resource=preload("res://mundo/kharzun/cueva/ajustes_cueva.tres")
	preload("res://mundo/kharzun/construccion_kharzun.gd").construir(ciudad,ajustes_cueva);await cuadros()
	verificar(ciudad.get_meta("modulos_recibidos_instalados",false),"capital instala los módulos recibidos")
	var instancias:=0
	for n: Node in ciudad.find_children("*","Node3D",true,false):
		if n.has_meta("modulo_kharzun"):instancias+=1
	verificar(instancias==10,"dos fachadas, pórtico y siete sectores de gradas")
	var coliseo:=ciudad.get_node("Coliseo") as Node3D
	verificar(not coliseo.get_node("GradasAmpliadas").visible,"gradas anteriores sin superficies superpuestas")
	for cuerpo: StaticBody3D in coliseo.get_node("GradasAmpliadas").find_children("*","StaticBody3D",true,false):verificar(cuerpo.collision_layer==0,"sin peldaños invisibles del graderío anterior")
	var espacio:=ciudad.get_world_3d().direct_space_state
	for x: float in [41.5,43.5,45.0,46.0,47.0,48.5,51.0]:verificar(libre(espacio,Vector3(x,1.31,18)),"pórtico transitable x="+str(x))
	for p: Vector3 in [Vector3(-72,1.31,13.0),Vector3(-72,1.31,14.5),Vector3(-45,1.31,39.2),Vector3(-45,1.31,40.7)]:verificar(libre(espacio,p),"viaje de edificio accesible "+str(p))
	for actor: Node3D in coliseo.get_node("Espectadores").get_children():
		var golpe:=espacio.intersect_ray(PhysicsRayQueryParameters3D.create(actor.global_position+Vector3.UP*.12,actor.global_position-Vector3.UP*.12,1))
		verificar(not golpe.is_empty() and absf(golpe.position.y-actor.global_position.y)<.04,"espectador apoyado "+str(actor.name))
	var recorrido: Array[Vector3]=preload("res://mundo/kharzun/vida/ajustes.tres").ruta_veterano
	for i in range(recorrido.size()-1):
		var segmento:=recorrido[i+1]-recorrido[i]
		for j in 9:
			var centro:=recorrido[i]+segmento*j/8.0
			verificar(libre(espacio,centro+Vector3.UP*1.31),"ruta directa del Veterano despejada "+str(centro))
	verificar(recorrido[-1].distance_to(Vector3(-45,0,39))<2.5,"Veterano espera junto a la puerta de la forja")
	var vida: Resource=preload("res://mundo/kharzun/vida/ajustes.tres")
	for p: Vector3 in [Vector3(0,-100,4),Vector3(-2.75,-100,1.8),Vector3(-2.5,-100,-.15),Vector3(2,-100,-1.7)]:
		verificar(libre(espacio,p+Vector3.UP*1.31),"preparación completa alcanzable dentro de la forja "+str(p))
	verificar(vida.caja.y==-100 and vida.trabajador.y==-100,"caja y trabajador al alcance sin un segundo viaje exterior")
	for x: float in [-4.0,13.0]:
		verificar(libre(espacio,Vector3(x,1.31,18)),"abertura del patio señalizada y libre x="+str(x))
	var cueva: Node3D=preload("res://mundo/kharzun/cueva/recinto.gd").new();cueva.ajustes=preload("res://mundo/kharzun/cueva/ajustes_cueva.tres");root.add_child(cueva);await cuadros()
	verificar(cueva.get_meta("modulos_recibidos_instalados",false),"paredes y bóvedas de cueva instaladas")
	var encuentro: Node=load("res://mundo/kharzun/cueva/encuentro_cueva.gd").new()
	encuentro.ciudad=ciudad
	encuentro.ajustes=cueva.ajustes
	encuentro.recinto=cueva
	encuentro._crear_fachada()
	encuentro.free()
	await cuadros()
	var boca:=ciudad.get_node("AccesoCuevaProhibida") as Node3D
	var boveda:=boca.get_node_or_null("BovedaDeLaCueva")
	var plantilla: PackedScene=load("res://mundo/kharzun/modulos/preparados/boveda_cueva.scn")
	verificar(boveda!=null and boveda.get_meta("plantilla_modulo",null)==plantilla,"el acceso usa la bóveda recibida")
	verificar(boca.has_node("LechoMineralDelAcceso"),"la piedra del vano continúa sobre el suelo exterior")
	var tramos_norte:=0
	for muro: MeshInstance3D in ciudad.find_children("MurallaNorte*","MeshInstance3D",false,false):
		verificar(not muro.get_aabb().has_point(muro.to_local(boca.global_position+Vector3(0,1,-2))),"la muralla termina antes de la boca")
		tramos_norte+=1
	verificar(tramos_norte==2,"dos extremos de muralla alrededor del macizo")
	var borde_cueva := boca.global_position + Vector3(0,1,-2.4)
	var limite := espacio.intersect_ray(PhysicsRayQueryParameters3D.create(borde_cueva+Vector3.BACK,borde_cueva+Vector3.FORWARD,1))
	verificar(not limite.is_empty() and str(limite.collider.get_parent().name).begins_with("LimiteTecnico"),"el macizo conserva el límite físico del distrito")
	verificar(not boca.has_node("CoronaRocosa") and not boca.has_node("OscuridadInterior"),"la fachada anterior no se superpone a la bóveda")
	verificar(boca.has_node("FondoRocosoDeLaBoca") and not boca.has_node("FondoEnPenumbra"),"fondo nativo en profundidad en lugar de placa negra")
	for apoyo: StaticBody3D in boca.get_node("FondoRocosoDeLaBoca").find_children("*","StaticBody3D",true,false):
		verificar(apoyo.collision_layer==0,"roca de fondo decorativa sin tapar la interacción")
	verificar(boca.position==cueva.ajustes.acceso_ciudad,"la entrada se mantiene en el punto del encargo")
	for desplazamiento_x: float in [-.5,0.0,.5]:
		for desplazamiento_z: float in [5.0,3.0,2.0,1.0,0.0]:
			var punto:=boca.to_global(Vector3(desplazamiento_x,1.31,desplazamiento_z))
			verificar(libre(espacio,punto),"paso hacia la boca libre "+str(punto))
	var ruta: Array[Vector2]=[Vector2(-27,14),Vector2(-23,14),Vector2(-7,6),Vector2(3,5),Vector2(15,8),Vector2(22,3),Vector2(26,-1.6)]
	for i in range(ruta.size()-1):
		for j in 5:
			var p: Vector2=ruta[i].lerp(ruta[i+1],j/4.0);var base: Vector3=cueva.to_global(Vector3(p.x,0,p.y))
			var piso:=espacio.intersect_ray(PhysicsRayQueryParameters3D.create(base+Vector3.UP*.8,base-Vector3.UP,1))
			var y: float=piso.position.y if not piso.is_empty() else base.y
			verificar(libre(espacio,Vector3(base.x,y+1.31,base.z)),"recorrido de cueva libre "+str(p))
	verificar(not is_instance_valid(cueva.muestra_blender),"la cámara usa el revestimiento de todo el recinto")
	var marcado: Node3D=ajustes_cueva.modelo_marcado.instantiate()
	cueva.add_child(marcado)
	var enlace := marcado.find_child("ArmaDelDuelo",true,false) as BoneAttachment3D
	verificar(enlace!=null and enlace.bone_name=="ManoDerecho" and enlace.has_node("ModeloMeshy"),"El Marcado lleva el mandoble antes del duelo")
	var copia := marcado.duplicate() as Node3D
	cueva.add_child(copia)
	copia.activar_equipo_del_duelo()
	verificar(copia.find_children("ArmaDelDuelo*","BoneAttachment3D",true,false).size()==1,"una sola espada en la copia de combate")
	ciudad.queue_free();cueva.queue_free();await cuadros()
	print("MODULOS_KHARZUN_FINAL controles=",controles," fallos=",fallos);quit(fallos)
