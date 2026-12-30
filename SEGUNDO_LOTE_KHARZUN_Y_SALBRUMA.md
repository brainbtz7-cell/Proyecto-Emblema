# Segundo lote de Kharzun y Salbruma

Trabajo en la copia aislada. Las conversiones se hicieron de a una en Blender, en segundo plano con dos hilos. Se conservaron los ZIP originales.

## Kharzun

- La habitación usa la mesa recibida junto con la cama y la silla del primer lote. La forja tiene tres repisas a las alturas previstas.
- La tierra naranja 2 es la más clara y cubre la capital. Los caminos se aclaran sobre la misma superficie con bordes suaves. La tierra 1 se usa en el recinto de la cueva. Los materiales conservan color y normales sobre el terreno físico original. Se excluyó el relleno oscuro fuera de la textura útil.
- Alga 2 se instancia como malla compartida con corriente suave en la ciudad y la cueva. Las burbujas conservan sus emisores. La formación 3 ocupa el segundo plano, fuera del perímetro transitable.
- Las dos puertas se midieron por cortes del vano. Se mantiene la segunda en la entrada jugable por su abertura lateral más amplia. La primera queda preparada como alternativa externa a la escena.
- El martillo se apoya en el banco al hablar con el Forjador. La mano derecha lo toma por el mango y se ajusta al contacto con la pieza del yunque. La izquierda estabiliza la pieza a un costado. El brazo usa la dirección real de sus articulaciones para llegar al objetivo.
- El Guardia y el Primer Aspirante usan los clips recibidos. El Ayudante, la Posadera, el Vecino y el Segundo Aspirante usan esqueletos y pesos nuevos ajustados a sus modelos. Sus gestos y, en el caso del aspirante, su tridente reutilizan el sistema de animación del juego. Los pesos y los gestos de estos cuatro quedan sujetos a revisión visual.
- La Posadera queda junto a la entrada de la posada como ambientación. Los diálogos, pruebas y encargos existentes conservan las mismas interacciones.

## Salbruma

Se separaron el cuerpo y la tapa del cofre recibido y se montó la tapa sobre una bisagra. Maneja los mismos estados del cofre anterior. El frasco rojo sigue representando la Poción de curación cuando aparece como botín.

## Comprobaciones

Pasaron 422 controles sin ventanas entre el montaje, el ambiente, los gestos, la geometría, el prólogo y la apertura y restauración del cofre. En 125 muestras del Forjador, el mango se separó como máximo 0,92 mm del centro de la palma. La cara de golpe quedó a unos 7 mm del objetivo en el punto más cercano, con la cabeza por encima de la pieza y lejos de la mano de apoyo.

## Preparación

El inventario completo, los scripts reproducibles, las exportaciones intermedias y los registros de control quedaron en `Codex/Revisiones/RecursosKharzunSalbruma`. Se hicieron comprobaciones del motor sin interfaz ni debugger. Queda la revisión visual cuando se juegue la copia aislada.
