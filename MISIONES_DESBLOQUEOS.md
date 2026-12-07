# Misiones: desbloqueos, presentación y partidas anteriores

**Actualización vigente 03/12/2026:** una incursión compacta de sigilo en el Bastión por decisión del creador. Encontrar al jefe enlaza rescate y La última marea; Capitán allí mismo y regreso. Sustituye las dos visitas y soldados obligatorios. Matriz siguiente actualizada; detalles en BASTION_SIGILO.md. No añade buceo.

Revisado el 2026-11-23 contra Documento Maestro v66, apartados 9.1, 9.4, 9.5 y 9.7, y Misiones y Escenarios. Mantiene el recorrido y las mecánicas existentes. Los nombres de los encargos de Junco corresponden a la ficha; los identificadores del guardado se conservan.

## Puerto Junco

| Momento | Ofertas locales nuevas | Condición |
| --- | --- | --- |
| Llegada | Pesca bajo asedio | Oferta inicial |
| Preparación | Levanta las defensas y Equipo para sobrevivir | Entregar Pesca bajo asedio |
| Reconocimiento | Mermar sus filas | Entregar defensas y cuero; siete enemigos solo de misión en Junco |
| Investigación | Sospechas en la calma | Entregar Mermar sus filas; recomienda curarse antes de la emboscada |
| Rescate | Rescata al jefe pesquero | Entregar la investigación de la emboscada |
| Desenlace | La última marea | Encontrar/liberar al jefe durante el rescate; se acepta automáticamente allí. Rescate histórico ya entregado también lo habilita. |
| Continuación | Desenmascara al impostor y primera tanda de Albor | Los siete encargos de Junco entregados |

Cumplir un objetivo no sustituye entregarlo. Un NPC puede recordar un encargo en curso sin estar ofreciendo uno nuevo.

El rescate se entrega al regresar con el jefe después de vencer al Capitán. La última marea conserva su entrega en el tablón y sus premios únicos. El campo opcional encargo_del_hito/elemento_del_hito permite este enlace sin exigir la entrega previa del rescate ni alterar otras cadenas.

## Puerto Albor

| Momento | Ofertas locales nuevas | Condición |
| --- | --- | --- |
| Primera tanda | La gruta olvidada, Arena de tierras lejanas y Caparazones de la isla | Cadena completa de Junco; las tres se habilitan simultáneamente |
| Investigación | Dudas razonables | Entregar las tres de la primera tanda |
| Testigo | El testigo silenciado | Entregar Dudas razonables |
| Regreso | Echa luz sobre tanta oscuridad | Cerrar El testigo silenciado; se ofrece en ambos tablones |
| Confrontación | El rostro del engaño | Entregar Echa luz; lo ofrece el líder |
| Continuación | Desentraña los misterios de la montaña | Siete encargos de Albor entregados |

La gruta se abre al aceptar su encargo y el bote de ida al aceptar Arena de tierras lejanas. Que una misión esté desbloqueada no equivale a haberla aceptado. Después de iniciarla esos accesos se conservan. El acceso a nado del Cayo continúa disponible físicamente; el pedido posterior del 24/11 añade una admisión física a Albor, sin dividir etapas.

## Qué cambió

- BLOQUEADO es un estado calculado distinto de DISPONIBLE. No se serializa como misión iniciada. Los valores guardados de activo/cumplido/entregado siguen siendo 1/2/3.
- CadenaDeEncargos es un recurso compartido por región. La condición no se reduce a comprobar el último encargo: no basta una Última marea o un Rostro aislados en un guardado incompleto.
- Cada encargo conserva sus requisitos individuales y puede declarar cadena_previa. Las cadenas se editan en encargos/cadenas/puerto_junco.tres y puerto_albor.tres; no hay una lista regional oculta en el código.
- Las comprobaciones de gruta/bote usan “iniciada”, de modo que un estado bloqueado no abra accesos por accidente.
- El tablón y los NPC priorizan encargos cumplidos para entregar, luego recordatorios de los activos y después ofertas válidas. Un encargo anterior bloqueado no tapa otro ya aceptado de una partida anterior.
- Exclamación: oferta nueva. Marca verde: objetivo por entregar. Puntos suspensivos: conversación de investigación. No hay marca de oferta para encargos bloqueados o activos. Los instructores ya estaban separados y no se modificaron.
- El diario muestra lo aceptado y el historial. Desde la revisión del 24/11 suma las ofertas actualmente habilitadas y el progreso 0/7 de Junco, sin presentar títulos futuros bloqueados como disponibles.
- “Nueva partida” sin archivo ahora limpia también el progreso en memoria y el estado de escena anterior. Con archivo, sigue esperando confirmación; cancelar no borra ni altera la partida. Se limpian avisos de encargos de la sesión anterior al abrir el mundo.
- La Voz se puede anunciar cuando se entrega el último pendiente de la cadena, aunque no sea el último encargo nominal. Al continuar no repite la aceptación ni el premio.

## Compatibilidad

No se borran misiones ni se otorgan completados, recompensas o experiencia retroactiva para rellenar antecedentes. Las misiones ya iniciadas conservan estado y avance, aunque su partida histórica tenga requisitos ausentes; los encargos sin iniciar respetan los requisitos actuales. La migración anterior de la dorada que se cerraba al llegar a Albor se conserva.

Por ejemplo: una Última marea entregada sin los otros seis encargos no desbloquea nuevas ofertas de Albor. Los pendientes anteriores se pueden terminar en Junco. Una misión de Albor que ya estaba aceptada no se elimina del diario por esa corrección.

El archivo personal del jugador no se usó para las pruebas ni se reinició.

## Verificación

herramientas/prueba_desbloqueos_misiones.gd recorre la matriz de tandas y comprueba rechazo de aceptación/conteo prematuros, entrega frente a objetivo cumplido, NPC/globos/acciones, diario, gruta/bote, nueva partida sin archivo con memoria previa, cancelación del reinicio, continuación con experiencia, misión histórica iniciada accesible y anuncio único de La Voz al recuperar una cadena incompleta. Usa un archivo propio en .godot con el ID del proceso.

También se comprobaron los recorridos reales de la primera tanda de Albor y su investigación completa, incluidas nota, acompañamiento, confrontación y cierre. Se mantienen las advertencias heredadas de objetos sin liberar al cerrar algunas herramientas headless; la importación y las capturas gráficas se revisan aparte.

Fuera de este bloque: misiones de Riscabruna, nombres/diálogos/recompensas aún abiertos, etapas aisladas, marcadores geográficos pendientes y economía. No se sustituyen por contenido inventado.


## Admisión y orientación · 24/11/2026

Pedido expreso del creador: impedir entrar en la próxima ciudad antes de completar los encargos de Junco. AccesoDeCiudad usa el recurso compartido puerto_junco.tres y exige **todas sus entregas**; no basta cumplir objetivos ni entregar solo La última marea. Recinto, entrada exterior, destino, cadena y altura técnica son exportados. Una barricada visible provisional marca el límite, con colisión de la huella completa y recuperación exterior para cargas históricas dentro del recinto. Contempla tierra, salto y borde inundado. No borra misiones históricas de Albor.

Guardia y Pescador intercambian posiciones y orientaciones, conservando IDs, encargos y persistencia. El diario informa las siguientes ofertas y la entrega avisa cuando habilita una tanda. El objetivo de asaltantes señala Caleta y la brújula mantiene su marca incluso fuera del radio local mientras el encargo está activo. Los ocho enemigos ya existían; se verificó su generación y se redujo el pasto alto en su claro, sin resucitar bajas anteriores automáticamente.

Prueba integrada: herramientas/prueba_revision_jugabilidad.gd; la matriz previa de 369 comprobaciones sigue pasando. Los tests de posada/natación ahora preparan las siete entregas y la dorada aceptada antes de entrar a Albor.

## Riscabruna · primer bloque del 07/12/2026

Tres derrumbes confirmados por el creador. Entregar Anúnciate ante el mandamás abre Cazadores cazados y Reforzando las minas simultáneamente; entregar ambos permite aceptar Ecos bajo la roca. Galerías se abre al aceptar el rescate. Recursos, premios provisionales y estado incompleto de la caza en ENCARGOS_RISCABRUNA.md. La tercera dorada espera los siete encargos completos del arco futuro; terminar esta primera tanda no abre la cumbre.

La prueba histórica de desbloqueos espera ahora la primera oferta minera tras Albor. Prepara el saludo del Bardo como visto para probar los dadores sin otra conversación automática concurrente. Las apariciones del Bardo mantienen su prueba independiente.

## Continuación minera del 07/12/2026

El creador aceptó la ficha del Desgarracarnes, el orden rescate → remanente → Nidal → verdad y la evidencia previa a la cumbre. Integrada la vía pacífica con siete recursos y tercera dorada. El auxilio del refugio usa provisionalmente E sin coste de objetos. Contrato de hostilidad preparado; combate del defensor y puesto pendientes de las consultas de contenido. Detalle vigente en ENCARGOS_RISCABRUNA.md. La regresión de desbloqueos alcanza 622 comprobaciones sin fallos.
