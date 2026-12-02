# Agua por proximidad y encuentros Klaimyr

**Decisión posterior vigente · 02/12/2026:** se sustituye la barca de Albor y la población permanente: siete exploradores aparecen solo para Mermar sus filas dentro de Junco, sin reposición por descanso. Caleta → Campamento → Bastión forman el recorrido del rescate y una segunda visita de dos soldados + capitán. Acceso provisional sin buceo. Ver RECONOCIMIENTO_Y_BASTION.md; lo siguiente conserva el antecedente histórico y las demás correcciones.

**Actualización 02/12:** olas −40 dB, alcance 7 m, viento −38 dB, distancia anclada al suelo durante saltos y pasos propios con ganancia estable. Asaltantes en sección separada por barca de Albor. Ver CORRECCIONES_COSTA_Y_COMBATE.md; los valores y ubicaciones de este informe del 28/11 son históricos.

28/11/2026. Retomada del pedido pendiente: bajar el ruido del agua, hacerlo depender de la cercanía y comprobar por qué no se encontraban los Klaimyr. No se modificó el Documento Maestro ni se incorporaron assets externos.

## Agua

Antes, olas y viento eran dos bucles globales a −14 dB. Sonaban igual en cualquier lugar y seguían activos al volver al menú. Ahora un único controlador sigue al **jugador de exploración**, conservándose al combatir o continuar sin crear nuevas copias de los bucles.

- Olas: máximo **−32 dB**, 18 dB por debajo del anterior. Alcanzan ese máximo a 2 m del agua y se atenúan suavemente hasta desaparecer a 18 m. El fundido evita cambios bruscos.
- La distancia se calcula contra zonas realmente inundadas del relieve y dentro del plano de agua. Incluye arroyos y agua bajo los muelles; la altura del personaje o la distancia de la cámara por sí solas no determinan el sonido. Se consulta cada 0,25 s.
- Viento: fondo independiente a **−24 dB**. Dentro de las tabernas ambos ambientes reciben otros −24 dB de atenuación. Al volver al menú se silencian por fundido; el silencio general los pausa inmediatamente.
- Se reutilizan los WAV existentes. Pasos, salpicaduras, efectos de combate y archivos de audio no se modifican.

**Valores de mezcla provisionales y editables:** abrir `nucleo/ambiente_salbruma.tres` en el Inspector para ajustar volúmenes, alcance, distancia de volumen pleno, muestreo, fundido y atenuación interior. `Sonido.volumen_ambiente` pasa a ser un ajuste general añadido a esos valores, con 0 dB por defecto; ya no representa por sí solo el volumen absoluto de cada bucle.

La solución actual reconoce el plano horizontal `Agua` y el relieve `Terreno` de los escenarios existentes. No simula propagación acústica ni oclusión por cualquier construcción; el tratamiento interior está aplicado a las tabernas actuales.

## Klaimyr

Los **ocho asaltantes están en la Caleta de las Redes Rotas**, al norte de Puerto Junco, junto al camino ribereño. No aparecen en el centro del pueblo. El mapa **M** nombra la Caleta; durante **Mermar sus filas**, la brújula marca el destino y los puntos rojos cercanos representan hostiles.

Había un bloqueo de interacción: su nivel hostil es 1 y la regla existente solo inicia agresión automática contra protagonistas de nivel igual o menor. El personaje de nivel 2 ya no provocaba esa agresión y el prefab no tenía zona de interacción manual. Se añadió **E → Enfrentar Klaimyr**, reutilizando la interacción y el combate existentes. Se conserva la regla de agresión automática a nivel 1, sin aumentar su nivel, estadísticas o recompensas.

Las derrotas cuentan una vez para el encargo, retiran al enemigo y persisten al guardar/continuar. **Descansar en una taberna** repone los asaltantes comunes; no basta con volver al pueblo. Emboscada y Última Marea reutilizan la zona heredada en lugar de agregar una segunda; mantienen sus puntos únicos y condiciones de aparición. El encargo y la ayuda local de Caleta explican cómo iniciar el encuentro.

**Límite visual:** los asaltantes y el capitán del mundo todavía usan los modelos provisionales. Los nuevos estudios Klaimyr siguen en el catálogo separado y sus rigs/animaciones enemigos están pendientes. Esta corrección no los sustituye ni migra los encuentros humanos al motor v2.

## Archivos

| Archivo | Cambio |
| --- | --- |
| `nucleo/sonido.gd` | Inicia un controlador único de ambiente; ajuste general de mezcla. |
| `nucleo/ambiente_de_exploracion.gd` | Agua cercana, fundidos, interiores, silencio y ausencia del jugador en el menú. |
| `nucleo/perfil_de_ambiente.gd`, `nucleo/ambiente_salbruma.tres` | Configuración exportada de la mezcla. |
| `personajes/asaltante_klaimyr.tscn` | Zona manual E de alcance 0,96 m, compatible con la detección del jugador. |
| `mundo/salbruma/encuentro_de_junco.gd` | Reutiliza la zona del prefab en los encuentros únicos. |
| `encargos/puerto_junco_guardia_asaltantes.tres`, `interfaz/mapa_de_salbruma.gd` | Indicaciones de Caleta e interacción. |
| `herramientas/prueba_audio_y_caleta.gd` | Mezcla real, cámara, menú, encuentro con E, victoria, persistencia, descanso y agresión original. |

No se modifican `project.godot`, las escenas grandes del mundo, la distribución de enemigos, las fuentes Blender ni la partida personal. Cada prueba usa progreso y guardado temporales.

## Verificación

**54 comprobaciones integradas en GPU, sin fallos.** El recorrido de muestreo usa la calle y el muelle reales de Junco, z = 27:

| X del personaje | Distancia al agua | Olas tras el fundido |
| --- | --- | --- |
| 60 y 72 | Fuera del alcance | En pausa, inaudibles |
| 82 | Unos 16,1 m | Aproximadamente −60 dB |
| 90 | Unos 8,2 m | Aproximadamente −35,5 dB |
| 104 | Unos 1,4 m, sobre el muelle | Aproximadamente −32 dB |

Se comprobó que girar/alejar la cámara no modifica esa distancia, el arroyo también cuenta, los interiores atenúan, el menú se silencia y no se duplican los bucles al continuar. Son mediciones de la mezcla del motor; el volumen percibido final depende de los altavoces y del sistema.

Los ocho Klaimyr aparecen sobre tierra; con nivel 2 se inicia el encuentro mediante E y se completa una victoria real del motor anterior. Se verifican avance único, baja persistente al continuar, reposición de ocho al descansar sin duplicados y ataque automático conservado a nivel 1. Emboscada y Última Marea mantienen una sola zona de interacción por rival.

Regresiones gráficas `captura.gd prueba` y `captura.gd encargo` completas, salida 0; siete Uscita y entrega confirmados. Importación y lanzador habitual `/comprobar` correctos, sin ERROR/WARNING. Capturas y registros en `../AudioYCaleta/`.

Para probar: cerrar el juego anterior, abrir **Jugar_Proyecto_Emblema.cmd → Continuar**. Caminar desde las calles de Junco al muelle para comparar el agua. Para los Klaimyr, seguir la ribera hacia el norte hasta la Caleta y usar E cerca de uno; si ya fueron derrotados, descansar primero.
