# Segunda visión y modelos incorporados al juego principal

Revisión completa trasladada desde la copia aislada `d99b34e`, incluidas la segunda visión `9912816` y la corrección del fundido `bb539a7`. Base anterior `a833895` conservada en `codex/respaldo-vision-modelos-a833895`. Commit local, sin publicación remota.

## Cómo probar

Usá el mismo acceso **Proyecto Emblema - Jugar**. En una partida nueva, completá la preparación, la forja, los dos aspirantes y la prueba del coliseo. Al salir se presenta la segunda visión de seis viñetas, con avance manual, ojos rojos graduales y la promesa de la Voz en la cueva. Al terminar, las cartelas desaparecen antes de ampliar el coliseo y fundir a negro; conserva 2,5 segundos y recupera la página si falla el guardado.

Después encontrás a **Antico con el nuevo modelo**. Su encargo conduce a la cueva y al **nuevo El Marcado**, presentado todavía como Desconocido, con la quemadura de su pecho y sus animaciones recibidas. El encuentro conserva tres rondas, salvación por la Marca, despertar con el Veterano y cierre hacia Salbruma. No se agregan recompensas o habilidades por las animaciones nuevas.

**Continuar** conserva el punto guardado: una partida posterior a la visión no se rebobina para repetirla. Tus partidas, respaldos, accesos y `project.godot` se conservaron por SHA-256; no hace falta borrar ni importar nada.

## Verificación

- En la carpeta principal: arranque y **408 controles** correctos: modelos 50, segunda visión 67, primeras viñetas 51, bordes 71, Antico 31, salvación 31, prólogo ampliado 71 y cierre 36. Todos con perfiles temporales y sin ventanas. Se excluye únicamente el aviso conocido del almacén de certificados raíz de Windows, sin modificar Windows.
- Antes del traslado: 37 controles gráficos de los modelos/encuentro y 55 de la segunda visión, en la copia aislada. Ventanas cerradas normalmente. Las revisiones gráficas usan puntos de partida preparados y, para la pelea narrativa, dados controlados; no constituyen una partida completa desde cero.
- Lote congelado y respaldado antes de copiar; escenas nativas autocontenidas, sin importación global. Originales ZIP intactos. Sin créditos Meshy.

[Capturas reales de Antico y El Marcado](C:/Users/Emi/Desktop/Emblema/Codex/Entregas/Antico_y_El_Marcado_Integrados/index.html) · [segunda visión](C:/Users/Emi/Desktop/Emblema/Codex/Entregas/Segunda_Vision_Kharzun_Revision_Visual/index.html) · [adaptación y límites de modelos](MODELOS_ANTICO_Y_MARCADO_RECIBIDOS.md). Registros finales en `arte_fuente/integracion_vision_y_modelos/`.
