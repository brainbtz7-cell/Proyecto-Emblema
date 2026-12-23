# Viñetas · bordes posteriores, entrada y nombre

Cambio sobre `fd46a5b`, únicamente en la copia aislada. El creador pidió retirar las divisiones que anticipaban las viñetas todavía ocultas, un borde acorde al título y la primera viñeta un segundo después de abrir la pantalla. Añadió que «Voz en la cueva» debe figurar desde la viñeta 1.

## Comportamiento

- La página permanece completamente negra al entrar. La primera viñeta empieza su aparición gradual **al cumplirse 1 segundo** desde la apertura de la pantalla del sueño, después de los fundidos del menú.
- El jugador sigue revelando las viñetas de una en una mediante clic, Enter o Espacio. No se dibuja ninguna división de la página mientras falte revelar o terminar de aparecer cualquiera de sus paneles.
- Cuando todos terminaron, entra suavemente el entramado del borde, durante **0,45 s**. Se reinicia al cambiar de página y se retira durante la expansión del cierre. No adelanta la disposición siguiente.
- El rótulo de los tres llamados iniciales es **«Voz en la cueva»**, desde el primero. Sustituye los dos «...» anteriores. El nombre «La Voz» continúa reservado para la explicación del Bardo al aceptar su compañía; guardado y compatibilidad se conservan.

La regla de bordes se aplica al lector compartido: primera página, despertar y visión posterior al coliseo. La nueva espera de un segundo corresponde a la entrada del primer sueño; no agrega una espera extra entre cada intervención ni modifica el ritmo de entrada de la visión posterior.

## Acabado del borde

Filete original de bronce envejecido con dos remates, bandas entrelazadas y pequeños reflejos cálidos, inspirado en la dirección del título metálico. No añade símbolos narrativos, imágenes generadas, paquetes externos o créditos. Mantiene el fondo oscuro y las ilustraciones existentes.

`interfaz/narrativa/borde_metalico.tres` permite ajustar ancho, paso del entramado y cinco tonos. `pagina_de_vinetas.gd` expone el estilo y el tiempo del fundido. La geometría se prepara por tamaño/página y se reutiliza como una sola superficie, en vez de reconstruir muchas líneas en cada cuadro.

Se respetan los segmentos aprobados de las tres composiciones, incluidos sus cortes diagonales. No cambia la geometría de las imágenes, las cartelas interiores, la lectura de los textos, la cueva progresivamente más visible o las respuestas negras del protagonista. El cambio es de las divisiones entre viñetas; no retira las cajas de diálogo ya reveladas.

La espera inicial está en `ajustes_primera_vision.tres` → `silencio_inicial`, con valor predeterminado 1,0. Se retiró la espera adicional anterior de revelación, que no mostraba una viñeta, y se actualizaron los comprobadores que la utilizaban.

## Verificación

**149 controles sin ventanas aprobados**, con perfiles temporales:

- 69 de entrada y bordes: negro y bloqueo antes de 0,99 s, primera viñeta al segundo, aparición gradual, tres páginas sin bordes mientras falta algún panel o su fundido, aparición final suave, reinicio, expansión de cierre y redimensionamiento.
- 51 de lectura/composición: diálogos, orden, textos interiores, negro de las respuestas, encuadre de cueva y recuperación de escrituras fallidas.
- 21 de identidad: rótulo desde el primer llamado, Bardo, persistencia y nueva partida.
- 8 del enlace menú → visión → aventura con destino mínimo, incluidos reanudación y fallos de guardado.

Registros en [resultado](arte_fuente/vinetas_bordes_y_entrada/resultado.json). Todos los finales sin errores ni avisos del motor. La prueba de geometría comprueba mallas válidas, finitas, acotadas y reutilizadas. **No se abrió el debugger ni una ejecución gráfica y no se generaron capturas de Godot.** El acabado artístico del entramado queda para la revisión del creador dentro del juego; no se presenta una revisión visual como realizada.

La versión habitual `a0edef3`, la partida real, Kharzun/Antico, Windows y los lanzadores permanecen intactos. Sin publicación remota.

## Probar

Cerrar la ejecución anterior y abrir `C:\Users\Emi\Desktop\Emblema\Probar_Kharzun_Aislado.cmd`. Nueva partida → clase/subclase → nombre → Empezar aventura. Después de los fundidos, esperar un segundo: empieza la primera viñeta, con «Voz en la cueva». Revelar la página completa para revisar el borde metálico. No hace falta borrar manualmente ningún archivo; la partida de esta copia es independiente.
