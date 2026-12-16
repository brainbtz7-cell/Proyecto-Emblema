# Domador, tamaño de cacerías y autoguardado

Cambios pedidos por el creador, conectados a la aventura y al motor de combate habituales. Reiniciar y continuar la partida aplica los ajustes; no hace falta Nueva partida. No se reemplaza ningún modelo 3D por las nuevas ilustraciones.

## Rastreo y básico

- Marca de Rastreo asegura el impacto, incluso con uno natural. Hace el 50 % del daño del látigo, marca dos turnos propios y no provoca Acoso. El pronóstico muestra 100 % salvo bloqueo contextual del encuentro, que impide usar ataques. Las inmunidades explícitas a Rastreado se conservan.
- Mientras queda Rastreado, el botón está bloqueado. Al expirar vuelve inmediatamente, sin otro enfriamiento. Se elimina la ampliación anterior a tres turnos en N4: la regla solicitada ahora es dos turnos.
- Tras desbloquear Vínculo mediante la cacería del Uscita, el básico acertado golpea con el látigo, renueva Rastreado por dos turnos y activa un Acoso, todo dentro de una principal. Un básico fallado no renueva ni provoca respuesta. Antes de ese hito, el básico sigue siendo solo del personaje, por confirmación expresa del creador.
- Acoso mantiene el 50 % del daño efectivo del látigo, sin otra tirada ni doble ajuste por nivel. Las órdenes siguen requiriendo Vínculo y Rastreado, con sus estados, enfriamientos e inmunidades. Se conserva el máximo de un aturdimiento por pelea. No se responde contra un rival ya muerto; la victoria se emite una vez.

Los tooltips del básico, habilidad, pasiva, selección de clase y menú de compañeros describen la regla actual. Las acciones y animaciones existentes del presentador reproducen ambos impactos en orden. La respuesta del compañero es daño directo de la acción, no un pasivo del cierre.

## Ajuste provisional de cifras

| Dato editable | Antes | Ahora |
|---|---:|---:|
| Daño fijo del látigo | +4 | +3 |
| Factor de Rastreo | 1,00 | 0,50 |
| Duración de Rastreado | 2; 3 en N4 | 2 en todos los niveles |
| Nivel del asaltante común | 1 | 2 |
| Salud del asaltante | 16 | 18 |
| Daño fijo del asaltante | +0 | +1 |
| Salud del Capitán | 22 | 24 |

Se alinean también Salud de respaldo y nivel hostil del asaltante. Reconocimiento, sigilo y encuentros únicos conservan sus condiciones de aparición. No se añade un multiplicador global a todas las clases. La ficha común estaba en N1: un Domador N2 recibía daño ×2 por combatir un enemigo inferior, además de un posible crítico. Ahora ese encuentro N2 contra N2 usa ×1,25. El máximo controlado del látigo de este ejemplo es 13, más 7 de Acoso tras Vínculo; no equivale a una promesa de daño fijo para cada personaje, equipo o estado.

[Kit y porcentajes](nucleo/combate/kit_domador.gd), [asaltante](nucleo/combate/asaltante_prueba.tres), [Capitán](nucleo/combate/capitan_klaimyr_prueba.tres). Las cifras de equilibrio son provisionales y editables.

Muestra breve de doce semillas por caso, usando recursos reales y un plan de Rastreo seguido de básicos: N2 contra asaltante N2, doce victorias, mediana 3 turnos y percentil 90 de 4; una pelea llegó a 6. N3 contra el mismo asaltante N2: doce victorias, mediana y percentil 90 de 2. Son 24 duelos de motor, no una campaña completa ni garantía de máximo absoluto ante fallos de dados. [Datos](arte_fuente/ajustes_domador_cacerias_20261216/balance.json).

## Tamaño

Los cuatro ejemplares especiales de cacería —Uscita, Escarión, Krabchio y Desgarracarnes— aumentan un **30 % lineal respecto de su tamaño actual**. Se amplían figura, colisión e interacción; el indicador se coloca después de aplicar el tamaño. La copia del modelo en arena conserva el aumento sin duplicarlo. La velocidad física de paseo no cambia; la cadencia recibe la velocidad local ajustada al tamaño para acompañar pasos mayores. `factor_tamano_caceria` queda exportado en [CriaturaDePrueba](fauna/criatura_de_prueba.gd).

La fauna común y las apariciones Anómalas ordinarias no reciben el aumento: no son los ejemplares únicos de cacería de clase. Sirve también para el Cazador, que comparte esos desafíos. Modelos, clips y materiales no se alteran.

## Autoguardado

[Guardado](nucleo/guardado.gd) reúne los cambios y guarda cada **120 segundos de partida**, con intervalo exportado. Encargos, equipo, EXP y cambios de progresión ya no escriben un archivo por cada señal. También guarda la posición/estado al cumplirse el período aunque no llegue una señal nueva.

Guardar manualmente, cerrar la ventana o suspender la aplicación conserva la escritura inmediata de seguridad. Un guardado correcto reinicia el reloj; cargar y comenzar una partida también. El menú inicial no acumula tiempo. Los archivos bloqueados por carga inválida conservan su protección. Ante un fallo de disco, el próximo intento automático espera otro intervalo en vez de repetirse cada cuadro. Se conserva el formato, escritura temporal, reemplazo y copia de respaldo existentes.

## Verificación y límites

**178 controles aprobados sin ventanas**, con perfil aislado: 32 Domador, 38 órdenes, 14 reloj/persistencia, 17 tamaño/copia/cadencia física, 35 hitos y continuidad, 35 cierre de ronda y 7 cifras/ritmo. [Registros finales](arte_fuente/ajustes_domador_cacerias_20261216/). Las pruebas históricas de Domador se actualizaron al desbloqueo por hitos vigente; el banco de hitos comprueba que no se salten encargos.

No hubo revisión visual ni recorrido completo nuevo de la aventura en este pase. Se adaptaron las expectativas de otras herramientas de campaña, pero no se declaran ejecutadas. Los registros finales no muestran errores de script ni avisos de recursos al cerrar estas pruebas; persiste el aviso de certificados de Windows. Esto no resuelve por sí mismo los antecedentes de liberación de recursos de las cargas completas del mundo. No se tocó la partida habitual ni se abrió un debugger. Sin Meshy/créditos ni publicación remota.
