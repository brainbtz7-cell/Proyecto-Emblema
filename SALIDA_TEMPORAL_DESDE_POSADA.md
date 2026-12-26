# Salida temporal desde la posada

La puerta existente de la habitación de Kharzun conserva su viaje normal. Después de la derrota de tres rondas ante El Marcado, la salvación por la Marca y el despertar, usar E en la puerta muestra:

1. **Continuar a Salbruma (prueba):** conserva el personaje y el progreso y carga la llegada normal de Bajíos.
2. **Salir a Kharzun:** utiliza el viaje anterior de la puerta y mantiene el prólogo activo.
3. **Quedarme en la posada:** cierra el diálogo sin cambiar destino o guardado; es la opción de cancelación predeterminada.

El HUD y la brújula señalan esta opción al despertar. La habitación inicial, antes de la salvación, conserva la salida habitual sin el menú de pruebas. Antico sigue ofreciendo su salida anterior durante la fase `cueva`; no reaparece después de la salvación.

## Condiciones y conservación

`estado_bloque.permite_salida_provisional()` es la condición compartida por el diálogo y el guardado: encargo de Antico aceptado y fase `cueva`, o fase `posada` con `derrota_marcado` y `salvacion_marca` registradas. La fase intermedia `salvacion` permanece bloqueada. No basta modificar el nombre de la fase.

El puente usa el guardado atómico ya existente. Retiene la fase `posada` y todos sus hitos; no llama a completar `posada`, `huida` o `completado`, no concede nivel ni recompensas extra y no altera al personaje. El indicador `origen_kharzun` cambia únicamente para que Continuar abra Salbruma; no representa la conclusión narrativa del prólogo. Se eliminan solo las coordenadas del traslado, para usar la entrada normal de Bajíos. Un progreso de Salbruma ya existente no se sobrescribe.

Cancelar o fallar la carga deja al personaje en la posada. Un fallo al escribir revierte el destino y permite reintentar. Las partidas ya guardadas en la posada obtienen la opción al cargar, sin repetir el encuentro ni empezar de nuevo.

## Validación aislada

153 controles sin ventanas: 45 del recorrido de salvación, recarga real y nueva puerta (incluidos cancelación, salida a Kharzun, errores, archivo y personaje completos); 19 de la salida anterior de Antico; 31 de guía/prólogo/gradas; 58 de geometría y reglas del encuentro. Todos con perfiles temporales, marcador final y cero fallos o errores. El destino del traslado es un alojamiento ligero con el sistema real de recepción de guardado; no se abrió el mundo completo ni una ventana para esta prueba.

La revisión gráfica previa de cueva, Kharzun y portada se conserva en `CUEVA_KHARZUN_Y_PORTADA_ACABADO.md`. El nuevo diálogo de la puerta se comprobó por sus controles reales, sin abrir otra revisión gráfica. Textos del aviso de posada editables en `salida_de_prueba.gd`. Denuncia y huida canónicas siguen pendientes.
