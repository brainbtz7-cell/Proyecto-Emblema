# Kharzun · continuidad y siguiente tramo

> Actualización posterior: [plano para revisar y salida temporal autorizada a Salbruma](KHARZUN_CUEVA_Y_SALIDA_PROVISIONAL.md). La cueva sigue sin construir; la opción de pruebas se ofrece al volver a hablar con Antico después de aceptar su encargo. Las referencias inferiores al antiguo límite son antecedentes.

> Actualización: el bloque de [Antico](KHARZUN_ENCUENTRO_ANTICO.md) ya está implementado y probado sin ventanas en la copia aislada. El acceso a la cueva sigue pendiente; las entradas inferiores conservan el estado y alcance anteriores.

Revisión de código y documentación sobre `7a18174`, en la copia aislada. No se abrió una ventana, no se cargó el mundo 3D y no se modificaron escenas, mecánicas, guardados reales ni el juego habitual.

## Qué está implementado

| Recorrido | Comportamiento existente |
|---|---|
| Selección y nombre | Antes del sueño, sobre la cueva del menú. |
| Primer sueño | Seis llamados/respuestas, luego cinco paneles de despertar. Interacción manual. |
| Habitación | Despertar junto al lecho; salida E a Kharzun. |
| Forjador | Pide los dos materiales de práctica; mensaje adaptado al arma elegida. |
| Dos duelos | Orden obligatorio; hitos únicos, equipo de instrucción, sin EXP extra. |
| Regreso a la forja | Confirma el armamento y habilita el coliseo. |
| Coliseo | Motor actual, prueba individual sin acompañantes; reintento ante derrota. |
| Segunda visión | «No temas», composición propia, cancelación/reintento y cierre persistente. |
| Fin del bloque actual | Recupera el control en el coliseo; queda en `mision_antico`. Antico aún no aparece. |

La etiqueta visible de la presencia es «Voz en la cueva» hasta la explicación del Bardo. Los cambios recientes no adelantan su nombre al prólogo. El mobiliario y los NPC de instrucción siguen siendo adaptaciones provisionales.

## Próxima entrega propuesta

Se propone construir un bloque pequeño, sin extender todavía la cueva ni crear el desenlace completo:

1. Antico reconoce la Marca durante o después de la admisión. Mostrarlo como un hecho de la escena, sin revelar su acuerdo con El Marcado al protagonista.
2. Tras la segunda visión, el objetivo conduce a una conversación privada con Antico dentro de la Kharzun existente.
3. Antico afirma haber perdido contacto con una patrulla cerca de la cueva prohibida y envía solo al protagonista. El jugador todavía desconoce que la patrulla nunca fue allí.
4. El diálogo confirma un objetivo concreto y un punto de recuperación persistente. Recargar o repetir la conversación no concede recompensas ni duplica el avance.
5. El acceso a la cueva queda para una entrega posterior basada en un plano aprobado; no introducir un pasillo vacío o un destino inexistente como si ya fuera jugable.

Estos son requisitos y una propuesta de alcance, **no una misión ya implementada ni diálogos aprobados**. No se asignaron nuevas recompensas, cifras, enemigos, decisiones morales o diseño visual definitivo a Antico.

## Qué falta acordar antes de construir el arco completo

- Aspecto de Antico y composición del lugar del encuentro privado. Su cargo y motivación ya están definidos.
- Plano de la cueva prohibida y representación de El Marcado.
- Desarrollo del combate de derrota narrativa, manifestación de la Marca y salvación.
- Denuncia, persecución y traslado desde Kharzun al comienzo de Salbruma.
- La prueba de fe y su bonificación siguen abiertas en Misiones y Escenarios. No se inventa una recompensa ni se inserta una misión adicional en el bloque aprobado.

El nombre fuera de las viñetas y las once viñetas siguen la decisión posterior del creador, por encima de la ubicación antigua del nombre en el documento. El orden segunda visión → misión de Antico se toma del Maestro v66 §9.2; no se cambia para copiar el orden de una enumeración anterior.

## Comprobación nueva

`herramientas/prueba_progreso_kharzun.gd`: **18 controles aprobados sin ventanas**, con perfil temporal. Comprueba orden de fases, señales repetidas, recuperación JSON, datos inválidos sin restauración parcial y que el final no se repita. [Registro](arte_fuente/kharzun_revision_continuidad/progreso.log).

La prueba verifica la máquina de estados; no sustituye la revisión visual ni demuestra que Antico o el arco posterior existan. Las 44 verificaciones gráficas del pase anterior conservan su propio alcance.

## Overwolf: autorizado, pendiente de confirmación local

El creador autorizó desactivar las dos referencias ausentes y aclaró que desinstaló Overwolf. Windows exigió confirmación de administrador; como el creador no estaba en la computadora, no se completó esa confirmación y el proceso terminó sin aplicar cambios. Lectura posterior: ambos valores continúan en DWORD 0. No queda un proceso de reparación ni una confirmación abierta.

La autorización del creador ya existe; cuando vuelva solo queda la confirmación local de Windows y la verificación breve de Vulkan. No volver a pedir autorización por chat para esas mismas dos entradas. No desactivar otras capas ni modificar controladores.

## Fuentes

- `Proyecto_Emblema_Documento_Maestro_v66.docx.txt`, §§8.7 y 9.2, en `Codex/ConsultaDocumentacion/AuditoriaActual`.
- `Proyecto_Emblema_Misiones_y_Escenarios.docx.txt`, Origen Klaimyr.
- `mundo/kharzun/kharzun.gd`, `estado_bloque.gd`, `progreso_del_origen.gd` y `interfaz/narrativa/segunda_vision.gd`.
- [Correcciones recientes](CORRECCIONES_RECURSOS_Y_NOMBRE_VOZ_V4.md).
