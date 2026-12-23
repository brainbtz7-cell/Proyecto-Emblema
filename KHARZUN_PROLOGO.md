# Kharzun: preparación del prólogo

Estado: primer bloque aprobado por el creador, con prioridad de diagramar antes de construir. Kharzun es una capital submarina. Preparación aislada; todavía no conectada al menú ni trasladada a la versión jugable. La primera visión, el nombre, los guardados existentes y Salbruma permanecen como estaban.

## Fuentes rectoras

- `Codex/ConsultaDocumentacion/AuditoriaActual/Proyecto_Emblema_Documento_Maestro_v66.docx.txt`, §§8.7 y 9.2.
- `Codex/ConsultaDocumentacion/AuditoriaActual/Proyecto_Emblema_Misiones_y_Escenarios.docx.txt`, Origen Klaimyr y Pendientes del origen.
- `PROPUESTA_APERTURA_LA_VOZ_20261218.md` y `PRIMERA_VISION_LA_VOZ_20261218.md`.

El Maestro prevalece sobre el orden antiguo de Narrativa: la cueva forma parte de la misión de origen. Antico, consejero de Nazarak, falsifica una patrulla desaparecida por miedo a una amenaza al statu quo. No se debe presentar como un aliado incondicional del Marcado ni revelar al protagonista la falsedad de su misión al recibirla.

## Secuencia confirmada

Primera visión y nombre (ya implementados) → confección del armamento según clase → prueba del coliseo sin ayudas/acompañantes → segunda visión («no temer») → encargo de Antico → cueva y primer encuentro con El Marcado → derrota y salvación por la Marca → posada → denuncia, persecución y huida → llegada al Acto 1.

La primera visión no contiene la advertencia de la segunda. El origen es Klaimyr, no se debe aplicar este arco automáticamente a otros orígenes futuros. Las clases actuales se conservan; no corresponde imponer lanza a todas.

## Diseño pendiente de confirmación

La documentación deja abiertos Kharzun y su arquitectura, Nazarak, el guerrero del coliseo, materiales y enemigos iniciales, bonificación/prueba de La Voz, combate con El Marcado y mecanismo concreto de salvación, denuncia y medio de traslado al Acto 1. No se consolidaron respuestas nuevas como canon.

Propuesta enviada al creador: primer bloque jugable de forja, dos duelos de instrucción para materiales de práctica, arma de la clase y coliseo contra un veterano sin acompañantes; valores y diálogos editables, sin EXP adicional y reintento tras derrota. Segunda visión y Antico para el bloque siguiente. APROBADO por el creador; pidió primero diagramar los escenarios como las referencias de Junco. Los planos propuestos están en revisión antes de construir. Se conservan cifras/diálogos editables y el arco posterior para el bloque siguiente.

## Base técnica preparada

`mundo/kharzun/progreso_del_origen.gd` conserva la etapa e hitos únicos, sin activar el prólogo al restaurar una partida anterior y sin duplicar avances ante señales repetidas. La restauración valida antes de sustituir datos válidos. Es un componente todavía sin conexión al guardado/menú; no declara el prólogo jugable.

No se abrió juego, editor o depurador, no se realizaron importaciones costosas y no se tocó la partida habitual. La autorización gráfica del pase anterior era para salto/rocas, no se extiende por inferencia a esta nueva escena.

Comprobación acotada: 18 controles aprobados de recuperación JSON, datos inválidos sin aplicación parcial, avance ordenado e idempotencia; registro en `arte_fuente/kharzun_preparacion/progreso.log`. El componente todavía no equivale a guardado de una escena de Kharzun.

## Nueva dirección: capital submarina y viñetas

El creador confirmó expresamente que Kharzun está construida bajo el agua. Las láminas de este pase proponen un distrito de piedra mineral, arcilla y arena, con posada/forja a izquierda, patio al centro y coliseo a derecha. Son propuestas de fachadas y composición; no constituyen una aprobación posterior automática. [Planos y maqueta](arte_diseno/kharzun/planos_y_vinetas_v1/index.html).

Se prepararon la vista general, tres detalles, plano de circulación y una página de cinco viñetas. Se corrigieron las entradas con rampas/acceso central y se retiraron de la lámina A figuras de animales no previstas. La lámina C usa un corte didáctico para ver la arena; no construir un hueco permanente en el muro.

El interior de la forja y su funcionamiento submarino siguen abiertos. No incorporar fuego sumergido ni una cámara seca por inferencia. Movimiento y respiración en la capital también requieren definición; la natación de superficie actual no equivale a recorrer una ciudad inundada.

La Voz debe mostrar información o escenas en cuatro o cinco viñetas acumulativas, reveladas de una en una, hasta completar la pantalla. También puede usarlo el intercambio previo al nombre. Las anteriores permanecen y se avanza por acción del jugador. El montaje propuesto conserva las frases aprobadas y dos pausas visuales; no inventa historia cosmológica. Detalle en `GUIA_VINETAS_LA_VOZ.md`.

La entrega para el creador se encuentra además en `Codex/Entregas/Kharzun_Planos_y_LaVoz_v1/index.html`. Cinco PNG validados por firma/dimensiones/CRC, enlaces locales, SVG/XML, JSON y sintaxis de JavaScript comprobados. No se ejecutó la maqueta en navegador ni el juego, no se tocaron escenas/guardados, no hubo créditos Meshy ni publicación remota.
