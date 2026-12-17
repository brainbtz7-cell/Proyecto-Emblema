extends Node3D
## Acabado visual sobre el Albor existente: conserva relieve, vecinos, patio y embarque.
const FACHADA := preload("res://mundo/edificios/fachada_de_junco.gd")
const PERFIL := preload("res://mundo/perfil_visual_regional.gd")
## Área de acabado gráfico; no delimita ni bloquea la exploración.
@export var recinto := Rect2(-42,-165,76,46)
## Semilla y densidad del borde costero, editables sin tocar las misiones.
@export var semilla := 4122026
@export_range(0,160) var matas := 72
## Luz compartida con el estilo aprobado de Junco.
@export var ambiente: Environment = preload("res://mundo/junco/ambiente_junco.tres")
## Separación entre el perfil definido y el exterior del pueblo.
@export var margen_visual := 12.0
## Coordenadas técnicas del recinto, sin cambiar su ubicación en el mapa del acto.
@export var desplazamiento := Vector3(0,0,1500)
## Distribución compartida con el suelo y las migraciones, sin escalar las casas.
@export var distribucion: Resource = preload("res://mundo/albor/distribucion_espacial.tres")
## Mantiene la misma malla y colisión, preparadas fuera del arranque.
@export var terreno_preparado: Resource
var terreno: Terreno
var acceso: BoteDeViaje
var preparada := false

var _terreno: Node3D
var _materiales: Dictionary = {}
var _modelos: Dictionary = {}

func _ready() -> void:
	_terreno = get_parent().get_node("Terreno")
	position = desplazamiento
	terreno = preload("res://mundo/albor/terreno_del_recinto.gd").new() as Terreno
	terreno.name = "Terreno"
	terreno.set("nativo",_terreno)
	terreno.set("desplazamiento",desplazamiento)
	terreno.set("distribucion",distribucion)
	terreno.geometria_preparada=terreno_preparado
	terreno.position = Vector3(0,0,-142)
	terreno.tamano = 140
	add_child(terreno)
	add_to_group("regiones_de_ambiente")
	set_meta("nombre_escenario","Puerto Albor")
	set_meta("pueblo_unificado",true)
	set_meta("ambiente",ambiente)
	set_meta("origen_plano",convertir(Vector3(0,0,-142)))
	set_meta("plano_rect",Rect2(Vector2(-47,-30)*distribucion.separacion,Vector2(86,58)*distribucion.separacion))
	_registrar_calles()
	set_meta("puntos_del_plano",[{"posicion":Vector2(-34,7)*distribucion.separacion,"nombre":"Salida al sendero"},{"posicion":Vector2(26,7)*distribucion.separacion,"nombre":"Barca al Cayo"},{"posicion":Vector2(-11,-19)*distribucion.separacion,"nombre":"Praderas · montaña"}])
	preparar.call_deferred()
	var ingreso := preload("res://mundo/albor/control_de_ingreso.gd").new()
	ingreso.name="ControlDeIngreso"
	add_child(ingreso)
func contiene(p: Vector3) -> bool:
	var q: Vector3 = distribucion.invertir(p-desplazamiento)
	return (recinto.grow(margen_visual).has_point(Vector2(q.x,q.z)) or Rect2(-16,-194,10,38).has_point(Vector2(q.x,q.z))) and p.y<30
func preparar() -> void:
	for i in 4:await get_tree().physics_frame
	_terreno = get_parent().get_node("Terreno")
	var taberna := get_parent().get_node("DescansoAlbor") as Node3D
	taberna.identidad = taberna.identidad.duplicate()
	taberna.identidad.inclinacion_camara = -35.0
	taberna.retiro_de_acceso = 4.2
	FACHADA.adaptar_servicio(taberna,"CasaTaberna",Vector2(12,8))
	# Solo se reemplazan materiales de las construcciones de Albor, nunca de sus actores.
	for construccion in get_parent().get_node("Elementos").get_children():
		if recinto.has_point(Vector2(construccion.position.x,construccion.position.z)):
			_acabados(construccion)
	var intriga := get_parent().get_node("IntrigaAlbor")
	for muro in intriga.get_children():
		if muro is StaticBody3D and (str(muro.name).begins_with("Muro") or muro.name=="PasoAlLider"):_acabados(muro)
	_acabados(taberna.get_node("Sala"))
	_acabados(taberna.get_node("MurosRecortados"))
	_suelo()
	_ambientar()
	_trasladar_recinto()
	PERFIL.registrar(self,contiene,ambiente,320)
	var casas: Array[Dictionary] = []
	for solar: Node3D in get_parent().get_node("Elementos").get_children():
		if solar.get_meta("poblado_visual","")!="Albor":continue
		casas.append({"posicion":Vector2(solar.global_position.x-convertir(Vector3(0,0,-142)).x,solar.global_position.z-desplazamiento.z+142),"planta":solar.get_meta("planta"),"giro":solar.global_rotation.y})
	var posada := get_parent().get_node("DescansoAlbor") as Node3D
	casas.append({"posicion":Vector2(posada.global_position.x-convertir(Vector3(0,0,-142)).x,posada.global_position.z-desplazamiento.z+142),"planta":posada.get("planta"),"giro":posada.global_rotation.y})
	var ayuntamiento := get_node("Ayuntamiento") as Node3D
	var origen: Vector3 = get_meta("origen_plano")
	casas.append({"posicion":Vector2(ayuntamiento.global_position.x-origen.x,ayuntamiento.global_position.z-origen.z),"planta":ayuntamiento.medio*2,"giro":0.0})
	set_meta("casas_del_plano",casas)
	_bordes_del_recinto()
	preload("res://mundo/pueblos/paisaje_del_pueblo.gd").ambientar_albor(self,terreno)
	var salida := preload("res://mundo/albor/salida_a_praderas.gd").new()
	salida.name="SenderoDeSalidaAPraderas"
	add_child(salida)
	preparada = true

func _acabados(nodo: Node) -> void:
	if nodo is MeshInstance3D and nodo.material_override is ShaderMaterial:
		var original := nodo.material_override as ShaderMaterial
		if original.shader.resource_path in ["res://shaders/material_costero.gdshader","res://shaders/toon.gdshader"]:
			var color: Color = original.get_shader_parameter("color")
			var clave := color.to_html()
			if not _materiales.has(clave):
				var material := StandardMaterial3D.new()
				material.albedo_color = color
				material.roughness = .90
				material.albedo_texture = preload("res://mundo/junco_muestra/texturas/madera_color.png")
				material.uv1_triplanar = true
				material.uv1_scale = Vector3.ONE*.65
				_materiales[clave] = material
			nodo.material_override = _materiales[clave]
	for hijo in nodo.get_children():_acabados(hijo)

func _suelo() -> void:
	# Copia los triángulos nativos, sin remuestrear alturas ni añadir cuerpos físicos.
	var original: MeshInstance3D = _terreno.get("_malla")
	var datos := original.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
	var normales: PackedVector3Array = datos[Mesh.ARRAY_NORMAL]
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0,vertices.size(),3):
		var centro := (vertices[i]+vertices[i+1]+vertices[i+2])/3
		if not recinto.grow(3).has_point(Vector2(centro.x,centro.z)):continue
		for k in range(i,i+3):
			superficie.set_normal(normales[k])
			superficie.set_uv(Vector2(vertices[k].x,vertices[k].z))
			superficie.add_vertex(distribuir(vertices[k])+Vector3.UP*.012)
	superficie.generate_tangents()
	var visual := MeshInstance3D.new()
	visual.name = "SueloVisualSinColision"
	visual.mesh = superficie.commit()
	var material := ShaderMaterial.new()
	material.shader = preload("res://mundo/albor/suelo_de_albor.gdshader")
	material.set_shader_parameter("textura",preload("res://mundo/junco_muestra/texturas/suelo_color.png"))
	material.set_shader_parameter("relieve",preload("res://mundo/junco_muestra/texturas/suelo_normal.png"))
	material.set_shader_parameter("desfase",Vector2(desplazamiento.x,desplazamiento.z))
	var esquina := distribuir(Vector3(recinto.position.x,0,recinto.position.y))
	material.set_shader_parameter("recinto",Vector4(esquina.x,esquina.z,recinto.size.x*distribucion.separacion.x,recinto.size.y*distribucion.separacion.y))
	var tramos:=PackedVector4Array()
	for calle: PackedVector2Array in distribucion.calles:
		for i in range(1,calle.size()):
			var a:=distribuir(Vector3(calle[i-1].x,0,calle[i-1].y))
			var b:=distribuir(Vector3(calle[i].x,0,calle[i].y))
			tramos.append(Vector4(a.x,a.z,b.x,b.z))
	material.set_shader_parameter("cantidad_caminos",tramos.size())
	tramos.resize(20)
	material.set_shader_parameter("caminos",tramos)
	var plaza:=distribuir(Vector3(distribucion.plaza.x,0,distribucion.plaza.y))
	material.set_shader_parameter("centro_plaza",Vector2(plaza.x,plaza.z))
	visual.material_override = material
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(visual)

func _prop(nombre: String,p: Vector2,escala: float,giro: float,grupo: Node3D) -> void:
	if not _modelos.has(nombre):_modelos[nombre] = load(FACHADA.BIBLIOTECA+nombre+".glb")
	var modelo := (_modelos[nombre] as PackedScene).instantiate() as Node3D
	modelo.position = distribuir(Vector3(p.x,_terreno.altura_en(p.x,p.y)-.02,p.y))
	modelo.scale = Vector3.ONE*escala
	modelo.rotation.y = giro
	grupo.add_child(modelo)
func _grupo(nombre: String) -> Node3D:
	var grupo := Node3D.new()
	grupo.name = nombre
	add_child(grupo)
	return grupo
func _ambientar() -> void:
	var vegetacion := _grupo("VegetacionDeBorde")
	var rocas := _grupo("RocasDeOrilla")
	var oficios := _grupo("UtileriaDePesca")
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	# Solamente bordes: calle, vecinos, patio del líder, salida y embarque quedan despejados.
	for i in matas:
		var p := Vector2(azar.randf_range(-19,11),azar.randf_range(-159.5,-156.8) if i%2 else azar.randf_range(-124.3,-121.2))
		if _reservado(p):continue
		_prop("Juncal" if i%4==0 else "Matorral",p,azar.randf_range(.55,1.0),azar.randf()*TAU,vegetacion)
	for p in [Vector2(-35,-162),Vector2(-37,-116),Vector2(15,-161),Vector2(17,-119)]:
		_prop("ArbolCostero",p,azar.randf_range(1.15,1.45),azar.randf()*TAU,vegetacion)
	for i in 20:
		var p := Vector2(azar.randf_range(15,18),azar.randf_range(-157,-149) if i%2 else azar.randf_range(-133,-124))
		_prop("Roca",p,azar.randf_range(.65,1.3),azar.randf()*TAU,rocas)
	_prop("SecaderoDeRed",Vector2(17,-131),.65,.2,oficios)
	_prop("Cargas",Vector2(13,-147),.8,.15,oficios)
	_prop("Cargas",Vector2(14,-151),.8,-.35,oficios)

func _reservado(p: Vector2) -> bool:
	if Rect2(distribucion.patio-Vector2(8,7.5),Vector2(16,15)).has_point(p):return true
	for casa: Vector2 in distribucion.solares.values():
		if absf(p.x-casa.x)<5 and absf(p.y-casa.y)<5.5:return true
	var posada: Vector2=distribucion.actores["DescansoAlbor"]
	if absf(p.x-posada.x)<5 and absf(p.y-posada.y)<6:return true
	for calle: PackedVector2Array in distribucion.calles:
		for i in range(1,calle.size()):
			if Geometry2D.get_closest_point_to_segment(p,calle[i-1],calle[i]).distance_to(p)<4:return true
	return false

func distribuir(p: Vector3) -> Vector3:
	return distribucion.distribuir(p)

func convertir(p: Vector3) -> Vector3:
	return distribuir(p)+desplazamiento

func adaptar_posicion_anterior(p: Vector2) -> Vector2:
	var local := p-Vector2(desplazamiento.x,desplazamiento.z)
	if not recinto.grow(margen_visual).has_point(local):return p
	var q := convertir(Vector3(local.x,0,local.y))
	return Vector2(q.x,q.z)
func _trasladar_recinto() -> void:
	var mundo := get_parent()
	var fuentes: Array[Node3D] = []
	for construccion: Node3D in mundo.get_node("Elementos").get_children():
		if recinto.has_point(Vector2(construccion.position.x,construccion.position.z)):
			if construccion.has_meta("tramo_pasarela"):
				# Recalcular ambos extremos evita huecos al separar las construcciones del pueblo.
				var tramo: Array = construccion.get_meta("tramo_pasarela")
				var elementos := mundo.get_node("Elementos")
				elementos._pasarela(convertir(tramo[0]),convertir(tramo[1]),tramo[2],tramo[3])
				var nueva := elementos.get_child(elementos.get_child_count()-1) as Node3D
				_acabados(nueva)
				fuentes.append(nueva)
				construccion.free()
				continue
			var antes := Vector2(construccion.position.x,construccion.position.z)
			var traslados: Dictionary=distribucion.solares.merged(distribucion.utileria)
			for origen: Vector2 in traslados:
				if antes.distance_to(origen)>.1:continue
				var destino: Vector2 = traslados[origen]
				construccion.position += Vector3(destino.x-antes.x,_terreno.altura_en(destino.x,destino.y)-_terreno.altura_en(antes.x,antes.y),destino.y-antes.y)
				if distribucion.giros.has(origen):construccion.rotation.y=distribucion.giros[origen]
			construccion.position = convertir(construccion.position)
			fuentes.append(construccion)
	for nombre in ["HabitanteDeAlbor","Barquero","Pescadora","InstructorAlbor","MercaderAlbor","DescansoAlbor","BoteAlCayo","LlegadaAlbor","PuertoAlbor","PobladoAlbor"]:
		var actor := mundo.get_node(nombre) as Node3D
		if distribucion.actores.has(nombre):
			var destino: Vector2 = distribucion.actores[nombre]
			actor.position = Vector3(destino.x,_terreno.altura_en(destino.x,destino.y)+(.05 if nombre!="DescansoAlbor" else 0),destino.y)
		actor.position = convertir(actor.position)
		var figura := actor.get_node_or_null("Modelo") as Node3D
		if figura!=null and distribucion.actores.has(nombre):
			var centro_calle := convertir(Vector3(distribucion.actores[nombre].x,0,-142))
			centro_calle.y = figura.global_position.y
			if figura.global_position.distance_to(centro_calle)>.1:figura.look_at(centro_calle,Vector3.UP)
	for ruta: String in ["IntrigaAlbor/HabitanteDesconfiado","IntrigaAlbor/TablonAlbor"]:
		var actor := mundo.get_node(ruta) as Node3D
		var p: Vector2 = distribucion.actores[ruta]
		actor.global_position = convertir(Vector3(p.x,_terreno.altura_en(p.x,p.y)+.05,p.y))
	fuentes.append(mundo.get_node("DescansoAlbor/Exterior"))
	for hijo in mundo.get_node("IntrigaAlbor").get_children():
		if hijo is StaticBody3D and (str(hijo.name).begins_with("Muro") or hijo.name=="PasoAlLider"):fuentes.append(hijo)
	var ayuntamiento := preload("res://mundo/albor/ayuntamiento.gd").new()
	ayuntamiento.name = "Ayuntamiento"
	ayuntamiento.intriga = mundo.get_node("IntrigaAlbor")
	ayuntamiento.distribucion = distribucion
	ayuntamiento.terreno = _terreno as Terreno
	add_child(ayuntamiento)
	fuentes.append(ayuntamiento)
	# Los habitantes llegaron antes que la plataforma; renovar su apoyo en el pavimento cívico.
	mundo.get_node("IntrigaAlbor")._lider._apoyar_en_el_suelo()
	for vecino: Node3D in mundo.get_node("IntrigaAlbor")._bloqueadores:vecino._apoyar_en_el_suelo()
	var vista:=preload("res://mundo/pueblos/presentacion_de_pueblo.gd").vista(self,fuentes,-desplazamiento)
	var suelo:=get_node("SueloVisualSinColision") as MeshInstance3D
	var copia:=suelo.duplicate() as MeshInstance3D
	copia.name="SueloDeLaVistaExterior"
	copia.material_override=suelo.material_override.duplicate()
	copia.material_override.set_shader_parameter("desfase",Vector2.ZERO)
	vista.add_child(copia)
	copia.global_transform=suelo.global_transform
	copia.global_position-=desplazamiento
	# La vista exterior ya está en coordenadas continentales: se guarda bajo el mundo.
	get_node("VistaExteriorSinInteracciones").reparent(mundo,true)
	mundo.get_node("DescansoAlbor").terreno_local = terreno
	preload("res://mundo/costa/agua_de_recinto.gd").crear(self,terreno,mundo.get_node("Jugador"),Rect2(-196,1304,392,392))
	var montaje := preload("res://mundo/pueblos/presentacion_de_pueblo.gd")
	var llegada := montaje.entrada(self,"EntradaDesdeSendero",distribuir(Vector3(-29,_terreno.altura_en(-29,-140)+.15,-140)))
	var retorno := montaje.entrada(mundo,"RetornoDeAlbor",Vector3(-44,_terreno.altura_en(-44,-132)+.15,-132))
	acceso = montaje.paso(mundo,"EntradaAPuertoAlbor",Vector3(-38,_terreno.altura_en(-38,-132),-132),-PI/2,llegada,"Puerto Albor")
	acceso.cadena_requerida = preload("res://encargos/cadenas/puerto_junco.tres")
	acceso._actualizar()
	montaje.paso(self,"SalidaAlSendero",distribuir(Vector3(-34,_terreno.altura_en(-34,-135),-135)),PI/2,retorno,"Sendero de los Faros")
	var llegada_norte := montaje.entrada(self,"EntradaDesdePraderas",distribuir(Vector3(-11,_terreno.altura_en(-11,-158)+.15,-158)))
	var retorno_norte := montaje.entrada(mundo,"RetornoDeAlborAPraderas",Vector3(-48,_terreno.altura_en(-48,-160)+.15,-160))
	var salida_norte := montaje.paso(self,"SalidaAPraderas",distribuir(Vector3(-11,_terreno.altura_en(-11,-161),-161)),0,retorno_norte,"Praderas de Piedra")
	salida_norte.cadena_requerida = preload("res://encargos/cadenas/puerto_albor.tres")
	salida_norte._actualizar()
	var entrada_norte := montaje.paso(mundo,"EntradaAAlborDesdePraderas",Vector3(-43,_terreno.altura_en(-43,-160),-160),-PI/2,llegada_norte,"Puerto Albor")
	entrada_norte.cadena_requerida = salida_norte.cadena_requerida
	entrada_norte._actualizar()

func _registrar_calles() -> void:
	var calles: Array[Dictionary]=[]
	var origen:=distribuir(Vector3(0,0,-142))
	for i in distribucion.calles.size():
		var puntos: Array=[]
		for p: Vector2 in distribucion.calles[i]:
			var q:=distribuir(Vector3(p.x,0,p.y))-origen
			puntos.append([q.x,q.z])
		calles.append({"id":"albor_calle_%d"%i,"ancho":5 if i==0 else 4,"puntos":puntos})
	set_meta("calles_del_plano",calles)

func _physics_process(_delta: float) -> void:
	if not preparada:return
	var jugador := get_parent().get_node("Jugador") as CharacterBody3D
	if recinto.has_point(Vector2(jugador.global_position.x,jugador.global_position.z)) and not Interfaz.ocupada():acceso._al_usar(jugador)

func _bordes_del_recinto() -> void:
	var borde := _grupo("BordesNaturales")
	for lado in [-1,1]:
		for i in 24:
			var p := Vector2(-40+i*2.8,-164 if lado==-1 else -117)
			if lado==-1 and absf(p.x+11)<4.8:continue
			var nodo := (preload("res://mundo/junco_muestra/modelos/Roca.glb") as PackedScene).instantiate() as Node3D
			nodo.position = distribuir(Vector3(p.x,_terreno.altura_en(p.x,p.y)-.1,p.y))
			nodo.scale = Vector3(1.6,2.5,1.3)
			nodo.rotation.y = i*.73
			borde.add_child(nodo)
			var cuerpo := StaticBody3D.new()
			cuerpo.position = nodo.position+Vector3.UP*.6
			var forma := CollisionShape3D.new()
			var caja := BoxShape3D.new()
			caja.size = Vector3(3.2*distribucion.separacion.x,2.2,1.6)
			forma.shape = caja
			cuerpo.add_child(forma)
			borde.add_child(cuerpo)
	for z in range(-159,-117,3):
		if absf(z+135)<4:continue
		var p := Vector2(-40,z)
		_prop("Valla",p,1,PI/2,borde)
		var cuerpo := StaticBody3D.new()
		cuerpo.add_to_group("sin_superficie_de_apoyo")
		cuerpo.position = distribuir(Vector3(p.x,_terreno.altura_en(p.x,p.y)+3.0,p.y))
		var forma := CollisionShape3D.new()
		var caja := BoxShape3D.new()
		caja.size = Vector3(.18,8.0,3.0*distribucion.separacion.y)
		forma.shape = caja
		cuerpo.add_child(forma)
		borde.add_child(cuerpo)
