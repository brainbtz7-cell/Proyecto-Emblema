"""Casa con vano libre y muros recortables. Reutiliza la biblioteca original aprobada."""
import sys, pathlib, json
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
import construir_junco_muestra as taller
import bpy

casa=taller.casa('CasaHabitable',12,6,True,'servicio')
original=next(o for o in casa.children if o.name=='Estructura')
estructura=taller.Malla();muros=taller.Malla()
uv=original.data.uv_layers.active.data
for p in original.data.polygons:
    centro=p.center
    borde=abs(centro.x)>5.78 or abs(centro.y)>2.78
    destino=muros if centro.z>1.18 and borde else estructura
    destino.cara([tuple(original.data.vertices[i].co) for i in p.vertices],p.material_index,[tuple(uv[i].uv) for i in p.loop_indices])
bpy.data.objects.remove(original,do_unlink=True)
estructura.objeto('Estructura',casa);muros.objeto('MurosRecortables',casa)
bajos=taller.Malla()
bajos.caja((0,3,1.095),(12,.12,.55),4)
for lado in [-1,1]:
    bajos.caja((lado*6,0,1.095),(.12,6,.55),4)
    bajos.caja((lado*3.65,-3,1.095),(4.7,.12,.55),4)
bajos.objeto('ZocalosDeJunco',casa)
muebles=taller.Malla()
muebles.caja((3,.1,1.56),(2,1,.12),0)
for x in [2.2,3.8]:
    for y in [-.28,.48]:muebles.palo((x,y,.82),(x,y,1.52),.045,0)
taller.vasija(muebles,(3,.1,1.63),.12,.25)
taller.cesto(muebles,(-4.8,2,.82),.32,.6)
taller.cesto(muebles,(-4,2,.82),.26,.48)
muebles.objeto('MobiliarioLateral',casa)
bpy.ops.object.select_all(action='DESELECT');casa.select_set(True)
for o in casa.children_recursive:o.select_set(True)
bpy.context.view_layer.objects.active=casa
bpy.ops.export_scene.gltf(filepath=str(taller.SALIDA/'CasaHabitable.glb'),use_selection=True,export_format='GLB',export_yup=True,export_apply=True,export_cameras=False,export_lights=False)
bpy.ops.file.pack_all();bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(taller.FUENTE/'CasaHabitable.blend'))
(taller.FUENTE/'casa_habitable_procedencia.json').write_text(json.dumps({'autor':'Proyecto Emblema; geometría y materiales originales','base':'Casa de junco/paja aprobada, mismo generador compartido','uso':'Interior accesible de la Casa del jefe en Junco; no nuevas recompensas o servicio'},ensure_ascii=False,indent=2),encoding='utf8')
print('CASA_HABITABLE_EXPORTADA',flush=True)
