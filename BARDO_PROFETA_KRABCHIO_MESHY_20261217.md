# Bardo, laúd, Falso Profeta y Krabchio · entrega Meshy

Los modelos recibidos ya reemplazan sus representaciones en la aventura. Se conserva la identidad de los actores, las misiones, los encuentros, las recompensas, los tiempos de reaparición y el guardado. No hace falta Nueva partida: cerrar el juego y **Continuar**.

[Galería de los modelos y fases de movimiento](arte_fuente/bardo_profeta_krabchio_20261217/revision/galeria.html) · [Resultados de verificación](arte_fuente/bardo_profeta_krabchio_20261217/verificacion.json).

La galería contiene vistas de los archivos preparados en Blender; **no son capturas de la aventura**. Las secuencias de cuatro imágenes muestran fases de los ciclos, no un video completo.

## Modelos incorporados

| Modelo | Fuente del creador | Destino y uso |
|---|---|---|
| Bardo | `Bardo movimientos.zip` | Primera aparición en Junco, músico del bosque y encuentro de Praderas/Riscabruna |
| Laúd | **`Laúd remesh.zip`** | Escena separada, enlazada al rig del Bardo; el ZIP anterior no se usa |
| Falso Profeta | `Falso Profeta.zip` | NPC, acusación de Albor y combate del sistema principal |
| Krabchio normal | `Krabchio.glb` | Fauna normal del Cayo; conserva el rig corregido y recibe marcha calibrada |
| Krabchio especial | `Krabchio especial.glb` | Ejemplar de la cacería existente, con diseño propio y aumento del 30 % |
| Krabchio anómalo | `Krabchio anomalo.glb` | Variante rara con modelo y materiales propios, sin recoloración azul genérica |

El Krabchio normal recibido coincide con la fuente anterior. Se verificó que su rig de reposo, posiciones, normales, UV, índices de articulaciones y pesos de piel permanecen idénticos: [comparación](arte_fuente/bardo_profeta_krabchio_20261217/conservacion_krabchio_normal.json). Se conservaron las seis articulaciones añadidas anteriormente a sus patas delanteras. No se duplicó la especie ni se agregaron ejemplares al mapa.

Los esqueletos finales tienen 79 huesos para el Bardo, 46 para el Krabchio normal, 46 para el especial y 68 para el anómalo. El Bardo conserva los dedos del rig recibido y añade controles para el instrumento, las manos y las puntas de los índices. El Profeta conserva el esqueleto recibido, normalizado a metros.

## Bardo y laúd

- Se eliminaron del rostro y del sombrero las influencias inadecuadas del brazo y del hombro. La mandíbula y el núcleo facial siguen a la cabeza; el cuello mantiene una transición de pesos. La corrección distingue piel y cabello de la camisa para conservar el cuello de la ropa. No se remodeló la cara ni se cambiaron sus texturas.
- Los brazos y las muñecas se ajustaron al instrumento real, con codos flexionados y sin invertir la muñeca de rasgueo. La posición de reposo tiene los brazos bajos; el laúd se lleva a la espalda cuando no está interpretando.
- La mano izquierda abraza el mástil y mueve los dedos sobre los trastes. La derecha rasguea transversalmente sobre las cuerdas. El ajuste considera el extremo real de las falanges, no solo la articulación distal.
- La roseta tiene un hueco: para calcular el contacto se mide también la tapa alrededor del hueco, evitando colocar la mano dentro de la caja.
- El laúd remesh pasa de **103.418 a 16.000 triángulos** en la copia de juego. Mide aproximadamente **75 × 28,5 × 20,6 cm**; se conservan sus proporciones. Los originales permanecen intactos.

Clips disponibles: `Reposo`, `Caminar`, `Correr`, `Saludo`, `TocarDePie`, `TocarSentado` y `TocarCaminando`.

El archivo recibido trae dos interpretaciones musicales: de pie y sentado. `TocarCaminando` se prepara con la marcha recibida y los brazos/dedos ajustados al laúd. El reposo se prepara sobre el rig porque el clip de reposo recibido elevaba los brazos. Son adaptaciones técnicas locales, no otras generaciones de Meshy.

El bosque utiliza automáticamente `TocarSentado`. Junco y el encuentro posterior conservan sus gestos y desplazamientos narrativos. Los otros clips musicales quedan disponibles mediante `interpretacion_musical` y `interpretacion_sentado` en la figura, sin introducir escenas, canciones o eventos nuevos. El Bardo unido sigue en el HUD y no vuelve a perseguir físicamente al protagonista.

Las cifras de ajuste de dedos son distancias a objetivos de contacto; no representan digitación musical exacta. El máximo error de objetivo puede corresponder a un dedo que queda separado de las cuerdas. Las pruebas comprueban por separado muñecas, punta del índice, montaje y cambios de clip.

## Falso Profeta

Se utilizan sus clips recibidos de reposo, marcha, carrera, hechizo y gesto, con nombres comunes: `Reposo`, `Caminar`, `Correr`, `Ataque`, `Hablar`. Se añade una `Derrota` provisional, apoyando la piel completa de la figura para que la túnica no atraviese el piso al caer.

El ataque, la guardia y la reacción al daño mantienen el contrato del combate actual y sus tiempos. No se reemplaza el enfrentamiento por una escena de prueba ni se modifican sus atributos. También se conserva el modelo nuevo en la representación de la acusación y huida de Albor.

## Krabchio

Los tres modelos tienen cinco clips locales: `Reposo`, `Caminar`, `Correr`, `Ataque`, `Derrota`. Las seis patas se animan mediante sus cadenas completas, separadas de las pinzas. Se conserva la geometría recibida y sus materiales; el especial y el anómalo no reutilizan accesorios temporales sobre el modelo común.

La zancada de marcha es de 0,35 m por modelo de un metro de altura; la de carrera, 0,45 m. El tiempo de apoyo y la duración real del ciclo determinan la velocidad de referencia. La reproducción se adapta al desplazamiento del actor, incluyendo la escala del especial. **La velocidad física de paseo no cambia.** Las cifras son parámetros técnicos editables del preparador.

Los movimientos de estos modelos con esqueleto, pero sin clips, son una primera animación funcional. Se pueden reemplazar por animación artística más elaborada conservando nombres y adaptador. No se retocan Uscita, Escarión, Whiskerwolf ni Serrabeak en esta entrega.

## Importación y continuidad

Las fuentes animadas de los personajes están a 60 FPS. Las copias se preparan a 30 FPS con interpolación y conservan la duración de los movimientos. Los ciclos cierran en la misma pose; los clips no trasladan al actor físico.

La preparación nativa conserva los canales constantes de las articulaciones. Su eliminación dejaba poses anteriores al cambiar de animación: desalineaba las manos y podía hundir las patas al pasar de carrera a ataque. Se usa `generate_scene(..., remove_immutable_tracks=false)`; [referencia de la API de Godot](https://docs.godotengine.org/en/stable/classes/class_gltfdocument.html#class-gltfdocument-method-generate-scene). La prueba compara clips consecutivos sin restablecer artificialmente el esqueleto.

El hueso del instrumento conserva sus ejes locales de Blender, mientras la geometría separada usa Y arriba. El adaptador aplica la corrección de orientación en la instancia del laúd. Las figuras ocultas reciben su pose inicial antes de mostrarse, evitando un destello de la pose de importación.

Las texturas PBR de las copias tienen un máximo de 2K. Las escenas nativas evitan importar toda la carpeta de trabajo al iniciar el juego. No se midieron FPS ni una mejora global de rendimiento; la reducción geométrica indicada corresponde al laúd.

## Ajustes y reproducción de la preparación

- `herramientas/blender/ajustes_bardo_profeta.json`: longitud del laúd, posición de interpretación y transporte, ajuste sentado, separación de muñeca, trastes y transición de pesos de mandíbula. Coordenadas Blender: Z arriba, frente -Y; metros y grados.
- `personajes/figura_humanoide_meshy.gd`: reproducción de clips, montaje y apoyo sobre relieve, compartido por ambos personajes. Los scripts específicos solo eligen gestos o conectan el contrato del combate.
- `herramientas/blender/animar_krabchio_variantes.py`: zancadas y configuración de las tres cadenas de seis patas. El adaptador expone velocidades de referencia y límite de ritmo; el valor previo de otras especies no cambia.
- Archivos locales de autoría, fuera de Git: `arte_fuente/bardo_profeta_krabchio_20261217/trabajo/bardo_corregido.blend` y `profeta_corregido.blend`. El laúd del archivo del Bardo sigue al hueso `ApoyoLaud` para revisar las animaciones al mover la línea de tiempo.
- GLB de intercambio: `arte_fuente/bardo_profeta_krabchio_20261217/exportaciones/`.

Para reconstruir esta entrega con las fuentes disponibles: ejecutar `herramientas/preparar_fuentes_bpk.py`, luego los preparadores de Blender `preparar_bardo_profeta_meshy.py` y `animar_krabchio_variantes.py`, y finalmente Godot sin ventanas con `--script herramientas/preparar_bardo_profeta_krabchio.gd`, usando un perfil temporal. Los preparadores no llaman a Meshy ni consumen créditos. La extracción utiliza nombres planos para evitar rutas excesivamente largas en Windows.

Los ZIP y GLB originales están en la carpeta Emblema del creador; sus huellas se registran en [fuentes](arte_fuente/bardo_profeta_krabchio_20261217/fuentes.json). Las copias extraídas y los archivos de autoría están excluidos de Git y de la importación del motor. No se creó un paquete público de recursos.

## Verificación

[Resultados finales, registros y límites](arte_fuente/bardo_profeta_krabchio_20261217/verificacion.json): **352 controles, sin fallos**. Las pruebas del motor se ejecutan sin ventanas, en un perfil aislado, sin tocar la partida habitual.

Se comprueban piel facial, huesos y dedos, montaje real, cierre de ciclos, ausencia de traslado del actor, apoyo de botas y patas, marcha calibrada, ataque y recuperación, representación en arena, tres apariciones del Bardo, compañía, canciones, entregas, veto de Albor y guardado/carga. Las vistas de Blender complementan estas verificaciones; no sustituyen la revisión artística dentro de la aventura.

## Archivos principales de integración

Se mantienen las entradas `personajes/modelos/profeta_y_bardo/{bardo,bardo_musical,profeta}.tscn`. Sus nuevos recursos están en `personajes/modelos/meshy_20261217/`. Los Krabchio utilizan `fauna/modelos/krabchio_meshy_20261217/`, conservando los puentes de escenas anteriores y los nombres de los actores del mapa.

No se cambia `project.godot`, la escena grande de Salbruma, el formato de guardado ni las fichas de combate. Commit local; sin publicación remota.
