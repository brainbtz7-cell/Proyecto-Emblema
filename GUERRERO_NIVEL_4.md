# Guerrero · Postura Buey y técnicas N4 · 13/12/2026

**Temporización vigente · 13/12/2026:** Sangrado pasa al cierre de ronda tras ambas acciones; respuesta de Buey permanece inmediata y los pasivos no generan otro contraataque. Una baja cancela pendientes. Sin cambios de cifras. Guía [CIERRE_DE_RONDA_Y_PASIVOS.md](CIERRE_DE_RONDA_Y_PASIVOS.md).

Fuente: Progresión y Clases v16, secciones 10.1/10.4. Prevalecen las decisiones posteriores: posturas equipadas como modo global, sin casillas activas; refuerzos exclusivamente ofensivos ejecutan el básico al activarse. La solicitud de seguir con las clases incluye completar este tramo documentado tras Duelista. No se modifican el documento fuente, las misiones, mapas, modelos, equipo existente o EXP.

**I → Posturas:** Escorpión desde N2, Buey desde N4. La selección fija el modo inicial de cada pelea. En combate, el botón bajo la ubicación cambia gratis una vez por turno propio entre las posturas desbloqueadas. Cambiar reinicia Cólera/Maestría; el segundo turno consecutivo las activa. El cambio de combate no reemplaza la postura inicial del inventario. Nunca hay que gastar una principal para encenderla ni equipar Buey en una casilla.

**I → Habilidades:** una de tres técnicas N4 del estilo actual, más +1 atributo N4 para la clase completa. N2 conserva su instructor y N3 su pestaña de pasivas. Cada estilo aprendido conserva su propia elección N4 al alternar armas; la clase sigue fija. Se confirman las elecciones y no se reemplazan gratuitamente. Los guardados históricos conservan sus armas/técnicas y dejan N4 sin elegir. No se crean premios o aprendizaje retroactivos.

| Variante | Técnica N4 | Funcionamiento |
| --- | --- | --- |
| Bárbaro | Martillo de la Manada | Una preparación gratuita por pelea: +2 Defensa hasta el siguiente turno, siguiente básico crítico asegurado y Derribo. Elegir Atacar o Guardia conserva la decisión defensiva; no hay segunda principal. |
| Bárbaro | Cambio de Presa | Requiere cambio de postura ese turno; básico inmediato con +2 Ataque y +2 daño. CD2. |
| Bárbaro | Réplica Salvaje | Requiere daño rival desde el turno anterior; básico inmediato con +3 daño. CD2. |
| Especialista | Compás del Cazador | Básico inmediato, +2 Ataque e ignora Desventaja propia de ese intento. CD2. |
| Especialista | Fijar al Rival | Básico inmediato; acertar impide Guardia en el siguiente turno rival. La IA ataca en su lugar, sin perder su acción. CD3. |
| Especialista | Quebranto de Asta | Básico inmediato; acertar reduce Defensa en 1 durante dos turnos rivales, sin acumular. CD3. |

**Buey Bárbaro:** +1 Defensa base; Cólera reduce un 25 % del daño después de resolver el impacto. **Buey Especialista:** mitiga un punto del siguiente impacto, una sola vez al entrar en la postura; Maestría mitiga dos del primer impacto por turno enemigo y responde con 0,50 B. Convención de ensayo: respuesta certera, con dado de daño y sin crítico forzado. El 20 natural sí puede ser crítico. No responde después de morir, no recibe efectos de Escorpión, no crea otro turno y respeta obstáculos del jefe.

**Qué es provisional:** mitigación 1/2, resistencia 25 %, respuesta 0,50 B/acierto certero, bonos de Cambio/Réplica/Compás, y Derribo como una acción anulada. Expuestos en `nucleo/combate/kit_guerrero_prueba.tres` a través de `kit_guerrero.gd`. Derribo respeta inmunidades a Derribo/Aturdimiento y las acciones no interrumpibles de Serrabeak. El crítico preparado es asegurado incluso ante un 1 natural, salvo un obstáculo que impida golpear; su porcentaje real muestra 100 %. Los enfriamientos, +2 Defensa de Martillo y −1 por dos turnos de Quebranto provienen de la ficha. Mejoras nuevas de insignia y N5+ no se inventan.

Se conservan los refuerzos anteriores del Guerrero: fijo **3 Especialista / 5 Bárbaro**, y las pasivas N3. El atributo N4 es un bono permanente identificado, aplicado una sola vez aunque se reconstruya el duelo varias veces. Defensa de Martillo vence al siguiente turno propio, aunque el básico preparado se reserve; su uso único se restablece en otro combate.

## Verificación y límites

435 comprobaciones ligeras, sin fallos ni errores/advertencias en los registros finales:

| Prueba | Controles |
| --- | ---: |
| Guerrero N4 | 44 |
| Duelista N2–4 | 57 |
| Controles reales con actor mínimo | 15 |
| Núcleo Duelista | 34 |
| Kit Guerrero anterior | 36 |
| Pasivas Guerrero N3 | 40 |
| Motor v2 | 36 |
| Asesino | 50 |
| Asedio | 37 |
| Muro, solo reglas | 48 |
| Órdenes Domador | 38 |

`prueba_paneles_clases_n4.gd` usa botones/confirmaciones/HUD reales con un actor mínimo, sin cargar aventura ni modelos. `prueba_muro_solo_reglas.gd` separa los controles del motor del recorrido pesado histórico. Todas usan `--headless` y APPDATA temporal en `Codex/DuelistaN420261213/perfil_unitario`; no leen ni modifican la partida habitual.

No se ejecutaron juego/editor/depurador, capturas, importaciones costosas, partidas completas o bancos estadísticos. Esas comprobaciones requieren permiso del creador; también sigue pendiente la colocación física de las nuevas cacerías del Domador. La duración objetivo permanece ≤5 turnos contra comunes iguales / 1–3 contra inferiores, pero todavía no se declara medido ese balance para todas las elecciones nuevas.

Archivos de producción: kits/estado Duelista, kit/estilo Guerrero, motor común, panel compartido de habilidades, inventario, HUD y catálogo. Pruebas específicas bajo `herramientas/prueba_*nivel_4.gd`, `prueba_paneles_clases_n4.gd` y actualización del recorrido histórico del Duelista (preparado, no ejecutado). Sin cambios en `project.godot`, escenas grandes, mallas ni servicios externos.
