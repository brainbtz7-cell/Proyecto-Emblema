# Propuesta de apertura: el primer llamado

Estado actualizado: el creador aprobó e indicó implementar la primera visión y el nombre, dejando Kharzun para el siguiente paso. Ese alcance ya se realizó; [guía y pruebas](PRIMERA_VISION_LA_VOZ_20261218.md). El resto de este documento conserva la propuesta y sus fuentes como antecedente, sin declarar implementado el prólogo completo.

## Fuentes y precedencia

Documento Maestro v66, §§2.1, 2.5, 8.7 y 9.2, consultado en `C:/Users/Emi/Desktop/Emblema/Codex/ConsultaDocumentacion/AuditoriaActual/Proyecto_Emblema_Documento_Maestro_v66.docx.txt`.

Narrativa y Sistemas Narrativos de agosto de 2026 aportan agencia, confianza y consecuencias; su orden antiguo de acceso a la cueva queda expresamente reemplazado por Maestro v66 §9.2. No hay que pedir al creador resolver de nuevo esa diferencia ya resuelta en la fuente vigente.

Puesta en escena aprobada de este proyecto: `MENU_CUEVA_LA_VOZ.md` y `PRESENCIA_DE_LA_VOZ.md`.

## Lo definido

La Voz es creadora, orienta y dice la verdad sin explicarla por completo. Su propósito incluye restaurar la verdad y conducir al Portavoz. No es el antagonista. Su naturaleza no se revela de entrada. La aceptación del llamado, las decisiones y las oportunidades de vínculo importan; no corresponde presentar la obediencia como una opción automática de «bien» frente a «mal».

El inicio Klaimyr tiene una primera visión donde aparece la cueva y se elige el nombre, confección del armamento, prueba de combate sin ayudas y una segunda visión con el mensaje «no temer». Luego Antico, consejero de Nazarak en Kharzun, inventa una patrulla desaparecida y conduce al protagonista a la cueva prohibida: un antiguo punto de comunicación convertido en trampa por El Marcado. Encuentro, derrota, salvación por la Marca, traslado a la posada, persecución y huida preceden a Bajíos. No mostrar estas revelaciones al jugador en la primera visión.

El prólogo es específico del origen Klaimyr; no debe copiarse sin cambios a las otras razas. La selección de clase determina el arma y no debe imponer lanza a las otras clases.

## Lo implementado hoy

El menú desaparece en 1,5 segundos; después el entorno funde a negro en 1,8 segundos y permanece negro al menos 0,4 segundos. Existe la señal `pantalla_en_negro` para anexar la apertura. Actualmente, tras ese punto, se carga directamente la aventura de Salbruma. No hay todavía prólogo de Kharzun ni elección narrativa del nombre en este flujo. Continuar no debe volver a ejecutar la introducción.

La cueva del menú ya dispone de imagen, contorno, luz irregular lenta, tres planos de roca, núcleo marfil, reflejos fríos y resonancia discreta reutilizable. Esa imagen no representa un cuerpo de La Voz ni sustituye la Tableta.

## Puesta en escena propuesta

Una escena breve de aproximadamente 50–75 segundos de presentación, más el tiempo que el jugador necesite para leer y elegir el nombre. Texto avanzable y opción de omitir lo ya visto; jamás avanzar una respuesta antes de que pueda leerse. Sin HUD de aventura durante la visión, sin logotipo y sin música triunfal permanente.

1. **Negro y espera, 2–3 s.** Después del fundido completo dejamos silencio. Entra la resonancia conocida a volumen tenue. No hay golpe sonoro ni voz de terror.
2. **Reconocimiento, 8–12 s.** La cueva emerge muy lentamente del negro; el primer pulso revela el interior y después las paredes próximas. El protagonista no aparece caminando dentro: es una visión. Se conserva la ausencia de suelo y superficie visible. No añadir ojos, rostro o figura divina.
3. **Primer contacto.** Una intervención corta, con palabras separadas por pausas y fondo de lectura discreto. Líneas tentativas, no citas bíblicas ni diálogos ya aprobados: La Voz: «Escucha». Protagonista: «¿Quién está ahí?». La Voz: «Te he llamado». La fuerza debe estar en el silencio, la luz y la respuesta del personaje, sin explicar la cosmología.
4. **Nombre.** Aparece un único campo «Tu nombre», integrado al diálogo. El protagonista responde con su nombre tras confirmarlo. La Voz no necesita preguntar algo que desconoce: es el jugador quien decide cómo presentarse. Nombre validado y guardado una sola vez en la futura implementación, sin tocar partidas existentes. No vincular todavía esta entrada a la aparición de la Marca: su momento y puesta en escena necesitan revisión.
5. **Invitación y corte, 8–12 s.** Propuesta de cierre: La Voz: «Hay algo que debes ver». Un último pulso descubre un poco más de túnel, sin mostrar el contenido final. El sonido se retira y la visión vuelve al negro. La intensidad expresa poder y misterio; la formulación expresa una invitación.
6. **Regreso al mundo.** Apertura en Kharzun para comenzar la preparación del arma y la primera prueba. La segunda visión conserva el «no temer» donde ya fue definido. No usar un despertar en Bajíos para dar por hecho que el prólogo completo ocurrió fuera de cámara.

No elegir todavía una respuesta irreversible de confianza ni prometer consecuencias de un botón hasta definirlas. Si se desean preguntas opcionales («¿Dónde estoy?»), sus respuestas deben revisarse y no revelar la trampa, El Marcado, El Imitador o el futuro de la Tableta.

## Viñetas y sonido

Para La Voz, una viñeta de cueva/roca iluminada sin retrato. Para el protagonista, un plano de su rostro aprobado cuando el modelo definitivo lo permita. Se pueden comenzar con texto sobre la ilustración sin fabricar una nueva cara. Tipografía actual, alto contraste local y máximo dos líneas por intervención; la oscuridad del mundo no debe impedir leer.

Sonido y subtítulos independientes: no hace falta grabación para probar el ritmo. Mantener la resonancia existente y evitar sonido continuo de agua o respiración que implique que el personaje está físicamente buceando. La entrada de cada frase puede coincidir con un crecimiento lento de luz; nunca parpadear por cada letra. El texto completo queda disponible hasta que el jugador avance.

## Próximo paso recomendado y límites

Revisar primero el guion de esa primera visión. Después construir una escena reutilizable de visión con nombre, avance/omisión y retorno definidos, usando la identidad audiovisual existente. Probarla separada antes de enlazarla a Nueva partida. La señal actual permite anexarla sin rehacer el menú.

Kharzun, Antico, confección del arma y prueba de combate son otro bloque: requieren su diseño y producción. Si se quiere seguir entrando directamente a Salbruma durante ese trabajo, mantener un acceso de prueba claramente diferenciado. No llamar a esa ruta «inicio narrativo completo».

Quedan por aprobar las palabras exactas, si habrá preguntas opcionales y el momento visual de la Marca. Ningún diálogo tentativo de esta propuesta se incorporó al juego ni se consolidó como canon.
