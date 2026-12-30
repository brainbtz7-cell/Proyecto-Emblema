extends Node3D
## Acabado visual sobre el Albor existente: conserva relieve, vecinos, patio y embarque.
const FACHADA := preload("res://mundo/edificios/fachada_de_junco.gd")
const PERFIL := preload("res://mundo/perfil_visual_regional.gd")
const MODULOS := preload("res://mundo/albor/modelos/catalogo_meshy.gd")
## Área de acabado gráfico; no delimita ni bloquea la exploración.
@export var recinto := Rect2(-42,-165,76,46)
## Semilla y densidad del borde costero, editables sin tocar las misiones.
@export var semilla := 4122026
@export_range(0,160) var matas := 72
## Solar nativo del cobertizo; no mueve el muelle ni sus interacciones.
@export var solar_cobertizo := Vector2(16,-132)
## Tamaño de las rocas nuevas del ramal, independiente de sus límites técnicos.
@export_range(.1,1.5) var escala_taludes := .34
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
var _posicion_revisada := false

var _terreno: Node3D
var _materiales: Dictionary = {}
var _modelos: Dictionary = {}

func _ready() -> void:
	_terreno = get_parent().get_node("Terreno")
	var referencia:=preload("res://mundo/albor/perfil_del_suelo.gd").new()
	referencia.name="SueloDeReferencia"
	referencia.preparar(_terreno)
	add_child(referencia)
	_terreno=referencia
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
	_modulos_de_oficio()
	_trasladar_recinto()
	_animar_oficios(intriga,taberna)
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

func _animar_oficios(intriga: Node3D,taberna: Node3D) -> void:
	var mundo := get_parent()
	for fila: Array in [
		["HabitanteDeAlbor",&"vecino"],["Barquero",&"barquero"],
		["Pescadora",&"redes"],["InstructorAlbor",&"instructor"],["MercaderAlbor",&"mercader"],
	]:
		var actor := mundo.get_node(fila[0]) as Node3D
		FiguraHabitante.asignar_oficio(actor,fila[1],actor.get("nombre"))
	var lider: Node3D=intriga._lider
	FiguraHabitante.asignar_oficio(lider,&"lider",lider.nombre)
	var vecino: Node3D=intriga.get_node("HabitanteDesconfiado")
	FiguraHabitante.asignar_oficio(vecino,&"vecino",vecino.nombre)
	for testigo: Node3D in intriga._bloqueadores:
		FiguraHabitante.asignar_oficio(testigo,&"vecino",testigo.get("nombre"))
	FiguraHabitante.asignar_oficio(taberna,&"tabernera",taberna.nombre)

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
	# El acabado comparte los vértices y cotas de la colisión adaptada; no añade otro cuerpo.
	var original: MeshInstance3D = _terreno.get("_malla")
	var datos := original.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
	var superficie := SurfaceTool.new()
	superficie.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0,vertices.size(),3):
		var centro := (vertices[i]+vertices[i+1]+vertices[i+2])/3
		if not recinto.grow(3).has_point(Vector2(centro.x,centro.z)):continue
		for k in range(i,i+3):
			superficie.set_uv(Vector2(vertices[k].x,vertices[k].z))
			var punto:=vertices[k]
			punto.y=_terreno.altura_en(punto.x,punto.z)
			superficie.add_vertex(distribuir(punto)+Vector3.UP*.012)
	superficie.generate_normals()
	superficie.generate_tangents()
	var visual := MeshInstance3D.new()
	visual.name = "SueloVisualSinColision"
	# El acabado ahora pertenece al terreno compartido; evita una segunda placa superpuesta.
	visual.visible=false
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
	var modelo: Node3D
	if nombre == "ArbolCostero":
		modelo = preload("res://mundo/costa/palmeras_de_playa.gd").crear(roundi(giro * 5.0), escala)
	elif nombre == "Roca":
		modelo = preload("res://mundo/costa/catalogo_rocas_recibidas.gd").crear(Vector3(2.2, .9, 2.2) * escala, roundi(giro * 5.0) % 2, false)
	else:
		if not _modelos.has(nombre):_modelos[nombre] = load(FACHADA.BIBLIOTECA+nombre+".glb")
		modelo = (_modelos[nombre] as PackedScene).instantiate() as Node3D
		modelo.scale = Vector3.ONE * escala
	modelo.position = distribuir(Vector3(p.x,_terreno.altura_en(p.x,p.y)-.02,p.y))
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
	for p in [Vector2(-35,-162),Vector2(-35,-113),Vector2(15,-161),Vector2(17,-119)]:
		_prop("ArbolCostero",p,azar.randf_range(1.15,1.45),azar.randf()*TAU,vegetacion)
	for i in 20:
		var p := Vector2(azar.randf_range(15,18),azar.randf_range(-157,-149) if i%2 else azar.randf_range(-133,-124))
		if p.distance_to(solar_cobertizo)<4:continue
		_prop("Roca",p,azar.randf_range(.65,1.3),azar.randf()*TAU,rocas)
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
				var extremos: Array[Vector3]=[tramo[0],tramo[1]]
				for i in 2:
					var p:=extremos[i]
					p.y=maxf(p.y,1.4) # El tablero conserva su cota sobre el agua, no sigue el fondo del río.
					extremos[i]=p
				elementos._pasarela(convertir(extremos[0]),convertir(extremos[1]),tramo[2],tramo[3])
				var nueva := elementos.get_child(elementos.get_child_count()-1) as Node3D
				_acabados(nueva)
				fuentes.append(nueva)
				construccion.free()
				continue
			var antes := Vector2(construccion.position.x,construccion.position.z)
			if not construccion.get_meta("flotante",false):
				construccion.position.y+=_terreno.altura_en(antes.x,antes.y)-get_parent().get_node("Terreno").altura_en(antes.x,antes.y)
			if construccion.get_meta("poblado_visual","")=="Albor":
				var anterior:=construccion.get_node_or_null("FachadaAlbor")
				if anterior:anterior.free()
				var alto:=2.8
				for cuerpo: CollisionShape3D in construccion.find_children("*","CollisionShape3D",true,false):
					if cuerpo.shape is BoxShape3D and cuerpo.shape.size.y>1.5:alto=cuerpo.shape.size.y
				var planta: Vector2=construccion.get_meta("planta")*1.12
				construccion.set_meta("planta",planta)
				for cuerpo: CollisionShape3D in construccion.find_children("*","CollisionShape3D",true,false):
					if cuerpo.get_parent().get_parent()==construccion:cuerpo.get_parent().queue_free()
				var galeria_anterior:=construccion.get_node_or_null("GaleriaDeJunco")
				if galeria_anterior:galeria_anterior.free()
				var modelo:=MODULOS.vivienda_habitable(planta)
				construccion.add_child(modelo)
				var interior:=preload("res://mundo/albor/interior_habitable.gd").new()
				interior.name="InteriorHabitable";interior.planta=planta;interior.modelo=modelo
				construccion.add_child(interior)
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
		if not distribucion.actores.has(nombre) and nombre not in ["BoteAlCayo","LlegadaAlbor"]:actor.position.y+=_terreno.altura_en(actor.position.x,actor.position.z)-mundo.get_node("Terreno").altura_en(actor.position.x,actor.position.z)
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
	var porton:=mundo.get_node("IntrigaAlbor/PasoAlLider") as Node3D
	fuentes.append(porton)
	var ayuntamiento := preload("res://mundo/albor/ayuntamiento.gd").new()
	ayuntamiento.name = "Ayuntamiento"
	ayuntamiento.intriga = mundo.get_node("IntrigaAlbor")
	ayuntamiento.distribucion = distribucion
	ayuntamiento.terreno = _terreno as Terreno
	add_child(ayuntamiento)
	fuentes.append(ayuntamiento.techo)
	fuentes.append(get_node("CobertizoDelMuelle"))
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
	(acceso._forma_cerco.shape as BoxShape3D).size.y=10
	acceso._forma_cerco.position.y=4
	acceso._actualizar()
	var salida_sendero:=montaje.paso(self,"SalidaAlSendero",distribuir(Vector3(-40,_terreno.altura_en(-40,-135),-135)),PI/2,retorno,"Sendero de los Faros")
	preload("res://mundo/albor/limites_de_albor.tres").ajustar_transicion(salida_sendero,6.0)
	var llegada_norte := montaje.entrada(self,"EntradaDesdePraderas",distribuir(Vector3(-11,_terreno.altura_en(-11,-158)+.15,-158)))
	var retorno_norte := montaje.entrada(mundo,"RetornoDeAlborAPraderas",Vector3(-48,_terreno.altura_en(-48,-160)+.15,-160))
	var salida_norte := montaje.paso(self,"SalidaAPraderas",distribuir(Vector3(-11,_terreno.altura_en(-11,-161),-161)),0,retorno_norte,"Praderas de Piedra")
	salida_norte.cadena_requerida = preload("res://encargos/cadenas/puerto_albor.tres")
	salida_norte._actualizar()
	var entrada_norte := montaje.paso(mundo,"EntradaAAlborDesdePraderas",Vector3(-43,_terreno.altura_en(-43,-160),-160),-PI/2,llegada_norte,"Puerto Albor")
	entrada_norte.cadena_requerida = salida_norte.cadena_requerida
	entrada_norte._actualizar()

func _modulos_de_oficio() -> void:
	var puesto:=MODULOS.crear("cobertizo_trabajo")
	puesto.name="CobertizoDelMuelle"
	var p:=solar_cobertizo
	var cota:=-INF
	for x: float in [-2,2]:
		for z: float in [-3,3]:cota=maxf(cota,_terreno.altura_en(p.x+x,p.y+z))
	puesto.position=distribuir(Vector3(p.x,cota-.27,p.y))
	puesto.rotation.y=-PI/2
	add_child(puesto)
	var suelo:=StaticBody3D.new()
	suelo.name="PlataformaDelCobertizo"
	var forma:=CollisionShape3D.new()
	var caja:=BoxShape3D.new()
	caja.size=Vector3(5.4,.12,3.5)
	forma.shape=caja
	suelo.position.y=.24
	suelo.add_child(forma)
	puesto.add_child(suelo)
	_rampa_del_cobertizo(puesto)
	var red: Node3D=(preload("res://mundo/junco_muestra/modelos/SecaderoDeRed.glb") as PackedScene).instantiate()
	red.name="RedReparadaDelCobertizo"
	red.position=Vector3(0,.3,-.8)
	red.scale=Vector3.ONE*.65
	puesto.add_child(red)
	for i in 6:
		var roca:=MODULOS.crear("roca_talud")
		roca.name="TaludMeshy%d"%i
		var q:=Vector2(-18 if i%2==0 else -4,-164-i*3.3)
		roca.position=distribuir(Vector3(q.x,_terreno.altura_en(q.x,q.y)-.1,q.y))
		roca.scale=Vector3.ONE*escala_taludes
		roca.rotation.y=i*.9
		get_node("RocasDeOrilla").add_child(roca)

func _rampa_del_cobertizo(puesto: Node3D) -> void:
	var puntos:=PackedVector3Array()
	var superficie:=PackedVector3Array()
	for x: float in [-1.5,1.5]:
		for z: float in [1.45,3.3]:
			var nativo: Vector3=distribucion.invertir(puesto.transform*Vector3(x,0,z))
			var alto: float=.3 if z<2 else _terreno.altura_en(nativo.x,nativo.z)+.015-puesto.position.y
			var punto:=Vector3(x,alto,z)
			superficie.append(punto)
			puntos.append(punto)
			puntos.append(punto-Vector3.UP*.18)
	var cuerpo:=StaticBody3D.new()
	cuerpo.name="RampaDelCobertizo"
	var colision:=CollisionShape3D.new()
	var forma:=ConvexPolygonShape3D.new()
	forma.points=puntos
	colision.shape=forma
	cuerpo.add_child(colision)
	puesto.add_child(cuerpo)
	var material:=StandardMaterial3D.new()
	material.albedo_color=Color("8b7150")
	material.albedo_texture=preload("res://mundo/junco_muestra/texturas/madera_color.png")
	material.roughness=.93
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	var constructor:=SurfaceTool.new()
	constructor.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in [0,1,2,2,1,3]:
		constructor.set_uv(Vector2(superficie[i].x,superficie[i].z))
		constructor.add_vertex(superficie[i])
	constructor.generate_normals()
	var vista:=MeshInstance3D.new()
	vista.mesh=constructor.commit()
	vista.material_override=material
	cuerpo.add_child(vista)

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
	if not _posicion_revisada and not Guardado._restaurando and contiene(jugador.global_position):
		var p:=jugador.global_position
		var altura:=terreno.altura_en(p.x,p.z)
		if p.y<altura-.15:jugador.teletransportar(Vector3(p.x,altura+.08,p.z))
		_posicion_revisada=true
	if recinto.has_point(Vector2(jugador.global_position.x,jugador.global_position.z)) and not Interfaz.ocupada():acceso._al_usar(jugador)

func _bordes_del_recinto() -> void:
	var borde := _grupo("BordesNaturales")
	# Rocas dispersas fuera del cerco; no se mezclan con postes ni forman otra pared.
	for lado in [-1,1]:
		for i in 9:
			var x: float=-36+i*6.2
			if lado==1 and x>0:continue
			if lado==-1 and absf(x+11)<7:continue
			var z: float=-173 if lado==-1 else -113
			var alto: float=_terreno.altura_en(x,z)
			if alto<.1:continue
			var nodo := preload("res://mundo/costa/catalogo_rocas_recibidas.gd").crear(Vector3(2.0,1.25,1.8),i%2,false)
			nodo.position=distribuir(Vector3(x,alto-.08,z));nodo.scale=Vector3(1.0,1.1,.85);nodo.rotation.y=i*.73
			borde.add_child(nodo)
	var limite:=preload("res://mundo/albor/limite_del_sendero.gd").new()
	limite.name="CercoDeAccesoAlSendero"
	limite.albor=self
	borde.add_child(limite)
	# La vista exterior comparte el cierre físico, sin convertir sus casas en otra ciudad visitable.
	var exterior:=Node3D.new();exterior.name="CierresDeVistaAlbor";get_parent().add_child(exterior)
	for original: StaticBody3D in borde.find_children("*","StaticBody3D",true,false):
		var copia:=original.duplicate() as StaticBody3D
		exterior.add_child(copia);copia.global_transform=original.global_transform
		copia.global_position-=desplazamiento
	for original: MeshInstance3D in borde.find_children("*","MeshInstance3D",true,false):
		var copia:=MeshInstance3D.new();copia.mesh=original.mesh;copia.material_override=original.material_override
		for i in original.mesh.get_surface_count():copia.set_surface_override_material(i,original.get_surface_override_material(i))
		exterior.add_child(copia);copia.global_transform=original.global_transform;copia.global_position-=desplazamiento
	var sellos:=preload("res://mundo/albor/limite_del_sendero.gd").new()
	sellos.name="SellosDeLaVistaExterior";sellos.albor=self;sellos.solo_sellos_exteriores=true
	exterior.add_child(sellos)
	var punto: Vector3=distribuir(Vector3(-40,0,-135))
	preload("res://mundo/albor/limites_de_albor.tres").ajustar_transicion(acceso,6.0)
	acceso.position=Vector3(punto.x-.6,get_parent().get_node("Terreno").altura_en(punto.x-.6,punto.z),punto.z)
	get_parent().get_node("RetornoDeAlbor").position=Vector3(punto.x-4,get_parent().get_node("Terreno").altura_en(punto.x-4,punto.z)+.15,punto.z)
