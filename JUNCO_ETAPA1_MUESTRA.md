# Puerto Junco · muestra jugable de Etapa 1

**Actualización posterior del 03/12:** el creador aprobó el estilo y autorizó continuar. Las vallas de esta muestra ahora excluyen cuerpo, galería, escalera y anexo. El desarrollo vigente de las tres etapas está en JUNCO_TRES_ETAPAS.md; esta guía conserva el antecedente de la primera muestra y sus mediciones originales.

03/12/2026. Primera muestra independiente autorizada por el creador: **3D estilizado más definido, sin pixelado grueso**. No sustituye las tres etapas ni traslada misiones. La aventura, Albor, los modelos aprobados del protagonista y las reglas de combate permanecen en su implementación actual.

## Probar

Abrir `Probar_Junco_Etapa1.cmd`. Alternativa en Godot: abrir `mundo/junco_muestra/Junco_Etapa1_Muestra.tscn` y ejecutar con F6.

- WASD/flechas, Shift, salto y ratón/rueda: controles originales.
- F8: alternar vista de conjunto y cámara del personaje. La vista de conjunto detiene al personaje para inspeccionar.
- F7: volver al punto inicial si se quiere repetir el recorrido.
- I: inventario original. No hay nuevos encargos, premios ni tiendas en este estudio.

El arranque no carga la partida habitual. El guardado automático se desactiva y la ruta se desvía a un archivo independiente bajo `.godot`; incluso guardar manualmente desde el menú escribe en esa ruta de prueba. Salir de la escena restituye perfil gráfico y ruta anteriores. Para continuar la aventura, cerrar la muestra y usar el arranque habitual.

## Qué se construyó

Biblioteca original, sin descargas ni assets de terceros: casa principal de entramado y junco tejido, dos viviendas pequeñas, galería elevada sobre pilotes, escalera, postigos, techo de paja en faldones con tallos y borde irregular, cumbrera atada, anexo lateral, cestos, vasijas, barriles, vallas, árboles costeros, matorrales, espadañas y rocas. Se reutiliza la vivienda pequeña con variación de giro; no son tres casas idénticas de la campaña con otro color.

La composición toma la Etapa 1: edificio principal central, viviendas secundarias al fondo, calle de arena firme de izquierda a derecha y bordes húmedos con rocas y vegetación. Es una adaptación jugable, no un calco a escala. El terreno de ensayo mide 76 × 58 m; **no cambia las dimensiones del mapa de la aventura**. Los solares y una franja de calle quedan excluidos de la distribución vegetal.

Materiales PBR originales con color y normal de madera, paja, junco, piedra y suelo. Luz cálida direccional, cielo y ambiente costero, sombras y MSAA 4×. El perfil local dibuja a escala 3D 1, en lugar de reducir la imagen a 360 px. No se cambian `Pixelado`, los shaders toon compartidos ni `project.godot`. El Portavoz conserva sus materiales y animaciones aprobados: no se declara aquí una nueva versión del personaje ni del HUD.

La galería se recorre caminando; una rampa técnica coincide con los escalones. Las paredes tienen colisión segmentada. Al pisar la galería se retiran las dos cubiertas locales y se utiliza `entrar_en_edificio` de la cámara existente; al salir vuelve el techo y el encuadre exterior. No se añade otro controlador de movimiento o cámara de exploración.

## Organización y edición

- Escena y adaptación local: `mundo/junco_muestra/`.
- Ocho modelos GLB reutilizables: `mundo/junco_muestra/modelos/`.
- Diez mapas originales: `mundo/junco_muestra/texturas/`.
- Fuente editable con texturas empaquetadas: `arte_fuente/junco_muestra/Biblioteca_Junco.blend`.
- Procedencia y hashes de las tres referencias aportadas: `arte_fuente/junco_muestra/procedencia.json`. Las referencias originales no se incluyen en el juego.
- Generadores reproducibles: `herramientas/blender/construir_junco_muestra.py` y `herramientas/generar_texturas_junco.py`.
- Arranque, captura y comprobación: `herramientas/ensayo_junco_muestra.gd`, `captura_junco_muestra.gd`, `prueba_junco_muestra.gd`.

Las casas son nodos separados bajo Arquitectura, con posición y orientación editables en la escena. Sus modelos tienen Estructura, Techo, CubiertaGaleria, Utileria y Postigos separados. Vegetacion, Rocas y CercosYOficios agrupan el entorno generado. En esta muestra los macizos se reconstruyen por semilla/densidad: para recolocar permanentemente un ejemplar se cambia su posición en la lista de composición o se coloca una instancia GLB propia en la escena, fuera de esos grupos. La fuente Blender permite modificar la arquitectura sin retocar la aventura.

## Verificación

Importación final: **0 ERROR / 0 WARNING**. Prueba específica: **42 comprobaciones, 0 fallos**, con recorrido físico completo en X, exploración en Z, escalera sin salto, corte/restauración de cubierta, uso/restauración de cámara existente, reinicio, perfil gráfico reversible, encargos intactos y ausencia de escritura automática de partida. Pruebas sin ventanas visibles, con sonido desactivado y archivos de prueba.

Regresión: **52 comprobaciones del Bastión, 0 fallos**; herramienta de movimiento/cámara/agua completada y misión Uscita aceptada, siete avances y entrega (`ENCARGO_V2_FINAL: true`). Los tres procesos terminaron con salida 0, sin errores ni avisos en los registros finales.

Capturas reales del render de Godot, obtenidas con ventana fuera del escritorio, Vulkan Forward+ y Radeon RX 580. No son imágenes generadas ni renders de Blender:

- `arte_fuente/junco_muestra/revision/01_Junco_conjunto.png`: cámara de inspección general.
- `arte_fuente/junco_muestra/revision/02_Junco_camara_juego.png`: cámara jugable original.
- `arte_fuente/junco_muestra/revision/03_Junco_galeria.png`: cámara jugable y cubierta retirada.
- `arte_fuente/junco_muestra/revision/04_Junco_arquitectura.png`: cámara de inspección cercana.

Treinta muestras por vista, ventana 1600 × 900 y escala 3D 1: medianas de render GPU de 4.02 / 3.41 / 3.54 / 3.88 ms respectivamente. Son mediciones de GPU de estas vistas quietas, **no FPS completos ni garantía de rendimiento en otras placas**. SSAO produjo bloques negros en la configuración probada con MSAA; desactivarlo eliminó el defecto. La muestra conserva sombras direccionales y no impone ese cambio al resto del juego.

La selección de materiales opacos e iluminación local sigue las recomendaciones oficiales sobre [rendimiento 3D](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) y las opciones de [entorno y posprocesado](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html). No se instala un renderizador o paquete externo.

## Alcance pendiente de revisión

Es una muestra de dirección visual: aún se debe validar parecido, proporciones, densidad, color y lectura jugando. La vegetación no tiene un pase nuevo de viento; el agua es material local básico. No se promete el detalle pictórico exacto de la lámina. Los interiores de viviendas secundarias permanecen cerrados; la galería comercial es un estudio visual sin nuevo servicio canónico.

Solo después de revisar esta muestra: extender el vocabulario arquitectónico a la plaza/taberna y al muelle de las Etapas 2 y 3, decidir cada edificio/oficio y trasladar los NPC, siete encargos, defensas, barca y accesos conservando su progresión. Revisar rendimiento del conjunto y luego evaluar Albor y un perfil gráfico general. No se aplican esas etapas por anticipado.
