# Serrabeak · gestos guiados por la referencia

**Pase posterior vigente:** [patas delanteras y alas separadas](SERRABEAK_PATAS_Y_ALAS_20261216.md). Corrige los cinco clips tras detectar flexión extraña y cruce de alas; sustituye la conservación de caminar/correr/derrota indicada debajo, que corresponde al antecedente. Se conserva la malla y el rig de reposo. Video nuevo de 23,27 segundos con frente/perfil/espalda y 210 controles aprobados.

**Revisión tras la devolución del creador:** las poses de la primera versión se parecían demasiado. Se ampliaron miradas, reajustes de alas e inclinación del ataque. Ahora el pico baja unos 43 cm durante la preparación; el ataque también abre las alas de forma más marcada. [MP4 y capturas vigentes](arte_fuente/serrabeak_movimiento_20261216/galeria.html). Los informes y capturas de `serrabeak_referencia_20261216` son el antecedente de menor amplitud.

Se refinan `Reposo` y `Ataque` en el modelo habitual de Serrabeak, conectado al encuentro de la cumbre. Basta reiniciar y continuar la partida. Las animaciones de caminar, correr y derrota conservan sus datos anteriores; también la malla, pesos, escala, materiales, cuarenta huesos y cuatro patas del rig corregido.

## Referencia aplicada

El creador aportó un video de Hogwarts Legacy para estudiar al hipogrifo: [fuente](https://youtu.be/-LZgmrpQN_4). Se revisó visualmente el MP4 recibido (426 × 240, aproximadamente 7:26), incluidos estos tramos:

| Tramo | Principio observado | Adaptación original |
| --- | --- | --- |
| 1:15–1:27 | Cuello erguido, observación y alas recogidas | Reposo de ocho segundos, respiración leve y dos miradas con pausas distintas |
| 1:35–1:37 | Inclinación conjunta de pecho/cuello con apoyo de las patas | Preparación del ataque: baja el cuerpo, inclina el pecho y luego el cuello |
| 3:24–3:31 | Apertura articulada y ajuste de alas | Flexión adicional del codo y pequeños ajustes escalonados de hombro, codo y plumas |

Las poses se reconstruyen sobre el Serrabeak recibido: no se extraen modelos ni animaciones de Hogwarts Legacy. El video no se copia al repositorio. Los aleteos en vuelo se conservan como referencia visual para otro trabajo; este cambio se aplica a los dos clips terrestres indicados.

## Movimiento y ajustes

El reposo alterna respiración, mirada y reajustes breves de cada ala; las articulaciones secundarias siguen al hombro con un pequeño retraso. El ataque baja el centro del cuerpo para sostener la inclinación y adelanta el cuello en el contacto; las cuatro plantas se mantienen ancladas. Recupera la postura al terminar la acción.

El adaptador de combate sigue dirigiendo preparación, contacto y recuperación: no se añaden acciones ni se cambian tiempos de turno, daño, reglas del jefe, acceso a la Tableta o guardado. Las comprobaciones comparan los datos de caminar/correr/derrota antes y después, además de la geometría.

Los valores artísticos siguen siendo provisionales y editables en [serrabeak_referencia.json](herramientas/blender/serrabeak_referencia.json): duración, respiración, miradas, plegado, retrasos y amplitudes del ataque. Los ángulos están en radianes; las distancias relativas se multiplican por la altura del modelo fuente. Cambiar ese archivo requiere volver a preparar el GLB con el generador de Blender; el juego utiliza los clips ya preparados, sin resolver la animación de nuevo en tiempo real.

Los clips nuevos parten del fotograma cero. La fase 0,36 termina la preparación y la 0,68 coincide con el contacto que dirige el adaptador existente. Las trayectorias usan entradas/salidas suaves y el ciclo vuelve a su pose inicial.

La revisión detectó además un problema en el adaptador compartido del lote: colocar manualmente el tiempo del clip no avanzaba la mezcla con la pose anterior. Ahora se avanza esa mezcla antes de aplicar el tiempo indicado por el combate; `mezcla_accion` queda editable en el Inspector. La caída termina de aplicar su pose al completar la espera, incluso en las pruebas sin procesamiento automático. Se verifica también el movimiento real del cuello durante el ataque, además de inspeccionar el clip por separado.

## Verificación y entrega

El MP4, cuatro capturas, el archivo Blender, los informes y la comparación vigentes quedan en `arte_fuente/serrabeak_movimiento_20261216`. Se usan perfiles temporales y el permiso gráfico/pesado ya concedido para la revisión de esta fauna. La resolución del video de referencia permite estudiar poses y peso; el resultado sigue siendo una adaptación artística provisional.

Pasaron 23 comprobaciones específicas y las 170 del lote. Se muestrean los ciclos completos a 60 muestras por segundo, midiendo continuidad, gesto de cuello/alas, cuatro apoyos, suelo y recuperación. Se exige que la preparación baje el pico más de 35 cm para diferenciarla del reposo. El deslizamiento horizontal máximo medido es de 7,2 mm en reposo y 10,5 mm en ataque; con el apoyo dinámico existente las plantas quedan a 4 mm del plano. El hueso del tobillo puede subir o bajar ligeramente al cargar peso: se mide separado del deslizamiento y de la piel de la planta.

La prueba recorre el adaptador de reproducción real, incluida su compensación sobre el terreno: la interpolación del clip aislado puede introducir una pequeña variación de altura que ese sistema corrige (máximo 2,1 cm en esta secuencia). El generador mide además las cuatro influencias normalizadas que se exportan. La comparación conserva la malla y los datos de caminar/correr/derrota.

La comparación de datos de los GLB confirma que solo cambian `Reposo` y `Ataque`; los canales de `Caminar`, `Correr`, `Derrota` y los atributos de la malla son idénticos. El aviso del almacén de certificados de Windows persiste; no corresponde a un error de script.

[Video y capturas vigentes](arte_fuente/serrabeak_movimiento_20261216/galeria.html). MP4 silencioso de 21,6 s, 1280 × 720 a 30 FPS, generado con tiempo fijo: no mide FPS reales. Reposo al inicio; ataque de perfil desde aproximadamente 0:09, repetición lenta explícita, caminar, correr y derrota. Se retiraron tres cuadros de encuadre inicial. La repetición lenta es solo de la demostración; el combate conserva sus propios tiempos. Copia de entrega: `Codex/Entregas/Serrabeak_Movimientos_20261216.mp4`.
