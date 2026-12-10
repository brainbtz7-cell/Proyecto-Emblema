extends Node
## Textos ambientales de ensayo por hitos. Nunca aceptan, cuentan o entregan encargos.
@export var reacciones: Dictionary = {
 "Pescador":[{"encargo":"puerto_junco_pescador_cuero","texto":"Los dos pedidos ya llegaron. La gente tiene provisiones y protección; gracias por ocuparte de quienes siguen trabajando en la costa."},{"encargo":"puerto_junco_pescador_lomos","texto":"Los lomos ya llegaron a quienes los necesitaban. Dejé mi siguiente pedido en el tablón; también podés entregar allí."}],
 "Guardia":[{"encargo":"puerto_junco_ultima_marea","texto":"El jefe volvió y el Capitán fue derrotado. Ahora podemos ocuparnos de recuperar el puerto."},{"encargo":"puerto_junco_jefe_defensas","texto":"Las defensas están levantadas. La guardia ya puede vigilar los accesos sin dejar desprotegido el muelle."}],
 "JefePesquero":[{"encargo":"puerto_albor_rostro_del_engano","texto":"Albor ya conoce las pruebas. Gracias por no responder a una acusación con otra: podemos volver a hablar entre pueblos."},{"encargo":"puerto_junco_ultima_marea","texto":"Estoy de vuelta con mi gente. Tu ayuda no terminó en el rescate: esas defensas y provisiones nos permiten seguir."}],
 "HabitanteDeAlbor":[{"encargo":"puerto_albor_rostro_del_engano","texto":"Estuve entre quienes te acusaron. Las pruebas demostraron el engaño. Tendría que haberte escuchado antes."}],
 "Barquero":[{"encargo":"puerto_albor_rostro_del_engano","texto":"El muelle vuelve a recibir gente de Junco. No olvidamos al vecino que perdimos ni lo que aprendimos al escuchar sus pruebas."}],
 "Pescadora":[{"encargo":"puerto_albor_rostro_del_engano","texto":"El miedo nos hizo seguir al Profeta. Ahora tenemos que reparar la confianza con los vecinos, no buscar otro culpable sin pruebas."}]
}
func _ready() -> void:
	for ruta: String in reacciones:
		var vecino := get_parent().get_node_or_null(ruta) as DadorDeEncargos
		if vecino!=null:
			vecino.reacciones.assign(reacciones[ruta])
			vecino.call_deferred("_actualizar")
