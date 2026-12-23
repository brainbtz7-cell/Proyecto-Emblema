# La Voz: cueva progresiva y revisión gráfica autorizada

> Seguimiento: [V4](CORRECCIONES_RECURSOS_Y_NOMBRE_VOZ_V4.md) corrige la retención de recursos; la reparación de las referencias externas de Vulkan sigue pendiente de autorización. Este informe conserva los resultados históricos de V3.

Cambio sobre `4ccb54f`, solamente en la copia `codex/ajustes-companeros-20261217`. El creador autorizó expresamente abrir una ejecución gráfica para revisar viñetas, habitación, cámara y salida a Kharzun.

## Ajuste del primer llamado

Se mantienen las seis viñetas y los diálogos. Los paneles 1, 3 y 5 reutilizan **cueva_general.png**, el mismo tamaño y foco, sin acercamientos o cambios de perspectiva; solo aumenta la luminosidad: **0,18 → 0,48 → 0,90**. Son valores de prueba editables en `interfaz/narrativa/paginas_vinetas.json`.

Los paneles 2, 4 y 6 presentan negro puro, sin textura de cueva. Las cartelas de esas respuestas también son negras, conservando el texto interior legible. Los campos `fondo_negro`, `luminosidad` y `sobre_negro` permiten reutilizar este tratamiento. El lector comparte las texturas repetidas dentro de una página para evitar copias innecesarias.

Nombre previo, segunda página de despertar, interacción manual, guardado y visión posterior al coliseo conservados. No se regeneraron imágenes ni se usaron créditos.

## Revisión ejecutada

[Galería de capturas reales](arte_fuente/revision_apertura_llamado_v3/index.html). Godot 4.7.2, Forward+/Vulkan sobre Radeon RX 580, 1280×720, ejecución del juego en perfil separado; sin abrir el editor ni conectar un depurador remoto.

- Menú de clase/subclase y nombre, fundidos, once paneles mediante clic/Enter y despertar en la habitación.
- Medición de los tres encuadres renderizados: luz creciente y negro puro en las tres respuestas del protagonista.
- Cámara real del jugador al aparecer y en tres bordes de la habitación. Lente dentro de los muros, personaje en pantalla y brazo libre mayor a tres metros. Inspección visual sin atravesar cerramientos.
- Marcha real desde el lecho hasta la puerta, salida por E a la posada, recuperación de cámara exterior y regreso a la habitación.
- Segunda salida, recorrido físico por las calles hasta la forja y entrada a su cámara seca.

**51 controles sin ventanas aprobados y 44 verificaciones gráficas funcionales correctas**, con 22 capturas. El cierre gráfico conserva una observación de limpieza, detallada debajo. Los casos extremos de cámara se preparan colocando al personaje en esos puntos; no se presentan como un recorrido caminando. Los tramos de puerta/calles sí utilizan movimiento real. El destino es Kharzun real, no la escena mínima usada en otras pruebas de menú.

`herramientas/revision_visual_apertura_v3.gd` concentra el procedimiento, cierra la escena y libera sus recursos antes de salir. Las otras pruebas de este frente siguen disponibles. La versión jugable habitual y su perfil permanecen intactos.

No fue necesario cambiar el comportamiento de cámara, colisiones o puerta: la revisión confirmó su funcionamiento. La habitación conserva sus materiales/mobiliario de prueba; esta pasada no constituye un rediseño artístico del interior. No se implementó Antico, no se modificó el Documento Maestro ni se trasladaron cambios al juego principal.

## Observación pendiente del cierre

La última pasada gráfica completó sus 44 comprobaciones funcionales y cerró la ventana, pero Godot informó **7 instancias RefCounted retenidas al salir**. Se conserva el aviso en `grafica_avisos.log`; no se considera una ejecución libre de avisos del motor. No se determinó la causa ni se alteraron sistemas ajenos para ocultarlo.

La pasada final acorta únicamente los tiempos de lectura del comprobador con `--revision-rapida`; los recursos de producción conservan sus tiempos. Hubo también una pasada completa con tiempos normales y 44 verificaciones funcionales correctas. El reloj auxiliar del comprobador mantiene la lectura si Windows quita el foco; el comportamiento normal del juego al perderlo permanece intacto.

Los avisos de conversión automática RGB8 observados en la GPU motivaron preparar explícitamente los PNG del lector como RGBA8. No modifica los archivos de ilustración ni sus colores; los 51 controles sin ventanas se repitieron después del ajuste. La liberación de caché al cierre pertenece al comprobador, no al flujo de la partida. La observación ObjectDB continúa pendiente.

El diagnóstico detallado de Vulkan informa además dos manifiestos de Overwolf ausentes en D:/overwolf, externos al proyecto, y una consulta de capas del registro fallida. El render siguió funcionando. Se conservan esos mensajes; no se modificó el registro de Windows ni la instalación de Overwolf. No se declara la revisión gráfica libre de errores/avisos de entorno.
