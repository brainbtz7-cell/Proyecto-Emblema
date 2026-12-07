# Pintura de personajes y cierre interior de Junco

06/12/2026. Corrección de los parches blancos observados por el creador en Portavoz, Uscita y Escarión, y del acceso lateral desde el interior del pueblo.

El cuerpo del Portavoz exportaba COLOR_0 completamente blanco en sus 131.303 vértices. La pintura se exportaba en COLOR_1. El exportador ahora elige explícitamente el atributo Color como canal principal y excluye el respaldo de pintura. Se reexportaron los GLB jugable y de catálogo desde la fuente actual, sin reconstruir el rig.

Uscita y Escarión tenían colores variables en COLOR_0, pero sus materiales Pigmento no usaban ese canal después de importar. Ambos reutilizan ahora el importador de pintura ya empleado por los Klaimyr. Se revisaron los 85 GLB locales buscando canales adicionales y colores uniformes. El patrón de canal blanco con pintura secundaria apareció en las dos exportaciones del Portavoz. No se interpreta el blanco legítimo de ojos, dientes o materiales lisos como un defecto.

Referencia cotejada: arte_fuente/referencias_aprobadas/catalogo_klaimyr/portavoz_klaimyr.png. La adaptación mantiene el rostro y las proporciones del refinado actual. Esta corrección recupera la pintura original de las fuentes. El parecido y acabado artístico siguen sujetos a la revisión del creador.

Junco incorpora CierreRocosoInterior reutilizando el mismo constructor del perímetro continental. Un contorno continuo de rocas bajas rodea el pueblo real. El paso occidental permite salir hacia Bajíos y dos vanos orientales permiten subir a los muelles físicos. El bloqueo de salto usa la capa técnica existente y la cámara la ignora. Las rocas mantienen margen alrededor de los árboles del pueblo. El contorno queda dentro de la región usada para calcular suelo y ambiente.

Una partida ubicada sobre el nuevo cierre se recoloca junto al acceso. Las posiciones interiores libres se conservan. No se escribió ni leyó la partida personal durante las pruebas.

Pruebas específicas en herramientas/prueba_pigmentos.gd y herramientas/prueba_cierre_interior_junco.gd. La primera examina los materiales y la pintura después de importar en Godot. La segunda recorre el contorno con rayos, intenta salir con doble salto, comprueba los vanos y vuelve por la salida con fundido.

Imágenes de revisión en ../RevisionPigmentos20261206/portavoz.png, uscita.png y escarion.png. Son renders de los GLB en Blender de fondo. Revisar en la aventura la luz, las sombras, las armas y el acceso a las barcas.

Verificación final: importación sin ERROR/WARNING; prueba de pigmentos sin fallos en las cuatro exportaciones; Portavoz 53 comprobaciones, equipo visible 60 y cierre interior 30 sin fallos. Movimiento/agua y encargo completados. La herramienta histórica del encargo conserva el aviso QA-03 de cuatro ObjectDB al cerrar. Godot exclusivamente sin ventana.
