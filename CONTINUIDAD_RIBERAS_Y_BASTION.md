# Continuidad de riberas y acabado del Bastión

04/12/2026 · Godot 4.7.2 / Forward+. Corrección solicitada tras la revisión de pueblos completos.

Corrección posterior: ARENA_FACHADAS_Y_BARCAS.md sustituye la paleta, la vista de regreso independiente y el rótulo del ingreso de Junco; el acceso al Bastión se realiza dentro de las barcas físicas. La ribera y el resto del recorrido se conservan.

## Resultado de esta entrega

- Junco está sobre tierra continental, no sobre una isla rectangular. Se mantienen las casas, servicios, calle, profundidad jugable y puntos de misión. El terreno continúa al oeste, norte y sur del pueblo; el río comienza después del arranque de los muelles. Al este hay una ribera opuesta visible con juncos, rocas y árboles costeros.
- Desde la salida occidental se reconoce el camino hacia Bajíos: reproduce el relieve real del continente con el desplazamiento técnico del acceso y utiliza su máscara de sendero. La vista tiene vegetación original, sin duplicar fauna, cofres, premios o interactuables. El retorno con fundido sigue separado de la aparición.
- Se retiran los tres marcos de madera de los accesos de Junco y Albor, incluidas sus colisiones. Se conservan los rótulos de destino sobre el suelo, requisitos y límites de transición. Los pasos internos de Bajíos no se cambian.
- Albor deja de recortar el terreno en los bordes del recinto: reproduce el relieve continental completo en su escenario, con el cauce, la ribera opuesta y el sendero exterior. Conserva su distribución e interiores.
- El agua local obtiene su profundidad de las alturas físicas del escenario. No hay una segunda fórmula de isla en el shader. El agua lejana comparte el mismo material que la cercana, evitando cambios de color al terminar un plano.
- Bastión: piedra con juntas, losas, cornisas, torres de esquina, herrajes de las cajas, banderines, acopios y embarcadero/barca de la biblioteca original. Perfil definido y ambiente costero también en combate. El nuevo embarcadero tiene apoyo y rampa coincidentes con su visual; la interacción de retirada está junto a él.

## Lo que se conserva

Junco y Albor siguen siendo un único escenario por pueblo. Se reutilizan los accesos, fundidos y puntos de retorno anteriores. Las misiones conservan IDs, requisitos, cantidades, recompensas, recibos y persistencia. No se reinicia la partida personal ni se mueve de nuevo una posición de geografía revisión 5. No cambia el motor de combate, las posturas, el movimiento o la cámara.

Bastión conserva el patio compacto de 52 × 32 m, las cinco coberturas y las dos rutas de patrulla. Las torres sólidas están en las esquinas, fuera de esas rutas; los muros anteriores conservan sus volúmenes de colisión. Se conserva la infiltración, detección y combate opcional, jefe cautivo, Capitán único y regreso automático. No se agregan objetivos o recompensas.

## Qué sigue siendo revisable

El ancho del río, la composición de la ribera lejana y el acabado del Bastión son una adaptación original de presentación, no una nueva definición de canon o arte final. `inicio_ribera` y `otra_orilla` se exponen en el terreno de Junco; colores y ambiente se exponen en el Bastión. El recorrido de misiones no depende de esos acabados. No se amplía Riscabruna ni se agregan interiores u oficios.

## Archivos

- `mundo/junco/terreno_del_pueblo.gd`, `junco.tscn`, `junco.gd`, `suelo_del_pueblo.gdshader`: relieve continental, río y sendero de regreso.
- `mundo/albor/terreno_del_recinto.gd`, `albor.gd`: prolongación del relieve, agua y retiro de los marcos.
- `mundo/pueblos/paisaje_del_pueblo.gd`, `presentacion_de_pueblo.gd`: fondos originales y eliminación del generador de arcos.
- `mundo/costa/agua_de_recinto.gd`, `agua_definida.gdshader`, `acabado_costero.gd`: profundidad local y continuidad del agua lejana.
- `mundo/salbruma/acabado_del_bastion.gd`, `bastion_compacto.gd`, `terreno_bastion_compacto.gd`, `rama_klaimyr.gd`, `mundo/sigilo/cobertura_de_sigilo.gd`: acabado, rampa/embarcadero y retirada. La profundidad exterior del recorte del Bastión llega al tono de agua honda; su patio firme no cambia.
- `herramientas/prueba_continuidad_pueblos.gd`, `captura_continuidad_pueblos.gd`: comprobación física y capturas reales, con guardados independientes.

Geometría nueva escrita dentro del proyecto y modelos/texturas originales de Junco ya disponibles. Sin paquetes, assets externos, descargas, compras o cambios en el Documento Maestro. Sin cambios en `project.godot` o en la escena grande `salbruma.tscn`.

## Verificación

155 comprobaciones sin fallos: continuidad 29, pueblos completos 41, Nueva/Continuar 33, Bastión 52. Incluyen suelo hasta el muelle, cauce/ribera opuesta, relieve de Bajíos, ausencia de arcos, recorrido físico de embarcadero, accesos bidireccionales, interiores, migración/vida/equipo, sigilo real, bajas persistentes, Capitán y regreso con el jefe. Movimiento/cámara/agua y misión de Uscita adicionales, salida 0 y ENCARGO_V2_FINAL true. Importación final sin ERROR/WARNING. Se conserva QA-03: la herramienta histórica del encargo avisa de cuatro ObjectDB de audio al cerrar; las pruebas nuevas y capturas no registran errores o avisos. Todos los datos son temporales, sin leer o reemplazar la partida personal.

Capturas reales de la RX 580 en `arte_fuente/continuidad_pueblos/revision`: entrada sin arco, vista hacia Bajíos, muelle/río, conjunto de Junco, ribera de Albor, Bastión desde la cámara jugable y cautiverio, y conjunto de inspección del Bastión. Las dos vistas de conjunto usan una cámara de inspección; el resto conserva la cámara jugable. No se deducen FPS de imágenes quietas. Se realizaron sin abrir ventanas visibles, editor o depurador.

## Probar

Abrir `Jugar_Proyecto_Emblema.cmd` desde Emblema y elegir **Continuar**. Los cambios se ven en la partida existente. El Bastión se abre por la misión y la barca del muelle; si ya está completado, `Probar_Bastion_Sigilo.cmd` mantiene su ensayo independiente. No se necesita reiniciar la aventura.

Evidencia local en `../ContinuidadPueblos/`: `geografia_muelle.log` (29/0), `pueblos.log` (41/0), `aventura.log` (33/0), `sigilo_cierre.log` (52/0), `movimiento.log`, `encargo.log`, `importacion_final.log` y `capturas_entrega.log`. Las tandas previas de diagnóstico no representan el cierre.
