# Escarión especial y Anómalo · vistas individuales para Meshy

El creador aprobó ambos diseños de la [lámina v2](../lamina_v2.png) y pidió preparar sus vistas para Meshy. Se entregan **ocho PNG de 1254 × 1254**, originales generados, sin recortes, deformación o remuestreo. Cada imagen tiene un solo animal, fondo blanco y ningún rótulo.

[Abrir galería comparativa](galeria.html).

| Vista | Especial veterano | Anómalo rojo |
|---|---|---|
| Frente | [01_frente.png](especial/01_frente.png) | [01_frente.png](anomalo/01_frente.png) |
| Perfil izquierdo, hocico a la izquierda | [02_izquierda.png](especial/02_izquierda.png) | [02_izquierda.png](anomalo/02_izquierda.png) |
| Espalda | [03_espalda.png](especial/03_espalda.png) | [03_espalda.png](anomalo/03_espalda.png) |
| Perfil derecho, hocico a la derecha | [04_derecha.png](especial/04_derecha.png) | [04_derecha.png](anomalo/04_derecha.png) |

## Uso

En `Codex/Entregas/`, junto al proyecto, están `Escarion_Especial_Meshy_20261216.zip` y `Escarion_Anomalo_Meshy_20261216.zip`. Cada ZIP contiene únicamente las cuatro imágenes de esa variante, ordenadas por nombre. Extraerlas y cargar sus cuatro PNG juntos en una generación; procesar cada variante por separado. La lámina y la galería son para revisar: las entradas del modelo son los archivos individuales.

Los animales tienen cabeza alineada con el cuerpo, boca cerrada, cuatro patas en apoyo y cola segmentada relajada en el plano central. En los perfiles se corrigieron cámara y superposición de patas: las del lado opuesto quedan naturalmente ocultas tras las cercanas; no es una pose con solo dos extremidades ni de marcha. La cola completa se define en los perfiles; de espalda aparece centrada y acortada por la proyección.

## Rasgos que deben conservarse

- **Especial:** placas de tierra/ocre envejecidas, melladas y con grietas finas antiguas. Ojo **izquierdo anatómico blanco/opaco**, con cicatriz facial; dos cicatrices curadas en la pata delantera izquierda. En el frente se ven a la derecha del observador. El perfil derecho tiene ojo sano ámbar y pata delantera sin esas cicatrices. Se conservan cuatro apoyos, rostro y cola aprobados. La ceguera sigue siendo visual, sin añadir reglas de combate.
- **Anómalo:** placas rojas/granates, sombras borgoña, bordes marfil y cresta algo irregular. Ambos ojos ámbar, sin cicatrices ni ojo blanco; no vuelve la paleta azul de la propuesta descartada.

Se inspeccionaron las ocho salidas: orientación, cabeza sin giro, rasgos por lado, cola completa en perfiles, paleta y pose de apoyo. Frente y espalda complementan las patas ocultas de los perfiles. Son **ilustraciones de referencia, no proyecciones extraídas de una malla única**: pueden persistir variaciones de escala, cantidad de pequeñas placas/garras, grietas o sombreado entre dibujos. El reverso y el costado anteriormente oculto son una continuación ilustrada del diseño aprobado. Al obtener el modelo, comprobar cuatro patas, longitud y segmentación de cola, capas de placas y lateralidad del ojo/cicatrices.

## Procedencia y comprobaciones

Se usó **image_gen integrada**, desde la lámina v2 aprobada, la anatomía original y las nuevas vistas de cada variante. Los perfiles izquierdos se corrigieron para retirar el ángulo de tres cuartos y alinear las patas en reposo; solo las versiones elegidas se incluyen en los ZIP. [Prompts exactos y correcciones](prompts/), [archivos y SHA-256](archivos.json) y `preparacion.json` conservan la procedencia.

Ocho PNG comprobados por firma, dimensiones, contenido distinto y CRC. Dos ZIP verificados por contenido y CRC, cuatro imágenes cada uno. Originales y láminas intactos. No se abrió Godot, editor o debugger, no se ejecutaron pruebas pesadas ni se modificó el juego/guardado. No se generó 3D ni se gastaron créditos Meshy: el creador generará los modelos.
