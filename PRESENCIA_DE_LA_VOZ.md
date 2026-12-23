# Presencia de La Voz en la entrada · 14/12/2026

**Dirección nueva del creador:** viñetas acumulativas de a una, cuatro o cinco hasta completar pantalla, también posibles antes del nombre. [Guía y propuesta](GUIA_VINETAS_LA_VOZ.md). El arte/montaje están para revisar; la escena jugable descrita debajo conserva por ahora su ejecución anterior.

**Actualización vigente:** la primera visión aprobada ya reutiliza la cueva y la resonancia con nombre persistente; el logo del menú queda en 900 px de ancho base. Kharzun continúa pendiente. [Integración, límites y galería](PRIMERA_VISION_LA_VOZ_20261218.md).

## Dirección aprobada

El creador autorizó avanzar con la propuesta de temor reverente: profundidad desconocida, poder y una invitación a acercarse. Maestro v66, 2.1, describe a La Voz como origen creador, guía y portadora de verdad. La puesta en escena no añade una figura, palabras, símbolos, amenazas o revelaciones narrativas nuevas. La cueva sigue siendo el lugar de encuentro, no una representación física de La Voz.

Se conserva la imagen v3, su contorno irregular, el entorno negro, el piso oculto y el único acceso «Comenzar aventura». Nueva partida, Continuar, selección de clases y progreso mantienen su flujo. No cambia ningún encuentro de la aventura.

## Luz y profundidad

Actualización vigente de planos: mapa RGB de datos trazado sobre las rocas, con túnel/pared/boca y transiciones mezcladas. El ambiente pierde detalle hacia el fondo, mientras los reflejos se distribuyen por superficie: pared a 0,45 s y boca a 0,95 s, más débiles y con sesgos laterales distintos. Detalle de v2 recuperado solo sobre roca durante el reflejo; exterior tenue/piso oculto conservados. No representa propagación física ni revela una entidad. 82 controles breves sin fallos, sin ventanas/debugger; render/contraste pendientes. Detalle vigente en MENU_CUEVA_LA_VOZ.md; sustituye halos y retardos del antecedente inferior.

Actualización ambiental posterior: acercamiento 1,24, tres grupos pequeños de algas originales con puntas flexibles/raíces ancladas, corriente óptica muy leve e insinuación mínima del exterior. El piso y los destellos siguen limitados, sin cambiar la identidad de luz/sonido. Detalle vigente y 74 controles ligeros en MENU_CUEVA_LA_VOZ.md; aspecto del movimiento pendiente de revisión visual. La escala 1,14 del antecedente siguiente quedó sustituida.

Actualización de encuadre: acercamiento centrado 1,14 para que la cueva ocupe aproximadamente 14 % más de pantalla. Contorno, planos y partículas mantienen la alineación, sin cambiar su luz, cadencia o sonido. Verificación actual de menú: 67 controles breves, perfil temporal/audio Dummy y sin ventanas; tamaño percibido pendiente de revisión visual.

- Núcleo marfil tenue y reflejo azul frío, sin dibujar un rayo ni un objeto luminoso.
- Tres planos de iluminación simulados sobre la ilustración: fondo primero, pared intermedia 0,12 s después y boca 0,28 s después. Los reflejos se debilitan hacia fuera: 0,65 y 0,30 relativos a la fuente profunda.
- El final del grupo incluye ese último reflejo antes de comenzar la pausa oscura; el siguiente grupo no corta la cola del anterior.
- Se conservan destellos lentos e irregulares, intensidades variables y pausas. La máscara del contorno limita todos los planos, manteniendo exterior y piso ocultos.

Es profundidad mediante iluminación en una ilustración, no geometría 3D nueva o un cambio de cámara. Los detalles realmente revelables dependen de la información de esa imagen.

## Resonancia discreta

`sonido/voz/resonancia_presencia.wav`: sonido original de 3,2 s, estéreo/22.050 Hz/16 bits, sin bucle y con inicio/final suaves. Parciales graves y quinta abierta con ecos tenues; sin grabaciones externas. Fuente reproducible en `herramientas/generar_resonancia_voz.py`. Importado sin compresión, normalización o aumento de volumen.

Solo algunos grupos pueden hacerlo sonar: probabilidad de ensayo 0,40, una vez por grupo al superar 0,45 de intensidad y con al menos 14 s entre apariciones. Volumen base **−34 dB**, combinado con `Sonido.volumen_ambiente` y limitado entre −60 y −18 dB. Respeta `Sonido.silencio` y el bus Master existente; no modifica volumen/mute del sistema o del usuario. No hay ambiente sonoro continuo.

Al perder foco, ocultar o pausar la animación, pausa el reproductor. Desactivar `resonancia_habilitada` o activar silencio lo detiene; salir del menú libera el reproductor. Estos controles también se verifican sin dispositivo físico mediante el controlador de audio Dummy.

## Identidad reutilizable y ajustes

`efectos/voz/identidad_de_la_voz.tres` concentra `color_nucleo`, `color_reflejo`, la resonancia y su volumen. Es un recurso compartible, sin dependencia de una escena o del guardado. El menú ya lo consume; queda preparado para reutilizarlo después en visiones/Tableta. **No se aplicó todavía a esos encuentros** ni se los reescribió.

`interfaz/menu/ajustes_cueva.tres` expone identidad, retardos/fuerzas por plano, activación/probabilidad/silencio mínimo del sonido y los parámetros anteriores. Colores, timbre y números son una puesta en escena de ensayo sujeta a valoración del creador, no un cierre del canon visual/sonoro de La Voz.

## Verificación y límites

**66 comprobaciones breves aprobadas**, sin errores/advertencias finales: identidad/colores, tres planos y su final, audio sin bucle/inicio brusco/cola truncada, silencio, volumen, pausa por foco, desactivación, contorno, primer plano, cadencia y navegación real. Registros/perfil temporal en `Codex/PresenciaVoz20261214`.

Se preparó únicamente el WAV en un proyecto mínimo aislado. Ensayos con `--headless --audio-driver Dummy`: sin ventanas, sonido físico, aventura, importación global o pruebas pesadas. La imagen anterior conserva sus aprobaciones; esta iluminación y resonancia nuevas todavía no se vieron/escucharon en ejecución real. La aceptación estética y el equilibrio de volumen requieren revisión del creador. Las pruebas gráficas/pesadas siguen requiriendo permiso, sin interpretar esta aprobación de implementación como permiso para ejecutarlas.
