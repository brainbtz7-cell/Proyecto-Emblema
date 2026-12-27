extends "res://herramientas/prueba_costa_recibida.gd"
var salida:=""
var camara: Camera3D
func foto(nombre: String,desde: Vector3,hacia: Vector3) -> void:
 camara.global_position=desde;camara.look_at(hacia);camara.make_current()
 for i in 35:await process_frame
 await RenderingServer.frame_post_draw
 var error:=root.get_texture().get_image().save_png(salida.path_join(nombre+".png"))
 verificar(error==OK,"captura "+nombre)
func medir_detalles() -> void:
 var resultados: Array=[]
 var cronometro:=RenderingServer.has_method("viewport_set_measure_render_time")
 if cronometro:RenderingServer.call("viewport_set_measure_render_time",root.get_viewport_rid(),true)
 for visible: bool in [true,false,true]:
  recursos.visible=visible
  for i in 30:await process_frame
  var tiempos: Array[float]=[];var llamadas:=0.0;var triangulos:=0.0;var gpu:=0.0;var cpu:=0.0
  var anterior:=Time.get_ticks_usec()
  for i in 90:
   await process_frame
   var ahora:=Time.get_ticks_usec();tiempos.append((ahora-anterior)/1000.0);anterior=ahora
   if cronometro:
    gpu+=float(RenderingServer.call("viewport_get_measured_render_time_gpu",root.get_viewport_rid()))
    cpu+=float(RenderingServer.call("viewport_get_measured_render_time_cpu",root.get_viewport_rid()))
   llamadas+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
   triangulos+=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
  tiempos.sort()
  var registro: Dictionary={"detalles_visibles":visible,"mediana_ms":tiempos[45],"p95_ms":tiempos[85],"llamadas_promedio":llamadas/90,"primitivas_promedio":triangulos/90}
  registro["gpu_ms_promedio"]=gpu/90;registro["cpu_render_ms_promedio"]=cpu/90
  resultados.append(registro);print("MEDICION_COSTA ",registro)
 recursos.visible=true
 var archivo:=FileAccess.open(salida.path_join("medicion_detalles.json"),FileAccess.WRITE);archivo.store_string(JSON.stringify(resultados,"  "));archivo.close()
func correr() -> void:
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--salida="):salida=arg.trim_prefix("--salida=")
 root.size=Vector2i(1280,800)
 await preparar()
 camara=Camera3D.new();camara.fov=48;camara.environment=preload("res://mundo/junco/ambiente_junco.tres");mundo.add_child(camara)
 var puentes:=get_nodes_in_group("puentes_costeros_recibidos")
 for i in puentes.size():
  var puente: Node3D=puentes[i]
  var inicio:=puente.to_global(Vector3(-puente.largo*.45,.5,0))
  jugador.teletransportar(inicio);await cuadros(30)
  await foto("%02d_puente_%d_conjunto"%[i*2+1,i+1],puente.global_position+Vector3(12,9,16),puente.global_position+Vector3.UP*.9)
  await foto("%02d_puente_%d_acceso"%[i*2+2,i+1],puente.to_global(Vector3(-puente.largo*.5-4,3.5,5)),puente.to_global(Vector3(-puente.largo*.2,1,0)))
 var piso: Terreno=mundo.get_node("Terreno")
 jugador.teletransportar(Vector3(35,piso.altura_en(35,30)+.1,30));await cuadros(20)
 await foto("05_senderos_piedras_y_playa",Vector3(25,15,57),Vector3(28,1.8,30))
 await foto("06_duna_union_y_pasto",Vector3(48,5.4,57),Vector3(40,2.5,47))
 jugador.teletransportar(Vector3(-8,piso.altura_en(-8,49)+.2,49));await cuadros(20)
 await foto("07_duna_oeste_y_terreno",Vector3(8,7,62),Vector3(-3,2.5,52))
 await foto("08_sendero_hacia_junco",Vector3(33,5,35),Vector3(51,2.4,32))
 jugador.get_node("Camara/Brazo/Lente").make_current();jugador.camara.rotation.y=0;jugador.camara.centrar();await cuadros(70)
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(salida.path_join("09_camara_jugable.png"))
 if not "--id=uniones" in OS.get_cmdline_user_args():await medir_detalles()
 print("COSTA_VISUAL_FINAL controles=",total," fallos=",fallos);quit(fallos)
