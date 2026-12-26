# Cierre de Kharzun integrado al juego principal

Pedido expreso del creador tras revisar las capturas del Veterano, denuncia/huida y llegada automática a Bajíos. Se trasladó el bloque completo verificado en `a125001` y `932ecc3`, con respaldo del principal anterior `564c37c` en `codex/respaldo-cierre-564c37c`.

## Cómo probar

Abrir **Proyecto Emblema - Jugar**, el mismo acceso habitual, y usar **Continuar**.

- Una partida en la posada después de la salvación inicia la advertencia del Veterano; luego se leen la denuncia y la huida y se llega automáticamente a Bajíos.
- Una partida nueva muestra al Veterano en la habitación tras la primera visión para presentar el día de prueba. Reaparece en el coliseo después de los dos duelos y vuelve en la posada tras la salvación.
- Una partida ya situada en Salbruma permanece allí; no se la devuelve al prólogo.
- Los paneles se revelan con clic, Enter o Espacio, con textos interiores. El entramado aparece solo cuando la página está completa. Esc pausa la lectura.

No hace falta cambiar el acceso, borrar la partida ni reinstalar Godot. La salida «Continuar a Salbruma (prueba)» queda reemplazada por la huida narrativa en el flujo jugable.

## Conservación y verificación

Nombre, clase/estilo, nivel, EXP, salud y equipo se conservan. La lectura se guarda por línea/panel y el cierre se confirma junto con el destino. No se inventan premios o niveles adicionales. Las partidas y respaldos originales, el lanzador y `project.godot` se cotejaron por SHA-256 y son idénticos a los anteriores al traslado.

**360 controles en la carpeta principal, más arranque, aprobados sin ventanas.** Recuento de marcadores: cierre 35 + páginas 63 + bordes 69 + viñetas 51 + primera visión 8 + cueva 58 + salida anterior 45 + Antico 31 = 360. Se corrige el recuento documental anterior de 420; los ocho resultados individuales siempre fueron los indicados. Perfiles temporales, sin abrir debugger, cargar el mundo completo o ejecutar importaciones globales en esta integración.

La revisión gráfica previa en la copia aislada incluyó 42 controles del recorrido y 13 adicionales del Veterano, con 19 capturas seleccionadas. [Galería real](arte_fuente/cierre_kharzun_revision/index.html) · [Guía del bloque](KHARZUN_VETERANO_DENUNCIA_Y_HUIDA.md).

Manifiesto de 48 archivos trasladados, respaldo de archivos y registros: `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/IntegracionCierreKharzun`. El principal anterior continúa identificable. Sin publicación en GitHub o cambios a Windows.

Los cinco módulos nuevos recibidos de Meshy se preparan aparte; no forman parte de este primer traslado. La segunda visión todavía conserva la versión actual: su revisión narrativa se presentará como propuesta antes de implementarla.
