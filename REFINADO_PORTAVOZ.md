# Portavoz · definición por su diseño frontal

**Actualización posterior:** el creador pidió integrarlo como protagonista predeterminado, con mayor altura, cara triangular y melena más larga. Ya tiene rig inicial y adaptación a las animaciones existentes; ver [PORTAVOZ_JUGABLE.md](PORTAVOZ_JUGABLE.md). Los apartados de alcance siguientes registran el estado previo a esa integración.

24/11/2026. El creador pidió comparar el Portavoz de Blender con su diseño y refinar su definición. La fuente principal sigue siendo **Portavoz reptiliano en pose T frontal.png**, del ZIP correcto recibido, conservada intacta en `arte_fuente/referencias_aprobadas/catalogo_klaimyr/portavoz_klaimyr.png`. La referencia al Portavoz funcional de la partida se mantiene como antecedente del afinado del hocico; no reemplaza la imagen original como dirección del personaje.

## Comparación y cambios

| Diseño | Diferencia del estudio anterior | Corrección |
| --- | --- | --- |
| Hocico corto, estrecho y con planos definidos | Mejillas redondas y mentón ancho | Pómulos menos inflados, mandíbula y mentón más contenidos; se conservan los factores de estrechamiento de cabeza y hocico ya revisados |
| Ojos oblicuos bajo cejas marcadas | Expresión demasiado redonda | Menor apertura vertical del globo, iris y cavidad orbital; mayor inclinación de cejas |
| Corona de placas y membranas puntiagudas | Cuernos redondeados y altos | Membrana dentada con borde/nervaduras oscuros y dos capas de placas cerradas, abiertas hacia los lados; altura ajustada con las capturas |
| Escamas superpuestas naranjas | Manchas grandes semejantes a camuflaje | Pigmentación costera naranja coherente y más de 1100 escamas con volumen bajo, filas alternadas en torso/extremidades/cola y placas pequeñas en la cara |
| Placas oscuras en hombros y rodillas, vientre claro | Color repartido sin jerarquía | Escamas oscuras en esas regiones y claras en el vientre; transiciones propias del rostro |
| Telas partidas, aros y vendas | Paño rectangular, hebillas rectangulares y anillos de muñeca | Paño dividido de borde irregular, aros de pecho/cintura y vendas helicoidales de cinta |
| Nervaduras oscuras en las aletas | Nervaduras claras muy contrastadas | Nervaduras cálidas oscuras sobre las membranas naranjas |

El detalle se modela como geometría local; no se generaron texturas con IA ni se incorporaron assets externos. Las escamas comparten una sola malla y cinco materiales, evitando un nodo por escama. En la revisión intermedia se redujo su relieve para evitar puntas exageradas, especialmente en el rostro. La cresta tiene espesor y se puede revisar desde atrás.

La limpieza final descarta escamas cuyos bordes cruzarían un pliegue o una articulación, y despeja la línea de la boca para conservar la lectura de la mandíbula. El dorso se revisa como volumen provisional: la imagen rectora muestra únicamente el frente.

## Editar y abrir

- **Abrir_Portavoz_en_Blender.cmd** abre el nativo actual: `arte_fuente/estudios_klaimyr/catalogo/portavoz_klaimyr/portavoz_klaimyr.blend`.
- **Ver_Modelos_Klaimyr.cmd** → Portavoz Klaimyr: exportación Godot actual, referencia con **F**, anatomía/equipo con **C**, arcilla con **M**, vistas con **V**.
- Perfil: `arte_fuente/estudios_klaimyr/perfiles/portavoz_klaimyr.json`. `acabado_portavoz` activa este acabado; `ojo_apertura`, `ceja_inclinacion`, `ancho_cara`, `ancho_hocico` y colores permiten ajustarlo. `cresta_membrana`/`cresta_borde` controlan la corona y sus nervaduras.
- Construcción: `herramientas/blender/construir_bandido_robusto.py -- --sin-render --perfil arte_fuente/estudios_klaimyr/perfiles/portavoz_klaimyr.json`, ejecutado desde la raíz con Blender. El módulo `refinar_portavoz.py` concentra escamas, cresta y prendas. Regenerar sobrescribe las ediciones manuales del nativo.
- Presentación del nativo sin guardarlo: Blender → `herramientas/blender/renderizar_portavoz.py`. Produce cinco vistas en `../RefinadoPortavoz`, con cámara/luz de estudio; también hay capturas de Godot y comparación con la imagen original.

## Alcance

Se modifica solo el estudio del Portavoz. Los otros doce modelos y el protagonista funcional de la campaña no se sustituyen. La pose relajada facilita ver volumen; no reproduce la pose T de la imagen. El dorso y superficies no visibles en esa referencia son interpretaciones provisionales. Conserva dos piernas y cola, naranja y matices cálidos, sin arma incrustada.

Es un estudio visual editable de mayor definición, pendiente de revisión del creador. Todavía requiere retopología, UV finales, rig, pesos y animaciones para integrarlo como personaje funcional. No se presenta como arte final aprobado.

## Verificación

- Blender 5.2.2: construcción y cinco renders del nativo completados con salida 0; revisados frente, tres cuartos, rostro, perfil y espalda. La presentación no guarda modificaciones en el archivo fuente.
- Godot 4.7.2: importación del acabado final sin ERROR/WARNING; 109 comprobaciones del catálogo, 0 fallos. Capturas del modelo importado en color, anatomía frontal y rostro, además de las vistas nativas.
- Movimiento y encargo Uscita completados durante el refinado con salida 0 y entrega confirmada. La limpieza posterior de escamas se reimportó y verificó con el catálogo; no modifica recursos de la campaña.
- Comparación con la imagen rectora: `../RefinadoPortavoz/comparacion_diseno.jpg` (recortes centrales, poses distintas) y `comparacion_rostro.jpg`. Las láminas de `../CapturasCatalogoKlaimyr` muestran el Portavoz actualizado. Logs contiguos con sufijos construccion_definitiva, importacion_definitiva, revision_definitiva y render_definitivo.
- Los otros doce GLB y fuentes nativas no cambian; tampoco project.godot, escenas de mundo, mecánicas o guardado. Sin publicación remota.
