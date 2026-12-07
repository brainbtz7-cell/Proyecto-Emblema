# Cierre jugable de Salbruma

## Estado al 06/12/2026

La aventura llega a Canteras Escalonadas desde Camino minero. Se puede inspeccionar físicamente cada frente y volver. Las marcas de inspección usan la clave `derrumbe_de_canteras` y la identidad estable del sector. El gestor solo cuenta elementos para un encargo activo. La cantidad exigida y la secuencia de ofertas esperan la respuesta del creador.

| Frente | Estado en la aventura | Fuente o decisión | Comprobación de cierre |
| --- | --- | --- | --- |
| 7 encargos de Junco | Integrados hasta el Capitán y la entrega | MISIONES_DESBLOQUEOS y BASTION_SIGILO | Siete entregas, un rescate, premios únicos y acceso a Albor |
| 7 encargos de Albor | Integrados hasta la reconciliación | MISIONES_DESBLOQUEOS y decisión de siete Krabchio | Visita a Cayo, investigaciones, Profeta y salida a la montaña |
| Doradas 1 y 2 | Recursos existentes, la segunda registra llegada a la ciudad | Maestro v66, RISCABRUNA_Y_BARDO | Guardar/cargar en cada desbloqueo |
| Anúnciate ante el mandamás | Tres frentes transitables e inspeccionables. Oferta y entrega pendientes | Misiones y Escenarios ed. 3, Guía ambiental, consulta de cantidad | Inspecciones distintas tras aceptar, retorno al jefe y entrega |
| Cazadores cazados | Modelo local de Desgarracarnes. Falta pelea y encargo | Misiones ed. 3, ficha rival pendiente | Cinco garras durante el encargo |
| Reforzando las minas | Siete Krabchio existentes. Sus victorias notifican también la clave mineral_incrustado_de_krabchio. Falta conectar la oferta al jefe | Misiones ed. 3 | Siete minerales en visita posterior, sin reutilizar caparazones |
| Ecos bajo la roca | Faltan Galerías, obreros y rescate | Guía ambiental y Misiones ed. 3 | Tres rescates únicos con retorno y carga |
| Los olvidados de la veta | Faltan remanente y decisión persistente | Maestro 9.8, alternativa hostil en consulta | Auxilio abre título/comercio, ataque cierra ambos y permite seguir |
| El nidal herido | Falta nidal e inspección de evidencia | Maestro 9.8 | Obtener las pruebas por ambas ramas |
| El peso de la verdad | Falta entrega y guía temporal | Maestro 9.8 | Entrega al jefe y apertura de la tercera dorada |
| La piedad es tu mayor aliado | Falta dorada, ascenso y encuentro | Maestro 3.12 | Siete entregas, ascenso inicial sin Estribos |
| Serrabeak | Faltan encuentro, ficha y resolución del turno límite | Maestro 3.12 | Ciclos de tres turnos, retirar anclaje o vencer, premio único |
| Tableta y Estribos | Falta cierre. Doble salto ya habilitado en el prototipo | Maestro 3.12, decisión de migración y Bardo opcional pendiente | Dos desenlaces, testigos, retorno y continuación preparada |
| Combate y progresión | Guerrero N2/N3 presente. Sicario/Profeta usan sistema anterior | Progresión v16 y reglas aprobadas | Verificar fichas, EXP real y una sola recompensa de jefe |
| Arte y servicios | Caprinos urbanos existentes. Pendientes fauna cavernaria, remanente, Serrabeak, recetas y mercancías | Referencias locales y Maestro | Revisar con el creador los diseños y la economía que falten |

## Prueba manual del tramo nuevo

Desde la aventura habitual, tras abrir Riscabruna, atravesar Camino minero hacia el oeste. En Bordes clausurados buscar la cuerda caída. En Terrazas activas y rotas mirar al pie de los escalones y en Frente profundo acercarse a los anclajes expuestos. Usar E junto a cada desprendimiento. M identifica el punto de inspección del sector. Volver al este por los tres pasos. Las distancias entre recintos son técnicas y el desplazamiento se resuelve con el fundido de la aventura.

## Punto de reanudación

Las preguntas iniciales se refieren a cantidad de inspecciones, primeras tandas de encargos, prueba alternativa del remanente hostil y premios/diálogos provisionales. Registrar las respuestas antes de cablear sus dependencias. La geometría de Canteras es una primera composición editable con materiales locales. La prueba específica es `herramientas/prueba_canteras.gd`.
