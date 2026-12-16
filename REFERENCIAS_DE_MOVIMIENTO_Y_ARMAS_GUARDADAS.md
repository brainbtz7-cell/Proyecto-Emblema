# Manos libres y referencias para movimiento · 15/12/2026

## Presentación provisional incorporada

Por indicación del creador se prioriza revisar al protagonista con su armadura y sin armas en las manos. En exploración y en el retrato de equipo se ocultan arma, escudo y accesorios asociados. No se dibujan fundas ni soportes improvisados. La elección equipada, sus estadísticas, inventario, habilidades y restricciones de estilo permanecen intactos. En combate la arena reconstruye su arma independiente como antes; su agarre todavía necesita revisión visual específica, no se declara resuelto.

`Jugador.mostrar_arma_en_exploracion` permite volver a la presentación anterior desde el Inspector. `ArmaDelGuerrero.en_manos` controla la presencia visual y si participa en el agarre. Cuando está guardada, `FiguraPortavozMeshy` la excluye del cálculo de brazos y abre las manos, de modo que se usan reposo/marcha del cuerpo y no una pose de arma invisible. El arma histórica de la figura sigue oculta. No requiere partida nueva ni cambia el formato de guardado.

Prueba acotada sin ventanas: `herramientas/prueba_armas_guardadas.gd`, **37 controles aprobados**. Compara rotaciones de hombros, antebrazos y manos con una figura sin arma, en reposo y marcha para diez combinaciones; comprueba restauración visual, manos abiertas, configuración intacta y reconstrucción independiente en arena. Sin errores de script observados en el registro final; aviso conocido de certificados de Windows. No se abrió debugger ni se hicieron capturas o importaciones para esta tarea. La comparación numérica no sustituye una revisión artística.

## Referencias consultadas

- [Anatomía funcional de la articulación radiocarpiana, NCBI/StatPearls](https://www.ncbi.nlm.nih.gov/sites/books/NBK539744/?report=reader): distingue flexión/extensión y desviaciones de muñeca de la pronación/supinación del antebrazo. No corresponde orientar la palma como si la muñeca fuese una rótula libre.
- [Biomechanics of pronation and supination of the forearm, PubMed](https://pubmed.ncbi.nlm.nih.gov/11280154/): giro longitudinal del antebrazo para orientar la mano.
- [Animation Mentor: Body Mechanics Breakdown](https://www.animationmentor.com/blog/animation-tips-tricks-what-makes-or-breaks-a-good-body-mechanics-shot/): secuencia de fuerzas y relación entre torso, hombro, brazo y mano; analizar video de referencia y los movimientos intermedios.

Son referencias humanas para evaluar credibilidad de una criatura humanoide. No fijan por sí mismas rangos exactos del Klaimyr ni un límite universal para cada eje de este rig. Los valores futuros deben quedar editables; no copiar un grado anatómico directamente a un eje local sin comprobar el enlace del modelo.

## Patrón para las próximas revisiones

1. Separar pose de enlace T de pose de descanso. La T sirve para vincular piel/huesos; no se corrigen sus hombros permanentemente para resolver una pose de juego.
2. Revisar el cuerpo sin objetos primero: hombros relajados, flexión leve del codo en reposo, balanceo de marcha y respuesta del torso, manos sin rotación de agarre forzada.
3. Con objeto, definir una empuñadura alcanzable y orientar el conjunto desde torso/hombro, luego codo/antebrazo y finalmente muñeca. El codo flexiona en un plano coherente; no invierte su lado al interpolar.
4. Mantener la palma razonablemente alineada con el antebrazo al transmitir fuerza. Distinguir giro longitudinal de flexión y desviación lateral. Repartir torsión con el antebrazo; no concentrarla en la muñeca para conservar a toda costa la posición del mango.
5. Respetar longitud de segmentos. Si una empuñadura exige estirar demasiado o torcer la mano, recolocar arma y objetivos o cambiar la animación. Un contacto matemáticamente preciso con el mango no prueba una articulación natural.
6. Revisar primero reposo, luego caminar/girar/frenar, y por último preparación, impacto y recuperación. Comparar frente, perfil y espalda, también a velocidad normal; las poses intermedias importan tanto como los extremos.
7. Para dos manos, usar un mismo mango rígido y ajustar el cuerpo a una separación viable. Para una mano/escudo, evitar que la muñeca absorba toda la orientación del objeto. Mantener agarre, apoyo en suelo y separación del torso sin giros repentinos.

Cuando lleguen nuevos clips de descanso, conservar los originales, identificar rig/pose de enlace y probar su retarget primero sin equipo. El reposo generado actual es provisional. Los agarres anteriores siguen disponibles en combate; futuras fundas, desenfundado y correcciones anatómicas completas no se simulan en esta entrega.
