# Serrabeak · apoyo delantero y separación de alas

Corrección solicitada tras el video anterior: las patas delanteras flexionaban de manera extraña y las alas se atravesaban. Se revisan los cinco clips de Serrabeak sobre la misma malla y el mismo rig de cuarenta huesos.

## Patas

El codo calculaba su plano desde una cadena casi recta. Al cambiar el apoyo, esa dirección podía pasar hacia el costado. Ahora las dos patas delanteras tienen una dirección de flexión fija respecto del pecho, ligeramente hacia fuera y hacia atrás, y límites editables de extensión/flexión. Se resuelve el triángulo de la pata para mantener su orientación durante la inclinación, la marcha, la carrera y la derrota.

Los pasos se centran dentro del alcance de las articulaciones. La recuperación usa una curva con velocidad continua al despegar y aterrizar, elevación suave y pequeña flexión de la garra antes de volver al apoyo. Las velocidades de lectura de los clips se ajustan a la distancia que recorren las patas durante la fase de apoyo: 0,9375 m/s de referencia al caminar y 3,181818 m/s al correr. Esto modifica la lectura visual, no la velocidad del actor ni las reglas de combate.

## Alas

Se abre más el hombro y se contrarresta parte del plegado en el codo. Se compararon combinaciones de ángulos sobre la malla deformada, buscando mantener cada abanico en su lado del cuerpo. El nuevo plegado base es 0,65 rad en hombro y −0,20 rad en codo; conserva los ajustes de reposo y la apertura del ataque.

La comprobación del generador usa cuatro influencias normalizadas por vértice y el marco del pecho. Se revisan 45.400 vértices de los abanicos, excluyendo la inserción inmediata junto al torso. En cada fotograma preparado, el abanico izquierdo debe permanecer a la izquierda y el derecho a la derecha con un margen mínimo configurable. Esta comprobación se complementa con vistas de frente, perfil y espalda; no es una prueba de todos los contactos entre plumas individuales.

## Entrega y ajustes

[Video de 23,27 segundos, seis capturas e informes](arte_fuente/serrabeak_patas_alas_20261216/galeria.html). Frente al inicio, ataque de perfil desde ~0:09, espalda desde ~0:14, marcha desde ~0:16 y carrera desde ~0:18. Incluye repetición lenta del ataque y derrota. Es una grabación del banco con la figura habitual, no del recorrido completo por la cumbre. MovieWriter usa tiempo fijo: los 30 FPS del archivo no son una medición de rendimiento.

Verificación final: **210 controles aprobados** — 17 de articulaciones, 23 del gesto y apoyo en el controlador, 170 del lote de fauna. Los codos conservan su dirección en los cinco clips; la variación máxima por muestra a 60 Hz es ~0,088 rad al caminar y ~0,145 al correr. La mediana de deslizamiento delantero durante el apoyo es ~0,00046 m/s y ~0,00423 m/s, respectivamente, en el banco sobre plano. No implica apoyo perfecto sobre cualquier relieve. Los abanicos muestreados mantienen ~0,49 m de separación mínima en unidades del juego. Se inspeccionaron las capturas y tramos del video de marcha/carrera/ataque; no se observaron los cruces centrales de alas del pase anterior.

La comparación de atributos confirma malla idéntica; cambian los cinco clips. Se adjuntan fuente Blender, hashes, informes y registros en `arte_fuente/serrabeak_patas_alas_20261216`. Importación y pruebas finalizaron sin errores de script observados. Persiste el aviso del almacén de certificados de Windows; la grabación avisó de poco espacio libre, pero se completó y convirtió correctamente. Los procesos de prueba y conversión están cerrados; la partida habitual se mantuvo aislada.

Los valores siguen editables en [serrabeak_referencia.json](herramientas/blender/serrabeak_referencia.json). Cambiar posiciones de apoyo, límites o plegado requiere volver a preparar los clips con el generador de Blender. La mezcla en el motor y el apoyo sobre el terreno se conservan.

La malla, materiales, esqueleto de reposo y tamaño siguen siendo los recibidos. Esta corrección afecta a los cinco clips de Serrabeak; sustituye la conservación de caminar/correr/derrota de los dos pases anteriores. Las demás especies, misiones, lógica del encuentro y formato de guardado conservan su implementación.

Se usa el permiso gráfico/pesado ya concedido para esta revisión, con perfiles temporales. Reiniciar y continuar la partida permite probar la versión corregida. La amplitud artística sigue sujeta a revisión del creador.
