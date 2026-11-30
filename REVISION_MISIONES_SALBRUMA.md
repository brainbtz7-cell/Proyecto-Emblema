# Misiones activas y desbloqueos · 29/11/2026

Revisión solicitada junto con la incorporación del bandido robusto. Se contrastaron los recursos de Godot, el gestor Encargos, el guardado personal leído en modo consulta y el Documento Maestro v66 recibido, secciones 9.5 y 9.7. No se alteraron requisitos, cantidades, avances ni el archivo de la partida.

## Estado encontrado en la partida

| Estado | Misión | Próxima acción |
| --- | --- | --- |
| Activa, 0/7 | **Pesca bajo asedio** | Conseguir siete lomos de Uscita y entregarlos al pescador de la entrada de Junco. Los lomos solo se obtienen mientras el encargo está activo. |
| Disponible, sin aceptar | **Mermar sus filas** | Hablar con el guardia junto al muelle. Derrotar siete asaltantes en Caleta; E permite enfrentarlos aunque por nivel ya no ataquen automáticamente. Volver al guardia. |
| Bloqueadas | Otras catorce misiones de los recursos actuales | Requieren las entregas indicadas abajo; incluye las dos misiones doradas. |

No hay encargos cumplidos pendientes de entrega ni encargos entregados en esta lectura. Tampoco aparecen misiones históricas iniciadas sin sus requisitos. Es una instantánea: si se juega después, el diario y el guardado pasan a ser el estado actual.

## Junco: siete encargos

| Tanda | Encargo | Quién lo ofrece o recibe | Se habilita al entregar |
| --- | --- | --- | --- |
| Primera | Pesca bajo asedio | Pescador de la entrada | Disponible inicialmente. |
| Primera | Mermar sus filas | Guardia del muelle | Disponible inicialmente. |
| Segunda | Levanta las defensas | Jefe pesquero | **Los dos** de la primera tanda. |
| Segunda | Equipo para sobrevivir | Pescador | **Los dos** de la primera tanda. |
| Tercera | Sospechas en la calma | Guardia | **Los dos** de la segunda tanda. |
| Tercera | Rescata al jefe pesquero | Tablón; retorno del jefe a Junco | Sospechas en la calma. |
| Tercera | La última marea | Tablón | Rescata al jefe pesquero. |

Cumplir un contador no equivale a entregar. El gestor distingue **Activa → Cumplida, falta entregar → Entregada**. Los requisitos consultan el último estado. Los objetivos narrativos con cierre automático conservan sus propios puntos de entrega existentes.

El acceso físico a **Puerto Albor** requiere las siete entregas de Junco. Al cerrar la cadena también se anuncia **Desenmascara al impostor**, la misión dorada que acompaña la investigación de Albor.

## Albor: siete encargos

| Orden | Encargo | Condición para ofrecerlo |
| --- | --- | --- |
| Primera tanda | La gruta olvidada | Cadena completa de Junco. |
| Primera tanda | Arena de tierras lejanas | Cadena completa de Junco. |
| Primera tanda | Caparazones de la isla | Cadena completa de Junco. |
| 4 | Dudas razonables | Entregar **los tres** de la primera tanda. |
| 5 | El testigo silenciado | Entregar Dudas razonables. |
| 6 | Echa luz sobre tanta oscuridad | Cerrar El testigo silenciado; nota y regreso al jefe pesquero según los pasos del encargo. Se consulta en los tablones de ambos pueblos. |
| 7 | El rostro del engaño | Entregar Echa luz sobre tanta oscuridad; el líder ofrece la confrontación con el profeta. |

Las fichas de Albor incluyen además La última marea como requisito explícito y la cadena completa de Junco como condición común. Es redundante, pero coherente: no habilita atajos.

Completar la investigación cierra **Desenmascara al impostor** y habilita **Desentraña los misterios de la montaña**. El recurso de esa segunda misión dorada ya existe; su continuación hacia Riscabruna y las montañas sigue fuera del recorrido construido. No se presenta como contenido jugable terminado.

## Qué sigue siendo provisional

La secuencia general de Junco y Albor está definida en el Maestro. En Albor siguen abiertos allí el objetivo/recompensa concretos de la gruta, cantidad/uso de la arena, nombre definitivo de los objetos de Krabchio y detalles de diálogos/recompensas. El prototipo conserva sus soluciones anteriores: explorar el fondo de la gruta, tres montículos de arena y los pasos de investigación ya implementados. Esta revisión no los convierte en canon ni añade recompensas.

El gestor conserva las misiones antiguas ya aceptadas aunque una versión anterior las ofreciera antes de tiempo; no borra progreso para forzar la secuencia nueva. En la partida revisada no ocurre ese caso.

## Comprobaciones y herramienta

`herramientas/auditar_misiones.gd` lee `user://partida.json` sin cargar el mundo ni escribir la partida. Restaura únicamente los encargos en memoria con autoguardado desactivado y escribe un informe separado, `../BandidoJugable/auditoria_misiones.json`: 16 recursos, estado calculado, requisitos y entregas faltantes. También verifica que todos los IDs de requisito existan.

`herramientas/prueba_desbloqueos_misiones.gd`: **369 comprobaciones sin fallos**, incluyendo tandas, rechazo de aceptar/contar misiones bloqueadas, interfaz, Nueva partida, continuación, anuncio único de La Voz y compatibilidad histórica. Usa archivos temporales distintos de la partida personal.

El resultado de la auditoría no requiere cambios de lógica de misiones. Para ver el estado durante la partida: **Tab → Diario**. Las ofertas habilitadas se distinguen de lo ya aceptado; los títulos futuros bloqueados no se revelan en el diario.

## Presentación ampliada posterior · 29/11/2026

La revisión de población incorpora un catálogo común para Junco y Albor: el diario presenta las ofertas actualmente habilitadas de ambas regiones y los avisos tras una entrega indican el nuevo contacto. No se modificó la secuencia de esta tabla, no hay autoaceptación y continuar no repite avisos. Se corrigió el apoyo de habitantes que tomaba como suelo la barrera técnica de Albor. Ver `POBLACION_Y_PROGRESION_SALBRUMA.md` para figuras, fauna, pruebas y capturas de esa tanda.
