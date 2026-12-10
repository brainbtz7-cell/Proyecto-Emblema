"""Serrabeak original, separado de la fauna existente. Solo exporta este modelo."""
import ast, hashlib, json, math, sys
from pathlib import Path
import bpy
sys.path.insert(0,str(Path(__file__).resolve().parent))
from taller_costero import *
RAIZ=Path(__file__).resolve().parents[2]
# Se recuperan únicamente las primitivas del rapaz; no se ejecuta el generador de otras especies.
fuente=Path(__file__).with_name('construir_fauna_costera.py')
arbol=ast.parse(fuente.read_text(encoding='utf-8'))
funciones=[n for n in arbol.body if isinstance(n,ast.FunctionDef) and n.name in ['iniciar','hueso','pata','desgarracarnes']]
exec(compile(ast.Module(body=funciones,type_ignores=[]),str(fuente),'exec'),globals())
pata_original=pata
def pata(sufijo,hip,knee,ankle,toe,grosor,mat,pie_mat,casco=False):
    pata_original(sufijo,hip,knee,ankle,toe,grosor,mat,pie_mat,casco)
    tubo('Corvejon '+sufijo,ankle,toe,grosor*.48,pie_mat,grosor*.43,'Pie'+sufijo)
desgarracarnes()
# Pizarra, marfil y garras oscuras de la referencia aprobada; nada de corrupción ni ojos luminosos.
paleta={'Piel de rapaz':'737e7c','Plumas crema':'e3dcc4','Pluma 0':'414f54','Pluma 1':'627176','Pluma 2':'87928e','Pluma 3':'a5aaa0','Pluma 4':'d2cdb7'}
for nombre,tono in paleta.items():
    m=bpy.data.materials.get(nombre)
    if m:
        m.diffuse_color=(*color(tono),1)
        m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=m.diffuse_color
pizarra=bpy.data.materials['Pluma 1'];marfil=bpy.data.materials['Plumas crema']
for lado in [-1,1]:
    n='AlaD' if lado<0 else 'AlaI'
    hueso(n,(lado*.24,0,1.2),(lado*1.04,.12,1.45))
    ovalo('Raiz del ala',(lado*.39,.07,1.26),(.4,.8,.38),pizarra,n)
    tubo('Ala de equilibrio',(lado*.3,0,1.25),(lado*.97,.10,1.46),.12,pizarra,.08,n)
    for i in range(10):
        t=i/9
        lamina('Remige de planeo',(lado*(.48+.5*t),.03+t*.13,1.40),(lado*(1.10+.46*t),.20+.68*t,1.28-.10*t),.13,pizarra if i%3 else marfil,n)
# Anclaje minero independiente, extraíble en Godot sin cambiar la piel.
metal=material('Anclaje de mina','626568',.35)
tubo('Anclaje minero',(0,.24,1.35),(0,.24,1.58),.025,metal,.025,'Cuerpo')
bpy.ops.mesh.primitive_torus_add(major_radius=.09,minor_radius=.019,major_segments=18,minor_segments=8,location=(0,.24,1.58),rotation=(math.pi/2,0,0))
acabado(bpy.context.object,'Argolla minera',metal,'Cuerpo')
carpeta=RAIZ/'arte_fuente/serrabeak';modelos=RAIZ/'fauna/modelos/serrabeak'
referencia=RAIZ.parents[1]/'Emblema_Imagenes/01_Fauna_Toon/Serrabeak alado en toon 3D.png'
registro=rig_y_exportar('serrabeak',carpeta,modelos,huesos,referencia if referencia.exists() else None)
registro.update({'referencia':str(referencia.name),'sha256_referencia':hashlib.sha256(referencia.read_bytes()).hexdigest() if referencia.exists() else '', 'estado':'Adaptación original revisable; cuatro patas aviares, alas de equilibrio y anclaje minero. No sustituye al Desgarracarnes.'})
(carpeta/'procedencia.json').write_text(json.dumps(registro,ensure_ascii=False,indent=2),encoding='utf-8')
print('SERRABEAK_EXPORTADO',json.dumps(registro,ensure_ascii=False),flush=True)
