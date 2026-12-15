# Armas Meshy integradas · 15/12/2026

Once diseños aprobados, generados una vez con **T3 Preview, triángulos y Meshy 7 PBR 2K**. Importe total comprobado: **231 créditos** (saldo 1091 → 860): 220 de generación/textura y 11 de tamaño. Sin remallados, rigging ni repeticiones pagadas. Los originales están intactos en `arte_fuente/armas_meshy_20261215/originales`; IDs y ajustes en esa misma carpeta. No se publicaron archivos ni cambios en GitHub.

`catalogo_meshy.tres` es el catálogo visual compartido por exploración, arena y retrato del inventario. Contiene lanza, tridente, mandoble, hacha, maza, vara, escudo, espada corta, daga, mango de látigo y cuerpo de arco. La daga sirve para ambos Pícaros; el escudo, para ambos Clérigos. No añade objetos al inventario ni cambia restricciones, estadísticas o clases: reemplaza la apariencia de las armas existentes. Las piezas temporales quedan como respaldo desactivable con `habilitado`.

Cada GLB está en metros, con eje longitudinal Y y origen en el centro del agarre dominante. El escudo presenta su frontal hacia −Z y conserva maneral/soportes físicos en el dorso. `SalidaMagica` permanece en la vara. El arco conserva cuerda y flecha animadas; dos anclajes del modelo fijan los extremos de la cuerda. El látigo conserva la correa articulada del juego.

Materiales originales con mapas PBR de 2048 × 2048, sin shaders externos. El catálogo limita metalicidad a 0,45 y rugosidad a un mínimo de 0,60 para conservar la lectura del acero sin reflejos de entorno. Ambos valores se editan en el catálogo. Los materiales adaptados se comparten entre instancias; las UV y texturas originales no se pintan ni reemplazan.

## Ajustar el montaje

`arte_fuente/armas_meshy_20261215/ajustes_montaje.json` define, por pieza: longitud en metros, distancia desde el extremo inferior hasta el agarre y si hay que invertir punta/pomo. Son tamaños técnicos provisionales. `herramientas/blender/preparar_armas_meshy.py` regenera los derivados desde los originales; admite `--solo=escudo,arco`. No requiere créditos. Tras regenerar se deben reimportar únicamente las piezas cambiadas en Godot. Medidas, triángulos, texturas y hashes comprobados en `medidas_y_procedencia.json`.

Los dedos, centros de palma y torsión de muñeca aprobados siguen vigentes. `PerfilAnimacionesMeshy` permite editar margen de suelo/cuerpo, radios de las envolventes, apertura máxima del recorrido y activación por arma pesada. Los cortes conservan sus clips e impacto único. Mandoble y hacha vuelven desde la pose visible; la separación del cuerpo puede trasladar o abrir el arco completo, manteniendo el mango rígido y ambas palmas acopladas. Escudo/daga secundaria se corrigen por separado. La figura ordena pose → protección → agarre, evitando que un segundo procesamiento del arma deshaga el ajuste.

## Verificación y límites

Pruebas ligeras con perfil temporal, sin cargar el mapa completo: catálogo activo, diez combinaciones, todos los agarres, marcha/carrera, nado, selección/retrato/arena, cortes y recuperación, acciones de las demás armas y anclajes del arco. Revisión gráfica autorizada del banco aislado. Registros y capturas en `Codex/Revisiones/ArmasLote_20261215`, fuera del repositorio. Persiste el aviso del anfitrión sobre certificados de Windows.

La protección es visual: envolventes del cuerpo animado y plano de apoyo a la altura de los pies. No constituye una colisión universal entre cada triángulo del arma, decorado y cualquier suelo irregular. No cambia las colisiones jugables ni promete resolver clips/modelos futuros. Las manos conservan el cierre colectivo existente; no se añadieron huesos de falanges.

Los once modelos contienen entre 3680 y 5780 triángulos, medidos después de adaptar sus ejes. Las dimensiones van de 0,32 m (mango) a 2,50 m (astas), como ajustes visuales editables. La aprobación de las láminas no se presenta como una aprobación posterior del resultado 3D: el creador puede revisarlos y pedir cambios de montaje desde estos mismos archivos, sin generar de nuevo.

Validación final: **399 controles aprobados** (70 de catálogo/acciones completas, 106 de protagonista/arena/inventario, 141 de presentación de clases, 61 de dedos y 21 de recorrido del hacha). Sin errores de script/materiales/UID observados en esos registros; queda el aviso del almacén de certificados de Windows. Importaciones limitadas a las once piezas en un proyecto aislado.

Cierre de revisión: banco gráfico autorizado terminado y cerrado. Inspeccionados modelos, agarres, escudo frontal, cuerda anclada, montaje del mango y remates pesados. Capturas finales de las piezas ajustadas en `Codex/Revisiones/ArmasLote_20261215/FinalValidado`; las demás combinaciones están en `Final`. El lanzador habitual `Jugar_Proyecto_Emblema.cmd` carga el catálogo al reiniciar, también con partidas existentes. Sin publicar ni modificar el perfil habitual.
