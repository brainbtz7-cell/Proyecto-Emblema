# Rediseño acordado del recorrido de Salbruma

Actualización vigente del ramal hostil · 03/12: bote directo al Bastión compacto con sigilo, jefe/Capitán y retorno en una incursión; Caleta/Campamento reservados. Ver BASTION_SIGILO.md. La costa y sus dos caminos aceptados permanecen; las dos visitas citadas en este informe son el antecedente reemplazado.

02/12/2026. Implementa el esquema confirmado por el creador después de revisar la primera reubicación. Referencia visual: mapa original del Acto 1 del Maestro v66. No se modifica ese documento ni se considera aprobación artística definitiva de este resultado.

Actualización 03/12/2026: el creador aceptó esta disposición costera. Su corrección de Gruta y la continuación a ciudad/canciones se implementan en RISCABRUNA_Y_BARDO.md; reemplaza aquí las menciones a Gruta sin salida, Riscabruna inexistente y canciones aún sin efecto.

## Recorrido aplicado

| Tramo | Distribución |
| --- | --- |
| Inicio/Bajíos → Junco | Entrada más compacta, lectura horizontal sobre X y desvíos cortos en Z. Dos grupos de cinco Uscita conservan sus claves, repartidos desde la primera sección. Pasarela sobre un bajo inundado; arbusto secreto y un cofre propio en desvíos diferentes. |
| Junco → Marismas → Faros → Albor | Marismas al oeste/noroeste y más próximas en Z a Junco. Dos grupos de cinco Escariones en el humedal. Faros y Gruta bastante más al oeste de Albor, con cuatro Uscita y tres Escariones en el camino. Se conserva el cofre de Marismas y el secreto de roca. |
| Desde Albor hacia montaña | Conexión por el norte del pueblo a un primer tramo transitable de Praderas de Piedra, Bardo en medio del recorrido y aproximación al Paso de los Vientos. El acceso exige completar los siete encargos de Albor. El pueblo de Riscabruna y sus misiones siguen pendientes; el extremo del tramo tiene un cierre visible de rocas. |
| Ramal de renegados | Bote por E desde el muelle de Junco, habilitado al iniciar el rescate, hasta Caleta. Conserva tres etapas de Caleta, una de Campamento y cinco del Bastión aisladas, fundidos internos y puntos de retorno. Otro bote en Caleta vuelve al muelle. Dos visitas conservadas: rescatar/volver y después dos soldados → capitán. |

Anclas del recorte, editables en el trazado y la escena: Llegada (−35,33), Bajíos (12,25), Junco (74,29), Marismas (−67,−38), Faros (−110,−108), Gruta (−145,−112), Albor (0,−142), Cayo (20,−103), Bardo (−78,−163). El Cayo conserva siete Krabchio y el encargo de siete caparazones.

Caleta/Campamento/Bastión se marcan en la ribera oriental y en el agua; representan el destino del bote, no una continuación visitable de la superficie civil. Sus recintos físicos siguen separados técnicamente desde X=700. El mapa indica el embarque y dirige a ese punto durante rescate/desenlace. Se ajustan nombres para evitar superposiciones, y la brújula incluye el nuevo recorrido de Praderas.

## Terreno y practicidad

Se reconstruyen el cauce amplio, sus orillas y la red fina de humedales, retirando el gran arroyo en V del primer recorrido. La costa baja usa la arena existente y pasa a vegetación hacia dentro. Marismas conserva agua, juncos y su pasarela; Praderas sube gradualmente y se separa de la costa mediante una cresta visible. Se reutilizan árboles, rocas, casas y materiales del proyecto.

Los caminos mantienen su paso libre: roca secreta fuera del sendero, instructor fuera de la calle, umbrales de las pasarelas al ras del suelo y unión abierta entre plataformas de los muelles. Se probaron caminando, sin salto o nado obligatorio. El nado sigue disponible como exploración opcional y acceso al Cayo. El bloqueo por siete entregas de Junco sigue protegiendo Albor; los Escariones se pueden cazar antes, evitando bloquear el encargo de cueros.

## Cofres y Bardo

Hay un cofre por cada camino costero. El nuevo, en Bajíos (−14,41), usa E para abrir sin llave y otra E para recoger una unidad del curativo existente de 6 PV, con valores editables. El cofre de Marismas (−59,−56) conserva llave por Levanta las defensas y Brazales sencillos. Arbusto y roca continúan como secretos independientes. Todos conservan recibos únicos y no se reponen al descansar.

Se amplía el mismo cofre configurable para admitir llave opcional y premio de equipo o consumible; no hay otro sistema de recogida o guardado duplicado. El Bardo usa el modelo basado en su diseño aprobado y el encuentro preparado: sueño/Marca, aceptar o posponer y seguimiento persistente. Aparece después de habilitar el viaje a montaña. Sus canciones y cifras siguen pendientes, sin introducir habilidades sin efecto. No se sustituye el personaje jugable.

## Partidas anteriores

Salbruma registra revisión geográfica 2. Adapta tanto la primera distribución como la primera reubicación: posición del jugador, caminos movidos y accesos seguros. Junco y los interiores del Bastión conservan sus coordenadas. No se borra la partida ni se reinician misiones, PV, EXP, dinero, equipo, recibos o bajas de fauna. Los IDs de los hallazgos existentes se conservan al moverlos. Guardar incorpora la revisión; volver a continuar no aplica otro desplazamiento. Bardo y cofre nuevo tienen claves nuevas sin regalos automáticos.

## Archivos principales

- Escena grande `mundo/salbruma/salbruma.tscn`: posiciones, fauna, accesos, Bardo y cofre nuevo.
- Trazado, terreno, elementos y revisión del guardado en `mundo/salbruma`; mapa y brújula en `interfaz`.
- `rama_klaimyr.gd` configura botes reutilizando `BoteDeViaje`; el viaje solicita el autoguardado existente al terminar.
- `mundo/secretos/cofre_bajios.tscn` hereda el cofre existente, ampliado con opciones de llave/premio.
- `personajes/encuentro_bardo.gd`: nombre en HUD y reunión del acompañante tras una travesía.
- Indicaciones de cuero, rescate y desenlace alineadas a fauna/caminos y al embarque, sin cambiar objetivos o premios.
- Nueva prueba `herramientas/prueba_redisenio_salbruma.gd`; adaptadas las herramientas de embarque, Albor, natación e investigación.

Sin paquetes o assets externos, cambios a project.godot, fuentes de modelos aprobados, estadísticas de combate, Documento Maestro o remoto. No se abrió juego/editor/depurador ni se usó la partida personal. Vista calculada del relieve y logs en ../RedisenoSalbruma; no es una captura nueva desde la cámara de juego.

Cierre verificado el 03/12/2026: importación final 0 ERROR/0 WARNING; 689 comprobaciones sin fallos: rediseño/recorridos/cofre/Bardo/guardado 76, cofre de Marismas 44, reconocimiento 57, dos visitas al Bastión 69, desbloqueos 400 y vida/equipo/natación al Cayo 43. Primera tanda de Albor con siete Krabchio y gruta, investigación completa hasta el profeta, movimiento/cámara/agua y encargo Uscita aprobados con salida 0; ENCARGO_V2_FINAL true. Recorridos costeros, desvío de gruta, acceso al muelle y camino del Bardo probados físicamente sin salto o nado obligatorio. Plano calculado con el terreno actual inspeccionado en ../RedisenoSalbruma/Mapa_Salbruma_Redisenado.png; no se presenta como captura de cámara. Todas las pruebas sin ventanas y con partidas temporales. Avisos ObjectDB heredados en algunas herramientas históricas (QA-03), sin errores de scripts/recursos en registros finales. Sin cambios a la partida personal o publicación remota.


Ajuste de cierre 03/12: la cresta solo eleva su propia franja y conserva las cotas negativas de los humedales. La adaptación de partidas espera a los colliders y apoya al jugador sobre madera cuando corresponde; descarta ajustes de una escena que ya salió del árbol. Prueba real de un guardado anterior sobre la pasarela de Marismas, además de ambos recorridos completos y la recogida del cofre. Registro final de la herramienta nueva sin ERROR, SCRIPT ERROR ni WARNING.
