# Segunda visión de Kharzun

> **Versión incorporada al juego principal.** La mirada de El Marcado ocupa la tercera viñeta. La cuarta anticipa la salvación en un plano amplio del interior sumergido, con roca y agua oscura hasta el borde superior. El Portavoz asciende casi horizontal, boca arriba, con las extremidades relajadas hacia abajo y un halo que nace de Aliento. Después siguen la pregunta, la promesa de la Voz y el regreso al coliseo. Las siete viñetas conservan el avance manual y el fundido de 2,5 s. [Ilustración](interfaz/narrativa/arte_vinetas/salvacion_del_portavoz.png) · [Referencias y encargo artístico](arte_fuente/segunda_vision_aprobada/procedencia_salvacion.json).

## Montaje anterior de seis viñetas

**El montaje anterior se incorporó al juego principal y se verificó.** [Guía de integración](INTEGRACION_SEGUNDA_VISION_Y_MODELOS.md). Los estados aislados de las secciones siguientes describen la preparación y revisión previas.

> **Revisión gráfica posterior completada:** se corrigió la superposición de cartelas al cerrar, conservando la duración total. [Capturas, controles y estado de integración](SEGUNDA_VISION_REVISION_VISUAL.md). Las referencias inferiores a revisión pendiente describen el estado anterior.

Implementada solo en la copia aislada. El creador aprobó este orden y estos diálogos expresamente. La propuesta histórica de cinco paneles queda sustituida para la segunda visión; la primera visión y el despertar conservan sus datos.

## Cómo probar

Abrir `C:/Users/Emi/Desktop/Emblema/Probar_Kharzun_Aislado.cmd`. Recorrer el prólogo hasta superar la prueba final del coliseo y leer el reconocimiento del Veterano. Después de salir del coliseo, la visión se activa mediante el flujo existente. Un progreso que ya pasó a Antico no se rebobina: probar con una nueva partida aislada o con un guardado anterior a la visión. No se reemplazó ningún perfil jugable.

1. Coliseo y protagonista; el entorno se atenúa. Sin texto.
2. Cueva familiar. **Voz en la cueva:** «{nombre}.»
3. Imagen aprobada de los ojos rojos de El Marcado, sin rótulo, Marca o diálogo.
4. Rostro inquieto del Portavoz. **{nombre}:** «¿Quién es?»
5. Cueva más visible. **Voz en la cueva:** «No temas. Yo estaré contigo.»
6. Mismo origen visual del coliseo, regreso al control. Sin texto.

La identidad de la Voz sigue reservada hasta la explicación del Bardo. No se revela la relación de Antico con la presencia, el nombre del antagonista, su Marca o una promesa de victoria.

## Lectura y presentación

Un segundo inicial en negro. Revelación acumulativa por clic/Enter/Espacio; no avanza por esperar ni por pulsar antes de terminar una aparición. La presencia tarda 1,4 s en aparecer suavemente. Las otras imágenes mantienen los 0,7 s del lector; la pausa mínima es de 0,9 s. Textos interiores, franja superior, tres paneles centrales y fila inferior con dos tercios para la promesa. Entramado de bronce solo al terminar de aparecer las seis viñetas. Última interacción: expansión del regreso y fundido de 2,5 s, con confirmación del progreso al final. Todos estos tiempos son editables.

Se conservan cancelación y reintento de guardado. Una escritura fallida mantiene pendiente la segunda visión y no habilita Antico. Confirmación única, sin añadir EXP, premios, combate o traslado. La posición 3D no se toca.

## Arte y fuentes

La presencia copia íntegramente la referencia aprobada `arte_diseno/kharzun/segunda_vision_revision/referencia_marcado.png`; no se repinta ni se expone su pecho. El retrato `interfaz/narrativa/arte_vinetas/rostro_inquieto.png` se generó con la herramienta integrada de imágenes y la identidad del rostro aprobado; [prompt y original](arte_fuente/segunda_vision_aprobada/procedencia_reaccion.json). Las otras imágenes reutilizan la cueva y el coliseo existentes; atenuación realizada por el lector. Sin música, voz grabada o créditos Meshy.

El retrato corresponde al Portavoz Klaimyr de las ilustraciones actuales; otras razas requerirán sus variantes artísticas cuando se prepare ese frente. No se modifican el modelo ni la animación del protagonista.

[Vista de lectura con los recursos reales](C:/Users/Emi/Desktop/Emblema/Codex/Entregas/Segunda_Vision_Kharzun_v2/index.html). Es una previsualización en HTML, no una captura o revisión gráfica de Godot.

## Comprobaciones y límites

**217 controles sin ventanas aprobados**, con perfiles temporales y alojamientos mínimos. Segunda visión: 64; primera visión y despertar: 51; entramado y espera: 71; continuidad con Antico: 31. Sin errores o avisos del motor en los registros finales. Se comprobaron tres tamaños de pantalla (800 × 600, 1280 × 720 y 1920 × 1080), geometría sin superposición/huecos, textos sin recorte, imágenes, identidad, interacción, errores de escritura y restauración del progreso desde archivo.

Arranque sin ventanas correcto. No se abrió debugger, juego, editor o navegador, ni se construyó la capital completa. Apariencia gráfica final en Godot pendiente de una revisión autorizada; esta entrega valida lectura, geometría y estado. El test del bloque completo se adaptó al recuento dinámico, pero no se ejecutó por su mayor coste. El alojamiento mínimo de Antico se actualizó para proporcionar el progreso que consulta el guardado actual, sin crear su figura; sus diálogos y reglas no se modificaron. Los intentos iniciales del comprobador se corrigieron y no forman parte del recuento aprobado.

Fuentes relevantes de la versión principal conservadas por SHA-256, incluido `project.godot`; no se escribieron partidas habituales, lanzadores o Documento Maestro. Sin traslado al principal o publicación remota. Registros: `arte_fuente/segunda_vision_aprobada/` y `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/SegundaVisionV2`.
