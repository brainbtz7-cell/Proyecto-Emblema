# HUD y fondos contextuales de combate

Actualizado: 2026-11-19. Rama local codex/combate-v2-arena-3d.

El HUD del duelo 3D se agrupa en una banda inferior: PV del Portavoz a la izquierda, Atacar/Guardia y las cuatro casillas en el centro y Ficha a la derecha. Se conserva el encabezado de turno y una sola tarjeta del rival, con inspección discreta. El resultado se muestra sobre la banda. La ficha tiene fondo opaco para leerla sobre escenarios con vegetación. Los combatientes mantienen la composición suroeste/noreste y se acercó la cámara.

## Fondo del lugar real

La arena v2 ya no usa la plataforma genérica ni el anillo decorativo de rocas. EntornoDeCombate toma una copia visual del suelo, agua, vegetación y construcciones cercanas al lugar donde se inicia el encuentro. Copia también el entorno y la luz del escenario. Mantiene las coordenadas mundiales para reutilizar las máscaras de senderos/altura de los shaders existentes.

No se copian scripts, colisiones, NPC ni lógica del mapa. Las mallas y materiales existentes se reutilizan; las matas se copian en lotes independientes para poder despejar las posiciones y el primer plano de los combatientes sin modificar la vegetación original. Las piezas que bloquean directamente el encuadre se omiten en la copia.

El relieve bajo los modelos se consulta al terreno original. Los cuerpos de exploración no se trasladan. Durante el duelo se deja de dibujar la cámara de exploración detrás de la arena para evitar renderizar dos mundos completos; al salir se restaura su máscara.

El nombre del lugar proviene de la misma función que usa el mapa de Salbruma. Se comprobaron Bajíos, Puerto Junco, Marismas del Caparazón y Caleta de las Redes Rotas. También funciona con la isla técnica. En mapas futuros se necesita un nodo Terreno y, opcionalmente, metadata nombre_escenario en la raíz para dar un nombre explícito. No se declararon SubZonas nuevas.

Los rivales que aún usan el combate anterior continúan peleando directamente sobre el escenario de exploración y ya conservan ese fondo real. No se les trasladaron reglas o estadísticas de Uscita.

## Ajustes

En interfaz/combate.tscn, seleccionar Arena:
- posicion_propia y posicion_rival: composición del duelo.
- posicion_camara, mira y apertura: encuadre.
- tamano_pixel: escala visual de la arena.
- radio_de_entorno: alcance de la copia de decorado.

EntornoDeCombate limita las piezas de decorado con maximo_piezas; el suelo se conserva aparte de ese límite. Los materiales, senderos y geometría fuente se editan en sus escenas originales; el siguiente encuentro recoge esos cambios.

## Verificación

- herramientas/prueba_entornos_combate.gd: cuatro lugares reales, nombre compartido con el mapa, decorado copiado, ausencia de colisiones/NPC duplicados, composición suroeste/noreste, controles visibles, restauración de la cámara y conservación de los cuerpos/suelo originales. Capturas a 1600×900 y comprobación del layout a 1280×720; también captura a 1920×1080.
- herramientas/prueba_arena_v2.gd: duelo completo, preparaciones, victoria, PV restantes, regreso, retiro del Uscita, derrota y reintento con el nuevo fondo.
- herramientas/prueba_combate_v2.gd: regresión del motor v2.
- herramientas/captura.gd, modos prueba y encargo: regresiones de exploración y del encargo del pescador.

Las pruebas de composición usan Uscita temporalmente en otros puntos únicamente en memoria; no agregan fauna a las escenas guardadas. No se alteraron las reglas, datos numéricos, recompensas, movimiento ni escenas grandes. Sin assets externos y sin publicación remota.

## Archivos

- interfaz/entorno_de_combate.gd: nuevo extractor visual.
- interfaz/arena_de_combate.gd: terreno contextual, encuadre y restauración de cámara.
- interfaz/combate_de_prueba.gd: HUD y nombre del entorno.
- mundo/salbruma/trazado_salbruma.gd e interfaz/mapa_de_salbruma.gd: nombre del lugar compartido.
- herramientas/prueba_entornos_combate.gd y ajuste de espera de cierre en prueba_arena_v2.gd.
- Documentación y metadatos de scripts nuevos.

Las imágenes de prueba se guardan fuera del proyecto, en ../CapturasEntornosGodot y ../CapturasDueloContexto. El diseño visual sigue siendo provisional y usa los modelos/terrenos actuales del colega.
