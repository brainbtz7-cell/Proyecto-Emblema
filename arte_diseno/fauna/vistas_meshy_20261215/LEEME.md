# Fauna de Salbruma · vistas individuales para Meshy

Seis diseños del archivo del creador, separados en **24 PNG**, cuatro por criatura: frente, izquierda, espalda y derecha. Cada archivo contiene un solo animal sin rótulos, fondo blanco y lienzo de 2048 × 2048. La altura visible se iguala aproximadamente dentro de cada especie, con una línea de apoyo común; no implica tamaño biológico compartido entre especies.

**Orden de trabajo elegido por el creador:** Uscita → Escarión → Krabchio → Desgarracarnes → Serrabeak. Generar y revisar de a uno para corregir sobre sus resultados antes de seguir. Escarión de las Profundidades queda como referencia adicional. Los ZIP individuales están en `Codex/Entregas/Fauna_<especie>_Meshy_20261215.zip`, junto al proyecto.

Abrir `galeria.html` para comparar. Para generar el modelo, cargar exclusivamente las cuatro imágenes de **una sola carpeta de `vistas/`**. No cargar las composiciones de `revision/`, láminas originales ni mezclar especies. Los nombres de los perfiles indican hacia dónde apunta la cabeza en la imagen: izquierda mira a la izquierda y derecha a la derecha.

| Carpeta | Diseño y tratamiento |
|---|---|
| `uscita` | Frente/espalda extraídos de la lámina aprobada; perfiles rehechos porque el original repite el mismo costado. Se conservan cuernos, orejas membranosas azules, patrón crema y cola de abanico. |
| `escarion` | Cuatro vistas separadas de la lámina aprobada; no se rediseña su armadura de placas ni la cola. |
| `escarion_profundidades` | Cuatro vistas separadas del diseño pálido con bigotes sensoriales y grandes garras. |
| `krabchio` | Cuatro vistas nuevas desde la referencia; seis patas caminadoras y dos brazos con pinza. Cristales azules en su lado izquierdo, marfil en el derecho y cristal salmón central, sin intercambiar colores al girar. |
| `desgarracarnes` | Cuatro vistas nuevas; cuadrúpedo emplumado, paleta ocre/marrón/crema, paneles de plumas recogidos y cola larga con franja crema. |
| `serrabeak` | Cuatro vistas nuevas: **alas recogidas hacia atrás**, según la corrección expresa del creador. Cuatro patas y dos alas; se conserva identidad azul grisácea/marfil. Las pruebas con alas abiertas quedan descartadas. |

## Uso y límites

Meshy documenta [hasta cuatro vistas complementarias del mismo objeto](https://help.meshy.ai/en/articles/16102789-meshy-multi-view-best-practices-angles-and-images): frente, izquierda, espalda y derecha. Recomienda mantener pose, iluminación y estilo coherentes. También lo confirma su [API Multi-Image](https://docs.meshy.ai/en/api/multi-image-to-3d). Consultado el 15/12/2026.

Las vistas nuevas se generaron con `image_gen` integrada; los recortes y el encuadre se prepararon localmente sin deformar el dibujo. Originales intactos en el archivo del creador y copiados bajo `fuentes/`; imágenes generadas elegidas en `generadas/`; prompts exactos en `prompts/` y registros de intentos. `archivos.json` contiene origen, dimensiones y SHA-256 de cada entrega.

Se revisan identidad, silueta, dirección de cabeza, apoyos, número de extremidades, patrón de color, accesorios naturales, contornos completos y concordancia general entre vistas. Son ilustraciones de referencia, no proyecciones extraídas de una misma malla: pueden persistir variaciones pequeñas de placas, plumas, escala o perspectiva en los dibujos originales. No se garantiza que Meshy resuelva automáticamente alas, bigotes, pinzas o extremidades ocultas; comprobar la malla y el rig antes de producir todas sus animaciones. Las partes no visibles en las láminas originales son una reconstrucción visual provisional, pendiente de valoración del creador.

Los PNG de 2048 incluyen reencuadre y remuestreo: no se presentan como nuevos detalles nativos de alta resolución. No se generó 3D, no se reemplazaron modelos jugables ni se gastaron créditos Meshy. Whiskerwolf y sus evoluciones ya tienen un paquete independiente y no se mezclan con esta fauna. Las cacerías especiales no se convierten aquí en especies nuevas.
