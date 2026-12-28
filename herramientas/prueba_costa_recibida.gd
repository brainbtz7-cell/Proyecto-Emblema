extends "res://herramientas/prueba_tablones_y_accesos.gd"
var recursos: Node3D
func preparar() -> void:
 guardado=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://costa_recibida.json"
 gestor=root.get_node("Encargos");interfaz=root.get_node("Interfaz");interfaz.establecer_en_menu_principal(false)
 Sonido.silencio=true;gestor.desde_diccionario({"encargos":registros_previos()})
 change_scene_to_file("res://mundo/salbruma/salbruma.tscn");await scene_changed
 mundo=current_scene;jugador=mundo.get_node("Jugador");jugador.get_node("AvistamientoDeFauna").set_physics_process(false)
 for i in 1800:
  recursos=mundo.get_node_or_null("AcabadoCostero/RecursosRecibidos")
  if recursos and recursos.preparada:break
  await process_frame
 verificar(recursos!=null and recursos.preparada,"costa recibida lista")
 await cuadros(15)
func andar_puente(puente: Node3D,inverso: bool) -> void:
 var sentido:=-1.0 if inverso else 1.0
 var a:=puente.to_global(Vector3(-sentido*(puente.largo*.5+1),.3,0))
 var b:=puente.to_global(Vector3(sentido*(puente.largo*.5+1),.3,0))
 jugador.teletransportar(a);jugador.camara.rotation.y=0;await cuadros(25)
 var limite:=Time.get_ticks_msec()+int((puente.largo+5)/jugador.velocidad*1600)
 var sin_apoyo:=0;var maximo_sin_apoyo:=0;var nado:=false
 while Vector2(jugador.global_position.x-b.x,jugador.global_position.z-b.z).length()>.25 and Time.get_ticks_msec()<limite:
  var direccion:=b-jugador.global_position;direccion.y=0;jugador.camara.rotation.y=0;mover(direccion.normalized());await physics_frame
  var local:=puente.to_local(jugador.global_position)
  if absf(local.x)<puente.largo*.47:
   sin_apoyo=0 if jugador.is_on_floor() else sin_apoyo+1
   maximo_sin_apoyo=maxi(maximo_sin_apoyo,sin_apoyo);nado=nado or jugador.nadando
 mover(Vector3.ZERO);await cuadros(12)
 verificar(Vector2(jugador.global_position.x-b.x,jugador.global_position.z-b.z).length()<.5,"recorrido completo sin salto "+str(puente.name)+str(inverso))
 verificar(maximo_sin_apoyo<=2 and not nado,"apoyo durante todo el cruce; máximo cuadros en aire "+str(maximo_sin_apoyo))
func correr() -> void:
 await preparar()
 var puentes:=get_nodes_in_group("puentes_costeros_recibidos")
 verificar(puentes.size()==2,"dos puentes reales reemplazados; muelles conservados")
 for puente: Node3D in puentes:
  var maximo_error:=0.0
  for i in 25:
   var x: float=lerpf(-puente.largo*.48,puente.largo*.48,i/24.0)
   var alto: float=puente.altura_del_tablero(x,0)
   var esperado:=puente.to_global(Vector3(x,alto,0))
   var consulta:=PhysicsRayQueryParameters3D.create(esperado+Vector3.UP*3,esperado-Vector3.UP*3,1)
   var excluidos: Array[RID]=[]
   for actor: CharacterBody3D in mundo.find_children("*","CharacterBody3D",true,false):excluidos.append(actor.get_rid())
   consulta.exclude=excluidos
   var apoyo:=jugador.get_world_3d().direct_space_state.intersect_ray(consulta)
   if apoyo.is_empty():print("APOYO_VACIO ",i," punto=",esperado," puente=",puente.global_transform)
   elif absf(apoyo.position.y-esperado.y)>.075:print("APOYO_DISTINTO ",i," esperado=",esperado," real=",apoyo.position," collider=",apoyo.collider.get_path())
   verificar(not apoyo.is_empty(),"apoyo continuo del puente "+str(puente.name)+" "+str(i))
   if not apoyo.is_empty():maximo_error=maxf(maximo_error,absf(apoyo.position.y-esperado.y))
  verificar(maximo_error<.075,"tablero físico coincide con el perfil original; error "+str(maximo_error))
  await andar_puente(puente,false)
  await andar_puente(puente,true)
 verificar(recursos.cantidad_dunas==3,"tres dunas situadas fuera de los caminos")
 verificar(recursos.get_children().all(func(nodo: Node)->bool:return not nodo is MultiMeshInstance3D),"se retiran los mosaicos de los bordes")
 var paisaje:=preload("res://mundo/salbruma/paisaje_de_bajios.gd")
 for punto: Vector2 in [Vector2(-35,33),Vector2(-9,29),Vector2(3,27),Vector2(24,25),Vector2(40,28)]:
  verificar(not paisaje.conservar_mata(punto,.15),"sendero despejado "+str(punto))
 for punto: Vector2 in [Vector2(-28.5,25.5),Vector2(-25,41.5),Vector2(37.5,20.0)]:
  verificar(paisaje.conservar_mata(punto,.9),"manchón conservado "+str(punto))
 verificar(paisaje.conservar_mata(Vector2(-80,-80),1),"el paisaje fuera del tramo no sufre cambios")
 var pasto := mundo.get_node("Pasto")
 var lotes_recibidos := 0
 for lote: MultiMeshInstance3D in pasto.get_children():
  if lote.is_in_group("pasto_recibido"):lotes_recibidos+=1
 verificar(recursos.cantidad_pasto>1000 and lotes_recibidos==pasto.get_child_count(),"la siembra recibida reemplaza el césped anterior y conserva una distribución amplia")
 for duna: Node3D in get_nodes_in_group("dunas_costeras_recibidas"):
  var punto:=duna.global_position
  var rayo:=PhysicsRayQueryParameters3D.create(punto+Vector3.UP*5,punto-Vector3.UP*5,1)
  verificar(not jugador.get_world_3d().direct_space_state.intersect_ray(rayo).is_empty(),"duna tiene apoyo físico")
 var continente: Terreno=mundo.get_node("Terreno")
 verificar(continente.preparado_en_uso,"terreno continental preparado conservado")
 verificar(mundo.get_node("Krabchios").get_child_count()>=7,"siete Krabchio conservados")
 for p: Vector2 in [Vector2(20,-116),Vector2(3,-103),Vector2(37,-103)]:
  verificar(continente.altura_en(p.x,p.y)<0,"canal de isla conservado "+str(p))
 for id: String in ["puente_1","pasto_1","pasto_2","piedras_1","dunas"]:
  var modelo: Node3D=load("res://mundo/costa/recibidos/"+id+".scn").instantiate()
  var esperados: Dictionary={"puente_1":14425,"pasto_1":88808,"pasto_2":89698,"piedras_1":6920,"dunas":211044}
  verificar(int(modelo.get_meta("triangulos_recibidos"))==esperados[id],"geometría original conservada "+id)
  modelo.free()
 for duna: Node3D in get_nodes_in_group("dunas_costeras_recibidas"):
  var a:=duna.to_global(Vector3(-7,0,0));var b:=duna.to_global(Vector3(7,0,0))
  a.y=continente.altura_en(a.x,a.z)+.2;b.y=continente.altura_en(b.x,b.z)+.2
  await andar(a,b,"duna "+str(duna.name))
 var datos: Dictionary=jugador.a_diccionario()
 verificar(datos.has("posicion"),"serialización del protagonista conservada")
 print("COSTA_RECIBIDA_FINAL controles=",total," fallos=",fallos);quit(fallos)
