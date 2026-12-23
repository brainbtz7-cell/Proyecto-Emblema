from pathlib import Path
import json,math,html
RAIZ=Path.cwd();D=RAIZ/'arte_diseno/kharzun/vinetas_secuencias_v3';D.mkdir(parents=True,exist_ok=True)
W,H=1600,1400
# Reutiliza únicamente las primitivas de dibujo; no reconstruye la entrega anterior.
fuente=(RAIZ/'arte_diseno/kharzun/vinetas_secuencias_v2/construir_diagramas.py').read_text(encoding='utf-8-sig')
fuente=fuente[fuente.index('class Lamina:'):fuente.index('A=Lamina(')]
fuente=fuente.replace('numero_clip+=1;out.append(', 'numero_clip+=1\n    if q.get("p"):\n     puntos=" ".join(f"{a},{b}" for a,b in q["p"]);out.append(f\'<defs><clipPath id="encuadre{numero_clip}"><polygon points="{puntos}"/></clipPath></defs><g clip-path="url(#encuadre{numero_clip})">\');continue\n    out.append(')
fuente=fuente.replace("  L.text(x+18,y+13,'ENCUADRE · ROSTRO ESQUEMÁTICO',16,'#c8bca3')",'')
fuente=fuente.replace(" L.rect(x,y,w,h,'none','#748078',2)",'')
exec(compile(fuente,'primitivas_de_storyboard','exec'))
POLIGONOS=[[(0,0),(965,0),(855,360),(0,360)],[(965,0),(1600,0),(1600,360),(855,360)],[(0,360),(1600,360),(1600,755),(0,970)],[(0,970),(860,854.4375),(860,1400),(0,1400)],[(860,854.4375),(1600,755),(1600,1400),(860,1400)]]
BORDES=[[(965,0),(855,360)],[(0,360),(1600,360)],[(0,970),(1600,755)],[(860,854.4375),(860,1400)]]
class Pagina(Lamina):
 def __init__(self):self.o=[];self.panel_actual=0;self.rect(0,0,W,H,'#102027')
 def entrar(self,n):self.panel_actual=n;self.o.append(dict(t='clipstart',p=POLIGONOS[n-1]))
 def salir(self):self.fin_clip();self.panel_actual=0
 def text(self,x,y,s,z=30,c='#e9e1cb',f='Georgia'):
  self.o.append(dict(t='text',x=x,y=y,s=s,z=z,c=c,f=f,panel=self.panel_actual))
 def cartela(self,x,y,w,lineas,z=35,interlocutor=None):
  altura=(len(lineas)*46)+(42 if interlocutor else 24)
  self.rect(x,y,w,altura,'#13232a','#84928b',1.5)
  texto_y=y+12
  if interlocutor:self.text(x+22,texto_y,interlocutor,19,'#b7c4b6','Segoe UI');texto_y+=28
  for linea in lineas:self.text(x+22,texto_y,linea,z);texto_y+=46
 def numero(self,n,x,y):
  self.ellipse(x,y,38,38,'#15242a','#a6afa0',1)
  self.text(x+12,y+4,str(n),24,'#e6ddc7','Segoe UI')
 def marcos(self):
  for borde in BORDES:self.line(borde,'#071116',8)
  self.rect(4,4,W-8,H-8,'none','#071116',8)
 def guardar(self,n):
  super().guardar(n)
  archivo=D/(n+'.json');datos=json.loads(archivo.read_text(encoding='utf-8'));datos['paneles']=[dict(n=i+1,p=p) for i,p in enumerate(POLIGONOS)];archivo.write_text(json.dumps(datos,ensure_ascii=False)+'\n',encoding='utf-8')

def arte(L,n,tipo,abiertos=False):
 L.entrar(n)
 if n==1:escena(L,0,0,965,360,tipo,abiertos)
 if n==2:escena(L,855,0,745,360,tipo,abiertos)
 if n==3:escena(L,0,360,1600,610,tipo,abiertos)
 if n==4:
  L.rect(0,854,860,546,'#4c4335');escena(L,0,820,860,580,tipo,abiertos)
 if n==5:
  L.rect(860,755,740,645,'#4c4335');escena(L,800,820,860,580,tipo,abiertos)

A=Pagina()
arte(A,1,'cueva');A.numero(1,30,25);A.cartela(50,244,555,['Escucha.'],38,'LA VOZ');A.salir()
arte(A,2,'cueva_cerca');A.numero(2,1050,25);A.cartela(1040,116,475,['¿Quién está ahí?'],34,'PROTAGONISTA');A.salir()
arte(A,3,'cueva');A.numero(3,30,389);A.cartela(83,433,630,['Te he llamado.'],38,'LA VOZ')
A.rect(84,625,625,112,'#1c3036','#b3bba9',2);A.text(108,642,'Tu nombre',24,'#b7c3b4','Segoe UI');A.text(108,681,'{nombre}  |',32)
A.cartela(840,598,630,['Me llamo {nombre}.'],32,'PROTAGONISTA');A.salir()
arte(A,4,'rostro',False);A.numero(4,30,997);A.cartela(42,1260,760,['Hay algo que debes ver.'],33,'LA VOZ');A.salir()
arte(A,5,'rostro',True);A.numero(5,910,883);A.salir();A.marcos();A.guardar('01_primer_sueno_comic')
B=Pagina()
arte(B,1,'coliseo');B.numero(1,30,25);B.salir()
arte(B,2,'cueva');B.numero(2,1050,25);B.salir()
arte(B,3,'cueva_cerca');B.numero(3,30,389);B.cartela(98,456,620,['No temas.'],42,'LA VOZ');B.salir()
arte(B,4,'rostro',True);B.numero(4,30,997);B.salir()
# Retorno con silueta del coliseo y del protagonista, sin introducir un lugar nuevo.
B.entrar(5);B.rect(800,755,800,645,'#665c47')
for i in range(4):B.ellipse(900+i*28,850+i*22,620-i*56,295-i*40,'#827052','#ad956d',3)
B.poly([(860,1400),(1120,1100),(1400,1100),(1600,1400)],'#a18b64')
B.rect(1050,840,58,360,'#a38c61');B.rect(1452,800,62,400,'#a38c61');B.rect(1042,800,480,54,'#b09a70')
B.poly([(1210,1184),(1200,1310),(1276,1310),(1260,1184)],'#864e2e')
B.ellipse(1210,1115,53,73,'#a56237');B.line([(1215,1300),(1208,1390)],'#5f3d2c',12);B.line([(1264,1300),(1280,1390)],'#5f3d2c',12)
B.numero(5,910,883);B.salir();B.marcos();B.guardar('02_segunda_vision_comic')
secuencias=json.loads((RAIZ/'arte_diseno/kharzun/vinetas_secuencias_v2/secuencias.json').read_text(encoding='utf-8'))
secuencias['estado']='secuencias base aceptadas; composición contigua V3 propuesta para revisar, sin integración'
secuencias['decision_del_creador']='Composición similar a la referencia de cómic: textos dentro de viñetas; ventanas tocándose, sin atravesarse.'
secuencias['reglas']['composicion']='dos viñetas superiores con corte diagonal, una central panorámica con borde inferior inclinado y dos inferiores; cero separación entre polígonos'
secuencias['reglas']['texto']='todo dentro del panel correspondiente; solo diálogos y campo de nombre en la página'
secuencias['reglas']['revelacion']='una por vez; se reserva la geometría de las futuras viñetas desde el principio y se mantiene estable toda la página'
secuencias['geometria']={'ancho':W,'alto':H,'paneles':POLIGONOS,'bordes_compartidos':BORDES}
(D/'secuencias.json').write_text(json.dumps(secuencias,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('Dos páginas contiguas V3 preparadas, con todo el texto dentro de las viñetas.')
