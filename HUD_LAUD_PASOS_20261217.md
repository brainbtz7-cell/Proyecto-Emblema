# HUD compacto, laúd y pasos · 17/12/2026

[Seis capturas finales y muestra de los pasos](arte_fuente/hud_laud_pasos_20261217/galeria.html).

Preparado y revisado en la copia aislada, antes de trasladar el conjunto al juego principal. Punto estable anterior: `c634345`. No se utiliza ni modifica el guardado habitual.

- **Laúd:** sustituido el desplazamiento lateral del montaje por un anclaje al tórax. Centrado sobre la espalda, con inclinación diagonal y leve ajuste para seguir su línea de perfil. Conserva el laúd remesh de 75 cm. Reposo, caminar, correr y saludo usan este anclaje; tocar de pie, sentado o caminando recupera ApoyoLaud y sus contactos originales. No se editaron fuentes 3D ni curvas de animación. Posición y ángulos son editables en `personajes/figura_bardo.gd`.
- **Pasos:** las cuatro superficies usan doce variantes originales nuevas, suaves y sin tonos ni impactos agudos. PCM mono 22.05 kHz y pico 0.24–0.26; ganancia de pasos -14 dB en vez de -6 dB, además del volumen general existente. La menor amplitud de origen reduce aún más el nivel respecto a las muestras anteriores. Se conserva la atenuación adicional de agua y no vuelve el sonido de salto. Los archivos anteriores quedan como antecedentes, pero el desplazamiento carga `sonido/pasos_suaves/*.tres`. No se modifica el volumen del sistema, la música, las voces ni el ambiente.
- **Acompañantes:** una sola lista sin recuadros: «Acompañantes», «Bardo», «Nehemías». Incluye al constructor durante sus tareas de acompañamiento aunque todavía no esté reclutado. No repite Tab, bonus de canciones ni el cartel del Whiskerwolf. Los detalles y la elección de canción siguen en el menú Tab. La lista se reconstruye solo al cambiar sus integrantes.
- **Misiones:** escala visual 0.75, exactamente 25 % menos, conservando el ancho lógico y todos los encargos activos. No se eliminan objetivos ni se trasladan al diario para ocultarlos.
- **Vida:** retrato circular de 72 px con la cara de la figura real, cifras actual/máxima y barra. A la izquierda, a la altura de la lista de acompañantes. Si hay varios encargos y necesitan más alto, ambos elementos descienden juntos para no solaparlos. El retrato se posa y renderiza al preparar el personaje; queda estático sin animación ni render continuo. Se reutiliza al cerrar y abrir paneles.
- **Experiencia:** ancho de 280 px, texto de 16 px y barra más fina. Redondeo visual a un decimal; el dato completo, la EXP de misiones/combates y el guardado conservan su precisión. Los avisos de elección de pasiva siguen disponibles. Se evita repetir el último bonus dentro de la barra.

## Verificación

**221 controles aprobados:** HUD y doce pasos (31), montaje musical y dedos del Bardo (171), detalles visuales de Albor (10), revisión gráfica/capturas (9). Sin errores de scripts ni fallos; excepción conocida del almacén de certificados raíz cuando corresponde. Pruebas automáticas con perfiles independientes y sin ventanas. Revisión gráfica autorizada en Godot 4.7.2, Vulkan/Forward+, RX 580, 1280 × 720, ventana fuera del escritorio y sonido de esa instancia silenciado.

Las capturas generales usan la cámara de juego. Los cercanos usan una cámara de inspección de espalda y perfil; son poses de los clips reales, no video continuo. Se revisaron los PNG finales, sus dimensiones, CRC y huellas. La validación de sonido comprueba datos, duración, amplitud y recursos; su timbre final queda sujeto a la escucha del creador. Hay una muestra en la galería, con ganancia -18 dB en seco y -28 dB en agua.

Reproducción: `herramientas/prueba_hud_compacto.gd`, `herramientas/prueba_montaje_bardo_revision.gd` y `herramientas/prueba_detalles_visuales_albor.gd` mediante `herramientas/verificar_revision.ps1`. Revisión gráfica autorizada: `herramientas/revision_visual_hud_y_laud.gd`. Generador reproducible: `herramientas/generar_pasos_suaves.py`; no ejecuta el generador global de sonidos ni requiere importación de WAV en el arranque.

## Qué es provisional

Las cifras de volumen, filtrado y duración de los pasos son una propuesta técnica editable para esta prueba. No son audio final. El transporte del instrumento admite ajuste desde el Inspector y conserva los montajes musicales ya revisados.

## Incorporación

Tras la revisión se traslada un paquete completo, con comprobación del inicio y protección del acceso habitual durante la actualización. Se conserva el commit estable anterior; no se hace una publicación parcial ni se sube a GitHub. Reiniciar desde el acceso habitual y elegir **Continuar**, sin Nueva partida.
