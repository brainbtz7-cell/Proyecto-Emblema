# Módulos de Kharzun incorporados al juego principal

Incorporación autorizada por el creador junto con el cierre de Kharzun. El cierre ya se había integrado en `cb86958`; ahora se añaden los cinco módulos preparados en `7bd7b89`. Respaldo anterior: `codex/respaldo-modulos-cb86958`. Sin publicación en GitHub.

## Cómo probar

Abrir **Proyecto Emblema - Jugar**, el mismo acceso habitual, y usar **Continuar**. No hace falta cambiar el lanzador, borrar la partida o importar los ZIP en Godot.

- En Kharzun: fachadas de la Posada y la Forja, pórtico del acceso oeste al coliseo y siete sectores de graderío con espectadores apoyados.
- En la cueva: cuatro revestimientos de pared y dos bóvedas sobre vestíbulo/pasaje; se conserva la cámara final y el recorrido del encuentro.
- El Veterano, las viñetas de denuncia/huida y la llegada automática a Salbruma siguen formando parte del principal.
- Las partidas de Salbruma conservan su destino. Una partida que quedó en la posada después de la salvación puede continuar con la advertencia y la huida.

## Preparación y verificaciones

Los modelos distintos pasaron de 6.727.400 a 102.000 triángulos, con texturas PBR de hasta 2K/S3TC y colisiones guardadas en escenas nativas. Los originales permanecen fuera de la importación del juego. La optimización se hizo sin ventanas, secuencialmente y con dos hilos, según el permiso recibido. [Fuentes, configuración editable y límites](MODULOS_KHARZUN_RECIBIDOS.md).

**232 controles en el principal, más arranque, correctos:** módulos/presupuestos/pasos físicos 88, cierre 35, cueva/salvación 58, Antico 31 y acabado 20. Perfiles temporales, sin abrir editor, juego o debugger; sin importar globalmente el proyecto. Se conserva también la revisión visual previa aprobada del cierre. La apariencia final de los módulos nuevos queda para una futura revisión gráfica o para la prueba del creador.

Las partidas y sus respaldos, el acceso, `project.godot`, el catálogo de las visiones y el lector de la segunda visión son idénticos por SHA-256 a los anteriores a este traslado. Manifiesto de 25 archivos, respaldo y registros en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/IntegracionModulosKharzun`.

## Segunda visión: solo propuesta

La secuencia actual no cambia hasta revisar el nuevo guion. [Propuesta de seis viñetas](PROPUESTA_SEGUNDA_VISION_MARCADO.md) · [Diagrama de lectura con la imagen de El Marcado](arte_diseno/kharzun/segunda_vision_revision/index.html).

Orden propuesto: coliseo → llamado desde la cueva → ojos rojos en la oscuridad → pregunta del protagonista → «No temas. Yo estaré contigo» → regreso al coliseo. La cartela conserva «Voz en la cueva» hasta que el Bardo revele su nombre. Se mantiene la identidad del Marcado sin revelar al jugador, y no se promete una victoria ni se explica aún la trampa de Antico.
