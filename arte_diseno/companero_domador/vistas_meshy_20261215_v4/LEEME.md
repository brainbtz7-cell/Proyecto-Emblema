# Acompañante del Domador · vistas individuales para Meshy

Cuatro imágenes por etapa, 16 PNG en total. Se conserva la posición neutral y la identidad de las láminas v3; ahora cada archivo contiene un solo animal, sin textos, paletas ni otras vistas. Generadas con la herramienta integrada de imágenes y guardadas sin alterar los PNG. No hay modelos nuevos ni gasto de créditos de Meshy.

[Galería con ampliación](galeria.html) · [Prompts exactos](prompts/) · [Procedencia y hashes](procedencia.json).

## Vistas verificadas en la documentación

La ayuda oficial de Meshy indica cuatro imágenes por carga: frente como principal, más izquierda, espalda y derecha. El creador eligió esas cuatro después de verificar la diferencia respecto de las seis que recordaba. La API también limita la carga a cuatro; en modelos que admiten superior/inferior, esas vistas sustituyen alguna auxiliar, no elevan el límite total. Fuentes consultadas el 15/12/2026: [guía de vistas](https://help.meshy.ai/en/articles/16102789-meshy-multi-view-best-practices-angles-and-images), [API Multi-Image](https://docs.meshy.ai/en/api/multi-image-to-3d).

## Archivos por etapa

| Etapa | Frente · principal | Izquierda · Left | Espalda · Back | Derecha · Right |
|---|---|---|---|---|
| Base | [PNG](base/01_frente.png) | [PNG](base/02_izquierda.png) | [PNG](base/03_espalda.png) | [PNG](base/04_derecha.png) |
| Nivel 4 | [PNG](nivel_04/01_frente.png) | [PNG](nivel_04/02_izquierda.png) | [PNG](nivel_04/03_espalda.png) | [PNG](nivel_04/04_derecha.png) |
| Nivel 7 | [PNG](nivel_07/01_frente.png) | [PNG](nivel_07/02_izquierda.png) | [PNG](nivel_07/03_espalda.png) | [PNG](nivel_07/04_derecha.png) |
| Nivel 10 | [PNG](nivel_10/01_frente.png) | [PNG](nivel_10/02_izquierda.png) | [PNG](nivel_10/03_espalda.png) | [PNG](nivel_10/04_derecha.png) |

Cargar sólo los cuatro PNG de una etapa. No usar las láminas con cuatro animales como una sola imagen de entrada ni mezclar distintas evoluciones. En perfil las extremidades lejanas pueden quedar ocultas por la proyección neutral.

## Alcance de la verificación

Las imágenes se inspeccionaron para revisar vista única, encuadre completo, orientación, cabeza alineada y ausencia de rótulos. Se comprobaron firma PNG, dimensiones, tamaño inferior a 20 MB por archivo, hashes, archivos de la galería y CRC de los ZIP. Fondo, iluminación, margen y escala visual se pidieron coherentes; siguen siendo referencias ilustradas generadas por separado, con posibles diferencias menores entre proyecciones, no renderizados medidos de un mismo modelo. No se garantiza por ellas el resultado de una futura generación o rig.

Las láminas v3 permanecen como referencia de diseño. El uso como entradas individuales corresponde a esta v4. Sin juego/editor/debugger, importación, pruebas pesadas, cambios de animación o guardado. Los originales del generador se conservan intactos.
