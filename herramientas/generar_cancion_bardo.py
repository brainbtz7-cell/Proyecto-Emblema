"""Frase original provisional: cuerdas pulsadas y tarareo sintetizado sin letra."""
import math, wave, struct, random
from pathlib import Path
salida=Path(__file__).resolve().parents[1]/'sonido/bardo_laudy_tarareo.wav'
fs=22050;duracion=16;datos=[0.0]*(fs*duracion);azar=random.Random(1703)
melodia=[62,65,69,67,65,64,62,60,62,65,67,69,67,65,64,62]
for pulso,nota in enumerate(melodia):
    frecuencia=440*2**((nota-69)/12)
    inicio=pulso*fs
    for i in range(fs):
        t=i/fs;envolvente=math.sin(math.pi*t)**1.3
        vibrato=.002*math.sin(2*math.pi*4.8*t)
        fase=2*math.pi*frecuencia*t*(1+vibrato)
        voz=sum(math.sin(fase*k)*a for k,a in [(1,.045),(2,.014),(3,.008)])*envolvente
        cuerda=sum(math.sin(2*math.pi*frecuencia*.5*k*t)*(.10/k**1.7)*math.exp(-t*(3+k*.3)) for k in range(1,9))
        ataque=azar.uniform(-1,1)*.012*math.exp(-t*110)
        datos[inicio+i]+=voz+cuerda+ataque
# La envolvente de cada nota cierra antes del empalme; no contiene voces ni grabaciones ajenas.
with wave.open(str(salida),'wb') as archivo:
    archivo.setnchannels(1);archivo.setsampwidth(2);archivo.setframerate(fs)
    archivo.writeframes(b''.join(struct.pack('<h',int(max(-1,min(1,v))*32767)) for v in datos))
print('CANCION_BARDO_GENERADA',salida)
