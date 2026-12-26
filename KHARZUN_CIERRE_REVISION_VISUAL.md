# Revisión visual del Veterano, las viñetas y la llegada a Salbruma

Realizada con autorización expresa, en la copia aislada y con un perfil nuevo de revisión. **42 controles gráficos del recorrido, más 13 de la comprobación final del Veterano; 19 capturas seleccionadas y cierre normal sin errores o avisos del motor**. El principal sigue intacto en `564c37c`; no se integró todavía.

[Ver la galería completa](arte_fuente/cierre_kharzun_revision/index.html) · [Resultados del motor](arte_fuente/cierre_kharzun_revision/resultado.json) · [Implementación y prueba jugable](KHARZUN_VETERANO_DENUNCIA_Y_HUIDA.md).

## Correcciones después de mirar las capturas

1. El Veterano quedaba cortado a la derecha en ambos diálogos. Su posición de habitación pasa de `(2.8, -50, 2.0)` a `(0.8, -50, -0.3)`: ambos personajes quedan dentro de la cámara habitual, sin mover el lecho o el mobiliario. Se conservan el modelo y la identidad del mismo NPC del coliseo. Durante la despedida se oculta su nombre flotante para que no crezca ante la cámara; vuelve a mostrarse en el coliseo.
2. Se ajustaron los encuadres de los guardias y del protagonista en la página de denuncia y el primer panel de huida. Las cartelas de la orden de expulsión y la persecución son más estrechas y dejan libres los rostros principales. La cartela de la orden recibió altura suficiente para sus dos líneas en ventana pequeña.
3. No se cambiaron los parlamentos aprobados, las disposiciones de las páginas, el ritmo de lectura o las reglas del guardado.

## Qué se revisó en el juego real

- Presentación automática en la habitación, cámara dentro de los muros, Veterano visible y sin paredes que lo oculten.
- Despedida caminando hacia la puerta; al terminar desaparece y libera el control.
- Mismo NPC en el coliseo después del segundo duelo.
- Advertencia automática después de la salvación y orientación final hacia la salida.
- Negro inicial, avance de cada panel por interacción, entramado ausente hasta completar la página y disposiciones distintas.
- Lectura de la denuncia a 1280×720 y en ventana de 640×480.
- Cierre, preparación y apertura de **Salbruma real**, apoyo físico del protagonista y desplazamiento después de llegar.
- Nombre, clase, nivel, vida, EXP y equipo idénticos; archivo real de revisión con el origen completado y Continuar apuntando a Salbruma. Sin botón de salida temporal.

Se prepararon explícitamente los hitos anteriores a la salvación para inspeccionar este bloque. No se reprodujeron de nuevo los tres combates ni la cueva: esos encuentros tenían sus revisiones previas. No se usaron dobles del mundo en la pasada gráfica.

La primera pasada detectó dos encuadres fallidos; se descartó como resultado final. La segunda terminó con `CIERRE_VISUAL_FINAL controles=42 fallos=0`, sin errores, avisos ni recursos retenidos al cerrar. Los originales de ambas pasadas permanecen fuera del proyecto en `Codex/Revisiones/CierreNarrativo`; la galería usa la segunda pasada para viñetas/llegada y la tercera para las cuatro capturas del Veterano. La tercera comprobó específicamente su retirada sin rótulo y su restauración en el coliseo: `CIERRE_VISUAL_FINAL controles=13 fallos=0`. No volvió a cargar Salbruma.

Después de ajustar las cartelas se aprobaron **63 controles ligeros** de composición/legibilidad a 640×480, 1280×720 y 1920×1080; la continuidad y recuperación se vuelven a verificar con los **35 controles** del cierre. Esos 98 controles son verificaciones enfocadas posteriores, no una repetición íntegra de los 360 del bloque inicial.

## Límites y siguiente paso

El Veterano mantiene su modelo anterior y Antico ilustrado sigue provisional; este pase no es un rediseño de NPC. La tipografía de las cajas de diálogo existentes se conserva. La carga completa de Salbruma aún demora: en la segunda pasada, desde confirmar el último panel hasta terminar de inspeccionar la llegada y el movimiento transcurrieron **39.8 segundos**; este dato incluye el fundido, asentamiento y capturas, no es una medición aislada de precarga. Optimizar esa carga es un frente posterior.

Juego principal, lanzadores, partidas habituales y perfil jugable aislado conservados. Todas las ventanas de revisión cerradas. Sin cambios a Windows, créditos Meshy, sonido nuevo ni publicación en GitHub. **Siguiente paso: revisar las capturas con el creador antes de incorporar el bloque al principal.**
