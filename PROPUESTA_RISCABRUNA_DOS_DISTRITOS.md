# Riscabruna · Dos distritos y catorce misiones

Propuesta de diseño 0.1 · 09/12/2026 · Para revisión del creador. No implementada. Se conserva el estilo gráfico actual; la muestra animé/cómic fue descartada para la aventura.

El creador solicita que Riscabruna sea la ciudad más grande de Salbruma, dividida en dos partes con siete encargos cada una; completar el séptimo abre la segunda. La trama debe desarrollarse entre trabajos cotidianos, incorporar una adaptación bíblica y ofrecer una decisión que afecte a un acompañante. Esta autorización sustituye para Riscabruna la regla anterior de siete encargos por ciudad. No cambia automáticamente los siete de Junco/Albor.

Los nombres nuevos, distribución, detalles de conflicto y acompañante de este documento son propuestas; no se incorporan al Maestro ni se presentan como canon aprobado. Los siete encargos existentes se conservan, intercalados con siete nuevos. No se reescribe el motivo del destierro del remanente, todavía pendiente en las fuentes.

## 1. Identidad y arquitectura

Base documental: ciudad caprina minera y comercial, próspera pero sobria; piedra escalonada, talleres, plazas de carga, lana, lino y cuero. La crisis afecta parcialmente al trabajo: no es una ciudad arrasada, una fortaleza militar ni un pueblo pesquero con tejados nuevos. Mantener los modelos caprinos y el acabado actual como base de revisión.

Propuesta arquitectónica: basamentos de piedra gris cálida, sillares en marcos y esquinas, madera oscura en galerías, cubiertas de laja/pizarra gris y textiles apagados en toldos. Las plantas se apoyan en terrazas con rampas y muros de contención. La riqueza se reconoce en obras durables, almacenes ordenados y buenos oficios. No se asumen emblemas religiosos, animales de tiro, nombres propios o costumbres caprinas todavía no definidos.

Tres fachadas reutilizables: vivienda de cantero, taller con portón de carga y edificio cívico con galería. Variantes de tamaño, chimenea, patio y alero evitan repetir una misma casa. Taberna y herrería conservan señales de servicio reconocibles de otros pueblos, pero con arquitectura local. Quien atienda dentro debe tener entrada transitable; viviendas sin contenido pueden permanecer cerradas de forma coherente.

Escala provisional: 24–30 edificios en total, de los cuales unos diez tienen interiores útiles. Más actividad y conexiones que en cada pueblo costero; la escala métrica se ajustará al comparar sus superficies jugables, sin duplicar distancias solo para parecer grande. Objetivo de recorrido: unos 25–40 segundos a pie por mitad, con atajos; servicios de una plaza a 5–12 segundos entre sí. Son metas de diseño, no dimensiones medidas o ya probadas.

## 2. Dos escenarios completos de ciudad

Las cuatro identidades documentales se agrupan de dos en dos. Cada mitad es continua internamente. Un único paso cubierto con recodo une ambas, con el fundido/puntos de entrada y retorno existentes, sin rótulos de destino entre etapas internas. Los edificios altos pueden sugerir la escala del otro distrito sin mostrar su recinto jugable.

### Primera mitad · Distrito de Carga y Oficios

Reúne Puerta de carga y Plaza de talleres. Entrada desde el Paso por el este; plaza de carga visible enseguida y calle principal que avanza al oeste hacia la plaza de oficios. El acceso de la Gruta permanece conectado a esta mitad y respeta el requisito de Albor.

- **Al este:** puerta comercial, puesto de control, almacenes y báscula. La carga ocupa patios laterales; la calle central queda libre. La primera misión se recibe en una mesa de crisis del jefe junto al registro de llegada.
- **En el centro-oeste:** plaza de talleres con taberna, herrería, mercader y tablón. Taberna al norte de la plaza, herrería al sur con patio ventilado, mercader al este y artesano al oeste. La fuente/cisterna funciona como referencia visual y punto de reunión.
- **En un lateral residencial:** casas de trabajadores, patio de lana/lino y pequeño puesto de cuidados. El barrio explica para quién se está resolviendo la crisis.
- **Al fondo occidental:** pasaje clausurado que sube al segundo distrito. Reparación visible del paso durante los encargos; no un guardia que exige un contador sin explicación.
- **Ruta exterior de servicio:** ramal perimetral desde la plaza de carga hasta Canteras, sin cruzar la segunda mitad. Es indispensable: las inspecciones, las garras y el refuerzo ya necesitan esa zona antes de la misión 7. Conservar retorno y entrada de Canteras accesibles desde aquí evita una dependencia circular.

El jefe atiende inicialmente en la mesa pública de emergencia, aunque su casa esté en el segundo distrito. Tras abrirlo, se traslada allí conservando identidad/progreso; el puesto inferior queda atendido por un encargado. No duplicar al jefe en dos lugares.

### Segunda mitad · Distrito de Canteros y Anclajes

Reúne Barrio de canteros y Camino minero. Se llega a una plaza alta de deliberación, no directamente a otra mina. La subida y las fachadas de mayor porte expresan una ciudad más grande, sin convertir el distrito en una residencia palaciega.

- **Plaza central:** casa/oficina del jefe y sala de reunión con galería accesible.
- **Al norte:** archivo de obra y contratos, junto al registro de turnos. Sus documentos están vinculados a las decisiones del arco, no son coleccionables de relleno.
- **Al sur:** viviendas de canteros y patio comunitario, con familias de obreros rescatados. La convivencia y las consecuencias se ven aquí.
- **Al oeste:** patio de anclajes y antiguo camino minero. Conecta con la misma red de Canteras mediante un acceso secundario que se vuelve atajo, sin sustituir el ramal inferior necesario al inicio.
- **En una terraza lateral:** casa/taller del posible acompañante y un mirador hacia la cordillera. La mesa de planos anticipa la preparación del ascenso sin habilitar la cumbre prematuramente.

Un circuito corto enlaza plaza, archivo, barrio y patio de anclajes; una rampa lateral ofrece un segundo regreso. Las escaleras decorativas no son la única ruta: el protagonista debe circular sin saltos obligatorios y con espacio para cola, cámara y acompañantes.

```mermaid
flowchart LR
  Paso[Paso de los Vientos] --> Carga
  Gruta[Gruta: acceso ya aprobado] --> Carga
  subgraph A[PRIMERA MITAD · Carga y Oficios]
    Carga[Puerta, almacenes y mesa de crisis] <--> Plaza[Plaza de talleres]
    Plaza <--> Servicios[Taberna, herrería y mercado]
    Plaza <--> Vecinos[Viviendas, textiles y cuidados]
  end
  Carga <--> Servicio[Ramal exterior de servicio]
  Servicio <--> Canteras[Canteras → Galerías → Nidal]
  Plaza <-->|Tras entregar misión 7| PasoInterno[Pasaje cubierto]
  subgraph B[SEGUNDA MITAD · Canteros y Anclajes]
    Alta[Plaza alta y jefe] <--> Archivo[Archivo de obra]
    Alta <--> Barrio[Canteros y familias]
    Barrio <--> Anclajes[Patio de anclajes]
    Alta <--> Anclajes
  end
  PasoInterno <--> Alta
  Anclajes <-->|Atajo posterior| Canteras
```

Es un esquema funcional: no fija coordenadas geográficas ni distancias cartográficas. El recorrido regional aprobado hacia la cumbre sigue saliendo al oeste, girando al sur y continuando al este. El desbloqueo urbano no concede la capacidad del jefe para el último ascenso.

## 3. Trama propuesta · «El peso de una ciudad»

La riqueza de Riscabruna se sostiene sobre un trabajo organizado y exigente. Tras los derrumbes, la explicación cómoda culpa al remanente desterrado. El rescate descubre que ambos grupos sufrieron el ataque y que la expansión minera invadió el nidal. Se conserva la causa ya aprobada: un anclaje hirió a Serrabeak.

La ampliación añade la vida cotidiana de la emergencia: suministros, herramientas, turnos, familias y una contabilidad que traslada el coste de la paralización a quienes menos pueden pagarlo. El jefe acepta su responsabilidad al final, como ya estaba establecido; el jugador decide qué reparación exige antes de reanudar el trabajo. No se introduce un saboteador nuevo que borre la responsabilidad minera ni una explicación definitiva del antiguo destierro.

Inspiración principal: **Nehemías 2–6**, especialmente el capítulo 5. La reconstrucción convive con tensiones dentro de la propia comunidad; atender sus daños y abusos importa tanto como restaurar la infraestructura. La adaptación usa ese conflicto moral, sin copiar personajes bíblicos, versículos o una reconstrucción literal de murallas. Las reparaciones aquí son caminos, anclajes y relaciones. Fuentes: [Nehemías 2](https://www.biblegateway.com/passage/?search=Nehem%C3%ADas%202&version=RVR1960) y [Nehemías 5](https://www.biblegateway.com/passage/?search=Nehem%C3%ADas%205&version=RVR1960).

El detalle de cobros/contratos es nuevo y queda sujeto a revisión. No constituye una acusación documental previa contra la raza caprina.

## 4. Catorce encargos

«Existente» conserva el encargo y su identidad actual. Los siete nuevos son propuestas. Cantidades de los originales aprobadas: tres derrumbes, cinco garras, siete minerales y tres obreros. No duplicar premios por renumerar.

| Nº | Encargo | Tipo y dador | Objetivo y función | Desbloqueo |
| --- | --- | --- | --- | --- |
| 1 | **Anúnciate ante el mandamás** | Existente · Jefe en mesa de crisis | Inspeccionar los tres derrumbes de Canteras. Presenta los daños y el trato con el jefe. | Siete entregas de Albor |
| 2 | **Lo que falta en los almacenes** | Nuevo · Encargado de carga | Comparar tres registros de necesidades con las existencias de cuidados, taller y almacén. Presenta vecinos y al aprendiz; elegir recorridos, no buscar objetos aleatorios. | Entregar 1 |
| 3 | **Cazadores cazados** | Existente · Vecina | Conseguir cinco garras de Desgarracarnes. Combate exterior con objetivo ya establecido; no matar animales dentro de la ciudad. | Entregar 1 |
| 4 | **Reforzando las minas** | Existente · Jefe/herrero | Obtener siete minerales de Krabchio del Cayo y entregarlos para fabricar refuerzos. Mantener la procedencia costera. | Entregar 1 |
| 5 | **Pan para el relevo** | Nuevo · Tabernera | Preparar y repartir raciones a los turnos de guardia y al puesto de cuidados, usando los suministros del encargo. Actividad civil corta, sin coste obligatorio para el jugador. | Entregar 2 |
| 6 | **Manos que sostienen** | Nuevo · Artesano | Examinar tres trabajos del patio de oficios y escoger qué necesita cuero, lino o lana según las indicaciones del artesano. Preparar protecciones de trabajo con esos suministros; no presupone un sistema de crafteo nuevo ni consume equipo personal. | Entregar 2 |
| 7 | **Volver a unir la ciudad** | Nuevo · Jefe y maestro de obra | Con inspección, refuerzos y suministros listos, asegurar el pasaje urbano y entregar el parte de reapertura. Cambia visiblemente el paso y abre la segunda mitad. | Entregar 2, 3, 4, 5 y 6 |
| 8 | **Ecos bajo la roca** | Existente · Jefe, ahora en plaza alta | Auxiliar a los tres obreros de Galerías Sin Luz. La apertura urbana permite organizar el rescate; no se olvida a los atrapados por hacer turismo. | Entregar 7 |
| 9 | **De vuelta a casa** | Nuevo · Puesto de cuidados/familias | Completar la recepción de los rescatados con un recorrido breve por cuidados y familias. Reutiliza el estado del rescate; no exige otra escolta larga ni inventa tres víctimas nuevas. | Entregar 8 |
| 10 | **Los olvidados de la veta** | Existente · Remanente | Escuchar, auxiliar y no atacar, o mantener la rama hostil. Conserva Pacificador/comercio y el bloqueo permanente si se ataca. | Entregar 8; disponible en paralelo a 9 |
| 11 | **Lo que cuesta la piedra** | Nuevo · Aprendiz del taller/archivo | Contrastar contratos y testimonios: quién asumirá herramientas, raciones y salarios durante el cierre. El aprendiz expresa su postura antes de la decisión final. No sustituye los indicios físicos del nidal. | Entregar 9 y 10 |
| 12 | **El nidal herido** | Existente · Investigación minera | Reconocer anclaje roto, expansión de excavación y rastro de plumas/sujeciones. Confirma la responsabilidad de la ciudad antes de la cumbre. | Entregar 10 y 11 |
| 13 | **El taller sigue abierto** | Nuevo · Artesano/mercader | Seguir las marcas de una carga por las rampas del barrio hasta recuperar una caja de herramientas extraviada y devolverla al taller. Abre un atajo residencial mientras el jefe reúne a los responsables para oír el informe; exploración urbana sin otro combate ni recolección de fauna. | Entregar 12 |
| 14 | **El peso de la verdad** | Existente, ampliado · Jefe y reunión ciudadana | Presentar las pruebas, detener represalias y decidir la reparación. Ambas ramas cierran la crisis y preparan al jefe como guía; una puede habilitar al nuevo acompañante. | Entregar 8–13 |

No se hacen las catorce en una fila de recados: tras 1 quedan 2/3/4 abiertas; tras 2 se suman 5/6. Se puede planificar una salida de caza y el viaje al Cayo, con actividades urbanas al regresar. En la segunda mitad 9/10 pueden coexistir. Los números ordenan la presentación, no obligan a una linealidad innecesaria.

Las esperas son narrativas por hitos: el herrero prepara los refuerzos mientras se completan 5/6 y el jefe reúne a la gente durante 13. Nunca hay que dejar el juego abierto, dormir días o esperar un cronómetro. Si ya se hicieron las tareas paralelas, la siguiente conversación está lista inmediatamente al cumplir los otros requisitos.

## 5. Decisión y acompañante

**Propuesta de personaje:** aprendiz caprino de un taller de anclajes, con nombre, género y diseño propio pendientes. Introducido en 2 como trabajador competente, visible ayudando en 5/6, implicado con las familias en 9 y con voz propia en 11. Así el reclutamiento no aparece como una recompensa desconocida al final. Se puede partir de un diseño caprino aprobado para la primera maqueta, sin afirmar que ya existe su lámina definitiva.

No sustituye al Bardo ni al jefe. El jefe conserva su compañía temporal necesaria para la cumbre en todas las ramas; perder un acompañante opcional nunca bloquea la Tableta.

Decisión en 14, con consecuencias expresadas en diálogo antes de confirmar:

- **Reparar antes de reabrir:** destinar parte de los recursos a atender familias, revisar cobros y corregir las condiciones de seguridad antes de recuperar el ritmo de extracción. Si además se resolvió pacíficamente el encuentro con el remanente, el aprendiz pide unirse: reconoce una forma de actuar que quiere acompañar. Se habilita como acompañante disponible, no se reemplaza al Bardo sin consultar.
- **Reabrir ahora y diferir la reparación:** priorizar la provisión y los salarios inmediatos de la ciudad, aceptando el compromiso de revisar daños después. El aprendiz se queda organizando ayuda local y no se incorpora durante este acto. Puede haber una recompensa material inmediata mayor, pero sus objetos/cifras no se fijan en esta propuesta.

No hay una opción de negar la evidencia y culpar otra vez al remanente: eso contradiría el cierre establecido. Ambas reconocen el daño y detienen represalias; difieren en la prioridad de la reparación. La compañía opcional no debe reducir el caso a elegir un botón moral sin coste: la reapertura rápida responde a necesidades reales, y reparar primero consume recursos de la recuperación.

En 10 el aprendiz y el diario deben advertir que atacar al remanente rompe su confianza; en 14 el diálogo informa con claridad si puede sumarse o por qué no. No usar un requisito secreto de reputación. La paz concede Pacificador/comercio por su regla propia, independientemente de la decisión urbana posterior. La reparación no devuelve el comercio perdido al atacar.

Kit, bono, límite de acompañantes simultáneos y persistencia entre actos quedan para una definición posterior. Esta propuesta desbloquea la relación/personaje: no inventa otra unidad con turnos o una estadística racial. El Bardo sigue reclutable con sus condiciones existentes.

## 6. Practicidad y cambios visibles

- Dos mitades de siete misiones, siete antiguas más siete nuevas; las doradas regionales no se cuentan como encargos locales.
- Al entregar 7 se abre exclusivamente la segunda mitad. Ningún objetivo de 1–7 está detrás de ese paso. Canteras y el regreso al Cayo están disponibles antes.
- El pasaje desbloqueado es bidireccional y permanente. La primera mitad conserva servicios; no hay que recorrer toda la segunda para curarse o volver a la costa.
- Un tablón por distrito indica ofertas por personaje; no regala todas al entrar. El diario distingue encargo listo, esperando otro hito y ubicación aún inaccesible.
- Tras 7 se retiran vallas de obra del pasaje. Tras 8/9 reaparecen obreros y familias reunidas. Tras 14 cambian el patio y los diálogos según la prioridad elegida; cambios de utilería/estado, no dos ciudades completas duplicadas.
- No ampliar mediante patios vacíos o edificios clonados. Colocar uno o dos desvíos cortos por distrito con un punto de interés; el número y contenido de cofres se definirán con las recompensas.
- Los interiores solo requieren transición cuando lo pida su implementación; dentro de cada mitad no hay cuatro cargas artificiales por los antiguos barrios. La decisión de dividir solo en dos sustituye la organización provisional de cuatro escenarios urbanos.

## 7. Incorporación futura y compatibilidad

Esta entrega es de diseño. Se propone conservar las siete claves actuales de misión y las recompensas ya aprobadas; añadir siete identidades nuevas y separar progreso por mitades. No editar los documentos fuente originales. Los diálogos/nombres de los encargos nuevos, las nuevas recompensas y los detalles del acompañante necesitan revisión antes de llevarse al juego.

La migración de partidas existentes debe diseñarse antes de cambiar requisitos: conservar entregas, pruebas, títulos y ramas hostiles/pacíficas; no revocar un acceso ya obtenido ni cobrar de nuevo un premio. Una partida avanzada podrá reconocer la apertura urbana como antecedente compatible y ofrecer los encargos nuevos sin obligar a rescatar de nuevo a los obreros. No se implementa aquí un algoritmo de migración ni se marca progreso personal.

Fuentes locales consultadas: Maestro v66, 3.11–3.13 y 9.3; Misiones y Escenarios edición 3, Riscabruna; Guía de Escenarios, Riscabruna; RISCABRUNA_Y_BARDO.md, ENCARGOS_RISCABRUNA.md y los siete recursos actuales. La solicitud del 09/12 prevalece para dos mitades, catorce encargos y estilo actual; la historia nueva sigue siendo una propuesta para conversar.
