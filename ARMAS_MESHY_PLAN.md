# Armas de las clases implementadas · lote integrado

**Estado vigente · lote integrado · 15/12/2026:** nueva orden explícita del creador: «Generá e integrá el lote aprobado de 11 armas (231 créditos)». Sustituye la pausa operativa que aparece como antecedente debajo. Once modelos T3 + Meshy 7 PBR 2K descargados, montados y activos en el juego; costo comprobado 231, saldo final 860. [Catálogo, ajustes y verificación](objetos/modelos/armas/LEEME.md). No volver a generar estas piezas: continuar desde sus IDs/GLB.

## Antecedentes de aprobación y preparación

**Actualización operativa · 15/12/2026:** el creador indica que generará los modelos 3D después y solicita revisar lo existente. Las aprobaciones de diseños/presupuesto inferiores son antecedentes vigentes, pero no se inicia producción Meshy durante este frente. Esperar las entregas y coordinar su montaje. El juego sigue usando geometría temporal. Auditoría y correcciones de agarres/alcance visual en [AUDITORIA_PROTAGONISTA_20261215.md](AUDITORIA_PROTAGONISTA_20261215.md), con 245 controles breves aprobados sin ventanas; cero créditos en este pase.

Estado vigente · 15/12/2026: **el creador aprobó el kit completo de once diseños y sus láminas**, con T3 + Meshy 7 PBR 2K por 231 créditos. Confirmación recibida: «Sí, me gustan todos». La aprobación visual y de presupuesto ya están dadas; la producción 3D todavía no se inició mientras se atiende su pedido de referencias neutrales del acompañante. [Galería aprobada](arte_diseno/armas_clases_20261215/galeria.html) e [índice con prompts](arte_diseno/armas_clases_20261215/LEEME.md). No volver a pedir estas aprobaciones salvo cambios de alcance/costo o repeticiones de pago.

Presupuesto consultado antes de las láminas: 1171 créditos de saldo, cuenta Pro con descargas sin límite según la herramienta conectada. En este paso de imágenes no se llamó a creación de Meshy ni se gastaron créditos allí. Las imágenes se crearon con la herramienta integrada de esta conversación. Escudo v2 vigente: un solo panel; v1 archivada. No hay cambios al juego, guardado o equipo; no se abrió el motor/debugger ni se hicieron importaciones o pruebas pesadas.

## Alcance propuesto

El catálogo jugable contiene Guerrero (Especialista/Bárbaro), Clérigo (Muro/Asedio), Pícaro (Duelista/Asesino) y Explorador (Domador/Cazador). Sus diez combinaciones de equipo necesitan once diseños únicos. Un mismo escudo sirve para ambos Clérigos; una misma daga se duplica para Asesino y acompaña a la espada del Duelista. No supone habilitar armas entre clases ni modificar sus reglas.

Son propuestas visuales reemplazables, no nuevas reglas ni diseños canónicos aprobados. Se propone madera oscura, cuero castaño y acero mate con pequeños remaches de bronce, siguiendo el equipo actual. Las empuñaduras se mantienen legibles para poder ajustar las manos.

| Grupo | Diseño propuesto | Operaciones de modelo distintas |
|---|---|---:|
| Guerrero / Especialista | Lanza de guerra de asta recta y punta de hoja; tridente de tres puntas con la central algo más larga | 2 |
| Guerrero / Bárbaro | Mandoble de dos manos con cruceta simple; hacha de guerra de un filo y cabeza contundente | 2 |
| Clérigo / Muro | Maza de aletas, corta y claramente de contacto | 1 |
| Clérigo / Asedio | Vara/cetro largo de madera y remate metálico pequeño, distinguible de la maza | 1 |
| Ambos Clérigos | Escudo grande de tablas, borde metálico y agarre trasero funcional | 1 |
| Pícaro | Espada corta de hoja recta; daga reutilizable en los dos juegos de armas | 2 |
| Explorador / Domador | Mango de látigo con cuero trenzado; conservar y ajustar la correa articulada existente | 1 |
| Explorador / Cazador | Cuerpo de arco recurvo de madera; cuerda y flecha conservan su movimiento actual | 1 |

La correa, cuerda, flecha y duplicación de dagas se resuelven localmente: no se presupuestan como generaciones adicionales. No se necesita rigging o animación de Meshy para estos objetos; conservar los sistemas de ataque existentes. Preservar también `SalidaMagica`, origen de empuñaduras y puntos de tiro.

## Costos consultados

Por pieza: geometría + textura 2K + una operación de tamaño de 1 crédito. No incluye regeneraciones opcionales ni intentos de pago repetidos. La adaptación local no consume créditos de Meshy. Los precios son los publicados por `get_balance`, no un cargo ya realizado.

| Geometría | Textura | Por diseño | Once diseños |
|---|---|---:|---:|
| Meshy T2 | N1 2K (color) o Meshy 7 2K (PBR) | 16 | 176 |
| Meshy T2.5 | N1 2K (color) o Meshy 7 2K (PBR) | 16 | 176 |
| Meshy T3 Preview | N1 2K (color) o Meshy 7 2K (PBR) | 21 | 231 |

T2/T2.5 cuestan 5 de geometría; T3 cuesta 10; ambos modelos de textura cuestan 10 a 2K; tamaño cuesta 1. N1 sólo entrega color. Para estas armas se recomienda **T3 + Meshy 7 PBR a 2K**, para distinguir metal, madera y cuero por sus materiales; al precio consultado cuesta lo mismo que T3 + N1. Se usaría geometría de juego con objetivo de triángulos, sin generar un modelo denso para remallarlo después.

También es posible dividir el trabajo con T3: Clérigos (maza, vara y escudo), 63; Guerreros (cuatro armas), 84; Pícaros (espada y daga), 42; Exploradores (mango de látigo y arco), 42. Total 231. Una repetición, variante o cambio de textura de pago necesitaría autorización adicional.

## Secuencia propuesta

1. Completado: el creador eligió once diseños con T3 + Meshy 7 PBR 2K, presupuesto de 231 créditos.
2. Completado: láminas entregadas y aprobadas por el creador, una por diseño. Prompts y originales preservados; no se usó generación de imágenes de Meshy.
3. Generar cada modelo una vez, conservar IDs, descargar GLB y originales, ajustar tamaño real, UV/material y puntos de agarre localmente. Registrar costos y procedencia.
4. Activar un catálogo visual independiente de daño, precisión, estilo y equipamiento permitido; preservar las apariencias anteriores como respaldo.
5. Verificar cambios con perfil temporal. No abrir una instancia gráfica sin autorización vigente; las pruebas de rutina pueden hacerse sin ventanas. El creador valora cada diseño en el juego antes de consolidarlo.

## Corrección de agarre ya aplicada

La captura del creador mostró la muñeca izquierda enrollada al sostener el escudo. El adaptador estaba imponiendo a esa mano la misma orientación que a la derecha. El rig Meshy necesita el sentido opuesto del pulgar en el agarre trasero del escudo. Se separó el cálculo de base de agarre en `FiguraPortavoz` y se ajustó únicamente ese caso en `FiguraPortavozMeshy`; los otros modelos y armas conservan su orientación previa. No se tocaron pesos, textura del cuerpo ni clips originales.

En el diagnóstico sin ventanas, la torsión longitudinal de la muñeca pasó de aproximadamente 162° en reposo a 17°; en guardia queda alrededor de 33°. El escudo temporal incluye ahora un maneral y sus soportes en el punto de contacto, en lugar de una tabla separada 12 cm de la palma.

El pedido adicional del creador exige brazos menos rígidos al caminar. La figura ahora toma posición, orientación y polo de codo del clip de marcha; las armas de una mano, dagas, escudo y arco acompañan esos movimientos. Las armas de dos manos mantienen el apoyo sobre su asta/mango y una inclinación de transporte junto al cuerpo, con el agarre dominante algo elevado respecto de la mano libre del clip. El escudo acompaña su brazo; la cuerda del arco permanece suelta. El cambio se mezcla en 0,28 s y se retira al detenerse, nadar o ejecutar un corte importado. No se cambian las poses de combate ni las reglas de ataque.

Los ajustes son visuales/provisionales y están expuestos en `jugador/modelos/animaciones_meshy.tres`, mediante `PerfilAnimacionesMeshy`: `portar_equipo_relajado`, `mezcla_de_portado`, `eje_de_portado_largo`, `elevacion_portado_largo` y separaciones de manos para asta/arma pesada. Se puede desactivar la postura nueva sin revertir otros cambios.

La prueba existente se amplió de 60 a **106 controles**: añade torsión menor de 70° y contacto de palma/maneral menor de 1,5 cm para Muro y Asedio, en reposo, guardia, insignia y ataque; brazos bajos, contacto durante 120 pasos de animación y recuperación al detenerse para las diez combinaciones de equipo. Pasan sin ventanas, con audio Dummy y perfil aislado. Incluyen copias, inventario, arena, marcha, nado y cortes. Importación sin errores de scripts; persiste el aviso del entorno al leer el almacén de certificados de Windows. No se abrió juego/editor gráfico/debugger para esta corrección. La valoración visual del resultado queda pendiente de la prueba del creador; el rig sigue sin dedos independientes para cerrar cada garra por separado.

Registros finales locales en `Codex/Revisiones/EquipoMeshy_20261215/`: `marcha_ciclo.log` e `importacion_final.log`. Los modos `prueba` y `encargo` de `captura.gd` también terminaron con salida 0, este último con `ENCARGO_V2_FINAL: true`; el cierre del modo `prueba` informa cuatro instancias de ObjectDB sin liberar. Ese ensayo antiguo no está validando la apariencia de las manos y no se presenta como un registro sin advertencias. La prueba específica de 106 controles no informa esa fuga.
