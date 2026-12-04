"""Texturas originales repetibles: color sRGB y normal OpenGL. Requiere numpy/Pillow."""
from pathlib import Path
import numpy as np
from PIL import Image

SALIDA=Path(__file__).resolve().parents[1]/'mundo/junco_muestra/texturas'
SALIDA.mkdir(parents=True,exist_ok=True)
rng=np.random.default_rng(3122026)
n=512
y,x=np.mgrid[:n,:n]/n

def ruido(escala):
    base=Image.fromarray(rng.integers(0,256,(escala,escala),dtype=np.uint8))
    # La imagen se repite antes del filtrado para que las normales no tengan costuras.
    tiled=Image.fromarray(np.tile(np.asarray(base),(3,3)))
    return np.asarray(tiled.resize((n*3,n*3),Image.Resampling.BICUBIC),dtype=float)[n:2*n,n:2*n]/255-.5

for nombre,color in [('madera',(124,105,73)),('paja',(185,150,81)),('junco',(150,138,92)),('piedra',(125,129,120)),('suelo',(166,145,105))]:
    grande=ruido(8);medio=ruido(42);fino=ruido(128)
    if nombre=='madera':
        lineas=np.sin(x*np.pi*2*37+np.sin(y*np.pi*4)*.9+grande*2)
        h=grande*.21+medio*.06+lineas*.045
        h-=np.maximum(0,np.sin(x*np.pi*2*11+np.sin(y*np.pi*2)*.4)-.92)*.6
    elif nombre in ['paja','junco']:
        h=grande*.13+medio*.10+np.sin(x*np.pi*2*83+medio*.6)*.06
        if nombre=='junco':h+=np.sin(y*np.pi*2*25)*.035
    elif nombre=='piedra':h=grande*.42+medio*.12+fino*.06
    else:h=grande*.23+medio*.11+fino*.1
    base=np.array(color)[None,None,:]*(1+h[...,None]*1.8)
    Image.fromarray(np.uint8(np.clip(base,0,255))).save(SALIDA/f'{nombre}_color.png')
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*3.5
    dy=(np.roll(h,-1,0)-np.roll(h,1,0))*3.5
    normal=np.stack([-dx,-dy,np.ones_like(dx)],axis=2)
    normal/=np.linalg.norm(normal,axis=2)[...,None]
    Image.fromarray(np.uint8((normal*.5+.5)*255)).save(SALIDA/f'{nombre}_normal.png')
print('TEXTURAS_JUNCO: 10 mapas originales 512 × 512')
