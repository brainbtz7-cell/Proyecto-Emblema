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

func resumen() -> String:
	var numero := rondas if inmovilizado else mini(rondas+1,int(reglas.rondas_maximas))
	var texto := "Ronda %d/%d · %s"%[numero,int(reglas.rondas_maximas),"Respuesta al mecanismo" if inmovilizado else intencion()]
	if inmovilizado:texto+="\nMecanismo del guía · Próximo ataque: acierto garantizado, sin crítico automático"
	if puede_piedad():texto+="\nPodés retirar el anclaje en lugar de atacar"
	if obstaculo:texto+="\nUn obstáculo: despejar, usar magia a distancia o aprovechar el próximo anclaje"
	return texto
