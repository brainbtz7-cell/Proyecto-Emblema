extends SceneTree
## Reproduce la aparición y prueba la física del cerco sin construir el mundo de Salbruma.
class Piso extends Terreno:
	func _ready() -> void:pass
	func altura_en(x: float,z: float) -> float:return 7+x*.3+z*.01
class Ciudad extends Node3D:
	var distribucion: Resource=preload("res://mundo/albor/distribucion_espacial.tres")
	var _terreno: Terreno
	func distribuir(p: Vector3) -> Vector3:return distribucion.distribuir(p)
	func convertir(p: Vector3) -> Vector3:return distribuir(p)+Vector3(0,0,1500)
class Paso extends Node3D:
	var _limite: Area3D
	var _forma_cerco: CollisionShape3D
const TESTIGO=preload("res://encargos/puerto_albor_testigo_silenciado.tres")
var gestor: Node
var interfaz: Node
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles+=1
	if not valor:fallos+=1
	print("ALBOR_CIERRES: ",texto," = ",valor)
func cuadros(n:=4) -> void:
	for i in n:await physics_frame
func atraviesa(a: Vector3,b: Vector3) -> bool:
	return root.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1)).is_empty()
func paso_minimo() -> Node3D:
	var paso:=Paso.new();paso._limite=Area3D.new();paso.add_child(paso._limite)
	var disparador:=CollisionShape3D.new();disparador.shape=BoxShape3D.new();paso._limite.add_child(disparador)
	paso._forma_cerco=CollisionShape3D.new();paso._forma_cerco.shape=BoxShape3D.new();var cuerpo:=StaticBody3D.new();paso.add_child(cuerpo);cuerpo.add_child(paso._forma_cerco)
	return paso
func correr() -> void:
	Sonido.silencio=true;root.get_node("Guardado").automatico=false
	gestor=root.get_node("Encargos");interfaz=root.get_node("Interfaz")
	var mundo:=Node3D.new();root.add_child(mundo)
	var piso:=Piso.new();piso.name="Terreno";mundo.add_child(piso)
	var ciudad:=Ciudad.new();ciudad.name="Albor";ciudad._terreno=Piso.new();mundo.add_child(ciudad);ciudad.add_child(ciudad._terreno)
	# La referencia del pueblo incluye la separación de solares; el continente no.
	var local: Terreno=load("res://mundo/albor/perfil_del_suelo.gd").new();local.fuente=piso;ciudad._terreno=local;ciudad.add_child(local)
	var intriga=load("res://herramientas/dobles/intriga_albor_acotada.gd").new()
	intriga._mundo=mundo;intriga._terreno=piso;intriga.fixture=mundo
	var modelo:=Node3D.new();var figura:=PackedScene.new();figura.pack(modelo);modelo.free();intriga.figura_del_sicario=figura
	var cayo:=TrazadoSalbruma.CAYO+Vector2(3.5,1)
	var punto: Vector3=intriga._suelo(cayo)
	verificar(absf(punto.y-piso.altura_en(cayo.x,cayo.y)-.05)<.001,"sicario usa altura continental exacta del cayo")
	verificar(absf(punto.y-local.altura_en(cayo.x,cayo.y)-.05)>.1,"el caso detecta la diferencia con el suelo separado de Albor")
	var pueblo:=Vector2(-5,-140);var convertido: Vector3=intriga._suelo(pueblo)
	verificar(convertido.z>1000 and absf(convertido.y-local.altura_en(pueblo.x,pueblo.y)-.05)<.001,"los vecinos del pueblo conservan su suelo y recinto")
	gestor.desde_diccionario({"encargos":[{"id":str(TESTIGO.id),"estado":1,"avance":0}]})
	gestor.cambiado.connect(intriga._actualizar)
	intriga._actualizar_rivales();verificar(intriga._sicario==null,"no aparece antes de examinar el cuerpo")
	intriga._investigar_cuerpo(null)
	interfaz.dialogo._terminar_de_escribir();interfaz.dialogo._seguir_dialogo();await process_frame
	verificar(is_instance_valid(intriga._sicario) and gestor.contado(TESTIGO,&"cuerpo"),"el evento real de examinar crea al sicario")
	var sicario: CharacterBody3D=intriga._sicario;sicario.set_physics_process(false)
	verificar(sicario._hogar.distance_to(punto)<.001 and sicario.position.distance_to(punto)<.001,"su hogar queda sobre el cayo desde ready")
	verificar(sicario.get_node("Interactuable").usado.is_connected(intriga._enfrentar_sicario),"interacción conectada al diálogo y combate existentes")
	intriga._actualizar_rivales();verificar(intriga._sicario==sicario,"repetir la actualización no duplica el encuentro")
	sicario.free();gestor.desde_diccionario({"encargos":[{"id":str(TESTIGO.id),"estado":1,"avance":1,"elementos":["cuerpo"]}]})
	verificar(is_instance_valid(intriga._sicario) and intriga._sicario._hogar.distance_to(punto)<.001,"continuar tras examinar restaura el encuentro en el apoyo correcto")
	intriga._sicario.set_physics_process(false);intriga._sicario.free()
	gestor.desde_diccionario({"encargos":[{"id":str(TESTIGO.id),"estado":1,"avance":2,"elementos":["cuerpo","sicario"]}]})
	verificar(not is_instance_valid(intriga._sicario),"victoria guardada no repite el premio ni el rival")
	gestor.cambiado.disconnect(intriga._actualizar);intriga.free();mundo.free();gestor.desde_diccionario({})
	var fixture:=Ciudad.new();fixture._terreno=Piso.new();fixture.add_child(fixture._terreno);root.add_child(fixture)
	var limites: Resource=load("res://mundo/albor/limites_de_albor.tres")
	var cerco=load("res://mundo/albor/limite_del_sendero.gd").new();cerco.albor=fixture;fixture.add_child(cerco)
	var sellos=load("res://mundo/albor/limite_del_sendero.gd").new();sellos.albor=fixture;sellos.solo_sellos_exteriores=true;sellos.position.x=200;fixture.add_child(sellos)
	await cuadros()
	var norte: Vector2=limites.abertura_norte(fixture.distribucion)
	verificar((norte.y-norte.x)*fixture.distribucion.separacion.x<limites.ancho_ramal+2*limites.separacion_lateral-limites.grosor_lateral,"el vano norte queda dentro de las paredes, sin rendijas laterales")
	for x: float in [norte.x-.15,norte.y+.15]:
		var origen:=fixture.distribuir(Vector3(x,fixture._terreno.altura_en(x,-169)+1,-169))
		verificar(not atraviesa(origen+Vector3(0,0,-2),origen+Vector3(0,0,2)),"física cierra la unión lateral norte: "+str(x))
	var centro:=fixture.distribuir(Vector3(-11,fixture._terreno.altura_en(-11,-169)+1,-169))
	verificar(atraviesa(centro+Vector3(0,0,-2),centro+Vector3(0,0,2)),"el camino norte visitable conserva su paso central")
	verificar(not atraviesa(centro+Vector3(200,0,-2),centro+Vector3(200,0,2)),"la vista exterior bloquea el hueco norte sin transición")
	var ribera:=fixture.distribuir(Vector3(21,fixture._terreno.altura_en(21,-142.5)+1,-142.5))
	verificar(atraviesa(ribera+Vector3(-2,0,0),ribera+Vector3(2,0,0)),"el muelle real conserva su acceso")
	verificar(not atraviesa(ribera+Vector3(198,0,0),ribera+Vector3(202,0,0)),"la maqueta exterior cierra la entrada falsa por el muelle")
	for ancho: float in [6.0,limites.ancho_ramal+2]:
		var paso:=paso_minimo();fixture.add_child(paso);limites.ajustar_transicion(paso,ancho)
		var forma: CollisionShape3D=paso._limite.get_child(0);var caja:=forma.shape as BoxShape3D
		verificar(caja.size.x>=ancho and forma.position.y+caja.size.y*.5>6 and forma.position.y-caja.size.y*.5<0,"transición cubre laterales, salto y nado: "+str(ancho))
		verificar((paso._forma_cerco.shape as BoxShape3D).size.y==caja.size.y,"bloqueo y disparador comparten altura: "+str(ancho))
		paso.free()
	verificar(limites.dentro_de_vista_cerrada(Vector2(-6,-142),fixture.distribucion),"se identifica un guardado atrapado en la maqueta")
	verificar(not limites.dentro_de_vista_cerrada(Vector2(-6,1358),fixture.distribucion) and not limites.dentro_de_vista_cerrada(Vector2(20,-103),fixture.distribucion),"la recuperación excluye la ciudad real y el cayo")
	for ruta: String in ["res://mundo/albor/albor.gd","res://mundo/albor/salida_a_praderas.gd","res://mundo/salbruma/salbruma.gd"]:
		var codigo: Script=load(ruta)
		verificar(codigo!=null and codigo.can_instantiate(),"compila el enlace real: "+ruta)
	fixture.free();await process_frame
	print("SICARIO_CIERRES_FINAL controles=",controles," fallos=",fallos);quit(fallos)
