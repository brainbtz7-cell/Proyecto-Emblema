# Puerto Albor · mapa de la distribución implementada

[PNG para ver o compartir](albor_distribucion_actual.png) · [SVG ampliable](albor_distribucion_actual.svg).

Norte arriba. Posiciones del recurso activo de distribución, cinco viviendas del constructor, taberna, patio cívico, plaza, calles, muelle y ramal a Praderas. El plano aplica la separación X/Z a las posiciones, sin agrandar las casas. Omite el desplazamiento técnico de escena Z+1500. Los puntos representan puestos habituales, no el estado actual de cada misión.

El guardia 7 está en el ramal norte, antes de la transición a Praderas. El número 8 señala el acceso oeste desde el lado del recinto; el guardia del veto se encuentra en el acceso exterior. El encuentro del Bardo y Riscabruna están después del fundido, fuera de este plano del pueblo.

**No es una captura del juego ni una reconstrucción exacta de su terreno.** Las posiciones de los elementos principales provienen de los archivos actuales; costa, agua, rocas y áreas verdes son esquemáticas. Las huellas de casas muestran la planta principal, sin porches, aleros ni detalles de colisión. No aparecen los cuatro modelos propuestos para Meshy, que todavía no se han generado.

Datos y huellas de las fuentes en `datos_del_mapa.json`. `generar_mapa.py` lee el proyecto y crea SVG/trazos; `renderizar_mapa.ps1` convierte esos trazos a PNG con las herramientas del sistema, sin instalar paquetes ni abrir Godot. No se modificó el juego.
