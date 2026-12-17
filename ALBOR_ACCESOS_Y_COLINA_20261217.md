# Albor: accesos, interiores y colina de la leyenda · 17/12/2026

**Ayuntamiento de Albor · revoque interior · 17/12/2026:** el blanco marfil continúa en los muros completos, el recorte interior y sus remates; se retira de esas superficies la textura marrón de madera. Material mate de grano sutil, editable en `mundo/albor/revoque_marfil.tres` y asignable desde el Inspector. Piso, mobiliario y viviendas conservados. Comprobación breve sin ventanas con perfil temporal: carga de material/scripts y alternancia del cerramiento aprobadas. Sin revisión gráfica nueva, regenerar geometría, créditos o cambios a la partida. Reiniciar y Continuar.

[Nueve capturas finales de la aventura](arte_fuente/albor_accesos_20261217/galeria.html).

Trabajo realizado en la copia aislada antes de incorporar la revisión completa a la carpeta jugable. Base estable anterior: `2cb1f5f`. Sin modificar el guardado habitual, comprar/generar assets o publicar en GitHub.

## Correcciones

- **Uscita anómalo introductorio:** cima existente en **(-150, -25)**, al oeste de Marismas del Caparazón, según la captura del creador. Se actualiza la indicación de «Animales raros». Claro acotado de árboles próximos para poder reconocerlo; pasto y relieve continental conservados. Aparece únicamente con la misión activa. Victoria, entrega, ficha y habilitación posterior de anómalos siguen funcionando como antes; no se mueve la cacería especial del Domador.
- **Relieve y materiales:** terraza de Albor con transición terrestre más amplia y una loma suave en lugar del antiguo corte vertical del fondo occidental. Se conserva la ribera oriental. El ramal norte y sus hombros utilizan el mismo perfil de altura de la colisión; se retira la rampa rectangular independiente. Tierra/arena y fondo de Praderas se mezclan en altura y color. El fondo continúa siendo una vista sin contenido visitable, detrás de la transición existente.
- **Salida al Sendero:** límite alineado con la abertura única del cerco. Dos tramos continuos cierran los costados, con colisión técnica alta para impedir saltarlos. La vista exterior comparte el cierre físico en un grupo separado y la entrada cerrada tampoco se puede saltar por el centro. El acceso y el retorno coinciden con este cierre. Conserva el fundido y el sistema de viajes existentes; salida y regreso comprobados realmente, sin llamar al viaje de forma directa.
- **Viviendas:** se conservan las cinco y sus solares. Huella visual un 12 % mayor, proporción vertical ajustada y paso libre de 2,3 × 2,6 m. Se recorta la geometría de la puerta manteniendo UV, normales y PBR; se sustituye el bloque macizo por paredes con acceso. Porches y rampas físicas ajustados a la fachada. Entrada y salida caminando, sin saltar, comprobadas con el protagonista real en las cinco casas.
- **Interiores domésticos:** habitaciones sencillas de madera con mobiliario lateral. Al entrar se presenta el interior y se recorta la cubierta; al salir vuelve toda la fachada. No se ocultan piezas sueltas por acercar la cámara. Los cerramientos quedan dentro de la forma original del tejado. Sin nuevas misiones ni traslado de servicios/personajes.
- **Ayuntamiento:** cerramiento continuo detrás de los huecos de la fachada; se conservan el acceso, las interacciones y las condiciones del portón de la investigación. Sala cívica con tablones, mesa de planos y estanterías. Los muros y suelo antiguos dejan de recuperarse al entrar. El recorte interior y la cubierta comparten la misma huella; la rampa y su colisión permanecen transitables.
- **Rocas:** fila norte apartada cinco metros del ayuntamiento y taludes del ramal más pequeños. La aproximación, el portón, la rampa cívica y la ruta de huida se comprobaron sin salto.

## Carga, archivos y límites

Las cinco fachadas recortadas se preparan fuera del arranque: **1,56 MB de geometría en total**, con texturas originales compartidas. El terreno nuevo usa `mundo/preparados/albor.res`; no se regeneran el continente, Junco ni Riscabruna. La capa de acabado calcula las alturas solo en los triángulos de Albor que necesita dibujar. No se cambiaron modelos originales, clases, armas, animaciones o recompensas.

| Frente | Archivos principales |
| --- | --- |
| Leyenda y orientación | `mundo/salbruma/maestro_y_leyendas.gd`, `encargos/animales_raros.tres` |
| Montaje y límites de Albor | `mundo/albor/albor.gd`, `mundo/albor/limite_del_sendero.gd` |
| Relieve y fondo | `perfil_del_suelo.gd`, `salida_a_praderas.gd`, `suelo_de_albor.gdshader`, `suelo_del_ramal.gdshader`, `fondo_de_praderas.gdshader` bajo `mundo/albor/` |
| Arquitectura | `mundo/albor/ayuntamiento.gd`, `interior_habitable.gd`, `apertura_de_puerta.gd`, catálogo y cinco recursos `habitable_*.res` en `mundo/albor/modelos/` |
| Verificación | `herramientas/prueba_albor_accesos.gd`, `prueba_redistribucion_albor.gd`, `preparar_albor_accesos.gd`, `revision_visual_albor_accesos.gd`, `inspeccionar_edificios_albor.gd` |

El mobiliario y la distribución interior son originales y provisionales para probar el acceso, no nuevos diseños canónicos de personajes. Las viviendas siguen sin identidades o servicios nuevos. La decoración interior utiliza el recorte de cámara del juego; no se agregan pantallas de carga domésticas. El fondo de Praderas sigue siendo representativo y no amplía la región transitable.

## Pruebas

**149 comprobaciones aprobadas, cero fallos:**

- 81 de geometría, casas, porches, recorridos, muelle, ayuntamiento, cierre lateral incluso saltando, huida y conservación del guardado.
- 46 del Maestro, introducción de la leyenda, combate/recompensa única, veto del guardia, conversaciones y guardar/continuar.
- 16 de la revisión visual completa y viajes centrales de ida y vuelta.
- 6 de la recaptura final de Praderas y repetición de ambos viajes.

Perfiles temporales para las pruebas, sonido silenciado solo en la instancia de revisión y autoguardado desactivado. Los registros se inspeccionan además del código de salida; marcador final obligatorio. Sin errores de scripts. Se conserva la excepción conocida del aviso de certificados raíz de Windows cuando corresponde.

Las imágenes son capturas de Godot 4.7.2, Vulkan/Forward+ en la RX 580, 1280 × 720. Interiores 05 y 08 con cámara de juego; vistas generales y detalles con cámara de inspección. Las tres primeras se recapturaron después del último ajuste del fondo. No es una medición de FPS ni una validación de cada posición posible del mapa.

Para repetir: `herramientas/verificar_revision.ps1` con el motor local, `-Script herramientas/prueba_albor_accesos.gd -Marca REDISTRIBUCION_ALBOR_FINAL -LimiteCuadros 30000`. El comprobador de Maestro/veto conserva `MAESTRO_VETO_FINAL`. La revisión gráfica requiere autorización vigente; argumento `-- solo_montana` limita las capturas a las tres primeras. `herramientas/preparar_albor_accesos.gd` actualiza exclusivamente los derivados locales de Albor cuando se cambie su perfil o sus puertas.

## Probar

Cerrar el juego anterior, abrir el acceso habitual y elegir **Continuar**. Probar el cerco por ambos costados y el centro, recorrer la salida norte y entrar al ayuntamiento y las viviendas. Si «Animales raros» está activa, buscar el ejemplar en la colina al oeste de Marismas; una misión ya entregada no vuelve a generar el ejemplar introductorio. No hace falta Nueva partida.
