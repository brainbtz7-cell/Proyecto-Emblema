from pathlib import Path
import json,shutil
RAIZ=Path.cwd();D=RAIZ/'arte_diseno/kharzun/vinetas_secuencias_v4'
fuente=(RAIZ/'arte_diseno/kharzun/vinetas_secuencias_v3/construir_paginas.py').read_text(encoding='utf-8-sig')
preludio=fuente[:fuente.index('A=Pagina()')].replace("D=RAIZ/'arte_diseno/kharzun/vinetas_secuencias_v3'","D=RAIZ/'arte_diseno/kharzun/vinetas_secuencias_v4'")
exec(compile(preludio,'primitivas_de_comic','exec'))
# El primer sueño conserva exactamente su composición y su arte de V3.
for extension in ['json','png','svg']:
 shutil.copy2(RAIZ/f'arte_diseno/kharzun/vinetas_secuencias_v3/01_primer_sueno_comic.{extension}',D/f'01_primer_sueno_comic.{extension}')
POLIGONOS=[[(0,0),(1600,0),(1600,290),(0,290)],[(0,290),(590,290),(730,1040),(0,1040)],[(590,290),(1600,290),(1600,680),(662.8,680)],[(662.8,680),(1600,680),(1600,1040),(730,1040)],[(0,1040),(1600,1040),(1600,1400),(0,1400)]]
BORDES=[[(0,290),(1600,290)],[(590,290),(730,1040)],[(662.8,680),(1600,680)],[(0,1040),(1600,1040)]]
B=Pagina()
B.entrar(1);escena(B,0,0,1600,290,'coliseo');B.numero(1,30,25);B.salir()
B.entrar(2);escena(B,0,290,730,750,'cueva');B.numero(2,30,322);B.salir()
B.entrar(3);escena(B,590,290,1010,390,'cueva_cerca');B.numero(3,800,322);B.cartela(800,422,680,['No temas.'],44,'LA VOZ');B.salir()
# Un recorte horizontal cercano de ojos y gesto, distinto de los dos retratos del despertar.
B.entrar(4);escena(B,350,530,1500,650,'rostro',True);B.numero(4,800,714);B.salir()
B.entrar(5);B.rect(0,1040,1600,360,'#665c47')
for i in range(4):B.ellipse(180+i*45,1075+i*16,1240-i*90,240-i*30,'#827052','#ad956d',3)
B.poly([(0,1400),(550,1180),(1050,1180),(1600,1400)],'#a18b64')
B.rect(470,1064,70,300,'#a38c61');B.rect(1060,1064,70,300,'#a38c61');B.rect(460,1054,680,45,'#b09a70')
B.ellipse(775,1170,53,65,'#a56237');B.poly([(780,1232),(760,1330),(840,1330),(825,1232)],'#864e2e')
B.line([(775,1320),(765,1390)],'#5f3d2c',12);B.line([(827,1320),(842,1390)],'#5f3d2c',12)
B.numero(5,30,1070);B.salir();B.marcos();B.guardar('02_segunda_vision_comic')
secuencias=json.loads((RAIZ/'arte_diseno/kharzun/vinetas_secuencias_v3/secuencias.json').read_text(encoding='utf-8'))
anterior=secuencias.pop('geometria')
secuencias['estado']='V4 para revisar: primer sueño conservado y segunda visión recompuesta con ritmo propio; sin integración'
secuencias['decision_del_creador']='Cada visión debe tener una disposición propia; se mantiene texto interior y viñetas contiguas sin cruces.'
secuencias['reglas']['composicion']='configurable por visión y por función narrativa; no se reutiliza una plantilla única'
secuencias['geometrias']={'primer_sueno':anterior,'segunda_vision':dict(ancho=W,alto=H,paneles=POLIGONOS,bordes_compartidos=BORDES)}
secuencias['composiciones']={'primer_sueno':'dos paneles arriba, franja del llamado/nombre y dos retratos de despertar abajo','segunda_vision':'apertura panorámica, cueva vertical a izquierda, advertencia y reacción a derecha, retorno panorámico abajo'}
(D/'secuencias.json').write_text(json.dumps(secuencias,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
renderer=(RAIZ/'arte_diseno/kharzun/vinetas_secuencias_v3/renderizar_paginas.ps1').read_text(encoding='utf-8-sig').replace("@('01_primer_sueno_comic','02_segunda_vision_comic')","@('02_segunda_vision_comic')")
(D/'renderizar_segunda_vision.ps1').write_text(renderer,encoding='utf-8')
print('Primer sueño conservado; segunda visión con una composición distinta.')
