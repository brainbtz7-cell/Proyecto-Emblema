# Kharzun · revisión 3D de la construcción inicial

**Actualización posterior:** [algas en corriente y burbujas incorporadas](KHARZUN_AMBIENTE_SUBMARINO.md), con siete capturas nuevas. Esta galería anterior conserva el estado de construcción previo a los efectos.

Revisión gráfica expresamente autorizada por el creador, realizada en la copia aislada `ajustes-companeros/EmblemaGodot-Revision`. El juego habitual permanece en `a0edef3`, sin cambios de código o guardado. No se incorporaron paquetes, modelos externos o gastos Meshy.

## Resultado visible

- Paleta mineral de arcilla, piedra y arena; agua representada por niebla parda de profundidad y sedimento suspendido. No se añade una superficie de agua visible sobre la capital.
- Fachadas con contrafuertes, marcos, rejas, banderolas y relieves originales agrupados por material. Piedra y arcilla con juntas y variaciones procedurales, filtradas a distancia. Reservas urbanas conservan su carácter provisional y el plano 260 × 112 m.
- Forja en cámara seca, con horno, banco, yunque y estantes. El forjador está a un lado del banco porque el yunque tapaba su modelo desde la cámara de entrada.
- Cámara más abierta en exterior e interior. El cerramiento del taller y sus estantes reservan espacio para la cámara; cuando queda encerrada, busca un ángulo con espacio físico real y gira suavemente. No se cambia la cámara general de Salbruma.
- Objetivo local sin indicación del pescador de Junco, título «Kharzun» en lugar de «Isla de pruebas» y panel separado de la vida. La brújula se oculta aquí porque todavía no hay un mapa local de Kharzun; el comportamiento se restaura fuera de esta escena.

[Galería de veinte capturas reales](arte_fuente/kharzun_revision_3d/index.html). Copia para el creador: `C:/Users/Emi/Desktop/Emblema/Codex/Entregas/Kharzun_Revision_3D/index.html`. Las vistas de arquitectura usan una cámara adicional declarada en su pie; las demás muestran la cámara de juego. Ninguna captura está retocada.

## Verificación

98 comprobaciones aprobadas en este pase, con perfiles temporales:

- **50 de recorrido gráfico:** movimiento físico desde la llegada a la forja, entrada/salida por E y fundido, conversación, ambos círculos, retorno a entregar materiales y acceso por la puerta oeste al coliseo. Se completaron los tres combates usando acciones reales de la interfaz, sin forzar PV o fase de victoria. En esta ejecución el Especialista realizó 3, 2 y 3 ataques respectivamente. Se comprobó retorno automático, desbloqueos, nado al esprintar y vuelta al apoyo.
- **9 de cámara/HUD:** nombre correcto, ausencia del seguimiento ajeno y brújula incorrecta; lente dentro del taller y distancia útil en sus cuatro extremos. Las primeras inspecciones revelaron acercamientos excesivos y estantes que tapaban al jugador; las capturas de diagnóstico fueron sustituidas tras corregirlos.
- **39 sin ventanas, sobre el código final:** construcción, huella, agua parda, contratos de las ocho armas, acceso a forja, movimiento, límites, duelos en motor vigente, práctica sin EXP adicional, materiales únicos, fallo de escritura sin premio, guardado y recarga real.

[Registros y marcadores](arte_fuente/kharzun_revision_3d/verificacion.json). Las verificaciones anteriores de menú/visión/autoguardado no se repitieron: esta revisión solo modifica Kharzun. No equivale a calibración estadística de los tres rivales o a haber jugado todo el prólogo con cada clase. Las ventanas de revisión quedaron cerradas.

## Archivos de esta revisión

- `mundo/kharzun/kharzun.gd`: HUD, acceso/posición del forjador, cámaras, iluminación y recuperación de espacio interior.
- `mundo/kharzun/ajustes_kharzun.gd`: distancia, inclinación, apertura y luz editables; conserva los valores de movimiento, recursos y diálogo.
- `mundo/kharzun/construccion_kharzun.gd`: asignación de materiales originales, detalle arquitectónico y colisión del cerramiento.
- `mundo/kharzun/detalle_arquitectonico.gd`: fachada, decoración agrupada, rocas de borde y taller. Las reservas de cámara de los detalles no alteran la colisión del jugador.
- `mundo/kharzun/piedra_y_arcilla.gdshader`: acabado procedural original, sin texturas descargadas.
- `herramientas/revision_visual_kharzun.gd`, `revision_recorrido_kharzun.gd`, `revision_camara_kharzun.gd`: capturas e interacciones reproducibles con permiso gráfico y perfiles independientes.
- Esta guía, documentación de estado y `arte_fuente/kharzun_revision_3d/`: evidencia y galería.

## Cómo probarlo y qué sigue provisional

Abrir `C:/Users/Emi/Desktop/Emblema/Probar_Kharzun_Aislado.cmd`. En esa copia: Nueva partida → clase/subclase → primera visión y nombre → Continuar a Kharzun. La partida habitual utiliza otro perfil y no se reemplaza. El recorrido es forja → primer aspirante → segundo aspirante → forja → coliseo. Caminar apoyado; mantener Correr desplaza nadando fuera del taller; E interactúa.

Esta es la primera construcción jugable, no arte final. Forjador, aspirantes y veterano comparten todavía un modelo Klaimyr provisional. Las reservas de edificios no son interiores ni servicios terminados. Falta el mapa local y el detalle ambiental de capital; los valores de práctica siguen editables. El bloque acaba al superar el coliseo, con `segunda_vision` guardada: segunda visión, Antico y el resto del origen no se inventan ni ejecutan en esta entrega. Las viñetas acumulativas de La Voz siguen en su propuesta separada.
