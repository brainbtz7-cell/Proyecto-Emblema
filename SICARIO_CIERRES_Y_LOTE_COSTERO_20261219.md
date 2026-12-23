# Sicario, cierres de Albor y lote recibido

**Actualización posterior:** salto y rocas preparados y revisados en el mundo; [resultado actual](SALTO_Y_ROCAS_COSTERAS_20261219.md). El permiso gráfico/pesado fue concedido y la revisión del sicario/cierres se completó.

## Correcciones jugables

El cálculo de apoyo de `IntrigaAlbor` consultaba la referencia de Albor incluso para sitios continentales. Esa referencia redistribuye X/Z para separar los solares del pueblo; aplicada al cayo obtiene la altura de otro punto. El sicario podía nacer bajo el suelo y caer, aunque el encargo hubiera contado correctamente la inspección del cuerpo. Ahora solo los sitios del pueblo usan esa referencia; cuerpo, nota y sicario del cayo consultan sus coordenadas continentales reales. Se conservan modelo, estadísticas, diálogo, combate y claves de misión. El hogar del rival queda establecido en la posición correcta antes de su `_ready`.

La maqueta exterior de Albor copiaba los vanos del norte y del muelle, aunque esos vanos no tienen viajes reales en la maqueta. Se sellan con cerco visible y colisión; el pueblo visitable conserva ambos pasos. Se estrecha y alinea la unión del vano norte con sus paredes laterales, evitando rendijas. Los disparadores de Sendero/Praderas ahora abarcan el ancho completo y una altura de 14 m, incluyendo salto y nado; sus cierres usan la misma altura. El camino norte conserva su guardia y requisito de encargos.

Medidas editables compartidas en `mundo/albor/limites_de_albor.tres`. La revisión geográfica 10 recupera solamente guardados antiguos atrapados dentro de la maqueta exterior y los deja fuera del acceso válido al Sendero. Excluye el recinto real de Albor y el cayo; no borra misiones, equipo, nombre o experiencia. No se cambia el generador del relieve ni se invalidan sus mallas preparadas.

## Verificación realizada

**26 comprobaciones ligeras aprobadas**, con perfil temporal y sin ventanas: evento real de examinar el cuerpo, creación/hogar/interacción del sicario, restauración del evento y no repetición tras victoria; rayos físicos contra las dos uniones del cerco y sellos de maqueta; pasos centrales y muelle real abiertos; volumen de los disparadores para salto/nado; clasificación de posiciones atrapadas y compilación de los tres enlaces reales de Albor/Praderas/Salbruma.

El comprobador usa un suelo analítico y geometría local, no carga el mundo completo. No constituye una inspección visual de todos los rincones de la ciudad. [Registro](arte_fuente/recepcion_costera_20261219/sicario_cierres_acotado.log). Nuevas herramientas: `herramientas/prueba_sicario_y_cierres_albor.gd` y `dobles/intriga_albor_acotada.gd`. No se modificó la partida habitual.

## Archivos recibidos e inspección

Fuentes originales intactas en `C:/Users/Emi/Desktop/Emblema/Pendientes`:

- `Animaciones protagonista portavoz klaimyr.zip`: contiene **Regular_Jump**, 1,867 s, además del FBX del personaje de referencia y sus texturas 4K. No contiene varios clips de locomoción distintos. Sus 28 huesos coinciden con la fuente original en nombres y transformaciones de reposo; sin diferencias encontradas. La cola y las adaptaciones del protagonista actual deben conservarse, incorporando una biblioteca adicional sin reemplazar su malla/materiales.
- `Roca costera 1.zip`: 1.110.000 vértices y 2.220.000 caras, color/normal 4K y mapas auxiliares 2K.
- `Roca costera 2.zip`: 1.144.227 vértices y 2.288.450 caras, color/normal 4K y mapas auxiliares 2K.

Informes de lectura binaria y procedencia en `arte_fuente/recepcion_costera_20261219`. Esta lectura no importa los originales al juego ni abre Blender o Godot gráfico. No se instalaron paquetes, descargaron modelos ni gastaron créditos.

## Preparación pendiente de permiso

Los originales de roca son demasiado densos para poblar la costa directamente. Queda preparada la conversión local en `herramientas/blender/preparar_rocas_y_salto_recibidos.py`, con verificación de la huella del ZIP antes de procesar. Su sintaxis se comprobó; **no se ejecutó la conversión ni se incorporaron todavía estos modelos o el salto**.

[Plan concreto](arte_fuente/recepcion_costera_20261219/plan_preparacion.json): rocas alrededor de 15.000 triángulos cada una, texturas máximas de 2K, origen sobre el suelo y tamaño reemplazable; colisiones simples aparte. El salto se prepara como biblioteca adicional, conservando personaje, manos, armadura y locomoción. Su integración debe sincronizar el clip con el salto físico para no duplicar la altura, mantener el nado y no añadir sonido al salto.

La optimización de más de dos millones de caras por roca y la revisión gráfica del mundo pueden ocupar bastante CPU/GPU. Requieren permiso según las reglas vigentes del proyecto y la instrucción del creador sobre sus procesos en vivo. La autorización gráfica anterior del menú no se extiende a esta prueba del mundo. Tras el permiso: ejecutar en copia aislada con hilos acotados, comprobar geometría/materiales/animación, distribuir una muestra costera sin árboles/puertas/colisiones superpuestas, revisar y recién incorporar el lote completo.

Kharzun sigue como siguiente frente después de cerrar este lote. No se adelantó su implementación.
