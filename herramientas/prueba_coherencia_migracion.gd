extends "res://herramientas/prueba_tablones_y_accesos.gd"
## Guardado histórico real: conserva ciudad abierta, recompensas y experiencia sin inventar entregas.
func correr() -> void:
	Sonido.silencio=true
	guardado=root.get_node("Guardado")
	gestor=root.get_node("Encargos")
	interfaz=root.get_node("Interfaz")
	guardado.automatico=false
	guardado.reiniciar_progreso()
	guardado.ruta="res://.godot/coherencia_migracion_%d.json"%OS.get_process_id()
	change_scene_to_file("res://mundo/salbruma/salbruma.tscn")
	await scene_changed
	await cuadros(40)
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	var registros:=registros_previos()
	for id: String in ["mandamas","cazadores","minerales","ecos","remanente","nidal","verdad"]:
		var e: Encargo=load("res://encargos/riscabruna_%s.tres"%id)
		registros.append({"id":str(e.id),"estado":3,"avance":e.cantidad})
	gestor.desde_diccionario({"encargos":registros})
	var obra: Node3D=mundo.get_node("Riscabruna/Reconstruccion")
	obra.escenas.assign(["aviso","llegada","plan","convocar","cierre"])
	jugador.teletransportar(mundo.get_node("Riscabruna/CanterosYAnclajes").to_global(Vector3(-75,1.45,-10)))
	await cuadros(18)
	verificar(guardado.guardar(),"guardar antecedente de los siete encargos antiguos")
	var datos: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(guardado.ruta))
	datos.escenarios[mundo.scene_file_path].erase("Riscabruna/Reconstruccion")
	var anterior: Dictionary=datos.escenarios[mundo.scene_file_path].Jugador
	var f:=FileAccess.open(guardado.ruta,FileAccess.WRITE)
	f.store_string(JSON.stringify(datos))
	f.close()
	verificar(guardado.cargar(),"carga histórica sin registro nuevo")
	await scene_changed
	await cuadros(45)
	mundo=current_scene
	jugador=mundo.get_node("Jugador")
	obra=mundo.get_node("Riscabruna/Reconstruccion")
	verificar(obra.apertura_historica and obra.abierta(),"no revoca distrito alto ya visitado")
	verificar(mundo.get_node("Riscabruna/CargaYOficios/PasoOeste")._zona.disponible,"pasaje histórico abierto en ambos sentidos")
	verificar(JSON.parse_string(JSON.stringify(jugador.progreso.a_diccionario()))==anterior.progreso,"sin pérdida ni cobro retroactivo de EXP")
	verificar(gestor.estado_de(obra.ficha("ecos"))==3 and gestor.estado_de(obra.ficha("verdad"))==3,"rescates y cierre antiguo conservados")
	verificar(gestor.estado_de(obra.ficha("almacenes"))==0 and not gestor.iniciada(obra.ficha("union")),"ofrece tareas nuevas sin marcarlas como entregadas")
	verificar(obra.escenas.has("cierre"),"no repite desenlace de la investigación")
	var reacciones: Node=mundo.get_node("ReaccionesDeLosPueblos")
	for nombre: String in reacciones.reacciones:
		var vecino: Node=mundo.get_node(nombre)
		verificar(not vecino.reaccion_actual().is_empty(),"reacción posterior: "+nombre)
	# Todos los puestos tienen una zona utilizable en suelo firme y fuera de los muros del edificio.
	for punto: Node3D in obra.puntos:
		var zona: Area3D=punto.get_node("Interactuable")
		verificar(zona.get_child_count()>0,"alcance físico del puesto: "+str(punto.name))
		var desde:=punto.global_position+punto.global_basis.z*1.5+Vector3.UP*.1
		jugador.teletransportar(desde)
		await cuadros(12)
		verificar(jugador.is_on_floor() and not jugador.nadando,"apoyo firme junto al puesto: "+str(punto.name))
	for sufijo: String in ["",".bak",".tmp"]:
		if FileAccess.file_exists(guardado.ruta+sufijo):DirAccess.remove_absolute(guardado.ruta+sufijo)
	print("COHERENCIA_MIGRACION_FINAL: %d comprobaciones · %d fallos"%[total,fallos])
	quit(0 if fallos==0 else 1)
