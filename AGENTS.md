# Reglas para agentes de IA (Codex, Claude y otros)

Este proyecto es **Proyecto Emblema**, un RPG en Godot 4.7. Lo trabajan dos
personas con ayuda de varias IA a la vez. Estas reglas valen para todas.

## Restricción expresa del creador · 12/12/2026

- Las verificaciones automáticas deben ejecutarse exclusivamente con `--headless`, sin ventanas.
- No abrir juego, editor, depurador ni otra instancia gráfica durante el trabajo. Esto incluye capturas o pruebas fuera de pantalla: tampoco están permitidas.
- Antes de necesitar una ejecución gráfica, pedir permiso y esperar su respuesta. Una aprobación expresa puede habilitarla; no inferir una excepción por necesitar capturas o revisar un modelo.
- El creador ejecuta otros procesos en vivo. Antes de iniciar simulaciones numerosas, importaciones costosas u otras verificaciones pesadas, pedir permiso también: `--headless` por sí solo no evita la interferencia de CPU/GPU.
- Usar perfiles temporales para no leer ni modificar la partida habitual.

## Antes de empezar

1. Leer `TRASPASO.md` (estado, arquitectura, trampas conocidas) y `LEEME.md`.
2. El diseño vive en el Documento Maestro, fuera del repositorio:
   `/Users/brianbenitez/Downloads/Proyecto_Emblema_Documento_Maestro.docx`
   (se lee con `textutil -convert txt -stdout <ruta>`). Si no está en esta
   máquina, pedírselo a la persona.

## Reglas del canon (obligatorias)

- No completar huecos del diseño por inferencia: lo "pendiente" sigue pendiente.
- Lo que se cree sin respaldo del documento es un **marcador de posición** y se
  anota en "Qué es provisional" del `LEEME.md`.
- Ante una contradicción del documento, frenar y preguntarle a la persona.
- No modificar el Documento Maestro salvo pedido expreso.
- El protagonista no muestra piernas ni cola (decisión pendiente del equipo).

## Trabajo en paralelo con Git

- Cada IA trabaja en **su propia carpeta y su propia rama**:
  - `JUEGO EMI` (rama `main`): Codex y la versión unida.
  - `JUEGO EMI-claude` (rama `claude`): Claude.
- No editar archivos de la carpeta de otra IA.
- Antes de empezar una tarea, traer lo último de `main`
  (`git merge main` desde la rama propia).
- Una tarea = un commit (o pocos) con mensaje claro en español.
- **Evitar tocar a la vez** los archivos que se mezclan mal:
  `project.godot`, `mundo/terreno_de_prueba.tscn` y cualquier `.tscn` grande.
  Si una tarea los necesita, avisarlo en el mensaje del commit.
- No subir a GitHub ni unir ramas sin que la persona lo pida.
- Antes de unir, cada una hace commit de su trabajo.

## Estilo de código

- Todo en español: nodos, scripts, variables, señales y comentarios. Sin
  acentos ni ñ en los identificadores; sí en comentarios y textos.
- GDScript con tipos (`:=` o anotaciones). Comentarios `##` en lo exportado.
- Valores ajustables con `@export` para que se editen en el Inspector.

## Verificar antes de dar algo por terminado

    G=/Applications/Godot.app/Contents/MacOS/Godot
    "$G" --headless --path . --import 2>&1 | grep -c -E "ERROR|WARNING"   # debe dar 0
    "$G" --headless --path . -s herramientas/captura.gd -- <carpeta_salida> prueba   # movimiento, sin capturas
    "$G" --headless --path . -s herramientas/captura.gd -- <carpeta_salida> encargo  # encargos, sin capturas

Los modos y lo que imprime cada uno están en `TRASPASO.md`.

## Versión jugable protegida · 17/12/2026

- El creador necesita ejecutar el juego mientras se trabaja. No editar código en curso en la carpeta que usa su acceso directo.
- Preparar cambios en una copia de trabajo aislada. Comprobar el arranque y los contratos afectados antes de trasladar una revisión completa.
- Usar `herramientas/verificar_revision.ps1` con perfil temporal: el código de salida de Godot no basta. Rechazar errores de scripts, errores del motor y comprobaciones fallidas. Solo se admite el aviso conocido del almacén de certificados raíz de Windows.
- No considerar aprobado un comprobador que terminó por `--quit-after` sin su marcador final.
- Conservar un commit estable identificable antes de actualizar la carpeta jugable; no publicar cambios parciales ni iniciar importaciones globales en su lanzador habitual.
- Mantener la autorización previa para abrir ventanas o realizar pruebas pesadas. La copia aislada no implica permiso para interferir con otros procesos.
