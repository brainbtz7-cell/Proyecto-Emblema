# Kharzun: preparación del prólogo

Estado: preparación aislada; todavía no conectado al menú ni trasladado a la versión jugable. La primera visión, el nombre, los guardados existentes y Salbruma permanecen como estaban.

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

Propuesta enviada al creador: primer bloque jugable de forja, dos duelos de instrucción para materiales de práctica, arma de la clase y coliseo contra un veterano sin acompañantes; valores y diálogos editables, sin EXP adicional y reintento tras derrota. Segunda visión y Antico para el bloque siguiente. Pendiente de respuesta; no se implementa esta propuesta sin confirmarla.

## Base técnica preparada

`mundo/kharzun/progreso_del_origen.gd` conserva la etapa e hitos únicos, sin activar el prólogo al restaurar una partida anterior y sin duplicar avances ante señales repetidas. La restauración valida antes de sustituir datos válidos. Es un componente todavía sin conexión al guardado/menú; no declara el prólogo jugable.

No se abrió juego, editor o depurador, no se realizaron importaciones costosas y no se tocó la partida habitual. La autorización gráfica del pase anterior era para salto/rocas, no se extiende por inferencia a esta nueva escena.

Comprobación acotada: 18 controles aprobados de recuperación JSON, datos inválidos sin aplicación parcial, avance ordenado e idempotencia; registro en `arte_fuente/kharzun_preparacion/progreso.log`. El componente todavía no equivale a guardado de una escena de Kharzun.
