# Maestro de Junco, leyendas y regreso a Albor

Implementado el 16/12/2026, tras las aclaraciones del creador. Completa el frente narrativo que había quedado pendiente en [Refuerzo y menú](REFUERZO_Y_MENU_20261216.md). No cambia la distribución urbana ni genera recursos externos.

## Cómo probarlo

Reiniciar el juego; **no hace falta Nueva partida**. Las fichas de enemigos, el menú de Tab y el autoguardado de 120 segundos del pase anterior se conservan.

- **Maestro de cacerías:** junto al tablón de Junco. Como Domador, hablar con él después de cada hito para recibir la cacería disponible. El ejemplar especial aparece al aceptar. La victoria conserva su recompensa de clase y nivel de uso; no requiere una segunda entrega ni añade EXP de misión.
- Hitos conservados: Uscita tras la primera entrega de Junco; Escarión tras la séptima de Junco; Krabchio tras la quinta de Albor; Desgarracarnes tras la quinta de Riscabruna. No requieren avistar la especie ni completar la cacería anterior. Los premios ya obtenidos en partidas anteriores siguen aprendidos.
- **Animales raros:** encargo adicional para cualquier clase, ofrecido tras las siete entregas de Junco. Aparece en el tablón y remite al Maestro. Se puede recibir directamente de él. No se añade a la cadena regional ni se exige para salir del pueblo.
- El Maestro cuenta que vio al Uscita azul de las leyendas y envía a cazarlo a la colina occidental de Bajíos, al norte del tramo de Llegada. Ejemplar único en `(-39, 18)`, con el modelo anómalo recibido y ficha N2/24 PV. Solamente aparece mientras el encargo está activo. Su derrota entrega la ficha Anómala habitual y completa el objetivo; no regala Vínculo ni sustituye al Uscita especial del Domador.
- **Volver y entregar al Maestro** habilita las apariciones Anómalas aleatorias existentes, al 0,25 % por nueva aparición de animal. El cierre relaciona el Uscita azul con las demás leyendas. No se convierten animales ya presentes; la siguiente reposición individual ya puede tirar esa chance. El primer ejemplar no reaparece después de vencerlo.
- **Veto de Albor:** tras la acusación/expulsión, las entradas oeste y de Praderas quedan cerradas. Hablar con el guardia mediante E muestra la amenaza solicitada. El bote desde el Cayo desembarca fuera del acceso si el veto está activo; así no permite eludirlo.
- En «Echa luz sobre tanta oscuridad», mostrar la nota al jefe de Junco hace que acompañe al protagonista. Regresar con él y hablar con el guardia permite pasar después de su diálogo. Dentro, siguen pendientes las **tres conversaciones con aldeanos** ante el portón del líder. El permiso del guardia no suma un paso ni sustituye un testimonio. La investigación entregada elimina el veto definitivamente.
- La salida de Albor nunca queda bloqueada por el veto. El paso a Praderas mantiene su requisito de siete entregas de Albor y su guardia propio.

## Guardado y compatibilidad

Asignaciones de cacerías en versión 5 del bloque de clase; recibos históricos completados siguen válidos aunque no hubiera asignación guardada. Una cacería pendiente antigua se recibe del Maestro, sin perder premios. Cazador conserva su propia progresión; el nuevo requisito de asignación se configura solo para Domador.

El bloque de Fauna Anómala guarda el desbloqueo en versión 2 sin cambiar el formato general de partida. Los archivos anteriores conservan fichas y colección; la introducción queda pendiente si nunca se entregó. Nueva partida restablece el bloqueo. Las tiradas forzadas de diagnóstico también respetan esa puerta: no habilitan contenido antes de la misión.

El permiso del guardia se guarda en `Albor/ControlDeIngreso`, creado antes de aplicar el guardado de escena. Para partidas antiguas con «Echa luz» ya entregada se permite entrar directamente; no se exige volver a conseguir un permiso inexistente entonces. Para partidas con la nota reconocida y testimonios pendientes, hablar con el guardia habilita el acceso.

## Parámetros y archivos

- `personajes/maestro_de_cacerias.gd`: ofertas de clase y de leyenda mediante el diálogo habitual.
- `mundo/salbruma/maestro_y_leyendas.gd`: posición relativa al tablón, colina, figura y ejemplar único. Se instala desde `salbruma.gd`, sin editar la escena grande.
- `encargos/animales_raros.tres`, `nucleo/combate/uscita_leyenda_prueba.tres`: textos, requisitos y cifras editables.
- `nucleo/cacerias_del_explorador.gd`, `kit_explorador.gd`, `kit_domador.gd`, `caceria_de_clase.gd`: asignación y avisos, conservando el controlador de desafíos existente.
- `nucleo/fauna_anomala.gd`: puerta y persistencia de las tiradas; probabilidad sin cambios.
- `mundo/albor/control_de_ingreso.gd`: guardias, textos, permiso, retorno desde Cayo. Se instala desde `albor.gd`.
- `mundo/bote_de_viaje.gd`: condición narrativa opcional de acceso; se reutilizan el viaje y el fundido, sin duplicarlos. Los viajes que no configuran esa condición conservan su disponibilidad.
- `encargos/puerto_albor_echa_luz.tres`: indicación explícita del guardia y los tres aldeanos.
- Cinco pruebas actualizadas/nuevas: hitos, Domador, órdenes, fichas/menú y `prueba_maestro_y_veto.gd`.

**Provisional:** el Maestro reutiliza el albatros aprobado del instructor; los guardias, el civil gris aprobado. No son diseños propios nuevos. Textos de enlace y ficha del Uscita de la leyenda son reemplazables. Su caza usa la recompensa Anómala existente; no se inventan monedas o un segundo premio de clase. Revisión artística en pantalla no realizada en este pase.

## Verificación

**231 comprobaciones aprobadas sin ventanas**, con perfil independiente: integración real 45; hitos y compatibilidad 43; Domador 32; órdenes 38; fichas/HUD/Tab 17; cifras y ritmo 7; autoguardado 14; cierre de ronda 35.

La integración carga Salbruma, verifica NPC/tablón/colina y modelo azul, libra una victoria en el combate habitual, entrega el encargo, comprueba las dos entradas y el bote, y guarda/carga la aventura para reconstruir asignación, permiso y desbloqueo. Verifica que los tres diálogos interiores permanezcan disponibles y que su conteo original siga siendo necesario. No automatiza la lectura visual de todas las viñetas ni declara revisada la campaña entera. La victoria de integración reduce a 1 PV al rival para validar el flujo, sin utilizarla como medición de balance.

Registros en `arte_fuente/maestro_y_veto_20261216`. Sin errores de script en las ejecuciones finales; permanece el aviso conocido de certificados de Windows. La primera ejecución de la herramienta se corrigió porque comprobaba como booleano un método de prueba sin retorno; no fue un fallo del flujo jugable. Sin abrir debugger, modificar la partida habitual o gastar créditos. Sin publicación remota.

## Albor: siguiente revisión

[Plano y presupuesto para revisar](PROPUESTA_ALBOR_Y_PASO_20261216.md): redistribución de plaza, servicios, patio, muelle y salida independiente a Praderas; biblioteca local primero y cuatro módulos opcionales en Meshy, estimados en 84 créditos. **No están generados ni aplicados.** Saldo consultado: 480 créditos. Revalidar costos y aprobar las láminas antes de consumirlos.
