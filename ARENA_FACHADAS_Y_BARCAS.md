# Arena compartida, fachadas y barcas abordables

04/12/2026 · Godot 4.7.2 / Forward+. Correcciones posteriores a CONTINUIDAD_RIBERAS_Y_BASTION.md.

Continuidad posterior: CIERRE_ACCESO_JUNCO.md cierra el resto del borde exterior mediante rocas bajas y bloqueo técnico de salto autorizado por el creador; conserva el paso punteado, las barcas y el resto de este pase.

## Cambios vigentes

- **Bajíos–Junco:** arena clara compartida, con la misma textura y coordenadas de detalle a ambos lados del acceso. Bajíos tiene césped disperso cerca de Junco y una transición gradual a pradera hacia el oeste. El sendero, agua, relieve, fauna, secretos y cofres conservan su lugar.
- La vista desde Junco copia la decoración real del camino: césped con las mismas posiciones/tonos, árboles y pequeñas piezas del entorno. Ya no utiliza un reparto independiente de juncos/rocas. Se conserva la siembra en memoria para compartirla sin leer de vuelta datos gráficos. No copia fauna, interacciones o recompensas.
- **Límite de Junco:** el nombre sobre el piso se reemplaza por una línea punteada sobre el relieve. Las marcas no colisionan y no se entierran; conservan el límite y el fundido anteriores. El nombre contextual del HUD permanece. El retorno a Bajíos y los rótulos de otros escenarios no cambian.
- **Fachadas:** mercado y galerías mantienen sus cubiertas. Casa del jefe, taberna y herrería recortan su exterior únicamente al entrar realmente al cuarto, conservando el encuadre interior y sus interacciones. Las viviendas decorativas de Albor ya no retiran techos por un cruce del rayo de cámara. Las vistas exteriores no desaparecen por piezas a 120 m ni copian geometría vieja que está pendiente de retirar.
- **Bastión:** las dos barcas visibles de los muelles de Junco son cuerpos físicos abiertos. Fondo, bordas, bancos y mástil tienen colisión; el fondo de madera coincide con el apoyo. Se puede saltar desde el muelle al interior. Solo allí, con los pies apoyados y el encargo habilitado, aparece **E · Embarcar · Bastión Sumergido**. No se inicia desde el muelle, el agua, el borde o el aire. Ambas barcas comparten el viaje, la advertencia y los requisitos existentes.

## Lo que se conserva y lo ajustable

No se rehacen movimiento, saltos, natación, cámara orbital, motor de combate o progresión. Los pueblos siguen completos y los accesos conservan fundido, entradas y retornos. Bastión mantiene sigilo, patrullas, Capitán y rescate. El retorno de retirada llega al muelle; el regreso con el jefe conserva su aparición segura en Junco. Sin nueva revisión geográfica, reinicio de progreso o modificación de la partida personal.

La densidad y extremos de la transición de césped se exponen en Pasto de Salbruma: .12 junto a la arena, transición entre X −32 y 38 del continente. Son controles visuales de prueba. Ancho, separación, tamaño y elevación de las marcas están expuestos en limite_punteado.gd. El punto de embarque es ajustable en cada barca. BoteDeViaje admite una embarcación opcional: los viajes que no la tienen, incluidos Cayo y los pasos de escenario, conservan su funcionamiento.

## Fuentes y archivos

Biblioteca original existente: BarcaCostera.glb, madera/suelo/normal y arquitectura de Junco; no se descargan ni incorporan assets externos. Nueva geometría física/visual original en mundo/barca_abordable.gd; distribución y paleta en mundo/costa/paleta_bajios_junco.gdshaderinc y mundo/pueblos/vista_de_bajios.gd. Límite en mundo/pueblos/limite_punteado.gd. Se actualizan los shaders de suelo, siembra de pasto, presentación de pueblos, cortes de galería/edificio, composición de Junco y enlace con RamaKlaimyr/BoteDeViaje. Sin cambios en project.godot, salbruma.tscn o Documento Maestro; sin operaciones remotas.

Ensayo Probar_Bastion_Sigilo.cmd actualizado: comienza dentro de una barca real con datos independientes. La aventura se sigue abriendo desde Jugar_Proyecto_Emblema.cmd y **Continuar**; no hace falta una partida nueva.

## Verificación

176 comprobaciones sin fallos: arena/acceso/barcas 25, interiores 29, pueblos 41, sigilo/Bastión 52 y continuidad 29. La prueba nueva salta desde ambos muelles y aterriza en cada casco, comprueba la E fuera/dentro/en el aire, conserva el requisito del encargo y viaja mediante la advertencia habitual. Verifica fachadas fuera/interior y separación del suelo punteado. La siembra de dos muestras iguales tiene 144 matas al este y 462 al oeste, con caminos y claros conservados. No representa un objetivo de densidad universal.

Siete capturas reales de la cámara jugable en arte_fuente/arena_y_barcas/revision: acceso y límite, regreso a Bajíos, pradera occidental, mercado, taberna, muelle y personaje a bordo con E. Revisión sin ventanas visibles ni depurador, archivos de prueba separados y guardado automático desactivado. Son capturas de Godot/Vulkan en RX 580, no montajes ni estimaciones de FPS.

Registros locales en ../ArenaYBarcas: accesos_cierre.log, interiores.log, pueblos.log, sigilo.log, continuidad.log, movimiento.log, encargo.log y capturas.log; el contraste final de las marcas se revisa en limite_final.log. Las primeras tandas de diagnóstico no son el cierre.

Cierre: importación sin ERROR/WARNING; movimiento/cámara/agua y encargo Uscita con salida 0 y ENCARGO_V2_FINAL true. Se conserva QA-03: aviso heredado de cuatro ObjectDB de audio al cerrar las dos herramientas históricas. Las cinco pruebas de este pase y las capturas no registran errores/avisos nuevos.
