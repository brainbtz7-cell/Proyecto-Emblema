# Roca de Marismas y hallazgos compartidos

30/11/2026. Continuación solicitada tras el secreto de Bajíos. Fuente: Guía de Escenarios e Interacciones Ambientales, Marismas del Caparazón: roca interactuable con fisura/veta, un consumible y cofre condicionado por recompensa costera. Identidad del consumible, medio de apertura y premio del cofre siguen abiertos.

## Probar en la partida actual

Acceso habitual → Continuar. Seguir el camino desde Junco hacia Marismas. Antes de la pasarela larga, buscar el ramal al este del sendero y una roca de placas bajas con una fisura oscura y veta clara.

- E · Examinar fisura de la roca aparta una laja y descubre el consumible.
- Otro E lo recoge. I → Consumibles permite usarlo durante la exploración.
- Se reutiliza provisionalmente una unidad del mismo consumible de 6 PV de Bajíos; curación, cantidad y referencia de objeto siguen editables. No se declara una identidad nueva ni balance canónico para Marismas.

Ambos hallazgos tienen recibos propios y acumulan unidades del mismo objeto en el inventario. Recoger o consumir uno no revela ni agota el otro. Continuar conserva el premio pendiente o retirado y descansar no repone ninguno de estos premios únicos. No hace falta empezar otra partida; no se añade una condición de misión.

## Integración

La interacción, estados, recibos, guardado, apoyos, claro del pasto y envase temporal se extraen de secreto_de_arbusto.gd a **mundo/secretos/hallazgo_oculto.gd**. Arbusto y roca solo construyen su presentación visual; no hay dos implementaciones de entrega o persistencia.

El prefab de Bajíos declara explícitamente su clave histórica bajios_arbusto_01 y su acción original. Nombre de nodo, posición y campos guardados se conservan. El nuevo prefab roca_marismas.tscn usa marismas_roca_01 y un nodo SecretoMarismas independiente. Los recibos y guardados anteriores se conservan sin migración destructiva.

Posición técnica de la roca: X -40 / Z -72, al este de la entrada de Marismas. Desvío de unos siete metros desde el camino, sin retocar relieve, dimensiones, agua o trazado principal. La roca tiene un cuerpo sólido dentro de la piedra visible; la laja y el premio quedan al frente, accesibles desde el ramal. Pasto reserva el claro local mediante el mecanismo ya usado por Bajíos.

Prefab configurable: clave, objeto, cantidad, acción, recorrido, ancho y desplazamiento/rotación de cubierta al revelar. Actualizar decoración reconstruye sus piezas sin borrar recogidas; el pasto recalcula claros al cargar/repartir. Geometría simple original y materiales del proyecto, con jerarquías legibles; sin assets externos ni modificaciones a los modelos aprobados.

## Alcance

El cofre de Marismas no se implementa ni se le asigna una llave, misión o premio arbitrarios. Separación de etapas permanece en MAP-01/04. No cambian movimiento, cámara, natación, combate, misiones, economía, recompensas previas o formato de guardado. salbruma.tscn solo incorpora el prefab y la referencia al claro; project.godot permanece intacto. Trabajo local, sin publicar a GitHub ni tocar la partida personal.

## Verificación

- 35/35 comprobaciones de Marismas: pista visible/premio oculto, acceso físico por el desvío, claro de vegetación, colisión dentro del cuerpo visible, cámara, recogida y recibos independientes, inventario apilado, curación, persistencia, descanso y guardado anterior a la roca.
- 60/60 de Bajíos: flujo completo, reconstrucción, cantidades inválidas, partida antigua, consumo, autoguardado, bloqueo en combate y fauna Anómala forzada. La extracción a la base compartida conserva los resultados.
- Total: 95 comprobaciones sin fallos. Ambos scripts finalizan sin errores ni advertencias.
- Importación final Godot 4.7.2: salida 0, sin ERROR/WARNING.
- Los puntos medidos del acceso están a más de 1 m sobre el agua y se recorren sin nado obligatorio ni combate forzado.

Todas las comprobaciones se realizan en segundo plano, sin ventanas de juego/editor/depuración. No se afirma revisión visual final de arte. Registros en ../ExploracionMarismas; archivos de partida aislados por proceso dentro de .godot y retirados al terminar.

## Próxima decisión

Para continuar con el cofre faltan el medio de apertura, qué misión costera lo entrega y el contenido del premio. No se consideran definidos por esta roca ni por el consumible provisional.


Cierre sin ventanas: movimiento/cámara/agua y encargo Uscita con ocho combates/entrega completados, salida 0. Importación final sin ERROR/WARNING; los 95 controles de hallazgos no registran errores ni advertencias. Advertencia heredada de cuatro ObjectDB al salir de la herramienta anterior de encargos, registrada en QA-03. Altura mínima medida del desvío: 1,103 m. Partida personal y remoto intactos.


## Decisiones resueltas posteriormente · 01/12/2026

El creador eligió llave al entregar Levanta las defensas, dada por el jefe pesquero, y Brazales sencillos (+1 Defensa) en el cofre. Ya se integra mediante el mismo sistema de hallazgos y datos opcionales de llaves/recibos de equipo, conservando esta roca. Estado y pruebas actuales en COFRE_MARISMAS.md; el pendiente de apertura/premio descrito arriba queda resuelto para el prototipo.
