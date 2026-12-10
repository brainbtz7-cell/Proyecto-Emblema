class_name Encargo
extends Resource
## Un encargo: qué se pide, cuánto y a quién hay que volver.
##
## Cada encargo es un archivo .tres de la carpeta encargos/ y se edita en el
## Inspector, sin tocar código.

## Identificador único, sin espacios. No se muestra al jugador.
@export var id: StringName
## Salbruma apunta al nivel 3. Al alcanzarlo, sus encargos pasan de 6 % a 1 %.
@export var nivel_objetivo_de_zona := 3
## Peso de EXP: permite ampliar una cadena sin duplicar su presupuesto de progresión.
@export_range(0,2,.05) var peso_experiencia := 1.0
## El avance representa objetos llevados y entregados, no derrotas ni pasos narrativos.
@export var mostrar_objetos_en_inventario := false
## Nombre con el que aparece en pantalla.
@export var titulo := ""
## Distingue en dorado las misiones de La Voz.
@export var de_la_voz := false
## Contacto previo a realizar el encargo; vacío permite aceptarlo desde el anuncio.
@export var contacto_previo := ""
## Detalle que aporta ese personaje antes de activar el objetivo.
@export_multiline var detalle_previo := ""
## La charla ya es un paso del objetivo, por lo que el anuncio se acepta directamente.
@export var contacto_es_parte_del_objetivo := false
## Presentar pruebas puede aceptar y cerrar en una sola conversación, sin otro menú.
@export var cierre_en_conversacion := false
## Las continuaciones se activan en su evento; el tablón solo las registra.
@export var inicio_en_evento := false
## Evita revelar descubrimientos narrativos antes del encuentro real.
@export var oculto_hasta_iniciar := false
## Lo que dice quien lo ofrece.
@export_multiline var oferta := ""
## Qué se está contando, por ejemplo "Lomos de Uscita".
@export var objetivo := ""
## Indicación opcional para encontrar el objetivo durante la exploración.
@export var indicacion := ""
## Clave de lo que hay que contar para cumplirlo: un objeto reunido o un
## enemigo vencido. El mundo avisa con Encargos.contar(clave).
@export var clave_de_conteo: StringName
## Cuántos hacen falta.
@export var cantidad := 1
## A quién hay que volver al cumplirlo, tal como se lee en pantalla.
@export var entregar_a := ""
## El tablón local recibe este pedido en nombre del solicitante.
@export var entrega_en_tablon := false
## Aviso opcional que aparece después de entregar el encargo.
@export var cierre := ""
## Objeto clave que se recibe al entregar, no al aceptar o cumplir el objetivo.
@export var recompensa_llave: Llave
## Piezas entregadas una sola vez al entregar el encargo; no se equipan automáticamente.
@export var recompensas_equipo: Array[PiezaArmadura] = []
## Una unidad por entrada. El inventario conserva el recibo aunque el objeto se use.
@export var recompensas_consumibles: Array[Consumible] = []
## Pago único al entregar. Cero conserva los encargos sin recompensa monetaria.
@export_range(0,100000,1) var recompensa_monedas := 0
## Identificadores de los encargos que se tienen que haber entregado.
@export var requisitos: Array[StringName] = []
## Encargo que debe contener un hito concreto; entregarlo también satisface el requisito histórico.
@export var encargo_del_hito: StringName
## Clave de un elemento ya contado, por ejemplo liberar a un cautivo.
@export var elemento_del_hito: StringName
## Cadena local que debe estar completamente entregada para ofrecer este encargo.
@export var cadena_previa: CadenaDeEncargos
## Indicaciones opcionales para cada paso, en orden de avance (la primera vale
## con avance 0). Si hay una para el avance actual, reemplaza a "indicacion".
@export var indicaciones_por_paso: PackedStringArray = []


## La indicación que corresponde a un avance dado.
func indicacion_para(avance: int) -> String:
	if avance >= 0 and avance < indicaciones_por_paso.size() and not indicaciones_por_paso[avance].is_empty():
		return indicaciones_por_paso[avance]
	return indicacion

func texto_de_entrega() -> String:
	if de_la_voz:
		return "Continuá el encuentro en la Cumbre de la Tableta." if id==&"la_voz_piedad" else "El llamado se resuelve al avanzar en la historia."
	return "Entregá el encargo en el tablón." if entrega_en_tablon else "Volvé con %s"%entregar_a

func texto_de_oferta() -> String:
	return oferta+("\n\n"+detalle_previo if not detalle_previo.is_empty() else "")
