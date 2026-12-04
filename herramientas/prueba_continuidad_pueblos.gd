extends SceneTree
## Costa física, fondo de regreso y ausencia de marcos; partida temporal independiente.
var total := 0
var fallos := 0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("CONTINUIDAD: ",texto," = ",valor)
func correr() -> void:
	root.get_node("Guardado").automatico = false
	root.get_node("Guardado").ruta = "res://.godot/qa_continuidad_%d.json"%OS.get_process_id()
	Sonido.silencio = true
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	for i in 40:await physics_frame
	var junco: Node3D = current_scene.get_node("Junco")
	var albor: Node3D = current_scene.get_node("Albor")
	var terreno: Node3D = junco.terreno
	var nativo: Node3D = current_scene.get_node("Terreno")
	for p in [Vector2(-32,908),Vector2(0,860),Vector2(42,940),Vector2(100,906)]:
		verificar(terreno.altura_en(p.x,p.y)>1.15,"continente firme en "+str(p))
	verificar(terreno.altura_en(115,906)<-.4,"agua comienza después del arranque del muelle")
	verificar(terreno.altura_en(160,906)<-4,"cauce profundo entre las riberas")
	verificar(terreno.altura_en(235,906)>1.5,"tierra visible en la orilla opuesta")
	for p in [Vector2(-70,908),Vector2(-100,900),Vector2(-140,920)]:
		verificar(absf(terreno.altura_en(p.x,p.y)-nativo.altura_en(p.x+82,p.y-874))<.15,"vista de Bajíos reproduce el relieve del camino: "+str(p))
	for pueblo in [junco,albor]:
		var agua: MeshInstance3D = pueblo.get_node("Agua")
		verificar(agua.material_override.get_shader_parameter("usar_relieve_local"),str(pueblo.name)+": profundidad desde el suelo físico")
		verificar(agua.material_override.get_shader_parameter("relieve_local") is Texture2D,str(pueblo.name)+": mapa de altura propio")
	verificar(current_scene.find_children("MarcoDeEntrada*","",true,false).is_empty(),"sin arcos ni sus colisiones")
	verificar(junco.get_node("EntradaDesdeBajios").get_node_or_null("Limite")!=null and junco.get_node("EntradaDesdeBajios").get_node_or_null("LineaPunteada")!=null,"acceso conserva el límite físico y el trazo punteado")
	verificar(not junco.get_node("VistaDeBajios").find_children("*","MultiMeshInstance3D",true,false).is_empty(),"Bajíos tiene el césped real visible desde Junco")
	verificar(junco.get_node("RiberaOpuesta").get_child_count()>50,"ribera lejana poblada con vegetación costera")
	verificar(junco.get_node("VistaDeBajios").find_children("*","CollisionObject3D",true,false).is_empty(),"la vista no duplica fauna, botín o interacciones")
	for p in [Vector2(-90,-132),Vector2(65,-142),Vector2(-50,-178)]:
		verificar(is_equal_approx(albor.terreno.altura_en(p.x,p.y+1500),nativo.altura_en(p.x,p.y)),"Albor prolonga el continente y el río: "+str(p))
	var bastion: Node3D = current_scene.get_node("RamaKlaimyr").recinto
	verificar(bastion.coberturas.size()==5,"Bastión conserva cinco coberturas físicas")
	verificar(bastion.get_node("Puestos").get_child_count()==2,"Bastión conserva sus dos patrullas")
	verificar(bastion.get_node_or_null("PiedraTalladaYHerrajes1")!=null,"acabado nuevo del Bastión presente")
	verificar(not preload("res://mundo/perfil_visual_regional.gd").perfil_en(bastion,bastion.global_position).is_empty(),"Bastión utiliza perfil definido")
	var jugador: CharacterBody3D = current_scene.get_node("Jugador")
	jugador.camara.rotation.y = 0
	jugador.teletransportar(bastion.to_global(Vector3(-22,1.5,6.5)))
	for i in 15:await physics_frame
	Input.action_press("mover_izquierda")
	for i in 240:
		await physics_frame
		if jugador.global_position.x<bastion.global_position.x-29:break
	Input.action_release("mover_izquierda")
	for i in 10:await physics_frame
	print("MUELLE_POSICION: ",bastion.to_local(jugador.global_position)," suelo=",jugador.is_on_floor()," nadando=",jugador.nadando)
	verificar(jugador.global_position.x<bastion.global_position.x-29 and jugador.is_on_floor() and not jugador.nadando,"muelle del Bastión conectado a pie por el hueco del muro")
	verificar(bastion.find_children("TorreDeRibera*","StaticBody3D",true,false).size()==4,"torres con colisión en las esquinas, fuera de las rutas de sigilo")
	verificar(bastion.get_node("Agua").get("jugador")==jugador,"ondas del Bastión enlazadas al personaje real")
	print("CONTINUIDAD_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
