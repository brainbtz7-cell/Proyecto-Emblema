# Reconocimiento de Junco y recorrido del Bastión

**Sustitución vigente · 03/12/2026:** el creador reemplazó las dos visitas y nueve recintos por una incursión compacta de sigilo, bote directo, jefe/Capitán en el mismo lugar y regreso a Junco. Los dos encargos y sus premios se conservan. Ver BASTION_SIGILO.md; el reconocimiento de Junco y su emboscada siguen vigentes. Lo que describe dos visitas abajo es historial.

**Actualización vigente 02/12:** el rediseño acordado ya está aplicado en REDISENO_DE_RECORRIDOS_SALBRUMA.md. Reemplaza las posiciones anteriores y el acceso a pie de Junco a Caleta: ahora se embarca en el muelle. Se conservan claves, premios y las dos visitas al Bastión.

**Actualización posterior · 02/12/2026:** la reubicación de Albor/Cayo y la adaptación conjunta del río, terreno y accesos ya se implementan en REUBICACION_REGIONAL_SALBRUMA.md. Las menciones de geografía pendiente de este informe registran el estado anterior.

02/12/2026. Sustituye la propuesta anterior de asaltantes permanentes con barca desde Albor. Decisiones expresas del creador: reconocimiento dentro de Junco; Caleta → Campamento → Bastión; **dos visitas**, conservando rescate antes de La última marea; acceso provisional sin añadir buceo.

## Cómo probarlo

Abrir el acceso habitual y elegir Continuar o Nueva partida. Las misiones históricas iniciadas conservan su estado; no hace falta borrar la partida.

1. Entregar Pesca bajo asedio habilita Levanta las defensas y Equipo para sobrevivir. Entregar ambas habilita Mermar sus filas.
2. Al aceptar Mermar sus filas aparecen **siete exploradores Klaimyr en Puerto Junco y su perímetro**, indicados en mapa/brújula. Son los necesarios para la misión. E inicia el duelo; se conserva la agresión por cercanía de nivel 1. No aparecen antes, no quedan después de cumplirla y descansar no los repone.
3. Entregar Mermar sus filas habilita Sospechas en la calma. Su aviso recomienda curarse; los tres duelos de la emboscada siguen siendo consecutivos, sin acciones libres entre ellos.
4. Aceptar Rescata al jefe pesquero abre el paso al norte de Junco, en la ribera. Cruzar sus límites activa el fundido automáticamente: **Caleta (3 etapas) → Campamento del Reflujo (1) → Bastión Sumergido (5)**. El jefe está en Recinto de cautiverio, cuarta etapa del Bastión. E lo libera; acompaña la vuelta a Junco, donde se entrega el rescate.
5. Se habilita La última marea. Aceptarla permite una segunda incursión. **Antes de entrar al Bastión desde Campamento** aparece «Preparáte bien», advirtiendo los dos soldados y el capitán, sin curarse ni cambiar equipo entre esos duelos. Se puede cancelar para prepararse.
6. La puerta de Cautiverio al Núcleo de mando solo abre después de iniciar La última marea. Dentro del Núcleo se enfrentan automáticamente **Soldado Klaimyr → Soldado Klaimyr → Capitán Klaimyr**, usando el mismo motor, arena y HUD. Conserva los PV entre duelos. Solo el capitán cumple el objetivo de misión. Al ganar vuelve a exploración sin pulsar otro botón.

El primer rescate no obliga a matar al capitán ni permite adelantar su sala. Los tres enemigos finales son únicos: guardar/continuar omite los ya vencidos y el descanso no los resucita. Si se continúa entre duelos, se conserva el bloqueo de secuencia y arranca el siguiente sin ventana libre para curarse/equiparse. El reintento por derrota pertenece al duelo actual; no se cuenta como victoria.

## Escenarios y configuración

Es greybox original de prueba: suelo, agua, rocas, postes, carga y corredores de piedra con la cámara abierta por arriba. No es la arquitectura final del Bastión. La natación de superficie sigue disponible, pero el acceso aprobado usa un paso con fundido, sin añadir movimiento submarino.

Cada etapa está separada técnicamente 360 m, fuera del alcance visual de la anterior. No son coordenadas geográficas de Salbruma. El recorrido conserva lectura sobre X, profundidad contenida en Z, cámara y movimiento existentes. Hay entradas y retornos seguros en ambos sentidos. **Los límites internos no llevan rótulo de destino**; el nombre sobre el suelo se reserva para cambios de SubZona completa. El mapa local muestra la etapa actual y sus pasos.

- `mundo/paso_con_fundido.gd` hereda el viaje existente: cruce automático, destino, bloqueo por misión, rótulo opcional y advertencia configurable. No duplica el fundido ni el teletransporte.
- `mundo/salbruma/rama_klaimyr.gd` organiza las nueve etapas, origen/separación exportados, entradas, enlaces, rescate y núcleo. `etapa_renegados.gd` genera cada recinto; `terreno_de_caleta.gd` define el terreno regional sin sobrescribir el shader del suelo civil.
- `reconocimiento_de_junco.gd` controla siete marcadores según estado y avance. Cantidad, escena, encargo y posiciones son editables. Recupera bajas de partidas históricas incluso si no tenían identificadores individuales; nunca regala una victoria o EXP.
- `encuentro_de_junco.gd` comparte emboscada y desenlace. Escenas/nombres por punto y opción de contar solo el último permiten la escolta del capitán. Guarda bajas por marcador y evita que una escena vieja continúe su secuencia después de cargar.
- Las fichas de soldados y capitán siguen siendo las provisionales editables existentes: soldados comunes N1/16 PV; capitán N2/22 PV y límite de 15 turnos propios. No se inventa una ficha definitiva de soldado ni premios adicionales. El capitán conserva su EXP incluida en el encargo.

## Archivos modificados

Escena grande: `mundo/salbruma/salbruma.tscn` (reconocimiento, retirada de la barca de Albor, rescate, núcleo final y rama). Nuevos scripts: paso, reconocimiento, rama y etapa, con sus UID.

Integración: `fauna/criatura_de_prueba.gd`; `mundo/salbruma/{encuentro_de_junco,rescate_de_junco,caleta_de_renegados,terreno_de_caleta,terreno_salbruma,elementos_de_salbruma,trazado_salbruma}.gd`; `nucleo/ambiente_de_exploracion.gd`; `interfaz/{mapa_de_salbruma,plano_del_refugio,brujula_de_exploracion}.gd`.

Misiones: los seis recursos `puerto_junco_{guardia_asaltantes,guardia_emboscada,jefe_defensas,pescador_cuero,tablon_rescate,ultima_marea}.tres`. Se conservan IDs guardados; cambian requisitos, indicaciones y ubicación, sin duplicar recompensas.

QA: nuevas herramientas de reconocimiento y rama; actualizadas las de asaltantes, audio/caleta, capitán, ciclo de descanso, costa y desbloqueos. Documentación: este informe, estado, registro, pendientes, LEEME, matriz de misiones y notas de sustitución en los informes anteriores.

`project.godot`, fuentes/modelos aprobados, Documento Maestro y partida personal no se modifican. Sin assets externos, nuevas dependencias ni publicación remota.

## Verificación y límites

Pruebas en segundo plano, sin ventanas del juego/editor/depurador, con partidas temporales. La herramienta de rama prueba las dos visitas completas, cruces físicos, rescate con E, acompañamiento, entrega, advertencia cancelada/aceptada, gate del núcleo y los tres duelos; también carga después del primer soldado y ausencia de EXP duplicada. Las herramientas de reconocimiento y desbloqueos cubren el orden nuevo y partidas históricas. Resultados finales en el registro y estado de esta entrega; logs en `../ReconocimientoYBastion`.

No se afirma una nueva revisión gráfica manual. Queda por revisar la composición visual jugando y reemplazar el greybox por el diseño ambiental aprobado. **Albor al noroeste de Junco y Cayo al sur de Albor siguen pendientes de reubicación conjunta con el río y los accesos**. Bajíos/Marismas y el resto del mundo continuo todavía no están divididos íntegramente en etapas aisladas. Buceo, arquitectura final, balance de soldados y migración de sicario/profeta siguen pendientes.

Verificación final: importación de Godot con 0 ERROR/0 WARNING; 745 comprobaciones sin fallos: reconocimiento 57, rama completa 69, asaltantes/retirada 47, audio/caleta 57, capitán 36, ciclo de descanso 40, costa 39 y desbloqueos 400. Movimiento/cámara/agua y encargo Uscita completos, salida 0 y ENCARGO_V2_FINAL: true. Sin ventanas ni uso de la partida personal. La herramienta histórica de desbloqueos conserva únicamente el aviso de cuatro ObjectDB al salir (QA-03); las demás ejecuciones finales indicadas y la importación no registran errores/avisos. No se realizó una nueva revisión gráfica manual.
