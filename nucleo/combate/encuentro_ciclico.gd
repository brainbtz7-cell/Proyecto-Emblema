class_name EncuentroCiclico
extends RefCounted
## Estado por combate; el motor común sigue resolviendo dados, clases, daño y victoria.
var reglas: Dictionary
var rondas := 0
var inmovilizaciones := 0
var inmovilizado := false
var obstaculo := false
var resolucion := ""

func _init(configuracion: Dictionary) -> void:
	reglas=configuracion.duplicate(true)

func accion_siguiente() -> int:
	return rondas%int(reglas.periodo)+1

func intencion() -> String:
	if accion_siguiente()==int(reglas.periodo):return "Carga potente · No interrumpible"
	if accion_siguiente()==int(reglas.periodo)-1:return "Preparar carga · No interrumpible"
	return "Hostigamiento a distancia"

func no_interrumpible() -> bool:
	return accion_siguiente()>=int(reglas.periodo)-1

func puede_piedad() -> bool:
	return inmovilizado and inmovilizaciones in reglas.oportunidades_de_piedad

func obstruye(magico: bool) -> bool:
	return obstaculo and not inmovilizado and not (magico and reglas.magia_ignora_obstaculo)

func despues_rival() -> void:
	rondas+=1
	if rondas%int(reglas.periodo)==0:
		inmovilizaciones+=1
		inmovilizado=true

func consumir_impacto() -> void:
	inmovilizado=false
	# Nunca se acumulan obstáculos, aunque el anterior se haya ignorado.
	obstaculo=true

func resumen(nombre := "El rival") -> String:
	var numero := rondas if inmovilizado else mini(rondas+1,int(reglas.rondas_maximas))
	var aviso := intencion()
	if inmovilizado:
		aviso = "Inmovilizado · Próximo ataque certero"
		if puede_piedad():
			aviso = "Inmovilizado · Podés retirar el anclaje"
	elif accion_siguiente() == int(reglas.periodo) - 1:
		aviso = "%s se prepara para cargar" % nombre
	elif accion_siguiente() == int(reglas.periodo):
		aviso = "Carga inminente · Podés defender"
	var texto := "Ronda %d/%d\n%s" % [numero, int(reglas.rondas_maximas), aviso]
	if obstaculo and not inmovilizado:
		texto += "\nObstáculo en tu camino"
	return texto
