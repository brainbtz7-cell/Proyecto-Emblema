# Bardo y Falso Profeta · vistas para Meshy

[Abrir galería](galeria.html). Se preparan las referencias desde las dos imágenes aprobadas de `Emblema_Imagenes/04_Personajes_y_Habitantes`, conservadas en [fuentes](fuentes/). Se entregan ocho PNG originales de 1024 × 1536, sin recortar, reflejar o remuestrear: frente, perfil izquierdo, espalda y perfil derecho por personaje. Una imagen contiene una sola vista y una sola figura, sin rótulos, con fondo blanco.

| Vista | Bardo | Falso Profeta |
|---|---|---|
| Frente | [01_frente.png](bardo/01_frente.png) | [01_frente.png](falso_profeta/01_frente.png) |
| Izquierda, nariz/apertura hacia la izquierda | [02_izquierda.png](bardo/02_izquierda.png) | [02_izquierda.png](falso_profeta/02_izquierda.png) |
| Espalda | [03_espalda.png](bardo/03_espalda.png) | [03_espalda.png](falso_profeta/03_espalda.png) |
| Derecha, nariz/apertura hacia la derecha | [04_derecha.png](bardo/04_derecha.png) | [04_derecha.png](falso_profeta/04_derecha.png) |

En `Codex/Entregas`, junto al proyecto, están `Bardo_Meshy_20261216.zip` y `Falso_Profeta_Meshy_20261216.zip`. Cada ZIP contiene únicamente los cuatro PNG de ese personaje. Extraer y usar juntos los cuatro del mismo personaje; no mezclar las referencias de Bardo y Profeta ni cargar la galería como lámina única. Son referencias, no archivos 3D ni animaciones.

## Pose y continuidad

Pose A suave: brazos bajos algo separados del torso, hombros nivelados, muñecas rectas, manos vacías, pies apoyados y cabeza alineada con el cuerpo. De perfil las extremidades lejanas quedan naturalmente ocultas: no es una figura con una sola pierna o un solo brazo. No se obliga a mostrar dedos o adornos que deberían quedar ocultos. La vestimenta amplia del Profeta oculta las piernas, como en el diseño aprobado.

El Bardo conserva rostro humano definido, bigote curvado, perilla, cabello oscuro, sombrero púrpura con pluma crema, capa corta verde petróleo, chaleco magenta, mangas crema, paños largos y botas marrones con dorado. La pluma y el paño magenta largo están a su izquierda anatómica; la bolsa, a su derecha. El Profeta conserva capucha carmesí, rostro negro sin facciones humanas, ojos rojos y ornamentos de latón en el frente. Su espalda no añade símbolos narrativos nuevos.

Las espaldas y detalles antes ocultos son **continuaciones ilustradas propuestas**, no nuevos diseños aprobados explícitamente por el creador. Se inspeccionaron las diez salidas por orientación, cabeza alineada, accesorios, color y encuadre. Al no provenir de una única malla pueden variar pliegues, bordados, proporciones pequeñas o ángulo de pluma entre vistas; no garantizan correspondencia geométrica exacta. Comprobar esas zonas al obtener el 3D, especialmente capa/sash del Bardo, separación de dedos, capucha y mangas del Profeta.

## Laúd separado

[Referencia frontal del laúd](accesorios/laud_frente.png), también en `Codex/Entregas/Bardo_Laud_Referencia_20261216.png`. Se retiró del cuerpo del Bardo para evitar que el generador una mano e instrumento. Esta imagen sirve para una generación de accesorio independiente; no es una quinta vista del personaje. El reverso y la profundidad del instrumento no quedan definidos por una única imagen frontal. La correa del personaje sigue siendo referencia de vestuario.

## Procedencia

Se usó **image_gen integrada**, sin Meshy ni créditos. [Prompts exactos](prompts/), [archivos, tamaños y SHA-256](archivos.json) y [preparación](preparacion.json). Referencias originales conservadas y salidas guardadas sin reemplazar diseños anteriores. Se verificaron firma, dimensiones y CRC de los diez PNG de esta entrega, contenido distinto, y ambos ZIP por contenido y CRC, cuatro imágenes cada uno. La lámina de Krabchio está en su carpeta propia.

No se abrió Godot ni debugger, ni se hicieron pruebas pesadas. No cambia el juego, las escenas, las misiones, los modelos actuales ni el guardado. La aprobación artística de las nuevas vistas queda pendiente del creador.
