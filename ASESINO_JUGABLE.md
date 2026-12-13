# Pícaro Asesino jugable · 08/12/2026

**Temporización vigente · 13/12/2026:** Sangrado/Veneno se ejecutan después de ambas acciones y consumen duración por cierres de ronda, por Iniciativa del causante. Una baja cancela pendientes; ya no dañan al inicio del afectado. Camuflaje y las principales conservan sus costes. Sustituye el momento histórico descrito debajo; guía [CIERRE_DE_RONDA_Y_PASIVOS.md](CIERRE_DE_RONDA_Y_PASIVOS.md).

Kit N1–4 aprobado por el creador tras revisar PROPUESTA_ASESINO_N1_A_N4.md, revisión 0.2. La corrección explícita es que Camuflaje no cueste una principal ni un turno de espera. Los números son de ensayo, editables; los documentos fuente originales permanecen intactos.

## Cómo probar

Abrir el acceso habitual Jugar_Proyecto_Emblema.cmd y elegir Nueva partida → Pícaro → Asesino. Reemplazar una partida requiere la confirmación habitual. Para conservar separada la partida personal, usar Probar_Picaro_Asesino.cmd en la carpeta Emblema: preselecciona Asesino y usa Codex/PerfilesPrueba/PicaroAsesino. Continuar restaura la clase, equipo, elecciones y vida.

El inicio actual es N2, con 24 PV y dos dagas. En I → Habilidades elegir una técnica N2; en N3 una pasiva; en N4 una técnica adicional y +1 atributo. No se permite cambiar de clase ni se inventa un instructor para alternar variantes de Pícaro. Salud documental: 16 iniciales y +8 por nivel. No tiene Lecturas, Guardias de Duelista o Posturas de Guerrero.

## Turno y habilidades

Camuflaje es la insignia permanente: preparación gratuita, CD3, una preparación opcional por turno. No ataca automáticamente ni cambia de fase. Después se elige básico o técnica, que consume la única principal de ese turno. Ventaja y +0,5 B al ataque actual; desde N2, Ataque +1; desde N4, +0,75 B. Se consume al intentar, incluso al fallar; cubrirse descarta la parte ofensiva. La protección defensiva da Ventaja al próximo intento enemigo, hasta el siguiente turno propio. Se consume aunque el rival falle o consiga crítico. No se apila consigo misma ni con Paso de Humo.

B es un único daño básico: dado del arma más su fijo y modificador de Agilidad, antes del ajuste compartido por nivel. Los bonus se suman sobre ese mismo B. El par de dagas puede animarse en secuencia, pero hace una tirada y un impacto mecánico. Un 20 maximiza el dado, sin volver a multiplicar el total.

| Hito | Elección | Efecto de ensayo | CD |
| --- | --- | --- | --- |
| N2 | Filo Envenenado | 1 B y Veneno al acertar | 2 |
| N2 | Corte Arterial | 1,25 B y Sangrado al acertar | 2 |
| N2 | Polvo Cegador | 0,75 B y Ceguera al acertar | 2 |
| N2 | Puñalada Oportuna | 1 B; +0,5 B si hay Camuflaje o Veneno/Sangrado/Ceguera previos, una vez | 3 |
| N3 | Heridas Profundas | Camuflaje acertado aplica Sangrado; el Sangrado propio causa 2 PV por activación | Pasiva |
| N3 | Paciencia Letal | Camuflaje añade +0,25 B al daño directo | Pasiva |
| N4 | Doble Incisión | 1,5 B y Sangrado; con Camuflaje también Veneno | 3 |
| N4 | Eviscerar | 1,5 B; +0,5 B si ya hay Veneno o Sangrado, una vez | 3 |
| N4 | Humo Asfixiante | 0,75 B, Veneno y Ceguera al acertar | 3 |
| N4 | Paso de Humo | 1 B; incluso al fallar da protección hasta el siguiente turno, sin renovar Camuflaje | 3 |

CD2 usado en T1 vuelve en T4; CD3 vuelve en T5. Las ocho técnicas ejecutan directamente su ataque. Filo en T1 seguido de Camuflaje + Eviscerar en T2 ocupa dos principales en total. Eviscerar con estado previo, Camuflaje N4 y Paciencia suma 3 B.

Veneno causa 2 PV al inicio de tres activaciones rivales. Sangrado causa 1 PV durante dos, o 2 con Heridas Profundas. Renovar reemplaza duración/intensidad, sin pilas; ambos estados coexisten. Los ticks no reciben Camuflaje, crítico o multiplicador por nivel. Ceguera da Desventaja al próximo intento de ataque: no aturde ni se consume al cubrirse/cargar. Los perfiles pueden declarar inmunidades explícitas; no se agregaron inmunidades por defecto a los jefes. Los estados temporales no se guardan y se limpian en cada encuentro. La limpieza existente de Asedio reconoce Veneno/Ceguera y sigue retirando un solo estado.

HUD: nombre real, descripción, porcentaje calculado con la tirada efectiva, CD, daño en B y aviso de Camuflaje preparado/protección. Camuflaje no muestra un porcentaje ficticio de ataque. Victoria por Veneno usa el retorno automático y premio único existentes.

## Valores y medición

Configuración en nucleo/combate/kit_asesino_prueba.tres y kit_asesino.gd: precisión +4, un d6 y fijo +7 para el par; atributos F10/Ag13/Arc7/Res7/Elo8 (45 puntos). Son valores provisionales, tomando como referencia el arma de ensayo del Duelista. Salud 16/+8 y escudo 0 explícitos. Factores, CD, estados, mejoras y pasivas están exportados. No se modifica la economía, botín o equipamiento de otras clases.

herramientas/medir_ritmo_asesino.gd registra 44.000 duelos reproducibles: 44 configuraciones N2–4, cinco especies actuales y 200 semillas por caso. Resultado en herramientas/resultados/ritmo_asesino_2026_12_08.json. Se activa Camuflaje cuando está listo; prioridad técnica N4, N2 y básico. Inicio con vida completa, protección inicial, sin Bardo o curativos. No mide desgaste de expedición ni una política exclusivamente defensiva/básica.

Los 12 casos de igual nivel cumplen cinco acciones propias en el 100 % de esta muestra; media máxima 1,51, percentil 90 máximo 3. Los 208 casos contra inferiores cumplen tres en el 100 %, con media/percentil 90 de 1. No hubo derrotas. Esto muestra una descarga muy fuerte con los perfiles actuales y sigue siendo balance provisional; no garantiza resultados futuros o elimina rachas posibles. No hay victoria forzada por turnos. Los perfiles comunes actuales son N1/N2: no valida enemigos nuevos del mismo nivel que un personaje N3/N4. Jefes excluidos; conservan sus mecánicas. Piso de Uscita y ajuste transversal por nivel compartidos con las demás clases.

## Verificación y límites

Pruebas automáticas sin ventana, editor visible o depurador. 50 verificaciones del kit y 18 de integración: menú normal, habilidades, dos dagas, guardado aislado, Camuflaje y ataque en el mismo turno, ticks/renovación, inmunidades, regreso automático, EXP y enemigo retirado una vez. Regresiones sin fallos: seis selecciones/guardado 90, agarres/Portavoz 137, Uscita 57, ritmo 32, Duelista 34 e integración 17, Asedio 36 e integración 21, Muro 64, motor v2 36, kit Guerrero 36, pasivas 40 e interfaz 25. Movimiento/agua/reaparición y encargo histórico completos; importación/menú de ambos lanzadores sin ERROR/WARNING con configuración real de Windows. El aviso del almacén de certificados emitido por algunos ensayos restringidos no aparece en esos lanzadores. Las pruebas no cargan ni sobrescriben la partida personal. No se afirma aprobación visual de la animación a partir de ensayos headless.

El pase reutiliza selección, progresión, inventario, persistencia, motor v2 y gestos de armas cortas. Sin cambios de anatomía/materiales de personajes, escenas grandes o project.godot; sin assets externos. Sicario/Profeta usan el combate actual desde el 09/12; sus fichas y revisión están en ASEDIO_Y_RITMO.md. Restan N5+, respec/economía, técnicas pendientes del Duelista y resto de clases. El Acto 1 no se declara terminado. QA-03, aviso conocido de ObjectDB al cerrar algunos ensayos, sigue pendiente.
