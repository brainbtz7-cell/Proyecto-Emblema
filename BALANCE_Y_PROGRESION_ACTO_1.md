# Balance y progresión del Acto 1 · 12/12/2026

**Actualización posterior del mismo día:** el creador pidió reforzar el daño de ambos Guerreros. Los recursos vigentes usan Especialista 3 y Bárbaro 5; las cifras/tablas siguientes describen el pase anterior. Nuevas mediciones e integración de Domador en [DOMADOR_Y_CACERIAS.md](DOMADOR_Y_CACERIAS.md).

Pase autorizado sobre las seis variantes jugables actuales. Se ajustan cifras provisionales, sin cambiar las reglas de sus habilidades, los jefes, las misiones, el arte ni los premios. Las nuevas actividades de exploración quedan para otro pase.

## Ajustes editables

| Recurso de `nucleo/combate/` | Campo | Antes | Ahora |
| --- | --- | ---: | ---: |
| `kit_guerrero_prueba.tres` | `dano_fijo_barbaro` | 1 | 3 |
| `kit_duelista_prueba.tres` | `dano_fijo` | 7 | 4 |
| `kit_asesino_prueba.tres` | `dano_fijo` | 7 | 2 |
| `kit_asedio_prueba.tres` | `aura_por_carga` | 2 | 1 |

El daño fijo se suma al dado y al atributo: no es el daño final de un golpe. El aura cuenta las cargas conservadas y su pasiva sigue sumando +1 al pulso completo. Sigue activándose gratis al comenzar la pelea. El Especialista conserva daño fijo 1; cambiar de Bárbaro a Especialista restablece ese valor. Muro conserva sus cifras y su ritmo particular de básicos/Represalia.

No se modificaron los multiplicadores compartidos contra enemigos comunes (×1,25 al mismo nivel y ×2 a nivel inferior), sus ayudas de precisión ni el piso de acierto del Uscita. Serrabeak mantiene 75 PV, su ciclo, el golpe certero sin daño extra, la piedad en la cuarta inmovilización y el máximo de quince acciones rivales.

## Método y límites

El banco usa `MotorDeCombate`, fichas, catálogo de clases, elecciones válidas y piezas reales. Personajes N2 con torso inicial; N3 con el primer conjunto completo. Salud inicial completa, sin Bardo ni consumibles. Cien semillas reproducibles por caso. Las estrategias automatizadas son ejemplos, no el conjunto de decisiones que puede tomar un jugador.

`medir_balance_acto_1.gd` admite salida JSON, muestras, modo (`base` u `opciones`), perfil (`vigente` o `historico`) y variante opcional. El histórico reproduce los cuatro valores anteriores en copias de prueba; no modifica recursos compartidos. `base` mide cinco familias comunes a N2/N3 y los encuentros mayores a N3. `opciones` recorre las alternativas N2/N3 de Serrabeak y la vía pacífica. `medir_serrabeak.gd` conserva una entrada al banco centrada en ese jefe.

Se reemplaza la medición anterior de la guía de Cumbre: intentaba seleccionar una técnica inexistente del Asesino y no validaba el resultado; además omitía pasivas de varias clases. El banco nuevo rechaza elecciones inválidas. La comparación histórica actual usa las mismas elecciones válidas que la vigente; no debe mezclarse con la tabla antigua de 1.200 ensayos.

El objetivo de 1–3 turnos contra rivales inferiores y hasta cinco contra iguales es una pauta de balance. Los fallos de dados y una elección defensiva pueden prolongar una pelea; no se añadió una victoria automática por contador.

## Resultado de las simulaciones

En los 60 casos comunes finales (6.000 combates), todas las muestras terminaron en victoria. Como mínimo, el 95 % de cada caso respetó su objetivo de duración. El percentil 90 no superó tres turnos contra inferiores ni cinco contra iguales. Son resultados de estas fichas/equipo/tácticas, no una garantía ante cualquier secuencia de fallos.

Serrabeak, selección ofensiva de referencia, N3 y conjunto completo, 100 muestras por variante:

| Variante | Victorias/100 | Mediana de acciones rivales | Percentil 90 |
| --- | ---: | ---: | ---: |
| Especialista | 99 | 12 | 14 |
| Bárbaro | 99 | 11 | 12 |
| Muro | 100 | 11 | 15 |
| Asedio | 100 | 9 | 10 |
| Duelista | 98 | 11 | 14 |
| Asesino | 100 | 9 | 10 |

La referencia de Muro ahora prepara Represalia antes del mecanismo y usa la técnica elegida entre básicos contra fauna; sus cifras no cambiaron. En el contrafactual con las cifras antiguas, Bárbaro tardaba una mediana de 14 acciones, Asedio 7, Duelista 8 y Asesino 5. No se añadieron PV diferentes por clase ni invulnerabilidad al jefe para alargarlo.

Las 43 combinaciones/planes de Serrabeak (4.300 combates adicionales) muestran las diferencias defensivas que conserva cada kit: medianas entre 8 y 15. La configuración más conservadora de Asedio alcanza el límite y gana 75/100; Asesino con Polvo cegador y Paciencia letal gana 88/100. No se declara balance definitivo de todas las elecciones. La ruta pacífica resuelve en la ronda 12 en todas sus victorias, con 99–100 victorias/100 según variante y tres piezas equipadas.

La emboscada se ensaya aparte: 30 semillas por variante, tres rivales consecutivos, vida conservada, sin curativos de inventario y con el conjunto ya obtenible. Las seis variantes completan sus 30 cadenas. Las curaciones que pertenezcan al kit siguen siendo acciones legales.

## Progresión y primer conjunto

Auditoría de 28 encargos regionales (7 Junco, 7 Albor y 14 Riscabruna) y tres dorados. Se verifican requisitos, aceptación, objetivos, entrega, bloqueo anticipado y entrega repetida. Rescatar al jefe abre La última marea al liberarlo, antes de entregar el rescate, conservando la incursión única. Los siete encargos de Albor abren Riscabruna; el séptimo de Riscabruna abre el distrito alto; completar los catorce habilita la Cumbre.

El conjunto está disponible después de los primeros tres encargos de Junco y un desvío opcional al cofre:

| Ranura | Fuente | Defensa |
| --- | --- | ---: |
| Torso | Protección inicial | +1 |
| Cabeza | Entregar Pesca bajo asedio; apariencia de arnés | +1 |
| Brazos | Cofre de Marismas; llave al entregar Levanta las defensas | +1 |
| Cola | Entregar Equipo para sobrevivir | +1 |

Las piezas se reciben en la bolsa: equiparlas continúa siendo una decisión del jugador. Las tres clases actuales pueden usarlas. El cofre no abre sin llave ni repite sus brazales. Guardar, continuar y recuperar premios históricos conservan recibos, propiedad, selección y EXP, sin premios o EXP duplicados.

La ruta mínima ensayada alcanza N3 al completar el arco de Albor y conserva ese nivel hasta la Tableta. Se mantienen las reglas documentadas de EXP: 6 % por encargo antes del nivel objetivo, 1 % después, y reducción por diferencia de nivel y repetición de rivales. Los catorce encargos de Riscabruna conservan el peso 0,5 previamente aprobado. No se aumentó la EXP para forzar niveles ni se añadió una recompensa de conjunto.

`auditar_progresion_acto_1.gd` ejecuta las entregas con el receptor real del jugador, el cofre, inventario, guardado y cierre de Tableta. Para aislar estos contratos prepara los objetivos y el desenlace del jefe, desactiva la simulación del mundo y aparta otros receptores de señales durante el ensayo. El presupuesto de bajas omite patrullas opcionales y Anómalos. No equivale a recorrer manualmente todo el acto. Los combates de misión tienen identidades separadas; los Krabchio del segundo encargo reutilizan la población del Cayo y descuentan repetición.

## Evidencia

Resultados y registros fuera del repositorio: `Codex/BalanceActo120261212`. Todo se ejecuta en perfiles temporales y sin ventanas del juego, editor o depurador; no se lee ni reemplaza la partida habitual. Los controles del cierre, muerte/retorno y movimiento se complementan con simulaciones del motor; no constituyen una revisión artística nueva.

Verificación final: **872 comprobaciones sin fallos**, entre motor (36), kit Guerrero (36), pasivas (40), Muro (64), Duelista (34), Asesino (50), Asedio (37), ritmo compartido (32), balance/cadena (10), progresión acumulada (380), cierre de Tableta (43), muerte/retorno (20) y selección de clase en la aventura (90). La herramienta de cierre ahora sigue respondiendo a las viñetas que aparecen después de cargar; antes podía terminar de pulsar antes de que reapareciera la siguiente. No se cambió el diálogo del juego para acomodar la prueba.

Movimiento/cámara/agua y encargo inicial completos, ambos con salida 0 y `ENCARGO_V2_FINAL: true`. Lanzador `/comprobar`: importación y menú correctos, sin errores ni advertencias de importación. El aviso histórico ObjectDB de QA-03 no se considera resuelto por este pase.

Datos finales: `base_final.json` (84 casos; integra la repetición de Muro con su táctica corregida), `opciones_final.json` (43 casos) y `progresion.json` (cronología/recibos). No se publica ningún cambio remoto.
