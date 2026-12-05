"""Utilería original sobre la biblioteca costera aprobada. No regenera otros modelos."""
import bpy
import sys
import json
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import construir_junco_muestra as biblioteca

RAIZ=Path(__file__).resolve().parents[2]
FUENTE=RAIZ/'arte_fuente/servicios_pueblos'
SALIDA=RAIZ/'mundo/pueblos/modelos'
FUENTE.mkdir(parents=True,exist_ok=True);SALIDA.mkdir(parents=True,exist_ok=True)
biblioteca.M.append(biblioteca.material('Papel_de_encargos','e5d7b1'))
papel=len(biblioteca.M)-1

tablon=biblioteca.raiz('TablonCostero');tablon.rotation_euler.z=3.14159265359
m=biblioteca.Malla()
for x in [-.83,.83]:
    m.palo((x,0,0),(x,0,2.0),.065,0,lados=12)
for i in range(15):m.caja(((i-7)*.126,0,1.31),(.12,.10,1.06),0)
for z in [.76,1.86]:m.caja((0,-.065,z),(1.98,.09,.09),1)
for x,z,w,h in [(-.53,1.32,.40,.51),(.04,1.40,.38,.48),(.53,1.24,.30,.39)]:
    m.caja((x,-.064,z),(w,.018,h),papel)
    for j in range(4):m.caja((x-.015,-.078,z+h*.27-j*.065),(w*(.65 if j%2 else .78),.005,.008),16)
    m.palo((x,-.08,z+h*.42),(x,-.097,z+h*.42),.016,8,lados=8)
m.objeto('PostesTablasYAvisos',tablon)
biblioteca.techo(tablon,2.12,.42,1.88,.22,'AleroDePaja')

soporte=biblioteca.raiz('SoporteDePractica');soporte.rotation_euler.z=3.14159265359
m=biblioteca.Malla()
for x in [-.48,.48]:
    m.palo((x,0,.04),(x,0,1.72),.045,0,lados=12)
    m.caja((x,0,.045),(.17,.38,.09),0)
for z in [.43,1.29]:m.caja((0,.015,z),(1.12,.10,.09),0)
# Armas de práctica decorativas: no son objetos recogibles ni cambian el préstamo.
for x in [-.36,-.12,.12,.36]:
    m.palo((x,-.095,.12),(x,-.095,1.45),.018,1,lados=10)
    m.caja((x,-.075,1.23),(.075,.09,.035),5)
m.palo((-.36,-.095,1.43),(-.36,-.095,1.65),.050,1,r2=.003,lados=8)
m.caja((-.12,-.095,1.46),(.20,.04,.04),1)
for x in [-.20,-.12,-.04]:m.palo((x,-.095,1.46),(x,-.095,1.64),.018,1,r2=.004)
m.caja((.12,-.095,1.04),(.23,.055,.045),1)
m.caja((.12,-.095,1.35),(.085,.035,.53),1)
m.caja((.45,-.095,1.38),(.18,.045,.25),1)
m.objeto('BastidorYArmasDePractica',soporte)

for id,objeto in [('tablon_costero',tablon),('soporte_practica',soporte)]:
    bpy.ops.object.select_all(action='DESELECT');objeto.select_set(True)
    for hijo in objeto.children_recursive:hijo.select_set(True)
    bpy.context.view_layer.objects.active=objeto
    bpy.ops.export_scene.gltf(filepath=str(SALIDA/(id+'.glb')),export_format='GLB',use_selection=True,export_apply=True,export_animations=False,export_cameras=False,export_lights=False)
bpy.ops.file.pack_all();bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(FUENTE/'utileria_costera.blend'))
(FUENTE/'procedencia.json').write_text(json.dumps({'autor':'Geometría original de Proyecto Emblema','biblioteca':'herramientas/blender/construir_junco_muestra.py','texturas':'mundo/junco_muestra/texturas','modelos':['tablon_costero','soporte_practica'],'estado':'Utilería provisional coherente con el estilo costero aprobado; sin assets externos ni objetos de botín'},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('UTILERIA_SERVICIOS_OK',flush=True)
