"""Pasos originales suaves: PCM listo para Godot, sin importar ni reemplazar otros sonidos."""
import math, random, struct, wave, json
from pathlib import Path
FRECUENCIA=22050
CARPETA=Path(__file__).resolve().parents[1]/"sonido/pasos_suaves"
def generar():
    CARPETA.mkdir(parents=True,exist_ok=True)
    resumen=[];preview=[]
    for numero,(superficie,duracion,corte,pico) in enumerate([("pasto",.16,620,.26),("arena",.18,480,.25),("roca",.13,760,.24),("agua",.22,680,.24)]):
        for variante in range(1,4):
            azar=random.Random(1700+numero*10+variante)
            alfa=1-math.exp(-2*math.pi*corte/FRECUENCIA)
            suave=0.;grave=0.;muestras=[]
            for i in range(int(duracion*FRECUENCIA)):
                t=i/FRECUENCIA
                suave+=alfa*(azar.uniform(-1,1)-suave)
                grave+=.022*(suave-grave)
                ataque=math.sin(min(1,t/.018)*math.pi/2)**2
                salida=(suave-grave*.6)*ataque*math.exp(-t/(duracion*.22))*math.sin(math.pi*i/(duracion*FRECUENCIA))**.5
                muestras.append(salida)
            escala=pico/max(abs(v) for v in muestras)
            datos=[int(max(-1,min(1,v*escala))*32767) for v in muestras]
            pcm=struct.pack('<'+'h'*len(datos),*datos)
            nombre=f"paso_{superficie}_{variante}"
            contenido='[gd_resource type="AudioStreamWAV" format=3]\n[resource]\nformat = 1\nmix_rate = 22050\nstereo = false\ndata = PackedByteArray('+', '.join(map(str,pcm))+')\n'
            (CARPETA/(nombre+'.tres')).write_text(contenido,encoding='utf-8')
            rms=math.sqrt(sum((v/32767)**2 for v in datos)/len(datos))
            resumen.append({'archivo':nombre+'.tres','duracion':duracion,'pico':pico,'rms':rms,'corte_hz':corte})
            if variante==1:
                # Vista previa con la ganancia real del juego (-18 dB), sin cambiar volumen del sistema.
                preview.extend([int(v*10**((-28 if superficie=="agua" else -18)/20)) for v in datos]+[0]*int(.4*FRECUENCIA))
    (CARPETA/'procedencia.json').write_text(json.dumps({'fuente':'Sintesis original, ruido filtrado sin tonos ni golpes agudos','frecuencia':FRECUENCIA,'muestras':resumen},ensure_ascii=False,indent=2),encoding='utf-8')
    return preview
if __name__=='__main__':
    import argparse
    parser=argparse.ArgumentParser();parser.add_argument('--preview');args=parser.parse_args()
    pistas=generar()
    if args.preview:
        with wave.open(args.preview,'wb') as f:
            f.setnchannels(1);f.setsampwidth(2);f.setframerate(FRECUENCIA);f.writeframes(struct.pack('<'+'h'*len(pistas),*pistas))
    print('Doce pasos suaves generados; PCM mono, 22.05 kHz, sin recursos externos.')
