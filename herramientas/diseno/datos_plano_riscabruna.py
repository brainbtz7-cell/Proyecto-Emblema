"""Fuente editable del plano de propuesta. No forma parte del juego."""
from pathlib import Path
import json
from math import hypot

RAIZ = Path(__file__).resolve().parents[2]
SALIDA = RAIZ / 'arte_diseno' / 'riscabruna'

def edificio(id, nombre, x, z, ancho, fondo, puerta, interior=False, nota=''):
    return dict(id=id, nombre=nombre, rect=[x,z,ancho,fondo], puerta=puerta, interior=interior, nota=nota)

edificios = [
 edificio('A01','Almacén de carga',99,-40,20,15,'S',True,'Recepción de suministros; misión 2.'),
 edificio('A02','Registro y mesa del jefe',78,-37,16,13,'S',False,'Galería pública de emergencia. Jefe aquí hasta abrir B.'),
 edificio('A03','Taberna y descanso',29,-42,22,16,'S',True,'Cura y relevos. Misión 5.'),
 edificio('A04','Puesto de cuidados',10,-30,14,13,'S',True,'Atención a rescatados y familias. Misión 9.'),
 edificio('A05','Mercader',71,14,17,14,'N',True,'Tienda local; economía por definir.'),
 edificio('A06','Herrería',35,19,22,15,'N',True,'Patio de forja al sur, separado del paso principal.'),
 edificio('A07','Artesano y textiles',10,20,18,15,'N',True,'Cuero, lana y lino. Misiones 6 y 13.'),
 edificio('A08','Depósito de lana y lino',57,-46,14,11,'S',False,'Suministros accesibles desde el patio de trabajo.'),
 edificio('A09','Vivienda de trabajadores',10,39,12,9,'S'),
 edificio('A10','Vivienda de trabajadores',27,39,12,9,'S'),
 edificio('A11','Vivienda de trabajadores',44,39,12,9,'S'),
 edificio('A12','Casa del almacenero',100,32,12,12,'O'),
 edificio('A13','Cobertizo de herramientas',118,20,12,11,'N'),
 edificio('A14','Puesto de llegada',124,-27,8,10,'S'),
 edificio('B01','Casa y oficina del jefe',-100,-55,22,16,'S',True,'Destino del jefe tras M7; cierre de M14.'),
 edificio('B02','Archivo de obra',-59,-51,19,16,'S',True,'Contratos y pruebas sociales de M11.'),
 edificio('B03','Galería de reunión',-125,-36,20,14,'E',False,'Pórtico abierto hacia la plaza; reunión pública.'),
 edificio('B04','Taller del constructor',-29,-32,15,15,'S',True,'Planos y personaje central del arco de Nehemías.'),
 edificio('B05','Taller de anclajes',-128,7,22,17,'N',False,'Actividad en patio abierto; preparación y ayuda del rescate.'),
 edificio('B06','Casa de familias rescatadas',-80,16,16,14,'N',True,'Reencuentros de M9 y estado posterior de la ciudad.'),
 edificio('B07','Vivienda de canteros',-121,30,12,10,'N'),
 edificio('B08','Vivienda de canteros',-103,30,12,10,'N'),
 edificio('B09','Vivienda de canteros',-43,26,12,12,'N'),
 edificio('B10','Vivienda de canteros',-24,26,12,12,'N'),
 edificio('B11','Almacén de piedra',-104,5,17,13,'N'),
 edificio('B12','Cooperativa de oficios',-58,7,18,12,'N'),
 edificio('B13','Casa del encargado',-73,-59,11,11,'S'),
 edificio('B14','Cobertizo de herramientas',-56,26,10,12,'N',False,'Rastro de carga de M13 hacia el atajo residencial.'),
]

def calle(id,tipo,ancho,puntos): return dict(id=id,tipo=tipo,ancho=ancho,puntos=puntos)
calles = [
 calle('A_principal','principal',8,[[6,0],[146,0]]),
 calle('A_circuito','secundaria',4,[[19,0],[19,14],[63,14],[63,52],[94,52],[94,0]]),
 calle('A_residencial','secundaria',3,[[16,52],[63,52]]),
 calle('A_entrada_almacen','acceso',3,[[109,-25],[109,0]]),
 calle('A_registro','acceso',3,[[86,-24],[86,0]]),
 calle('A_taberna','acceso',3,[[40,-26],[40,0]]),
 calle('A_cuidados','acceso',3,[[17,-17],[17,0]]),
 calle('A_mercader','acceso',3,[[79.5,14],[79.5,0]]),
 calle('A_herreria','acceso',3,[[46,19],[46,14]]),
 calle('A_artesano','acceso',3,[[19,20],[19,14]]),
 calle('A_lana','acceso',3,[[64,-35],[64,0]]),
 calle('A_casas','acceso',3,[[16,48],[16,52]]),
 calle('A_casas2','acceso',3,[[33,48],[33,52]]),
 calle('A_casas3','acceso',3,[[50,48],[50,52]]),
 calle('A_almacenero','acceso',3,[[100,38],[94,38]]),
 calle('A_herramientas','acceso',3,[[124,20],[124,0]]),
 calle('A_puesto','acceso',3,[[128,-17],[128,0]]),
 calle('B_principal','principal',8,[[-145,-10],[-6,-10]]),
 calle('B_circuito','secundaria',4,[[-99,-10],[-99,-30],[-35,-30],[-35,-10]]),
 calle('B_barrio_oeste','secundaria',3,[[-117,-10],[-117,0],[-83,0],[-83,27]]),
 calle('B_barrio_este','secundaria',3,[[-28,-10],[-28,22],[-58,22]]),
 calle('B_atras','secundaria',3,[[-115,27],[-83,27]]),
 calle('B_senda_este','secundaria',3,[[-51,22],[-18,22]]),
 calle('B_jefe','acceso',3,[[-89,-39],[-89,-10]]),
 calle('B_archivo','acceso',3,[[-49.5,-35],[-49.5,-10]]),
 calle('B_portico','acceso',3,[[-105,-29],[-89,-29]]),
 calle('B_constructor','acceso',3,[[-21.5,-17],[-21.5,-10]]),
 calle('B_anclajes','acceso',3,[[-117,7],[-117,0]]),
 calle('B_familias','acceso',3,[[-72,16],[-72,-10]]),
 calle('B_casa7','acceso',3,[[-115,30],[-115,27]]),
 calle('B_casa8','acceso',3,[[-97,30],[-97,27]]),
 calle('B_casa9','acceso',3,[[-37,26],[-37,22]]),
 calle('B_casa10','acceso',3,[[-18,26],[-18,22]]),
 calle('B_piedra','acceso',3,[[-95.5,5],[-95.5,0]]),
 calle('B_cooperativa','acceso',3,[[-49,7],[-49,-10]]),
 calle('B_encargado','acceso',3,[[-67.5,-48],[-67.5,-10]]),
 calle('B_cobertizo','acceso',3,[[-51,26],[-51,22]]),
 calle('ramal_cantera','servicio',6,[[63,14],[63,58]]),
 calle('enlace_cantera','enlace',1,[[63,58],[-147,58],[-157,-10],[-173,-10]]),
 calle('B_atajo_cantera','enlace',1,[[-145,-10],[-157,-10]]),
 calle('pasaje_M7','pasaje',4.5,[[6,0],[4,0],[4,28],[-4,28],[-4,-10],[-6,-10]]),
 calle('gruta','exterior',4,[[129,0],[143,0],[143,35],[157,46]]),
]

plazas = [dict(nombre='Plaza de carga',rect=[95,-12,28,24]),dict(nombre='Plaza de oficios',rect=[29,-17,35,30]),dict(nombre='Plaza alta',rect=[-101,-31,38,37]),dict(nombre='Patio de anclajes',rect=[-134,-1,30,29])]
hitos = [
 dict(id='V1',p=[28,-10],nombre='Encuentro con el constructor',detalle='La Voz / llegada. Mesa de planos móvil.'),
 dict(id='V2',p=[48,7],nombre='Convocatoria de los oficios',detalle='M6–7: el constructor reúne y dirige a la cuadrilla.'),
 dict(id='V3',p=[-81,-25],nombre='Reunión pública',detalle='M11 y M14: respaldo al compañero y verdad de la ciudad.'),
]
datos = dict(version='0.1',fecha='2026-12-09',estado='Plano propuesto; no implementado',unidad='metros locales orientativos; enlaces exteriores fuera de escala',cotas={'A':0,'B':6},edificios=edificios,calles=calles,plazas=plazas,hitos=hitos,accesos_cantera={'A':{'p':[63,58],'requisito':'desde misión 1'},'B':{'p':[-145,-10],'requisito':'entregar misión 7; también bloquea el retorno desde Canteras a B'}},nota_enlaces='Los trazos enlace representan viajes con la transición existente, no calles físicas ni tramos nuevos de exploración.')

# Comprueba recorridos y separación antes de dibujar; las puertas pueden tocar su propio muro.
def solapan(a,b):
    x,z,w,h=a;u,v,p,q=b
    return min(x+w,u+p)>max(x,u)+.01 and min(z+h,v+q)>max(z,v)+.01

fallos=[]
for i,a in enumerate(edificios):
    for b in edificios[i+1:]:
        if solapan(a['rect'],b['rect']):fallos.append(f"Edificios superpuestos: {a['id']}/{b['id']}")
for c in calles:
    if c['tipo']=='enlace':continue
    for (x,z),(u,v) in zip(c['puntos'],c['puntos'][1:]):
        if x!=u and z!=v:continue
        r=c['ancho']/2
        caja=[min(x,u)-r,min(z,v)-r,abs(x-u)+2*r,abs(z-v)+2*r]
        for b in edificios:
            # La caperuza final del trazo entra en el umbral; el recorrido debe quedar fuera.
            bx,bz,bw,bh=b['rect']
            nucleo=[bx+.1,bz+.1,bw-.2,bh-.2]
            if c['tipo']!='acceso' and solapan(caja,nucleo):fallos.append(f"Calle atraviesa edificio: {c['id']}/{b['id']}")

pasaje=next(c for c in calles if c['id']=='pasaje_M7')
longitud=sum(hypot(u-x,v-z) for (x,z),(u,v) in zip(pasaje['puntos'],pasaje['puntos'][1:]))
datos['revision']=dict(edificios=len(edificios),interiores=sum(bool(b['interior']) for b in edificios),pasaje_m=longitud,pendiente_porcentaje=round(600/longitud,1),incidencias=fallos)
SALIDA.mkdir(parents=True,exist_ok=True)
(SALIDA/'plano_riscabruna_v01.json').write_text(json.dumps(datos,ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps(datos['revision'],ensure_ascii=False))
if fallos:raise SystemExit(1)
