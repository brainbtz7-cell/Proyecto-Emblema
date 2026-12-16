# Manos, fauna y rendimiento · revisión autorizada · 16/12/2026

Actualización posterior: la carga inicial se optimizó sin ventanas mediante geometría preparada, de 25,5 a 10,8 s de construcción en la comparación acotada. [Mediciones, población y cacerías por hitos](CARGA_INICIAL_Y_HITOS_DOMADOR_20261216.md). Las mediciones gráficas originales de este informe se conservan como antecedente; no se ha vuelto a medir FPS ni abierto el debugger.

Se revisaron los tres modelos en movimiento con autorización expresa, sin abrir ni guardar la partida habitual. El problema principal encontrado fue el coste de animar la fauna completa en cada cuadro. Se corrigieron además dos defectos de apoyo del Uscita. Modelos, texturas, calidad gráfica y reglas de juego conservados.

## Resultado visual

- **Protagonista:** controlador real, reposo, marcha, carrera y frenado desde frente y perfil. Armas ocultas y dedos parcialmente curvados; no se observaron retornos a T ni torsiones bruscas de muñeca en las secuencias revisadas. No se modificaron otra vez sus curvas o su malla.
- **Uscita:** el idle retargeteado dejaba ambas pezuñas delanteras elevadas. En reposo se mezcla el tronco/patas con la postura neutra del propio rig, conservando la animación de cabeza/cola. La mezcla tarda 0,25 s y se libera al caminar. Los cuatro apoyos quedaron a un máximo de 4,47 mm del plano en el ensayo numérico, y se comprobó visualmente la nueva postura.
- **Galope del Uscita:** el clip recibido hundía las pezuñas delanteras. Ahora se eleva la figura cuando necesita apoyo; no se la baja cuando todas las patas están en fase aérea. Tope independiente editable de 0,75 m, necesario para el recorrido vertical del retarget recibido. No se cambiaron los ángulos del galope, sus claves ni su fase aérea.
- **Escarión:** reposo, marcha articulada, ensayo de marcha rápida y gesto de ataque revisados. Sin cruces del plano observados en las muestras revisadas. Conserva su animación provisional sobre el esqueleto recibido; el archivo original sigue sin tener clips nativos.

Video de 19,2 s, 1280 × 720 a 30 FPS: `Codex/Entregas/Revision_Visual_Fauna_y_Manos_20261216.mp4`, junto al proyecto. Primer tramo: protagonista; tramo central: Uscita; tramo final: Escarión. La grabación usa tiempo fijo y **no sirve para medir FPS reales**. Las mediciones siguientes se hicieron por separado, sin grabar.

[Capturas seleccionadas y registros](arte_fuente/fauna_meshy_20261216/revision_visual_y_rendimiento). El banco controla la velocidad de los animales sobre un plano; no sustituye una revisión de todos los relieves del Acto 1. Los gestos de ataque siguen siendo provisionales.

## Causa de las trabas

El apoyo de cada Uscita evaluaba 1.769 muestras de piel y el de cada Escarión 1.941, con varios pesos de hueso por muestra, en cada cuadro. La prueba aislada inicial midió medianas de 3,61 ms y 4,35 ms por figura. La aventura tenía 41 criaturas cargadas, incluidas las lejanas y fuera de cámara. Estos cálculos consumían gran parte del cuadro en CPU.

Se seleccionan ahora extremos representativos de cada planta en 90 direcciones y se reutilizan las plantillas entre copias con la misma malla, piel, escala y configuración. Se conserva un modo de referencia con todas las muestras para comprobar la diferencia. En las secuencias probadas, el error vertical máximo fue 2,20 mm para Uscita y 1,65 mm para Escarión. Las muestras de referencia permanecieron por encima del plano en reposo, marcha y carrera.

La fauna comparte también un ritmo visual por distancia a la cámara de su propio viewport:

| Distancia | Actualización visual |
| --- | --- |
| Hasta 45 m | Cada cuadro |
| De 45 a 120 m | Cada 0,20 s |
| Más de 120 m | Cada 0,60 s |

Los plazos lejanos se distribuyen entre figuras mediante un desfase estable, evitando que toda una manada se actualice junta. Al acercarse se recupera el tiempo acumulado. Esto incluye la presentación anterior de Krabchio/Desgarracarnes. Paseo físico, encuentros, detección, recompensas y cuentas de reaparición no se suspenden. Las figuras de combate están cerca de su cámara y conservan actualización completa. Whiskerwolf no se modificó.

## Medición en la aventura real

Godot 4.7.2, Forward+, Radeon RX 580, ventana 1280 × 720, cámara habitual del jugador, 41 criaturas y unos 19.850 nodos. Perfil temporal y límite de 60 FPS. Se tomaron intervalos breves tras la construcción del mundo; los valores no son una garantía para todo el mapa ni para otros procesos abiertos.

| Tramo | Mediana del cuadro | P95 | FPS aproximados derivados de la mediana |
| --- | ---: | ---: | ---: |
| Referencia anterior, llegada | 191,45 ms | 198,01 ms | 5,2 |
| Versión final, llegada | 30,98 ms | 37,02 ms | 32,3 |
| Versión final, caminando | 31,92 ms | 38,68 ms | 31,3 |

Se conservaron los modelos/materiales y la resolución. La medición final de GPU fue aproximadamente 13,5–13,8 ms; en otras pasadas varió cerca de 4 ms por el estado de carga/reloj del dispositivo. La física final estuvo aproximadamente entre 3 y 5,5 ms. El motor informó unos 373 MB de memoria propia y 2.288 MB de memoria de vídeo; no son la memoria total del proceso ni la memoria libre del sistema.

La referencia inicial construía manualmente el árbol y emitió tres errores de montaje del banco al buscar el jugador desde tabernas sin escena actual. Se corrigió la herramienta para usar el cambio normal de escena; las mediciones finales y los registros de regresión no muestran esos errores. La distribución aleatoria/paseo de la fauna varía entre ejecuciones: la comparación es indicativa. El coste del apoyo también se midió por separado, sin cargar la aventura.

## Pendiente importante

La entrada todavía carga recursos y construye el mundo completo: la última medición necesitó aproximadamente 6,9 s de recursos y 16,3 s de construcción. La mejora de FPS no resuelve esa espera inicial ni certifica 60 FPS sostenidos. El siguiente frente de rendimiento es preparar/cargar los sectores y decorados de forma gradual, conservando misiones y persistencia. En esta tarea no se reestructuró el mapa.

## Validación y ajustes

- 37 controles de integración de fauna aprobados, incluidos actores, colisiones, encuentros/arena y ejemplares especiales.
- 24 controles de locomoción/manos aprobados.
- Comparación contra las muestras completas, cuatro apoyos del Uscita, caché entre copias, recuperación de tiempo al acercar la cámara y comprobaciones de Krabchio/Desgarracarnes aprobadas.
- Revisión gráfica de movimiento y capturas, más mediciones reales sin grabación. Sólo persiste el aviso conocido del almacén de certificados de Windows en los registros finales.

Los parámetros de distancia/intervalos están en `fauna/figura_fauna.gd`. Los ajustes de reposo y galope están en `fauna/figura_fauna_meshy.gd`, con la postura neutra habilitada sólo en la escena del Uscita. La reducción/caché está en `fauna/apoyo_patas_meshy.gd`. Herramientas: `diagnostico_rendimiento_fauna.gd`, `prueba_apoyo_fauna_reducido.gd` y `revision_visual_fauna_y_manos.gd`, dentro de `herramientas`.

Referencias de instrumentación: [monitores de Godot](https://docs.godotengine.org/en/stable/classes/class_performance.html) y [medición de CPU/GPU de un viewport](https://docs.godotengine.org/en/stable/classes/class_renderingserver.html#class-renderingserver-method-viewport-set-measure-render-time). No se abrió el editor ni se importó todo el proyecto. Las ventanas de juego y los procesos de revisión finalizaron. La autorización gráfica correspondió a esta revisión; conservar consulta previa para otra ejecución gráfica. Reiniciar el juego para cargar los cambios; no hace falta nueva partida.
