> **Actualización:** las aclaraciones llegaron y el frente narrativo quedó completado. Ver [Maestro, Anómalos y veto](MAESTRO_ANOMALOS_Y_VETO_20261216.md). El texto inferior conserva el estado parcial anterior como antecedente; ya no es el punto de reanudación vigente.

# Refuerzo de enemigos y menú · implementación parcial

Parte independiente del pedido, ya aplicada. **El Maestro, «Animales raros» y el guardia de la expulsión todavía no están incorporados**: quedan pendientes las dos aclaraciones enviadas al creador sobre pueblo/cadena de siete misiones y condición de reingreso a Albor.

## Implementado

| Rival N2 | PV |
|---|---:|
| Asaltante Klaimyr | 24 |
| Capitán Klaimyr | 28 |
| Defensor del remanente | 22 |
| Desgarracarnes | 24 |
| Desgarracarnes especial | 28 |
| Escarión | 24 |
| Escarión especial | 28 |
| Krabchio | 22 |
| Krabchio especial | 26 |

Falso Profeta: **nivel 3, 34 PV**. Las fichas conservan sus otros atributos, patrones y mecánicas. Se alinean valores de respaldo de los Klaimyr y la creación del Profeta lee su Salud de la ficha. N1 y Serrabeak N3 conservan su Salud.

HUD sin los accesos Inventario, Mapa, Diario y Pausa, y sin el cartel de Whiskerwolf. Tab conserva Diario y agrega Inventario/Mapa como accesos directos; Partida pasa a mostrarse como Pausa. No hay otra opción llamada Tab. Se conservan las teclas directas existentes. El cambio del menú al mapa/inventario libera primero la pausa del panel anterior, sin añadir el margen de cierre que bloqueaba el acceso inmediato.

## Comprobaciones

**93 controles sin ventanas aprobados**, perfil aislado: 16 de fichas/HUD/navegación del menú, 32 Domador, 38 órdenes y 7 de cifras/ritmo. Registros en `arte_fuente/refuerzo_y_menu_20261216`. Sin errores de script observados; persiste el aviso del almacén de certificados de Windows. Sin abrir debugger, cargar la aventura completa ni tocar la partida habitual.

Muestra de doce semillas por caso con los nuevos 24 PV: Domador N2 frente a Klaimyr N2, doce victorias, mediana 3 y percentil 90 de 6; dos combates alcanzaron 6 turnos. Domador N3 frente al mismo rival, doce victorias, mediana 2 y percentil 90 de 3. La mayor Salud pedida eleva algunos combates por encima del objetivo práctico de cinco ante malas tiradas; no se impone victoria automática. Son 24 duelos del motor, no una prueba de todas las clases/campaña.

## Pendiente de aclaración para completar el pedido

1. Ubicar al Maestro en Junco y usar sus siete entregas para «Animales raros», o en Albor tras sus siete entregas. Las cuatro cacerías del Domador deben conservar sus hitos previos, pero recibirse del Maestro. Hace falta decidir también a qué colina al oeste apunta su ubicación; elegir un punto transitable de esa región, no inventar una ampliación del mapa.
2. Confirmar que el guardia **impide** pasar tras la expulsión (el mensaje decía también «que nos permita pasar»). Se propuso levantar el veto al regresar con el jefe pesquero durante «Echa luz sobre tanta oscuridad», para que pueda resolverse esa trama. Texto solicitado: «Tienes prohibido el ingreso a Puerto Albor. Tienes suerte que no te parta la cara. ¡Vete ya!».

Después de la respuesta: crear Maestro reutilizando provisionalmente un habitante aprobado; encargo «Animales raros» adicional a la cadena, con relato del Uscita azul, ejemplar único en la colina oeste y retorno al Maestro. Solo entregar ese encargo debe habilitar las tiradas Anómalas globales (probabilidad existente 0,25 %), con persistencia, sin perder fichas ni premios anteriores. El primer ejemplar no se repone tras cumplir el objetivo y no hay resolución pacífica que sustituya la caza. Diálogo de cierre sobre las demás leyendas, según pedido. Incorporar también el anuncio al tablón, conservando las siete entregas regionales.

Preparación técnica **fuera de la implementación activa**: `Codex/Revisiones/Maestro_y_Anomalos_20261216/estados_maestro_preparados.patch` contiene el estado serializable de asignaciones de clase y la puerta de tiradas Anómalas; `prueba_desbloqueo_preparada.gd` conserva comprobaciones iniciales. Se retiró esa puerta del juego mientras falta el NPC/misión para evitar bloquear contenido sin un modo de desbloquearlo. No declarar implementados el nuevo encuentro, sus chances condicionadas, el Maestro ni el guardia.
