# Oficios costeros · mercader y herrero · 30/11/2026

Tanda iniciada el 29/11 y retomada para su cierre el 30/11.

## Incorporado

Dos adaptaciones originales de las láminas de oficio del creador, del archivo `Emblema_Imagenes_Desde_2026-10-05_Completo.zip`:

| Figura | Referencia y rasgos | Ubicación provisional |
| --- | --- | --- |
| Mercader | `04_Personajes_y_Habitantes/Mercader albatros de fantasía.png`: abrigo oliva ribeteado, faja ocre, bolsa con broche de concha y mapas enrollados. | Albor, junto al puesto, mirando hacia la plaza. Nodo MercaderAlbor, X 81,8 / Z −156,5. |
| Herrero | `04_Personajes_y_Habitantes/Herrero albatros costero de fantasía.png`: delantal oscuro, tirantes, remaches, trapo, martillo y cinceles en el cinturón. | Junco, sector sur de las casas. Nodo HerreroJunco, X 63,5 / Z 43,7. Yunque original de geometría simple junto al personaje. |

Las imágenes originales y sus SHA-256 están en `arte_fuente/oficios_costeros/referencias/` y `procedencia.json`. Las mallas son nuevas adaptaciones para revisión, no arte final aprobado. Se conserva la familia visual de habitantes costeros, con vestuario específico por lámina.

Ambos personajes están incorporados como **presencia ambiental**: tienen nombre, cuerpo físico y reposo animado. No ofrecen compras, forja, encargos, precios, recetas o recompensas. Esos datos siguen abiertos en la documentación; no se inventan para habilitar botones. Tampoco muestran exclamación ni capturan E frente a los encargos existentes.

## Animación y organización

Reutilizan `FiguraHabitante`, el rig de 21 huesos, sus parpadeos/respiración y su marcha de revisión. Los accesorios de cintura siguen la pelvis; se corrigió la asignación de las uñas para que acompañen la elevación de cada pata. En el juego permanecen en sus puestos, sin rutinas de paseo nuevas. Las ocho figuras anteriores conservan sus fuentes y copias existentes.

- `arte_fuente/oficios_costeros/`: fuentes Blender estáticas, referencias y procedencia.
- `personajes/modelos/habitantes/oficios/`: GLB estáticos de comparación.
- `arte_fuente/habitantes_animados/{mercader,herrero}.blend`: copias con rig y pesos editables; el manifiesto común ahora reúne diez figuras.
- `personajes/modelos/habitantes/animados/{mercader,herrero}.{glb,tscn}`: presentación reusable.
- `personajes/oficios/{mercader,herrero}_costero.tscn`: prefabs independientes del habitante.
- `mundo/edificios/yunque_costero.tscn`: soporte/yunque con materiales básicos y colisión, sin servicio asociado.

`herramientas/blender/construir_oficios_costeros.py` reutiliza la anatomía de los primeros habitantes y el preparador de rigs. Se hicieron importables esos dos generadores, sin reconstruir sus figuras anteriores. El registro del rig se combina por identificador para no perder las demás entradas al preparar otro personaje. Regenerar reemplaza las copias de estos oficios: conservar aparte cualquier edición manual que se quiera guardar.

## Colocación y lectura

Dos claros pequeños alrededor de los puestos mantienen visibles las figuras y el yunque. En Pasto se configuran `despejar_habitantes` y `radio_de_trabajo` (3 m de prueba). El filtro consume las mismas muestras de azar que antes: conserva el reparto exterior, el relieve y las distancias. No se modificaron árboles, costa, caminos, cámara, agua o límites del mapa.

Se modifica la escena grande `salbruma.tscn` solo para agregar las dos instancias y el yunque y asignar los claros. No cambia `project.godot`, el Documento Maestro, las reglas de combate, los servicios anteriores ni la partida personal. Sin assets externos, instalaciones o publicación remota.

## Probar y verificar

Abrir el acceso habitual y **Continuar**. El herrero está al sur de las casas de Junco; el mercader aparece al lado del puesto de Albor cuando se accede al pueblo. No se reinicia ni adelanta el progreso. Sus nombres sirven para reconocerlos; el comercio y la forja todavía no están habilitados.

- **23/23** comprobaciones nuevas en GPU: rigs, escala, apoyo en el terreno, presencia en el mundo, colisiones, figuras sin cuerpos extra, claros de pasto, ausencia de falsas ofertas y convivencia con las misiones. Se verifica también que las uñas se eleven con la pata sobre la geometría deformada real.
- **53/53** tabernas: acceso, descanso, E, interiores, cámara y continuación con guardado aislado.
- **77/77** jugabilidad: encargos, acceso a Albor, arsenal y estilos aprendidos, entre otras regresiones.
- Movimiento/cámara/agua y encargo Uscita con ocho combates, progreso y entrega en GPU, sin fallos.
- Importación y lanzador correctos, sin errores de compilación. Referencias y diez fuentes cotejadas por SHA-256; sin vértices sin peso. Capturas en `../OficiosCosteros/`.

La inspección de las poses detectó y corrigió las uñas desacopladas. La medición espera a que el render actualice la pose del esqueleto antes de comparar posiciones. Las capturas del mundo se hacen con el encuadre de revisión de la cámara, sin guardar esos ajustes en el juego.

## Pendientes que siguen abiertos

Revisión/pulido visual de estas adaptaciones y servicios reales de comercio/forja: moneda, precios, materiales, recetas y obtención de equipo. Para el Capitán Klaimyr sigue pendiente asignar un diseño específico del catálogo; se consultó al creador entre los jefes gris (9), verde (8) u ocre (11). No se sustituyó su figura por inferencia. Las otras variantes, civiles aún no usados y fauna de escenarios posteriores conservan su estado.


## Servicio añadido posteriormente · 01/12/2026

La descripción anterior de ambos oficios como exclusivamente ambientales queda sustituida solo para el mercader: ahora ofrece consulta y tienda de consumibles después del desenlace de Albor. Se conservan modelo, rig, posición y claro. Herrero sigue ambiental. Moneda, precios y existencias iniciales aprobados como prueba; ver COMERCIO_ALBOR.md.
