# Kharzun y cueva integrados al juego principal

Integración completa solicitada por el creador: muestra gráfica de Kharzun y cámara final, cueva de Antico con encuentro de tres rondas, salvación por la Marca y salida temporal desde la posada. Código preparado y verificado en la copia aislada `965b951`; base principal anterior `260547c`, conservada en `codex/respaldo-prologo-260547c`. El menú intermitente ya integrado se conserva.

## Cómo probar desde el mismo acceso

1. Abrir **Proyecto Emblema - Jugar** y usar Continuar. No hace falta borrar la partida ni elegir otra clase. Las partidas de Salbruma conservan su destino; las del prólogo conservan su fase.
2. En el prólogo, aceptar el encargo de Antico y seguir la brújula a la cueva. E permite entrar, regresar antes del encuentro y hablar con la presencia de la cámara final.
3. El combate usa la interfaz actual, protagonista suroeste y rival noreste. Tras tres rondas completas se activa la derrota narrativa sin Reintentar; la Marca resplandece y el personaje despierta en la posada.
4. Después de despertar, acercarse a la puerta de la habitación y pulsar **E**. Elegir **Continuar a Salbruma (prueba)**, **Salir a Kharzun** o **Quedarme en la posada**. La brújula y el objetivo lo indican. La habitación inicial conserva su salida normal.
5. Al confirmar Salbruma, aparece la espera de carga y se llega al punto habitual de Bajíos. Continuar recuperará ese destino. Antico conserva también su salida temporal anterior a la cueva.

No se copiaron partidas entre perfiles: ambos guardados originales siguen intactos. Una partida ya guardada en `posada` obtiene la opción al recargar, sin repetir el combate. La actualización no fuerza a una partida anterior de Salbruma a volver al prólogo.

## Progreso y límites

Se conserva el personaje entero: nombre, clase/estilo, salud, nivel, EXP, bolsa, equipo, llaves y monedas. El guardado del prólogo mantiene `posada` y todos sus hitos, incluida la salvación; no completa `posada`, `huida` o `completado`, ni concede recompensas o nivel extra. Solo cambia el indicador de escena de entrada para que Continuar abra Salbruma. Se descartan las coordenadas de Kharzun al trasladar para usar la entrada normal de Bajíos.

La salida requiere el encargo de Antico y la fase `cueva`, o la fase `posada` con derrota y salvación registradas. Durante `salvacion` está bloqueada. Cancelación, errores de carga/escritura y reintentos conservan el punto anterior; un progreso de Salbruma ya existente no se sobrescribe.

**Pendientes:** modelo definitivo de El Marcado, denuncia de Antico y huida narrativa. La figura del rival y el detalle artístico siguen como muestra. El puente temporal no sustituye esas escenas.

## Acabado incorporado

- Cámara final modelada en Blender: roca, bóveda, arena PBR, grava, algas y burbujeo de borde. Agua parda y recorrido conservados; corrección local del SSAO que ocultaba la muestra.
- Kharzun: materiales minerales en fachadas, calzadas e interiores, y aristas biseladas sin mover edificios ni cambiar colisiones. Forja seca y ciudad sumergida con agua parda, peces y burbujas conservadas.
- Portada actual intacta: corriente cada 5 segundos, respiraderos 5/7/8 segundos y título menor. Fuente editable y capturas reales en `arte_fuente/cueva_muestra_blender/`.

[Guía de salida y reglas de conservación](SALIDA_TEMPORAL_DESDE_POSADA.md) · [acabado y capturas previas](CUEVA_KHARZUN_Y_PORTADA_ACABADO.md) · [prompts para Meshy](PROMPTS_MESHY_KHARZUN_Y_CUEVA.md).

## Comprobaciones y respaldo

153 controles aprobados en la preparación aislada; **322 controles en la carpeta principal**, más arranque sin errores. Incluyen tres rondas y salvación reales sobre alojamiento ligero, archivo y recarga de posada, opciones reales de la puerta, traslados, fallos/cancelación, reglas de los ocho estilos actuales, geometría, guía, gradas, Antico, materiales, menú y primera visión. Todos usan perfiles temporales y marcadores finales. No se abrió una ventana ni una importación global en esta integración. La revisión gráfica previa de la muestra aislada queda como evidencia anterior; el nuevo diálogo se comprobó sin renderizar.

Las partidas `.json` y sus respaldos, el lanzador y `project.godot` se cotejaron por SHA-256 y permanecen idénticos. Manifiesto de archivos trasladados, respaldo y registros en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/IntegracionKharzunCompleto/`. Al terminar se retira `.godot/revision_en_curso`. Sin créditos o publicación remota.
