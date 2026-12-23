# Revisión gráfica de apertura · V3

`index.html` muestra capturas reales de Godot (Forward+, Vulkan, Radeon RX 580, ventana 1280×720), no montajes. Todas se obtuvieron en la copia aislada y con un perfil nuevo. No se leyó o modificó la partida habitual.

La primera página mantiene seis paneles. La Voz utiliza la misma imagen, escala y foco en los tres llamados, con intensidades editables 0,18 → 0,48 → 0,90. Las respuestas del protagonista no cargan imagen y sus cartelas son negras, con texto legible. No se regeneró arte ni se alteró el fondo del menú o la página de despertar.

La secuencia avanza por interacción, conserva los textos elegidos por el creador y comienza el control en la habitación. Se revisaron cámara inicial, tres bordes interiores, marcha a la puerta, salida y retorno por E y camino físico hasta la forja. Los casos de borde se prepararon posicionando al personaje; el resto del recorrido usa movimiento e interacción reales.

`resultado.json` contiene 44 controles gráficos y mediciones de luz; `funcional.log`, 51 controles sin ventanas. Se verifican orden de brillo y negro puro sobre píxeles renderizados. `composiciones.json` guarda el manifiesto de esta versión. Ninguna prueba usa la partida del lanzador habitual.

Usar `Probar_Kharzun_Aislado.cmd` → Nueva partida para ver el comienzo. Habitación/mobiliario conservan su carácter de primera adaptación. Antico continúa pendiente. Sin créditos Meshy, imágenes nuevas, traslado a la versión habitual o publicación remota.

Observación: el cierre de la pasada gráfica informa siete RefCounted retenidos. Las comprobaciones funcionales pasaron, pero no se declara el cierre libre de avisos. La pasada final utiliza pausas aceleradas solo dentro del comprobador; el juego conserva los tiempos normales. Registros completos en `grafica_salida.log`, `grafica_avisos.log` y `funcional.log`.

El registro detallado también informa dos manifiestos Vulkan de Overwolf ausentes fuera del proyecto. El render funcionó; esos mensajes de entorno permanecen registrados y no se modificó Windows.
