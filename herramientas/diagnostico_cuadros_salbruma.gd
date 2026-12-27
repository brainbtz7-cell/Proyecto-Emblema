extends "res://herramientas/prueba_costa_recibida.gd"
## Ensayo temporal por subsistemas. No guarda, reduce mallas ni modifica la aventura principal.
var salida:=""
var grupos: Dictionary={}
var originales: Array[Dictionary]=[]
var informe: Dictionary={}
var medir:=false
var ultimo:=0
var muestras: Array[Dictionary]=[]
func _process(_delta: float) -> bool:
 var ahora:=Time.get_ticks_usec()
 if medir and ultimo>0:
  var dato: Dictionary={"cuadro_ms":(ahora-ultimo)/1000.0,"proceso_ms":Performance.get_monitor(Performance.TIME_PROCESS)*1000,"fisica_ms":Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000}
  if DisplayServer.get_name()!="headless":
   dato["gpu_ms"]=RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
   dato["cpu_render_ms"]=RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid())
   dato["primitivas"]=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
  muestras.append(dato)
 ultimo=ahora;return false
func resumen(valores: Array[float]) -> Dictionary:
 valores.sort();return {"mediana":valores[valores.size()/2],"p95":valores[mini(valores.size()-1,int(valores.size()*.95))]}
func recorrer(n: Node,lista: Array[Node]) -> void:
 lista.append(n)
 for hijo in n.get_children():recorrer(hijo,lista)
func restaurar() -> void:
 for dato in originales:
  if is_instance_valid(dato.nodo):
   dato.nodo.set_process(dato.proceso);dato.nodo.set_physics_process(dato.fisica)
   if dato.has("alcance"):dato.nodo.distancia_maxima_animacion=dato.alcance
func suspender(nombre: String,fisica:=false) -> void:
 for n: Node in grupos[nombre]:
  if fisica:n.set_physics_process(false)
  else:n.set_process(false)
func micro() -> void:
 var costos: Dictionary={}
 for nombre: String in ["vecinos","fauna_visual","jugador_visual","otras_figuras"]:
  for n: Node in grupos[nombre]:
   if not n.has_method("_process"):continue
   var ruta: String=n.get_script().resource_path
   if not costos.has(ruta):costos[ruta]={"cantidad":0,"total_ms":0.0,"lejanas":0}
   costos[ruta].cantidad+=1
   if n is Node3D and n.global_position.distance_to(jugador.global_position)>120:costos[ruta].lejanas+=1
   var inicio:=Time.get_ticks_usec()
   for i in 3:n.call("_process",0.0)
   costos[ruta].total_ms+=(Time.get_ticks_usec()-inicio)/3000.0
 informe["costos_manuales_delta_cero"]=costos
 print("MICRO_CUADROS ",JSON.stringify(costos))
func correr() -> void:
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--salida="):salida=arg.trim_prefix("--salida=")
 root.size=Vector2i(1280,800);Engine.max_fps=60
 if DisplayServer.get_name()!="headless":RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
 var inicio:=Time.get_ticks_msec();await preparar()
 informe["carga_mundo_ms"]=Time.get_ticks_msec()-inicio
 var terreno: Terreno=mundo.get_node("Terreno")
 jugador.teletransportar(Vector3(-8,terreno.altura_en(-8,49)+.15,49));jugador.camara.rotation.y=0;jugador.camara.centrar()
 await cuadros(60)
 var nodos: Array[Node]=[];recorrer(root,nodos)
 grupos={"vecinos":[],"fauna_visual":[],"jugador_visual":[jugador.modelo],"otras_figuras":[],"fauna_fisica":[],"hud":[],"controles_mundo":[]}
 var censo: Dictionary={}
 for n in nodos:
  var original: Dictionary={"nodo":n,"proceso":n.is_processing(),"fisica":n.is_physics_processing()}
  if n is FiguraHabitante:original["alcance"]=n.distancia_maxima_animacion
  originales.append(original)
  var script: Script=n.get_script()
  if script==null:continue
  var ruta:=script.resource_path
  if not censo.has(ruta):censo[ruta]={"cantidad":0,"proceso":0,"fisica":0}
  censo[ruta].cantidad+=1;censo[ruta].proceso+=int(n.is_processing());censo[ruta].fisica+=int(n.is_physics_processing())
  if n is FiguraHabitante:grupos.vecinos.append(n)
  elif n is FiguraFauna:grupos.fauna_visual.append(n)
  elif n!=jugador.modelo and ruta.get_file().begins_with("figura_"):grupos.otras_figuras.append(n)
  if n.is_in_group("criaturas_de_caza"):grupos.fauna_fisica.append(n)
  if n==interfaz or interfaz.is_ancestor_of(n):grupos.hud.append(n)
  elif ruta.begins_with("res://mundo/"):grupos.controles_mundo.append(n)
 informe["censo_por_script"]=censo;informe["modo"]=DisplayServer.get_name();informe["grupos"]={}
 for nombre: String in grupos:informe.grupos[nombre]=grupos[nombre].size()
 print("CENSO_CUADROS ",JSON.stringify(informe.grupos))
 var fases: Array[String]=["normal_inicio","sin_vecinos","sin_fauna_visual","sin_jugador_visual","sin_otras_figuras","sin_fauna_fisica","sin_hud","sin_controles_mundo","sin_animaciones","normal_final"]
 if "--id=vecinos" in OS.get_cmdline_user_args():fases.assign(["normal_inicio","sin_vecinos","normal_final"])
 if "--id=alcance" in OS.get_cmdline_user_args():fases.assign(["animacion_sin_limite","alcance_120","sin_limite_final"])
 for fase in fases:
  restaurar()
  match fase:
   "animacion_sin_limite","sin_limite_final":
    for vecino in grupos.vecinos:vecino.distancia_maxima_animacion=0.0
   "alcance_120":
    for vecino in grupos.vecinos:vecino.distancia_maxima_animacion=120.0
   "sin_vecinos":suspender("vecinos")
   "sin_fauna_visual":suspender("fauna_visual")
   "sin_jugador_visual":suspender("jugador_visual")
   "sin_otras_figuras":suspender("otras_figuras")
   "sin_fauna_fisica":suspender("fauna_fisica",true)
   "sin_hud":suspender("hud");suspender("hud",true)
   "sin_controles_mundo":suspender("controles_mundo");suspender("controles_mundo",true)
   "sin_animaciones":
    for g: String in ["vecinos","fauna_visual","jugador_visual","otras_figuras"]:suspender(g)
  await create_timer(1.25).timeout
  muestras.clear();medir=true
  for i in 90:await process_frame
  medir=false
  var datos: Dictionary={}
  for clave: String in muestras[0]:
   var valores: Array[float]=[]
   for m in muestras:valores.append(float(m[clave]))
   datos[clave]=resumen(valores)
  informe[fase]=datos;print("PERFIL_CUADROS ",fase," ",JSON.stringify(datos))
 restaurar();micro()
 var archivo:=FileAccess.open(salida.path_join("informe.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify(informe,"  "));archivo.close()
 print("DIAGNOSTICO_CUADROS_FINAL fallos=",fallos);quit(fallos)
