extends SceneTree
## Banco gráfico aislado. Ejecutar sólo con autorización; no carga ni guarda la aventura.
var mundo: Node3D
var jugador: CharacterBody3D
var figura: Node3D
var arma: ArmaDelGuerrero
var camara: Camera3D
var pet: CharacterBody3D
var pet_ataque: Node3D
var blanco: Node3D
var piso: MeshInstance3D
var agua: MeshInstance3D
var titulo: Label
var detalle: Label
var seguir: Node3D
var acercamiento:=false
var vista_pet:=false
var caminando_pet:=false
var salida:=""
var muestras_apoyo: Array[float]=[]

func _initialize() -> void:correr.call_deferred()
func foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
func plano(color: Color) -> MeshInstance3D:
	var m:=MeshInstance3D.new()
	var mesh:=PlaneMesh.new()
	mesh.size=Vector2(60,60)
	m.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=.9
	m.material_override=mat
	mundo.add_child(m)
	return m
func _process(delta: float) -> bool:
	if caminando_pet:
		jugador.global_position.z-=1.8*delta
	if is_instance_valid(seguir) and is_instance_valid(camara):
		var offset:=Vector3(2.8,1.8,-4.0)
		var mira:=Vector3(0,1,0)
		if acercamiento:
			offset=Vector3(1.1,1.25,-1.8);mira=Vector3(.3,1.15,0)
		elif vista_pet:
			offset=Vector3(1.8,.55,-2.0);mira=Vector3(0,.36,0)
		camara.global_position=seguir.global_position+offset
		camara.look_at(seguir.global_position+mira)
	if is_instance_valid(pet) and caminando_pet and pet.figura.estado=="caminar":
		registrar_apoyo.call_deferred()
	return false
func registrar_apoyo() -> void:
	await RenderingServer.frame_post_draw
	if not caminando_pet or not is_instance_valid(pet):return
	var apoyo: Vector3=pet.figura.apoyo.punto_mas_bajo()
	muestras_apoyo.append(apoyo.y)
	if apoyo.y<-.005:print("APOYO_DIAGNOSTICO ",apoyo.y," cuerpo=",pet.position.y," piso=",pet.is_on_floor()," visual=",pet.figura.cuerpo.position.y," estado=",pet.figura.estado)
	detalle.text="Pata de apoyo: %.1f mm sobre el plano · velocidad real %.2f m/s"%[apoyo.y*1000,pet.get_real_velocity().length()]
func correr() -> void:
	salida=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(salida)
	root.get_node("Guardado").automatico=false
	root.get_node("Guardado").clase_inicial="Explorador"
	root.get_node("Guardado").subclase_inicial="domador"
	var interfaz:=root.get_node("Interfaz")
	interfaz.establecer_en_menu_principal(false)
	interfaz._explorando=true
	interfaz.visible=false
	root.mode=Window.MODE_WINDOWED
	root.size=Vector2i(1280,720)
	root.get_node("Pixelado").alto_interno=10000
	root.msaa_3d=Viewport.MSAA_2X
	mundo=Node3D.new()
	root.add_child(mundo)
	current_scene=mundo
	var entorno:=WorldEnvironment.new()
	entorno.environment=Environment.new()
	entorno.environment.background_mode=Environment.BG_COLOR
	entorno.environment.background_color=Color("243036")
	entorno.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	entorno.environment.ambient_light_color=Color("d4dbe2")
	entorno.environment.ambient_light_energy=.4
	mundo.add_child(entorno)
	var luz:=DirectionalLight3D.new()
	luz.rotation_degrees=Vector3(-45,-25,0)
	luz.light_energy=.9
	luz.shadow_enabled=true
	luz.shadow_normal_bias=.2
	luz.shadow_bias=.1
	luz.directional_shadow_max_distance=15.0
	mundo.add_child(luz)
	var relleno:=OmniLight3D.new()
	relleno.position=Vector3(1,2,-3)
	relleno.light_energy=.6
	relleno.omni_range=12
	mundo.add_child(relleno)
	piso=plano(Color("58615a"))
	piso.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	agua=plano(Color("245269"))
	agua.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	agua.visible=false
	var cuerpo:=StaticBody3D.new()
	var colision:=CollisionShape3D.new()
	var forma:=BoxShape3D.new()
	forma.size=Vector3(60,.2,60)
	colision.shape=forma
	colision.position.y=-.1
	cuerpo.add_child(colision)
	mundo.add_child(cuerpo)
	jugador=load("res://jugador/jugador.tscn").instantiate()
	mundo.add_child(jugador)
	jugador.set_physics_process(false)
	jugador.get_node("Camara").set_process(false)
	figura=jugador.modelo
	var equipo: EquipoJugador=jugador.equipo
	for id: String in equipo.catalogo:
		equipo.recibir(id)
		equipo.equipar(id,10)
	figura.mostrar_equipo(equipo)
	arma=jugador._arma_visible
	pet=jugador.acompanante_domador
	pet.set_physics_process(false)
	pet.hide()
	camara=Camera3D.new()
	camara.fov=35
	mundo.add_child(camara)
	camara.current=true
	seguir=figura
	var capa:=CanvasLayer.new()
	root.add_child(capa)
	titulo=Label.new()
	titulo.position=Vector2(20,14)
	titulo.add_theme_font_size_override("font_size",23)
	capa.add_child(titulo)
	detalle=Label.new()
	detalle.position=Vector2(20,680)
	detalle.add_theme_font_size_override("font_size",18)
	capa.add_child(detalle)
	var gestos:=GestosDeCombate.new()
	var domador:=GestosDomador.new()
	mundo.add_child(gestos)
	mundo.add_child(domador)
	blanco=Node3D.new()
	blanco.position=Vector3(0,0,-2.6)
	mundo.add_child(blanco)
	var diana:=MeshInstance3D.new()
	var cilindro:=CylinderMesh.new()
	cilindro.height=1.5
	cilindro.top_radius=.18
	cilindro.bottom_radius=.25
	diana.mesh=cilindro
	diana.position.y=.75
	blanco.add_child(diana)
	var lista:= ["whip","war_spear","trident","greatsword","war_axe","mace_shield","scepter_shield","shortsword_dagger","dual_daggers","bow"]
	for id: String in lista:
		arma.free()
		arma=ArmaDelGuerrero.new()
		arma.instalar(figura,id)
		arma.name="ArmaEquipada"
		figura.animar(.016,Vector3.ZERO,5.5,true,Vector3.ZERO)
		titulo.text=arma.ARMAS.get(id,id)+" · reposo"
		print("REVISION_FASE ",id," reposo")
		await create_timer(.7).timeout
		await foto(id+"_reposo")
		figura.animar(.016,Vector3(0,0,-5.5),5.5,true,Vector3.ZERO)
		titulo.text=arma.ARMAS.get(id,id)+" · marcha"
		await create_timer(.8).timeout
		await foto(id+"_marcha")
		figura.animar(.016,Vector3.ZERO,5.5,true,Vector3.ZERO)
		await create_timer(.25).timeout
		if id=="whip":
			acercamiento=true
			titulo.text="Látigo · salida curva del mango"
			await create_timer(.7).timeout
			await foto("latigo_curva")
			acercamiento=false
			titulo.text="Domador · ataque y recuperación"
			await domador.atacar(arma,figura,blanco,1,gestos)
			await foto("latigo_retorno")
		elif id in ["greatsword","war_axe","mace_shield"]:
			titulo.text=id+" · corte y recuperación"
			await gestos.corte(arma,figura,blanco,false,false,func() -> void:pass)
		elif id in ["war_spear","trident"]:
			titulo.text=id+" · ataque y recuperación"
			await gestos.estocada(arma,figura,blanco,1,false,false,func() -> void:pass)
	figura.hide()
	blanco.hide()
	pet.show()
	pet.set_physics_process(true)
	seguir=pet
	vista_pet=true
	titulo.text="Whiskerwolf · reposo animado"
	detalle.text="Respiración, orejas y cola · cuatro apoyos"
	await create_timer(4.8).timeout
	await foto("whiskerwolf_reposo")
	titulo.text="Whiskerwolf · seguimiento caminando"
	print("REVISION_FASE pet caminar")
	jugador.velocity=Vector3(0,0,-1.8)
	caminando_pet=true
	await create_timer(4).timeout
	await foto("whiskerwolf_marcha")
	caminando_pet=false
	jugador.velocity=Vector3.ZERO
	await create_timer(.5).timeout
	pet.set_physics_process(false)
	pet.hide()
	pet_ataque=load("res://fauna/companeros/figura_whiskerwolf.gd").new()
	pet_ataque.position=pet.position
	mundo.add_child(pet_ataque)
	seguir=pet_ataque
	blanco.position=pet_ataque.position+Vector3(0,0,-2.0)
	blanco.show()
	titulo.text="Whiskerwolf · Acoso y regreso al reposo"
	await domador.acosar(figura,blanco,1,gestos,pet_ataque,"marca_rastreo")
	await create_timer(.5).timeout
	await foto("whiskerwolf_retorno")
	blanco.hide()
	pet_ataque.position.y=0
	pet_ataque.locomocion(0,true)
	piso.hide()
	agua.show()
	titulo.text="Whiskerwolf · nado original conservado"
	detalle.text="El propio clip sumerge el cuerpo; no se modifica su altura"
	await create_timer(1.6).timeout
	await foto("whiskerwolf_nado")
	print("REVISION_APOYOS ",muestras_apoyo.min()," ",muestras_apoyo.max()," n=",muestras_apoyo.size())
	print("REVISION_VISUAL_FINAL")
	seguir=null
	current_scene=null
	root.remove_child(mundo)
	mundo.queue_free()
	pet=null
	pet_ataque=null
	figura=null
	arma=null
	camara=null
	await create_timer(.12).timeout
	quit()
