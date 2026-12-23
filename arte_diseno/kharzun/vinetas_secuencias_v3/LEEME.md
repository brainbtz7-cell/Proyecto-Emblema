# La Voz · páginas contiguas V3

El creador aceptó el planteo de secuencias y pidió una distribución similar a su referencia de cómic: **textos dentro de las viñetas y ventanas tocándose, sin atravesarse**. Esta entrega adapta ambas páginas para revisar la composición; conserva las ilustraciones esquemáticas, no introduce un nuevo diseño del protagonista ni implementa todavía las visiones en el juego.

## Composición aplicada

- Dos viñetas superiores unidas por un corte diagonal.
- Una viñeta central panorámica, con límite inferior inclinado.
- Dos viñetas inferiores que comparten ese límite y una división vertical.
- Los cinco polígonos cubren exactamente la página de 1600 × 1400; comparten sus bordes sin margen intermedio, superposición o huecos.
- Diálogos, identificación de interlocutores y campo del nombre están dentro de la viñeta correspondiente. No hay títulos, notas de producción ni explicaciones fuera de los paneles en las páginas.
- Los números pequeños solo explican el orden en la maqueta; no obligan a incluir numeración en la versión jugable.

[Primer sueño](01_primer_sueno_comic.png) · [Segunda visión](02_segunda_vision_comic.png). Los SVG correspondientes permiten ampliar la composición.

## Secuencias conservadas

Primer sueño: cueva/llamado → respuesta → nombre → rostro con ojos cerrados → mismo rostro con ojos abiertos. Se mantiene la propuesta de situar la entrada/confirmación del nombre en la tercera viñeta para dejar el cierre sin interrupciones. La maqueta muestra el campo y la respuesta para explicar ambos estados: al implementarlo, la respuesta «Me llamo {nombre}.» aparece después de confirmar, no simultáneamente con un nombre aún sin aceptar.

Segunda visión: final del coliseo → cueva → advertencia de no temer → reacción despierta → retorno al mismo lugar. El mensaje «No temas.» conserva la formulación breve propuesta. El enlace posterior con Antico y sus palabras no se amplía en esta entrega.

La Voz conserva su presencia sin cuerpo, la oscuridad y la luz contenida. La referencia enviada se usa para organizar la página; no se incorporan sus onomatopeyas, explosiones o imágenes.

## Revelación futura

Se reserva desde el comienzo la posición de las cinco viñetas. Aparecen de una en una, con avance manual, y las anteriores permanecen sin desplazarse ni cambiar de tamaño. Así no se cruzan ventanas al completar la página. Al cierre, una acción permite expandir la quinta y encadenar con la escena 3D. Los marcos se separarán en el render de arte mediante recortes exactos, no con ventanas rectangulares encimadas.

## Qué se verificó

Archivos PNG/dimensiones, XML de SVG, cinco paneles por página, área total cubierta y las diez intersecciones entre pares de polígonos: todas de área cero. Los textos están asociados a su panel; al dibujarlos se mide cada bloque y se comprueba que sus cuatro esquinas queden dentro del polígono. Inspección visual de las dos páginas y recortes. [Registro](verificacion.json).

Sin cambios a código de juego, escenas, guardado o versión habitual. No se abrió Godot, navegador ni depurador; no se instalaron herramientas ni se gastaron créditos. Fuentes reproducibles incluidas; las V1/V2 permanecen como antecedentes.
