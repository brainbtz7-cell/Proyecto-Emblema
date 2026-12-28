# Módulos recibidos de Kharzun y cueva

**Integrado al juego principal:** mismo acceso habitual, con cierre narrativo conservado y 232 controles más arranque correctos en la carpeta principal. [Prueba, respaldo y alcance](INTEGRACION_MODULOS_KHARZUN_PRINCIPAL.md). La segunda visión propuesta todavía no se implementa.

Cinco ZIP aportados por el creador desde `C:/Users/Emi/Desktop/Emblema/Pendientes`. Optimización sin ventanas expresamente autorizada: Blender secuencial con dos hilos, sin renderizar. Los originales no se modificaron, ni se subieron a otro servicio. No se gastaron créditos Meshy.

## Preparación

| Módulo | Triángulos originales | Triángulos finales | Escena nativa |
| --- | ---: | ---: | ---: |
| Pared de cueva | 1,708,676.0 | 16,000 | 9.89 MiB |
| Bóveda de cueva | 1,599,026.0 | 20,000 | 10.37 MiB |
| Fachada de Kharzun | 1,347,844.0 | 24,000 | 10.23 MiB |
| Entrada al coliseo | 1,173,672.0 | 24,000 | 10.40 MiB |
| Gradas del coliseo | 898,182.0 | 18,000 | 10.65 MiB |

**6.727.400 → 102.000 triángulos** entre los cinco modelos distintos. Texturas propias de color/normal/rugosidad de hasta 2K; compresión S3TC con mipmaps para reducir memoria y carga. Piedra sin metal. El conjunto de escenas nativas ocupa aproximadamente **51,54 MiB**, incluidas sus colisiones; los FBX pesados y las exportaciones intermedias quedan fuera de la importación del juego.

Los materiales se conservaron a partir de sus propias texturas. Se normalizó la base y el centro del módulo; el tamaño de montaje se define por separado. La reducción conserva huecos medidos por cortes de la geometría. No se realizaron nuevas capturas ni una revisión gráfica del lote, conforme al permiso recibido para trabajar sin ventanas.

## Dónde aparecen

- **Fachada:** frente de la Posada y de la Forja de Kharzun. Los vanos dejan acceder a las puertas y a las interacciones existentes. Los viajes a los interiores conservan sus coordenadas.
- **Entrada al coliseo:** sustituye el pórtico del acceso oeste. Se retira la geometría/colisión del marco anterior y se usa la propia del módulo; el eje de entrada sigue libre.
- **Gradas:** siete sectores alrededor de la arena, con el pasillo oeste abierto. Se desactiva el graderío visual/físico anterior para no superponer superficies o dejar peldaños invisibles. Los seis espectadores se apoyan sobre el modelo nuevo, mirando a la arena.
- **Pared de cueva:** cuatro tramos de revestimiento en vestíbulo/pasaje, separados del recorrido principal.
- **Bóveda:** dos tramos elevados sobre vestíbulo/pasaje. En la copia aislada también se monta en el acceso de la capital, con sus materiales y colisiones, en el punto original del viaje.

La planta de la capital, la forja seca, el agua parda, peces, burbujas, encuentros, misiones y guardado no se modifican.

## Ajustes y fuente editable

- `mundo/kharzun/modulos/ajustes.tres`: habilitar/deshabilitar el lote; comparte su configuración entre capital y cueva.
- `mundo/kharzun/modulos/distribucion.json`: alturas de fachadas, posiciones, giros, radio y escala del graderío, apoyo de espectadores y montaje de roca/bóveda.
- `mundo/kharzun/modulos/catalogo.json`: ruta de escena, dimensiones, presupuesto, texturas y SHA-256 de cada ZIP.
- `mundo/kharzun/modulos/geometria.json`: mediciones de los vanos y del apoyo de las gradas.
- `mundo/kharzun/modulos/montaje.gd`: instalación sin importar FBX al iniciar; cada instancia conserva la referencia a su plantilla para compartir mallas/texturas.
- `herramientas/blender/preparar_modulos_kharzun_recibidos.py`: preparación reproducible desde los ZIP extraídos.
- `herramientas/preparar_modulos_kharzun_recibidos.gd`: formato nativo, compresión y colisiones calculadas fuera del arranque.

Originales y registros externos: `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/ModulosKharzunRecibidos`. Se conservan las exportaciones optimizadas para volver a preparar las escenas sin decimar otra vez.

## Comprobaciones en la copia aislada

**232 controles ligeros correctos:** módulos/presupuestos/pasos 88, cierre 35, cueva/salvación 58, Antico 31 y acabado anterior 20. Se usan las piezas estáticas reales de la capital y la cueva, sin iniciar la aventura completa o renderizar. Las pruebas físicas comprueban una cápsula de 2,4 m de altura por el pórtico, los accesos de Posada/Forja y 30 muestras del recorrido de la cueva; los seis espectadores tienen apoyo en el graderío.

Sin errores o avisos del motor. La composición visual final del lote queda para una revisión gráfica posterior o para las pruebas del creador. El cierre narrativo sí tiene su revisión visual previa aprobada.

## Segunda visión

Se prepara como **propuesta separada**: [seis viñetas con la aparición de El Marcado](PROPUESTA_SEGUNDA_VISION_MARCADO.md). Esta incorporación de assets no cambia la segunda visión jugable ni adelanta su guion.
