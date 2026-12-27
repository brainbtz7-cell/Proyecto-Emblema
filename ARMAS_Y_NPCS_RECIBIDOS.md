# Guardias, ataques y personajes recibidos · 27/12/2026

Integrado al juego principal después de la revisión aislada y los controles finales.

- Nueve estilos de armas: guardias derivadas de los clips recibidos; cortes, estocadas, disparo y gesto de cetro conservan sus agarres y un solo impacto mecánico. La lanza y el tridente combinan el paso del clip con su estocada existente.
- Giro de pelvis y torso acotado, mirada al frente, recuperación de cortes pesados en dos fases. Las armas siguen ocultas en exploración.
- Separación visual mínima de cuerpos y encuadre con reserva para el HUD, sin cambiar alcance mecánico, daño ni habilidades.
- Veterano de Guerra y Forjador: escenas recibidas, reposo, caminar y correr. El Veterano utiliza su conversación en los diálogos y un corte adaptado para el duelo; el archivo recibido no incluía ataque.
- Se conservan los puestos, las interacciones y el progreso del prólogo. Los originales permanecen en Pendientes.

## Recursos estáticos retirados

El usuario rechazó la reducción de casas, árboles y pastos y se encargará de sus polígonos. Se detuvo el lote y se retiraron sus cinco cambios del escenario. Las copias descartadas quedaron fuera del proyecto, en Codex/Revisiones/ArmasYAssets/estaticos_descartados. No reanudar el lote ni incorporar esos modelos. Junco, Albor y el terreno conservan sus recursos anteriores.

## Ajustes visuales

`jugador/perfil_animaciones_meshy.gd`: respiración de guardia, peso de torso, límite de giro y separación visual. `jugador/poses_equipo_meshy.gd`: fuentes y recortes de cada estilo. `interfaz/arena_de_combate.gd`: reserva inferior del encuadre. Las reglas y estadísticas permanecen en sus recursos habituales.

## Comprobación

Registros y capturas de la revisión: Codex/Revisiones/ArmasYAssets. Se usan perfiles temporales, sin escribir la partida real. Comprobadores nuevos: prueba_equipo_derivado.gd y prueba_veterano_forjador.gd. El primero mide apoyos y agarres; el segundo evalúa la piel de los pies durante los clips, no la altura del tobillo.

Controles aislados finalizados: 72 de equipo, 143 de presentación de clases, 34 de Veterano/Forjador, 50 de Antico/Marcado, 21 de hacha, 13 de látigo, 24 de locomoción y 107 de accesos/interiores. Revisión gráfica: 36 controles de armas, 10 de NPC y 15 en Kharzun con diálogo, forja y combate normal hasta victoria. Conversor de NPC comprobado con salida temporal.

[Galería local](C:/Users/Emi/Desktop/Emblema/Codex/Entregas/Armas_y_NPC/index.html) · Los valores visuales permanecen editables.

## Integración al principal

307 controles y arranque correctos sin ventanas, con perfiles temporales. Partidas, acceso directo, lanzador y project.godot conservados por SHA-256. Respaldo: `codex/respaldo-armas-npcs-25e99fe`. Se prueba desde el mismo acceso. Para encontrar los NPC nuevos, recorrer el prólogo de Kharzun en una partida nueva; no se reinicia el progreso existente.
