# Kharzun · encuentro con Antico

> Actualización posterior: [plano para revisar y salida temporal autorizada a Salbruma](KHARZUN_CUEVA_Y_SALIDA_PROVISIONAL.md). La cueva sigue sin construir; la opción de pruebas se ofrece al volver a hablar con Antico después de aceptar su encargo. Las referencias inferiores al antiguo límite son antecedentes.

El creador aprobó continuar con el reconocimiento de la Marca y la misión de la supuesta patrulla. Implementado sobre `0cdc13e`, únicamente en la copia aislada. La versión habitual `a0edef3` y su partida permanecen intactas. No se abrió juego, editor, debugger ni una ventana de captura; no hubo pruebas pesadas, recursos nuevos o créditos.

## Recorrido jugable

Después de finalizar la segunda visión, el objetivo indica hablar con **Antico, consejero de Nazarak**, en la calzada al noroeste del coliseo. Espera en `(33,0,-9)`, fuera del patio, la arena y las reservas de edificios del plano existente. La ubicación es editable; no se amplía ni se redistribuye la ciudad.

Antico reconoce la Marca y se presenta. Luego afirma haber perdido contacto con una patrulla cerca de la cueva prohibida, pide buscar sus rastros y envía solo al protagonista. No revela a El Marcado, la falsedad de la misión, su motivación ni el acuerdo entre ambos.

| Momento | Texto de prueba editable |
|---|---|
| Reconocimiento | «Un momento... Esa marca. La vi durante tu prueba.» |
| Presentación privada | «Soy Antico, consejero del rey Nazarak. Este asunto requiere discreción.» |
| Encargo | «Se perdió el contacto con una patrulla cerca de la cueva prohibida.» |
| Oferta | «Busca sus rastros y averigua qué ocurrió. Tendrás que ir solo. ¿Puedes encargarte?» |
| Respuestas | «Buscaré la patrulla.» / «Necesito prepararme.» |

Todas las líneas esperan la interacción del jugador. Prepararse devuelve el control y conserva la oferta. El reconocimiento ya leído se guarda y no se repite al regresar. Aceptar confirma **La patrulla desaparecida** y pasa a la fase `cueva`; Antico conserva un recordatorio interactuable, sin símbolo de encargo nuevo.

**El acceso y el escenario de la cueva todavía no están construidos.** El HUD lo indica como continuación no disponible en esta muestra. No se crea un disparador, un teletransporte o un destino vacío que parezca jugable. Este es el límite aprobado del bloque actual.

El nombre de la presencia sigue siendo «Voz en la cueva» hasta la explicación del Bardo. Antico no lo revela. El encargo es un paso privado del origen; no se añade al tablón público ni altera los encargos de Salbruma.

## Configuración y figura provisional

`mundo/kharzun/ajustes_antico.tres`, expuesto en la raíz de Kharzun mediante `ajustes_antico`, reúne posición, nombre, título, líneas, respuestas, recordatorio, objetivos y aviso del límite de la muestra. Puede asignarse otro PackedScene para el modelo.

**Qué es provisional:** textos concretos, posición y figura del consejero. Usa el mismo Klaimyr robusto de los figurantes de instrucción; no es un diseño definitivo de Antico ni un modelo nuevo aprobado. `puesto_kharzun.gd` permite reemplazar su figura sin rehacer la interacción. Los otros instructores conservan el modelo anterior.

No se dibuja una Marca nueva o se inventa su posición anatómica. El reconocimiento sucede mediante la intervención del consejero. Fachadas, agua parda, cámara, locomoción, nado, duelos, clases, armas y las viñetas existentes se conservan.

## Guardado y recuperación

El encuentro reutiliza `estado_bloque.gd` y `Kharzun.confirmar_accion`; no añade un segundo sistema de misiones o archivos de guardado. Los hitos `marca_reconocida` y `encargo_antico` son únicos. El segundo exige la fase correcta y el primero ya confirmado. No se dan EXP, monedas u objetos nuevos.

El punto de recuperación se confirma solo si la escritura real termina correctamente. Ante un fallo, se restaura el estado anterior y el jugador puede volver a intentar; la conversación libera movimiento e interfaz. Recargar tras aplazar o aceptar reconstruye el mismo estado. Un guardado del bloque anterior en `mision_antico`, sin esos hitos, permite escuchar el encuentro normalmente. No cambia la versión del archivo de partida.

Salir de la escena durante la charla libera el diálogo y el bloqueo de secuencia. No se modifica la autorización pendiente de Windows/Overwolf ni se intenta abrir nuevamente su confirmación.

## Verificación

**49 comprobaciones sin ventanas aprobadas**, con perfil temporal:

- 31 del encuentro real: visibilidad por etapa, contenido sin revelaciones, doble pulsación, reconocimiento, aplazar, aceptar, recordatorio, escrituras fallidas, recarga real y liberación de la interfaz.
- 18 de continuidad del origen: orden, repetición, formato JSON y restauración válida.
- Arranque general correcto, sin errores ni avisos del motor.

El alojamiento de prueba hereda la escena de Kharzun y usa su método de creación del encuentro y su escritura transaccional. Sustituye la construcción del mundo y el modelo por nodos mínimos. **Esto no es una revisión gráfica ni una comprobación física del trayecto**; no se cargó la capital completa para interferir con otros procesos. La posición se comparó con las plantas existentes, pero se revisará visualmente cuando se autorice el siguiente pase.

[Registros y resumen](arte_fuente/kharzun_antico/resultado.json). Comprobador: `herramientas/prueba_encuentro_antico.gd`. Las revisiones gráficas previas conservan su alcance anterior; no se cuentan como pruebas nuevas de Antico.

## Probar cuando vuelvas

Usar el acceso aislado `C:\Users\Emi\Desktop\Emblema\Probar_Kharzun_Aislado.cmd`. Si ya terminaste la segunda visión, Continuar permite encontrar a Antico al noroeste del coliseo. Si no, completar habitación → forja → dos duelos → forja → coliseo → segunda visión. No hace falta borrar una partida del bloque anterior.

Interactuar con E, leer el reconocimiento y probar «Necesito prepararme». Al regresar, aceptar «Buscaré la patrulla». Continuar después de recargar debe conservar el encargo y ofrecer solo el recordatorio.

## Siguiente bloque pendiente

Diseño propio de Antico y plano de la cueva prohibida antes de construirla; presentación de El Marcado, derrota narrativa, manifestación de la Marca, salvación y arco de denuncia/huida. No se implementaron recompensas o condiciones de una prueba de fe todavía abiertas.

Fuentes: Maestro v66 §§8.7 y 9.2, Misiones y Escenarios (Origen Klaimyr), decisiones posteriores del creador y [revisión de continuidad](KHARZUN_REVISION_DE_CONTINUIDAD.md).
