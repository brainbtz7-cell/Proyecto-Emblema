# Primera visión de La Voz y nombre del protagonista

**Dirección nueva del creador:** viñetas acumulativas de a una, cuatro o cinco hasta completar pantalla, también posibles antes del nombre. [Guía y propuesta](GUIA_VINETAS_LA_VOZ.md). El arte/montaje están para revisar; la escena jugable descrita debajo conserva por ahora su ejecución anterior.

## Implementado

Por aprobación del creador se incorporó únicamente la primera visión del origen Klaimyr: negro/silencio → aparición gradual de la cueva → «Escucha» / «¿Quién está ahí?» / «Te he llamado» → nombre → «Me llamo…» → «Hay algo que debes ver» → cierre en negro. No se muestra un cuerpo de La Voz, Marca nueva, rostro, revelación de la trama o HUD de aventura.

Se reutilizan la imagen y los planos de roca, el agua sutil, las algas, burbujas, luz lenta irregular y resonancia discreta de la cueva aprobada. No se aclara el entorno ni se generan assets nuevos. La visión usa una configuración independiente, sin título comercial. El logo del menú se reduce de 1100 a 900 px de ancho base sobre la ilustración (aproximadamente 18 %), conservando proporción, oro y oclusión.

El texto se avanza por botón o teclado, permanece hasta la acción del jugador y tiene una pausa mínima contra dobles pulsaciones. La aparición y el cierre son graduales. Se pausa al perder foco. No hay voces grabadas nuevas: las palabras están subtituladas y la presencia conserva la resonancia existente.

## Continuidad y guardado

El nombre admite letras con acentos, números, espacios, apóstrofe y guion; debe comenzar con una letra, no quedar vacío y tener hasta 24 caracteres. Se normalizan espacios. Se confirma y persiste antes de continuar. Si falla la escritura, la escena permite reintentar; no da por guardado un nombre o cierre fallido. Un segundo envío no cambia la identidad ya confirmada.

Se guarda un punto ligero con nombre, clase, estilo y estado de la visión, mediante la misma escritura temporal/reemplazo/respaldo del guardado normal. El campo opcional `inicio` mantiene la versión 1 compatible: las partidas anteriores sin ese campo siguen cargando y no requieren repetir la visión. El guardado posterior del mundo conserva esta identidad; el intervalo automático continúa en 120 s. No se alteró ninguna partida real.

Continuar recupera una visión pendiente cuando ya hay un nombre confirmado y permite omitir lo visto. Una visión terminada no se repite. Volver al menú conserva el punto guardado. Antes de confirmar el nombre no se permite omitir esa elección. El nombre está disponible en `Guardado.nombre_protagonista`; no se reemplazaron en masa las denominaciones canónicas de Portavoz del resto del juego.

## Qué queda provisional

Kharzun queda fuera de este pase por indicación expresa. Al cerrar esta primera visión se puede elegir **Continuar a Salbruma** para seguir jugando la aventura existente o **Volver al menú**. Este enlace es provisional y no representa que haya ocurrido el prólogo pendiente.

El siguiente paso es anexar la preparación del arma y primera prueba en Kharzun. El «no temer» pertenece a la segunda visión y no se anticipó. Se mantienen las fuentes y precedencia descritas en [la propuesta aprobada](PROPUESTA_APERTURA_LA_VOZ_20261218.md).

Tiempos editables en `interfaz/narrativa/ajustes_primera_vision.tres`: silencio inicial 2,5 s, aparición 10 s, pausa mínima de lectura 1,8 s y cierre 8 s. Texto e interlocutores también son editables. El tiempo total depende de cuánto permanezca leyendo el jugador; no hay avance automático de las respuestas. El menú conserva su fundido previo de 1,5 s + 1,8 s + negro.

## Cómo probar

Reiniciar el juego con el acceso habitual. **Comenzar aventura → Nueva partida → elegir clase y subclase → Empezar aventura**. Tras los fundidos aparece la visión. Si hay una partida previa, se conserva la confirmación explícita de reemplazo antes de iniciar una nueva. **Continuar** conserva su comportamiento para las partidas anteriores.

## Verificación y archivos

**154 comprobaciones aprobadas y diez capturas revisadas**, en la copia aislada y con perfiles temporales: 42 de la visión/nombre/recuperación/integración real, 98 de menú/selección/fundidos y 14 del autoguardado/respaldo/fallos de disco. Probado avance real por teclado, nombre con acentos, rechazos, doble envío, fallo al guardar nombre y al cerrar, retorno al menú, recuperación pendiente, continuación terminada y compatibilidad con formato anterior. Revisión gráfica autorizada de 1280×720 y campo de nombre en 640×480, además de medidas de salida en 1920×1080. Sin mundo 3D, importación global, editor o debugger online, créditos, compras ni publicación remota. [Galería y registros](arte_fuente/primera_vision_20261218/galeria.html).

Ejecución: `interfaz/narrativa/primera_vision.gd/.tscn`, `ajustes_primera_vision.gd/.tres`, `nombre_de_personaje.gd`; enlaces mínimos en `interfaz/menu_principal.gd`, logo en `interfaz/menu/ajustes_cueva.gd` y persistencia opcional en `nucleo/guardado.gd`. Comprobadores: `herramientas/prueba_primera_vision.gd`, `revision_visual_primera_vision.gd` y adaptación del comprobador anterior del menú para revisar por separado su punto de salida. Se preservan `project.godot`, escenas del mundo, combate, fauna, misiones y modelos.
