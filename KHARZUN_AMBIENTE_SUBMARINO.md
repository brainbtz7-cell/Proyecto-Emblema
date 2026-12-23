# Kharzun · ambiente submarino

Implementación local en la copia aislada, después de aprobar el creador la revisión 3D y pedir burbujas/algas. [Siete capturas reales](arte_fuente/kharzun_ambiente_submarino/index.html); copia para revisar en `C:/Users/Emi/Desktop/Emblema/Codex/Entregas/Kharzun_Ambiente_Submarino/index.html`.

- 44 grupos de algas originales, con siluetas curvas, nervadura y color oliva/ocre. Reemplazan los antiguos bloques estáticos de borde y añaden pequeños grupos junto a fachadas y extremos del patio. Una sola malla, sin colisiones ni sombras costosas; corriente animada en el material y raíces fijas.
- Diez focos discretos de burbujas junto a los grupos urbanos y suspensión cerca del área de cámara. Presupuesto inicial de 128 partículas (28 cercanas + 10 × 10). Burbujas de tamaño/ritmo variable, borde translúcido y brillo suave; quedan en coordenadas del mundo, sin arrastrarse al caminar.
- Se conserva el sedimento existente y la niebla parda. No se añade sonido, superficie del agua, peces, servicios o reglas de respiración.
- El componente se oculta por completo y deja de emitir en la cámara seca de la forja; al volver al exterior se reactiva. Los accesos y ambos círculos de duelo conservan espacio libre. Movimiento, cámara, clases, recompensas y guardado no cambian.

## Ajustes y archivos

En `mundo/kharzun/ajustes_kharzun.gd` / recurso `ajustes_kharzun.tres`, grupo **Ambiente submarino**: cantidad cercana y por foco, escala de algas, amplitud y velocidad de corriente. Geometría, distribución y efectos siguen siendo provisionales/editables.

`ambiente_sumergido.gd`, `algas_en_corriente.gdshader` y `burbuja_sumergida.gdshader` contienen el componente y los materiales originales. `kharzun.gd` lo actualiza según la ubicación real del jugador; `construccion_kharzun.gd` retira el kelp estático anterior. No hay recursos externos ni gasto de créditos.

## Verificación

**69 comprobaciones aprobadas:** 15 específicas sin ventanas, las mismas 15 durante la revisión gráfica de Kharzun ya autorizada y 39 del bloque existente sobre el resultado final. Incluyen entrar/salir por E con fundido, suspensión sin arrastre, taller seco, ausencia de colisiones nuevas, accesos/duelos despejados, movimiento y recuperación de guardado. Materiales comprobados en Vulkan/Forward+ y movimiento de hojas/burbujas contrastado en dos instantes con cámara fija. No se efectuó una medición extensa de FPS o simulaciones masivas. [Marcadores y registros](arte_fuente/kharzun_ambiente_submarino/verificacion.json).

El juego principal continúa intacto en `a0edef3`; perfil habitual sin cambios. Todas las ventanas de revisión se cerraron. Abrir **Probar_Kharzun_Aislado.cmd** y continuar la prueba de Kharzun; no hace falta reiniciar el progreso para estos efectos. Segunda visión y resto del prólogo siguen pendientes.
