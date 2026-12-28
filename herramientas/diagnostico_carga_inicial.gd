extends SceneTree
## Medición de lectura, construcción y preparación. Solo observa, no guarda ni modifica recursos.
const CRONO := preload("res://herramientas/cronometro_carga_temporal.gd")
var salida:=""
var tiempos: Array[Dictionary]=[]
var figuras_fauna: Array[Node3D]=[]
var informe: Dictionary={}
func _initialize() -> void: correr.call_deferred()
func tipo(guion: Script) -> String:
 var inicial:=guion.resource_path
 while guion!=null:
  var ruta:=guion.resource_path
  if ruta=="res://fauna/figura_fauna.gd":return "figura_fauna"
  if ruta=="res://personajes/figura_habitante.gd":return "habitante"
  if ruta=="res://mundo/terreno.gd":return "terreno"
  guion=guion.get_base_script()
 if inicial=="res://fauna/manada.gd":return "manada"
 if inicial.begins_with("res://jugador/figura"):return "protagonista"
 return "otros"
func agregado(nodo: Node) -> void:
 var guion: Script=nodo.get_script()
 if guion==null:return
 var categoria:=tipo(guion)
 if categoria=="figura_fauna":figuras_fauna.append(nodo as Node3D)
 if nodo is Node3D:
  nodo.ready.connect(preparado.bind(nodo,Time.get_ticks_usec(),categoria,guion.resource_path),CONNECT_ONE_SHOT)
func preparado(nodo: Node,inicio: int,categoria: String,guion: String) -> void:
 tiempos.append({"nodo":str(nodo.get_path()),"ms":(Time.get_ticks_usec()-inicio)/1000.0,"categoria":categoria,"guion":guion})
func correr() -> void:
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--salida="):salida=arg.trim_prefix("--salida=")
 var guardado:=root.get_node("Guardado");guardado.automatico=false;guardado.ruta="user://diagnostico_carga.json"
 root.get_node("Interfaz").establecer_en_menu_principal(false);Sonido.silencio=true
 Engine.max_fps=60
 CRONO.activo=true
 node_added.connect(agregado)
 var inicio:=Time.get_ticks_usec()
 var retenidos: Array[Resource]=[]
 if "--id=recursos" in OS.get_cmdline_user_args():
  var lecturas: Array[Dictionary]=[]
  for dependencia: String in ResourceLoader.get_dependencies("res://mundo/salbruma/salbruma.tscn"):
   var partes:=dependencia.split("::");var ruta:=str(partes[-1])
   if not ruta.begins_with("res://") and str(partes[0]).begins_with("res://"):ruta=str(partes[0])
   if not ruta.begins_with("res://"):continue
   var antes:=Time.get_ticks_usec();var carga:=ResourceLoader.load(ruta)
   lecturas.append({"ruta":ruta,"ms":(Time.get_ticks_usec()-antes)/1000.0})
   if carga!=null:retenidos.append(carga)
  informe["dependencias_directas"]=lecturas
 var recurso: PackedScene=load("res://mundo/salbruma/salbruma.tscn")
 informe["lectura_recursos_ms"]=(Time.get_ticks_usec()-inicio)/1000.0
 if recurso==null:push_error("No se cargó Salbruma");quit(1);return
 inicio=Time.get_ticks_usec()
 change_scene_to_packed(recurso);await scene_changed
 informe["hasta_scene_changed_ms"]=(Time.get_ticks_usec()-inicio)/1000.0
 var mundo:=current_scene as Node3D
 if mundo.get_script()==null or mundo.get_node("AcabadoCostero").get_script()==null:
  push_error("Un componente no pudo compilarse durante la medición.");quit(1);return
 mundo.get_node("Jugador/AvistamientoDeFauna").set_physics_process(false)
 for i in 6000:
  var acabado:=mundo.get_node_or_null("AcabadoCostero/RecursosRecibidos")
  if acabado!=null and acabado.preparada and mundo.get_node("Albor").preparada:break
  await process_frame
 for i in 60:await physics_frame
 informe["construccion_y_diferidos_ms"]=(Time.get_ticks_usec()-inicio)/1000.0
 informe["total_ms"]=float(informe.lectura_recursos_ms)+float(informe.construccion_y_diferidos_ms)
 informe["fauna"]=get_nodes_in_group("criaturas_de_caza").size()
 informe["nodos"]=Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
 informe["memoria_estatica_mb"]=Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0
 var agregados: Dictionary={}
 for dato in tiempos:
  if not agregados.has(dato.categoria):agregados[dato.categoria]={"cantidad":0,"ms_acumulados_inclusivos":0.0,"maximo_ms":0.0}
  agregados[dato.categoria].cantidad+=1
  agregados[dato.categoria].ms_acumulados_inclusivos+=dato.ms
  agregados[dato.categoria].maximo_ms=maxf(agregados[dato.categoria].maximo_ms,dato.ms)
 informe["categorias"]=agregados
 tiempos.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return a.ms>b.ms)
 informe["terrenos"]={}
 for n: Node3D in mundo.find_children("*","Node3D",true,false):
  var guion: Script=n.get_script()
  if guion!=null and tipo(guion)=="terreno":informe.terrenos[str(n.get_path())]={"preparado":n.get("preparado_en_uso"),"recurso_asignado":n.get("geometria_preparada")!=null}
 informe["tiempos_ready"]=tiempos
 informe["funciones"]=CRONO.mediciones
 var modelos: Array[Dictionary]=[]
 for figura in figuras_fauna:
  if not is_instance_valid(figura):continue
  var dato: Dictionary={"nodo":str(figura.get_path()),"escena":figura.scene_file_path,"escala":str(figura.global_basis.get_scale()),"mallas":[]}
  var apoyo: Variant=figura.get("apoyo")
  if apoyo!=null:
   dato["cache_plantillas"]=apoyo._plantillas.size()
   dato["claves_cache"]=apoyo._plantillas.keys()
   dato["puntos_planta"]=0
   for g: Dictionary in apoyo.grupos:dato.puntos_planta+=g.puntos.size()
  for m: MeshInstance3D in figura.find_children("*","MeshInstance3D",true,false):
   if m.skin!=null:dato.mallas.append({"malla":str(m.mesh.get_rid()),"piel":str(m.skin.get_rid()),"ruta_malla":m.mesh.resource_path,"piel_local":m.skin.resource_local_to_scene})
  modelos.append(dato)
 informe["modelos_fauna"]=modelos
 var pasto := mundo.get_node("Pasto")
 var firma := HashingContext.new()
 firma.start(HashingContext.HASH_SHA256)
 var matas := 0
 var lotes := 0
 for lote: MultiMeshInstance3D in pasto.get_children():
  var grupo := lote.multimesh
  var matrices: Array = lote.get_meta("posiciones_originales")
  var tonos: Array = lote.get_meta("tonos_originales")
  assert(matrices.size() == grupo.instance_count and tonos.size() == grupo.instance_count)
  firma.update(var_to_bytes([lote.position, lote.visibility_range_end, lote.extra_cull_margin,
   lote.cast_shadow, grupo.transform_format, grupo.use_custom_data, matrices, tonos]))
  matas += grupo.instance_count
  lotes += 1
 informe["pasto"] = {"lotes": lotes, "matas": matas, "huella": firma.finish().hex_encode()}
 if pasto.has_meta("origen_de_siembra"):
  informe.pasto["origen"] = pasto.get_meta("origen_de_siembra")
 if pasto.has_meta("siembra_ms"):
  informe.pasto["ms"] = pasto.get_meta("siembra_ms")
 if "--id=preparar" in OS.get_cmdline_user_args():
  if not pasto.has_method("guardar_distribucion_preparada") or pasto.guardar_distribucion_preparada(salida.path_join("pasto_preparado.res")) != OK:
   push_error("No se pudo guardar la distribución preparada.")
   quit(1)
   return
 var archivo:=FileAccess.open(salida.path_join("informe.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify(informe,"  "));archivo.close()
 print("CARGA_INICIAL_ETAPAS lectura_ms=",informe.lectura_recursos_ms," construir_ms=",informe.construccion_y_diferidos_ms," total_ms=",informe.total_ms)
 print("CARGA_CATEGORIAS ",JSON.stringify(agregados))
 for i in mini(12,tiempos.size()):print("CARGA_READY ",JSON.stringify(tiempos[i]))
 print("CARGA_INICIAL_FINAL")
 quit()
