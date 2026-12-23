from pathlib import Path
import json, math, html
D=Path('arte_diseno/kharzun/vinetas_secuencias_v2');D.mkdir(parents=True,exist_ok=True)
W,H=1900,1300
class Lamina:
 def __init__(self,titulo,subtitulo):
  self.o=[];self.rect(0,0,W,H,'#e9e2d2');self.text(60,35,titulo,46,'#23363a','Georgia');self.text(61,101,subtitulo,26,'#52615d');self.line([(60,141),(1840,141)],'#b6b3a1',2)
 def rect(self,x,y,w,h,c,stroke=None,sw=1):self.o.append(dict(t='rect',x=x,y=y,w=w,h=h,c=c,stroke=stroke,sw=sw))
 def poly(self,p,c,stroke=None,sw=1):self.o.append(dict(t='poly',p=p,c=c,stroke=stroke,sw=sw))
 def line(self,p,c,sw=1):self.o.append(dict(t='line',p=p,c=c,sw=sw))
 def ellipse(self,x,y,w,h,c,stroke=None,sw=1):self.o.append(dict(t='ellipse',x=x,y=y,w=w,h=h,c=c,stroke=stroke,sw=sw))
 def text(self,x,y,s,z=23,c='#23363a',f='Segoe UI'):self.o.append(dict(t='text',x=x,y=y,s=s,z=z,c=c,f=f))
 def clip(self,x,y,w,h):self.o.append(dict(t="clipstart",x=x,y=y,w=w,h=h))
 def fin_clip(self):self.o.append(dict(t="clipend"))
 def guardar(self,n):
  (D/(n+'.json')).write_text(json.dumps(dict(w=W,h=H,objetos=self.o),ensure_ascii=False),encoding='utf-8')
  out=[f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">','<title>'+html.escape(n)+'</title>']
  numero_clip=0
  for q in self.o:
   if q["t"]=="clipstart":
    numero_clip+=1;out.append(f'<defs><clipPath id="encuadre{numero_clip}"><rect x="{q["x"]}" y="{q["y"]}" width="{q["w"]}" height="{q["h"]}"/></clipPath></defs><g clip-path="url(#encuadre{numero_clip})">');continue
   if q["t"]=="clipend":out.append("</g>");continue
   t=q['t'];c=q.get('c','none');st=q.get('stroke') or 'none';sw=q.get('sw',1)
   if t in ('rect','ellipse'):
    if t=='rect':out.append(f'<rect x="{q["x"]}" y="{q["y"]}" width="{q["w"]}" height="{q["h"]}" fill="{c}" stroke="{st}" stroke-width="{sw}"/>')
    else:out.append(f'<ellipse cx="{q["x"]+q["w"]/2}" cy="{q["y"]+q["h"]/2}" rx="{q["w"]/2}" ry="{q["h"]/2}" fill="{c}" stroke="{st}" stroke-width="{sw}"/>')
   elif t=='poly':out.append('<polygon points="'+' '.join(f'{x:.2f},{y:.2f}' for x,y in q['p'])+f'" fill="{c}" stroke="{st}" stroke-width="{sw}"/>')
   elif t=='line':out.append('<polyline points="'+' '.join(f'{x:.2f},{y:.2f}' for x,y in q['p'])+f'" fill="none" stroke="{c}" stroke-width="{sw}" stroke-linejoin="round"/>')
   else:out.append(f'<text x="{q["x"]}" y="{q["y"]+q["z"]*.9}" font-family="{q["f"]}" font-size="{q["z"]}" fill="{c}">'+html.escape(q['s'])+'</text>')
  out.append('</svg>');(D/(n+'.svg')).write_text('\n'.join(out)+'\n',encoding='utf-8')

def escena(L,x,y,w,h,tipo,abiertos=False):
 L.clip(x,y,w,h)
 L.rect(x,y,w,h,'#172a30' if tipo.startswith('cueva') else '#4c4335')
 def P(p):return [(x+a*w,y+b*h) for a,b in p]
 if tipo.startswith('cueva'):
  for k,col in enumerate(['#233a40','#1c3037','#15272e','#101c22','#0b141b']):
   t=k*.018
   L.poly(P([(0,0),(1,0),(1,1),(.88-t,.85),(.75-t,.33+t),(.60,.14+t),(.43,.12+t),(.27+t,.32+t),(.12+t,.83),(0,1)]),col)
  # Rocas asimétricas y luz contenida en profundidad; sin cuerpo, suelo o superficie.
  L.poly(P([(0,0),(.26,0),(.34,.09),(.21,.24),(.27,.40),(.14,.49),(.19,.69),(.07,.94),(0,1)]),'#28383a')
  L.poly(P([(1,0),(.78,0),(.68,.15),(.78,.31),(.69,.43),(.84,.57),(.83,.78),(.97,1),(1,1)]),'#233236')
  L.line(P([(.16,.66),(.25,.39),(.30,.28),(.44,.17),(.59,.18),(.70,.32)]),'#6c807f',3)
  L.line(P([(.69,.34),(.75,.55),(.79,.75)]),'#465e63',3)
  # Pequeños reflejos, no un relámpago dibujado.
  L.line(P([(.43,.38),(.47,.32),(.53,.33),(.56,.38)]),'#889e9d',3)
  if tipo=='cueva_cerca':
   L.poly(P([(0,.1),(.17,.05),(.25,.26),(.21,.47),(.29,.73),(.14,1),(0,1)]),'#33413e')
   L.line(P([(.18,.14),(.22,.30),(.18,.48)]),'#71817c',3)
  if tipo=='cueva_nombre':
   L.rect(x+w*.10,y+h*.67,w*.80,h*.22,'#1e3035','#aeb8a9',1)
   L.text(x+w*.14,y+h*.71,'Tu nombre  |',24,'#e8e2cd')
 elif tipo.startswith('rostro'):
  # Encuadre esquemático: no sustituye ni reinterpreta el modelo aprobado.
  for i in range(5):
   px=x+w*(.04+.23*i)
   L.rect(px,y+h*.22,w*.16,h*.70,'#59523f')
   L.rect(px-w*.012,y+h*.18,w*.185,h*.06,'#746349')
  L.poly(P([(.25,1),(.34,.78),(.42,.69),(.58,.69),(.66,.78),(.75,1)]),'#402e24')
  L.poly(P([(.40,.68),(.43,.95),(.58,.95),(.61,.68)]),'#8a512f')
  L.poly(P([(.28,.32),(.26,.15),(.35,.20),(.35,.04),(.44,.15),(.49,.0),(.54,.13),(.63,.02),(.63,.19),(.73,.13),(.70,.34),(.69,.62),(.61,.77),(.39,.77),(.30,.61)]),'#633c29')
  L.poly(P([(.35,.21),(.43,.12),(.57,.12),(.65,.21),(.67,.42),(.61,.69),(.55,.83),(.45,.83),(.39,.69),(.33,.42)]),'#a35e33','#422f27',3)
  L.poly(P([(.35,.23),(.43,.16),(.50,.21),(.45,.37),(.34,.43)]),'#b97541')
  L.poly(P([(.65,.23),(.57,.16),(.50,.21),(.55,.37),(.66,.43)]),'#90502d')
  L.poly(P([(.40,.47),(.50,.42),(.60,.47),(.58,.68),(.50,.75),(.42,.68)]),'#c19161','#6a4730',2)
  L.poly(P([(.47,.46),(.50,.43),(.53,.46),(.52,.52),(.48,.52)]),'#573a2c')
  L.line(P([(.435,.65),(.50,.67),(.565,.65)]),'#624333',3)
  for lado in [-1,1]:
   cx=.50+lado*.105
   if abiertos:
    L.poly(P([(cx-.043,.372),(cx+.036,.36),(cx+.046,.391),(cx-.03,.405)]),'#c7a65e','#3b2d25',2)
    L.line(P([(cx,.37),(cx,.397)]),'#2f2a24',3)
   else:L.line(P([(cx-.04,.386),(cx-.012,.398),(cx+.018,.393),(cx+.043,.379)]),'#3c2d26',4)
   L.line(P([(cx-.05,.342),(cx+.05,.321)]),'#6b3e2a',5)
  L.text(x+18,y+13,'ENCUADRE · ROSTRO ESQUEMÁTICO',16,'#c8bca3')
 elif tipo=='coliseo':
  L.rect(x,y,w,h,'#6d6047')
  for i in range(4):
   L.ellipse(x+w*(.08+.045*i),y+h*(.18+.07*i),w*(.84-.09*i),h*(.75-.13*i),'#887455','#b59b6d',3)
  L.ellipse(x+w*.26,y+h*.46,w*.48,h*.36,'#a18b64')
  L.poly(P([(.48,.56),(.49,.39),(.53,.39),(.54,.56),(.59,.65),(.52,.64),(.48,.70),(.43,.67)]),'#503d2c')
  L.line(P([(.50,.55),(.48,.72),(.45,.88)]),'#503d2c',7)
 elif tipo=='regreso':
  L.rect(x,y,w,h,'#6a5b43')
  for i in range(5):
   a=.05+i*.21
   L.rect(x+w*a,y+h*.2,w*.17,h*.50,'#805538')
   L.rect(x+w*(a-.01),y+h*.17,w*.19,h*.05,'#ab956d')
  L.poly(P([(0,1),(.42,.48),(.58,.48),(1,1)]),'#a5916d')
  L.poly(P([(.48,.68),(.47,.82),(.53,.82),(.52,.68)]),'#78422a')
  L.ellipse(x+w*.478,y+h*.58,w*.045,h*.10,'#985735')
  L.line(P([(.482,.82),(.473,.98)]),'#613a27',5)
  L.line(P([(.52,.82),(.53,.98)]),'#613a27',5)
 L.fin_clip()
 L.rect(x,y,w,h,'none','#748078',2)

def panel(L,n,titulo,x,y,w,h,tipo,frases,nota,abiertos=False):
 L.text(x,y-39,f'{n} · {titulo}',28,'#263f44','Georgia')
 escena(L,x,y,w,h,tipo,abiertos)
 if frases:
  alto=40+32*(len(frases)-1)
  L.rect(x+18,y+h-alto-14,w-36,alto,'#132228')
  for j,s in enumerate(frases):L.text(x+32,y+h-alto-7+j*32,s,24,'#f1ead6','Georgia')
 for j,s in enumerate(nota):L.text(x,y+h+15+j*30,s,23,'#3e5355')

A=Lamina('PRIMER SUEÑO · EL LLAMADO','Propuesta para revisar · Cinco viñetas acumulativas · Cierre en el rostro del personaje elegido')
panel(A,1,'El llamado',60,200,560,275,'cueva',['La Voz: «Escucha.»'],['Cueva distante, casi en silueta.','Un pulso lento revela la entrada.'])
panel(A,2,'La respuesta',670,200,560,275,'cueva_cerca',['«¿Quién está ahí?»'],['Otro encuadre de roca y profundidad.','La respuesta llega fuera de cuadro.'])
panel(A,3,'El nombre',1280,200,560,275,'cueva_nombre',[],['La Voz: «Te he llamado.»','Nombre → «Me llamo {nombre}.»'])
A.text(60,595,'1 → 2 → 3 → ELEGIR Y CONFIRMAR EL NOMBRE → 4 → 5',27,'#8a5538')
panel(A,4,'La visión se retira',60,710,865,320,'rostro',['La Voz: «Hay algo que debes ver.»'],['Primer plano del Klaimyr con los ojos cerrados.','La cueva cede al fondo pardo de Kharzun.'])
panel(A,5,'El despertar',975,710,865,320,'rostro',[],['Mismo encuadre: abre los ojos, sin brillo mágico.','La quinta viñeta se expande hacia la escena 3D.'],True)
A.line([(60,1155),(1840,1155)],'#b6b3a1',2)
A.text(60,1180,'PÁGINA COMPLETA → EXPANDIR VIÑETA 5 → ENCADENAR A KHARZUN → ENTREGAR EL CONTROL',25,'#263f44')
A.text(60,1230,'Las anteriores permanecen. Avance manual. Rostro final: el modelo aprobado, adaptado a la elección del jugador.',22,'#52615d')
A.guardar('01_primer_sueno')
B=Lamina('SEGUNDA VISIÓN · DESPUÉS DEL COLISEO','Propuesta para revisar · Cinco viñetas acumulativas · La Voz acompaña; la historia continúa hacia Antico')
panel(B,1,'La prueba termina',60,200,560,275,'coliseo',[],['Kharzun y el coliseo sitúan el momento.','Una pausa recoge el final del combate.'])
panel(B,2,'El lugar del encuentro',670,200,560,275,'cueva',[],['La cueva reaparece como vínculo visual.','Luz contenida y silencio; presencia sin cuerpo.'])
panel(B,3,'La advertencia',1280,200,560,275,'cueva_cerca',['La Voz: «No temas.»'],['El mensaje de no temer ya está definido.','Esta formulación breve queda para revisar.'])
B.text(60,595,'1 → 2 → 3 → 4 → 5 · UNA VISIÓN DESPIERTO, CON AVANCE MANUAL',27,'#8a5538')
panel(B,4,'La reacción',60,710,865,320,'rostro',[],['Primer plano despierto: escucha y asimila.','Silencio; no se añade una decisión todavía.'],True)
panel(B,5,'El mundo permanece',975,710,865,320,'regreso',[],['Vuelve al mismo lugar al terminar la visión.','Después continúa el encuentro con Antico.'])
B.line([(60,1155),(1840,1155)],'#b6b3a1',2)
B.text(60,1180,'PÁGINA COMPLETA → EXPANDIR VIÑETA 5 → VOLVER AL COLISEO → CONTINUAR HACIA ANTICO',25,'#263f44')
B.text(60,1230,'No se adelantan la trampa, El Marcado o la salvación por la Marca. La puesta en escena sigue como propuesta.',22,'#52615d')
B.guardar('02_segunda_vision')
secuencias={
 'estado':'propuesta para revisar; sin integración en Godot',
 'decision_del_creador':'Las viñetas pueden cambiar de escenario. El primer sueño puede cerrar con el personaje elegido de ojos cerrados a abiertos.',
 'reglas':{'revelacion':'manual, una por vez; las anteriores permanecen','cantidad_por_pagina':5,'rostro':'Usar el modelo aprobado del personaje elegido; los dibujos solo indican encuadre.','nombre':'propuesta: entrada y confirmación después de la viñeta 3, antes del despertar','cierre':'página completa; por acción del jugador la quinta se expande y encadena a la escena 3D'},
 'primer_sueno':[
 {'n':1,'plano':'cueva distante','texto':'Escucha.','habla':'La Voz'},
 {'n':2,'plano':'roca más cercana, protagonista fuera de cuadro','texto':'¿Quién está ahí?','habla':'Protagonista'},
 {'n':3,'plano':'profundidad con luz contenida','texto':'Te he llamado.','habla':'La Voz','interaccion':'elegir, validar y confirmar nombre; Me llamo {nombre}.'},
 {'n':4,'plano':'rostro elegido, ojos cerrados; fondo del sueño cede a Kharzun','texto':'Hay algo que debes ver.','habla':'La Voz'},
 {'n':5,'plano':'idéntico rostro y encuadre, ojos abiertos naturales','texto':'','cierre':'expandir y encadenar a cámara jugable de Kharzun'}],
 'segunda_vision':[
 {'n':1,'plano':'Kharzun, coliseo al terminar la prueba','texto':''},
 {'n':2,'plano':'la cueva como lugar de encuentro, sin cuerpo de La Voz','texto':''},
 {'n':3,'plano':'roca revelada por la luz','texto_propuesto':'No temas.','canon':'mensaje de no temer; frase exacta para revisar'},
 {'n':4,'plano':'rostro despierto, escucha','texto':''},
 {'n':5,'plano':'mismo lugar del coliseo en que comenzó la visión','texto':'','cierre':'volver al control; continuación posterior hacia Antico'}],
 'fuentes':['Maestro v66 §§2.1, 9.2; prevalece sobre orden antiguo de Misiones y Escenarios','ajustes_primera_vision.gd: textos existentes','Pedido actual del creador: encuadres variados, ojos cerrados/abiertos al final del primer sueño'],
 'pendientes_de_revision':['Ubicar la elección del nombre tras el panel 3, reemplazando el antiguo cierre tras completar toda la página.','Composición 3+2 y expansión del último panel.','Texto exacto de la segunda visión y enlace escénico a Antico.']}
(D/'secuencias.json').write_text(json.dumps(secuencias,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('Dos diagramas vectoriales y secuencias preparados.')
