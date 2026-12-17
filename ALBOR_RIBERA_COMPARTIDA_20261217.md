# Albor: relieve y ribera compartidos · 17/12/2026

Corrección de las capturas del creador: la vista exterior copiaba las casas a la cota del recinto, pero conservaba otro suelo continental. La capa rectangular de acabado también introducía un cambio brusco de tono.

## Resultado

- El continente sostiene ahora los solares y la ribera de Albor. El recinto obtiene sus alturas de ese mismo terreno, aplicando la distribución espacial existente. Las cinco casas conservan dimensiones, posiciones, puertas e interiores.
- Arena marfil y manchas de hierba utilizan una paleta compartida con el mismo criterio visual de Junco. Se retiran de la vista las dos placas adicionales de suelo de Albor y su ramal: queda una sola superficie visible.
- Laderas occidentales y hombros del camino norte más amplios. Fondo de Praderas ajustado en altura y color, conservando su condición de vista no visitable tras el fundido.
- Cerco visible en todo el perímetro salvo los pasos del Sendero, Praderas y el muelle. Colisiones altas detrás de la madera; las rocas pasan a ser pequeñas agrupaciones exteriores separadas de los postes. La vista continental reproduce también el cerco.
- Se conserva el canal alrededor del Cayo de Salcristal: la isla no cambia de ubicación ni de forma, y conserva sus siete Krabchio, encuentros y bote. El ajuste de ribera basta para acomodarla.
- Los tableros del muelle y los botes conservan su cota sobre el agua; su altura no se calcula desde el fondo del río. Entradas, viaje al Cayo y retorno conservados.

## Archivos

`mundo/albor/geografia_compartida.gd` define la adaptación local del terreno continental; `perfil_del_suelo.gd` muestrea esa misma altura para el recinto. `paleta_albor.gdshaderinc` se utiliza desde `mundo/costa/suelo_definido.gdshader`. El cerco está en `limite_del_sendero.gd` y su montaje en `albor.gd`. El horizonte utiliza `fondo_de_praderas.gdshader` y `salida_a_praderas.gd`.

`elementos_de_salbruma.gd` identifica las barcas flotantes para que su montaje no siga el fondo. `terreno_salbruma.gd` aplica el perfil solo alrededor de Albor y comprueba su firma antes de usar geometría preparada. Los tres derivados `continente.res`, `albor.res` y `junco.res` se renovaron por el cambio de fuente; no se reconstruye Riscabruna. El trazado geográfico, las escenas grandes, las misiones y los guardados no cambian.

## Verificación

Trabajo preparado en la copia aislada; base jugable anterior `97d4225`. Perfiles temporales, sin leer ni escribir la partida habitual. Revisión gráfica y preparación pesada autorizadas expresamente en este turno. Sin assets externos, créditos o publicación en GitHub.

Comprobador: `herramientas/prueba_ribera_albor.gd`, marcador `REDISTRIBUCION_ALBOR_FINAL`. Incluye las entradas/salidas de viviendas, recorrido por servicios y muelle sin salto, cierres laterales, suelo bajo las cuatro esquinas de cada casa, alturas compartidas, cayo seco/canal inundado, viajes reales de ida/vuelta y continuidad del guardado.

Preparación: `herramientas/preparar_ribera_albor.gd`, marcador `RIBERA_ALBOR_PREPARADA_FINAL`. Revisión visual: `herramientas/revision_visual_ribera_albor.gd`, marcador `RIBERA_ALBOR_VISUAL_FINAL`.

[Capturas de revisión](arte_fuente/albor_ribera_20261217/galeria.html). Son cámaras de inspección de la aventura real, no imágenes de diseño ni una medición de FPS. **107 controles jugables aprobados y seis capturas finales revisadas**, sin errores de scripts. Incluye ida/vuelta real por el acceso y paso al muelle sin saltar. PNG, dimensiones, CRC, huellas y registros comprobados. Integrado como revisión completa después de estas comprobaciones.

Para probar, cerrar la ejecución anterior, abrir el acceso habitual y elegir Continuar; no hace falta Nueva partida.
