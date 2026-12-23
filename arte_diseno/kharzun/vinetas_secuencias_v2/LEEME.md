# La Voz · propuesta de secuencias V2

Estado: **storyboards para revisar**, sin implementación. La dirección pedida por el creador permite cambiar de escenario dentro de la página; en el primer sueño el cierre muestra al personaje elegido con los ojos cerrados y luego abiertos. Los dibujos son encuadres esquemáticos: el arte definitivo debe conservar el diseño y el rostro del modelo aprobado que haya elegido el jugador.

## Página A: primer sueño y comienzo de la historia

[Ver lámina](01_primer_sueno.png) · [Vector ampliable](01_primer_sueno.svg)

1. Cueva distante, silueta y pulso contenido. La Voz: «Escucha.»
2. Acercamiento de roca y profundidad. El protagonista, fuera de cuadro: «¿Quién está ahí?».
3. Encuentro y nombre. La Voz: «Te he llamado.» Se propone habilitar el campo de nombre en esta tercera viñeta. Tras confirmarlo: «Me llamo {nombre}.» Los tres paneles siguen visibles durante la interacción.
4. Primer plano del personaje elegido con los ojos cerrados. La cueva se retira y aparece una insinuación parda de Kharzun detrás del rostro. La Voz: «Hay algo que debes ver.»
5. Mismo encuadre, escala y anatomía; abre los ojos, con su aspecto natural. Con la página completa, una acción del jugador expande la quinta viñeta y encadena con la cámara 3D de Kharzun. A partir de ahí se habilita el control y comienza el recorrido de la forja.

El cambio de ubicación del nombre a la tercera viñeta es una **propuesta**, para que los dos últimos planos cierren sin una entrada de texto en medio. Sustituye, si el creador lo aprueba, la colocación tras completar cinco vistas de cueva de la maqueta V1. No añade un dormitorio o cama no definidos: el fondo del despertar solo sugiere Kharzun y enlaza con el punto de comienzo existente.

## Página B: segunda visión tras el coliseo

[Ver lámina](02_segunda_vision.png) · [Vector ampliable](02_segunda_vision.svg)

1. El coliseo y el protagonista después de la prueba sitúan el momento; pausa visual.
2. Vuelve la cueva como lugar de encuentro, con luz contenida y presencia sin cuerpo.
3. La advertencia de no temer. El mensaje es canónico; «No temas.» es la formulación mínima **propuesta para revisar**, no una cita bíblica atribuida a una traducción.
4. Primer plano del rostro despierto: escucha y asimila. Silencio, sin añadir respuestas o una elección moral no definida.
5. Plano del lugar del coliseo en que comenzó la visión. Una acción expande el último panel y devuelve el control allí. El encuentro con Antico continúa en el siguiente tramo; no se inventa todavía su puesta en escena o diálogo.

La segunda es una visión, no un nuevo sueño: no se establece que el personaje se duerma o se desplome. Se mantiene el orden vigente del Maestro v66 §9.2: prueba → segunda visión → misión de Antico. No se enseñan la falsedad de la patrulla, El Marcado o la salvación por la Marca.

## Comportamiento común propuesto

Cinco viñetas por página, lectura de izquierda a derecha y luego fila inferior. Aparecen por acción del jugador y las anteriores permanecen. La composición 3 + 2 reserva más espacio para las reacciones del rostro y el retorno al mundo. Al completar la página no se cambia de escena sin permitir leerla: otra acción cierra/expande el último panel y hace el encadenado. Sin HUD durante las visiones. La intensidad luminosa no marca cada letra; La Voz mantiene autoridad, guía y misterio sin una figura física.

Se conservan para la futura implementación la validación del nombre, la confirmación única, los puntos de recuperación, la lectura sin límite y la compatibilidad con guardados anteriores. Esta entrega no modifica ninguno de esos sistemas.

## Fuentes, alcance y revisión

- Pedido actual del creador: variar los encuadres y cerrar el primer sueño en rostro con ojos cerrados/abiertos.
- Maestro v66 §§2.1 y 9.2; prevalece sobre el orden anterior de Misiones y Escenarios.
- `interfaz/narrativa/ajustes_primera_vision.gd`: textos existentes de la apertura, conservados.
- `GUIA_VINETAS_LA_VOZ.md`: comportamiento acumulativo y esencia de La Voz.

Archivos: dos PNG de 1900 × 1300, sus SVG ampliables, datos de escena/composición y una galería. Verificados firma/dimensiones de PNG, XML de SVG, cinco encuadres recortados por página, orden y conservación de textos. Dibujos vectoriales originales, sin modelos o servicios externos. No se abrió Godot, navegador o depurador, no se hizo una prueba pesada y no se cambió el juego principal ni su guardado.

Queda para revisar: posición del nombre, composición 3 + 2, ampliación de la última viñeta y palabras exactas de la segunda visión. Todavía no es arte final ni una secuencia jugable.
