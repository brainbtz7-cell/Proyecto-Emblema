# Clases restantes · revisión del 13/12/2026

**Avance posterior vigente:** el creador aprobó e indicó implementar Cazador; ya integrado en selector/aventura, con arco, Acecho/En la mira y cuatro premios de cacería. Ocho variantes y 280 controles ligeros aprobados. Recorrido completo, revisión visual y balance masivo pendientes de permiso. Guía CAZADOR_Y_CACERIAS.md. Siguiente diseño: Mago → Bombardero, después Ilusionista. Las propuestas de Cazador conservadas abajo son antecedentes ya resueltos.

**Avance previo:** aprobados e implementados los abanicos Duelista N2–4 y Contrarréplica conjunta con Parry; implementado Guerrero N4 documentado con Buey separado de activas. 435 controles ligeros aprobados, sin cargar aventura ni iniciar gráficos. Guías [DUELISTA_JUGABLE.md](DUELISTA_JUGABLE.md) y [GUERRERO_NIVEL_4.md](GUERRERO_NIVEL_4.md). Cazador se abordó en la entrega superior; Mago continúa siguiente. Mejoras adicionales de insignias, balance estadístico de elecciones nuevas y pruebas pesadas requieren diseño o permiso según corresponda.

**Ampliación previa aprobada:** Domador incorpora los tres especiales y órdenes de Impacto, Ceguera y Desgarro; mejora N4 de Rastreado. Veneno espera una especie futura, por decisión del creador. Ver estado de verificación y valores en [DOMADOR_Y_CACERIAS.md](DOMADOR_Y_CACERIAS.md).

Fuentes: Documento Maestro v66, 9.10–9.11, y Progresión y Clases v16, secciones 1–14, de los archivos entregados por el creador. Sus reglas se contrastaron con el juego y las decisiones posteriores de esta conversación. No se modifican esos documentos. El crecimiento se completa primero hasta N4; no se necesita diseñar N5–10 para probar Salbruma.

## Qué existe y qué falta

| Clase / variante | En el juego | Pendiente de diseño o implementación |
| --- | --- | --- |
| Guerrero / Especialista y Bárbaro | Insignias, Escorpión/Buey, técnicas N2/N4 y pasivas N3; estilos, armas y guardado | Validación de balance de las nuevas alternativas y mejoras de insignia sin cifras definidas. N5+ abierto. |
| Clérigo / Muro y Asedio | N1–4, selección, equipo, animaciones, persistencia y motor compartido | Balance de elecciones defensivas, futuros enemigos/estados y N5+. |
| Pícaro / Asesino | Kit N1–4 posterior al documento, aprobado por el creador e integrado | N5+ y arte final. No hay que volver a inventar su insignia. |
| Pícaro / Duelista | Parry, Lecturas, Guardias, cuatro alternativas N2, dos pasivas N3 y cuatro alternativas N4; Contrarréplica condicional | Balance estadístico, prueba de aventura con permiso y mejoras adicionales de Parry sin diseño. N5+ abierto. |
| Explorador / Domador | Núcleo, cuatro cacerías, tres órdenes y mejora N4 implementados | Verificación física de los nuevos puntos con permiso; especie/modelo del compañero, Veneno y cacerías futuras. |
| Explorador / Cazador | Arco, Acecho/En la mira, Pulso y tres flechas, cuatro cacerías, selección y guardado integrados | Prueba física/gráfica y balance con permiso; mejoras futuras/N5+ sin definir. |
| Mago / Bombardero e Ilusionista | Arcana, Salud y reglas generales documentadas | Armas concretas, ambas insignias, núcleos y abanicos N2–4. No existen kits aprobados que puedan trasladarse directamente. |

El selector actual ofrece cuatro clases y ocho variantes con la integración del Cazador. Se distingue contenido implementado de dirección futura. Las excepciones aprobadas por el creador prevalecen: posturas del Guerrero separadas de activas, aura automática de Asedio, Camuflaje sin gastar la principal y clase fija durante la partida.

## Camino recomendado y motivos

1. **Domador: primer ciclo completo.** Es la variante ausente con menos diseño por resolver: látigo → Marca de Rastreo → avistar Uscita → vencer a un ejemplar especial → Vínculo de Persecución → Acoso en la misma acción. Probar primero la ausencia de respuesta y luego su desbloqueo; guardado, derrota/retorno y HUD. No necesita decidir todavía las órdenes de cuatro especies.
2. **Duelista hasta N4 y tramo documentado del Guerrero: implementados el 13/12.** Contrarréplica fue confirmada por el creador, junto con su abanico. Guerrero conserva posturas globales y sus tres alternativas activas por estilo en N4. Verificación ligera cerrada; revisión jugando, balance nuevo y mejoras de insignia continúan pendientes.
3. **Cazador: implementado el 13/12.** Insignia y cuatro premios aprobados; comparte avistamientos/recibos/gestor con Domador, con premios por variante. Un especial por especie, sin habilidades regaladas por subir de nivel. Pruebas completas y balance aún pendientes de permiso.
4. **Bombardero.** Primera variante del Mago: puede reutilizar daño a distancia, Arcana, enfriamientos, Concentración e interrupciones ya presentes. Debe funcionar en el combate de un protagonista contra un rival; no necesita introducir mana ni inventar un sistema de áreas con varios objetivos.
5. **Ilusionista.** Una vez validado el Mago: engaños y defensa táctica dentro de la acción existente. Conviene definir qué hace ante jefes y enemigos inmunes antes de construir duplicados visuales. Una ilusión no implica otra unidad con vida o turnos propios.

Cada variante nueva debe incorporarse a Nueva partida únicamente cuando tenga arma visible, acciones/ayudas, guardado, retorno y un primer tramo honesto de progreso. Las partidas existentes conservan su clase; no se convierten para probar novedades. Las pruebas no abrirán el depurador ni leerán la partida personal.

## Propuestas para cerrar el diseño pendiente

Las propuestas de Mago siguen para discutir; no son reglas aprobadas ni habilidades implementadas. Duelista y Cazador se registran como decisiones ya resueltas:

- **Duelista:** propuesta ya aprobada e implementada, documentada en DUELISTA_JUGABLE.md. No volver a pedir ese diseño ni tratar sus elecciones como inexistentes.
- **Cazador:** propuesta ya aprobada e implementada; Acecho/En la mira, Pulso y tres técnicas según CAZADOR_Y_CACERIAS.md. No volver a tratar ese núcleo o sus cuatro premios como abiertos.
- **Bombardero:** ofensiva mágica inmediata con enfriamientos; potencia frente a vulnerabilidad a interrupciones. Falta decidir si su insignia es una descarga directa o una carga que también haga daño al prepararse, para no introducir un turno vacío obligatorio contra fauna.
- **Ilusionista:** desviar un ataque y aprovechar el error rival para un remate mágico; controles de corta duración y sin cadenas de turnos perdidos. Falta fijar el beneficio que conserva contra jefes inmunes al estado.

No se asignan nombres definitivos, cifras de objetos, afinidades elementales, compañeros nuevos ni recompensas de misión por inferencia. La identidad y los efectos se revisan con el creador; las magnitudes técnicas se calibran después y quedan editables.

## Criterio compartido de balance

Mantener el acordado: comunes del mismo nivel hasta cinco turnos y de nivel inferior entre uno y tres, como pauta probabilística compatible con fallar dados. Uscita conserva más de 79 % de acierto base. Los jefes usan su mecánica; Serrabeak conserva piedad en la cuarta inmovilización y su límite. No se cambia su vida según la clase para acomodar resultados.

Comparar las variantes con el mismo equipo, nivel, rivales y semillas. Separar núcleo previo a recompensa y núcleo mejorado. Medir también tres duelos consecutivos sin curación externa; la mascota no debe crear una segunda principal, aplicar dos veces el ajuste de nivel ni duplicar EXP, premios o bajas.

## Decisiones de la primera incorporación y ampliación

El creador confirmó compañero provisional sin especie y efecto de Acoso; cacerías descubiertas en el Diario, simultáneas con encargos locales y sin EXP adicional. La especie y sus diseños siguen sin fijarse; la primera recompensa documentada es Vínculo de Persecución, no otra criatura ni un segundo premio material.

La corrección posterior del creador reemplaza las siete bajas históricas por **un solo ejemplar especial por especie**, con lugar fijo, rasgo distintivo y atributos levemente superiores. Uscita enseña Vínculo; la ampliación posterior confirmó e implementó los premios de Escarión, Krabchio y Desgarracarnes. Su verificación física sigue pendiente de permiso. Veneno y la especie/modelo del compañero permanecen abiertos.
