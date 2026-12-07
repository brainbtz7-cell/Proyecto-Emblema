"""Acabado localizado sobre el nativo aprobado; mantiene vértices, pesos y reposo del rig."""
import bpy, bmesh, json, math, hashlib, struct, sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from direccion_klaimyr import Direccion, rgb
from hocicos_klaimyr import altura_original, suave
from rostro_angular_portavoz import transformar as angularizar
import mirada_portavoz
import ajustar_manos_portavoz

RAIZ=Path(__file__).resolve().parents[2]
FUENTE=RAIZ/'arte_fuente/estudios_klaimyr/catalogo/portavoz_klaimyr/portavoz_klaimyr.blend'


def firma(rig,objetos):
    h=hashlib.sha256()
    for b in rig.data.bones:
        h.update(b.name.encode());h.update(struct.pack('16f',*(x for fila in b.matrix_local for x in fila)))
    for o in sorted(objetos,key=lambda o:o.name):
        h.update(o.name.encode())
        for v in o.data.vertices:
            for g in v.groups:h.update(struct.pack('If',g.group,g.weight))
    return h.hexdigest()


def original(o):
    atributo=o.data.attributes.get('Posicion_antes_acabado_2')
    if atributo is None:
        atributo=o.data.attributes.new('Posicion_antes_acabado_2','FLOAT_VECTOR','POINT')
        for v,a in zip(o.data.vertices,atributo.data):a.vector=v.co
    else:
        for v,a in zip(o.data.vertices,atributo.data):v.co=a.vector


def construir():
    c=json.loads((RAIZ/'arte_fuente/estudios_klaimyr/acabado_portavoz.json').read_text(encoding='utf-8'))
    d=Direccion(json.loads((RAIZ/'arte_fuente/estudios_klaimyr/perfiles/portavoz_klaimyr.json').read_text(encoding='utf-8')))
    raiz=bpy.data.objects['portavoz_klaimyr'];rig=bpy.data.objects['RigPortavoz']
    for o in list(raiz.children_recursive):
        if o.name.startswith('Acabado2_'):bpy.data.objects.remove(o,do_unlink=True)
    objetos=[o for o in raiz.children_recursive if o.type=='MESH' and not mirada_portavoz.es_ojo(o)];contrato=firma(rig,objetos)
    cuerpo=bpy.data.objects['Cuerpo_organico'];escamas=bpy.data.objects['Escamas superpuestas']
    def matriz(o):return raiz.matrix_world.inverted()@o.matrix_world
    def relieve(p):
        x,y,z=p;altura=altura_original(z,d)
        if y<-.25 and 2.15<altura<3.10 and abs(x)<.48:
            peso=(1-suave(.30,.48,abs(x)))*suave(2.15,2.32,altura)*(1-suave(2.90,3.10,altura))
            p.y-=c['relieve_abdomen']*peso*(.55+.45*math.cos((altura-2.15)*math.tau*3))
        return mirada_portavoz.esculpir(angularizar(p,d,c),d,c)
    for o in [cuerpo,escamas]:
        original(o);m=matriz(o);inversa=m.inverted()
        for v in o.data.vertices:v.co=inversa@relieve(m@v.co)
        o.data.update()
    color=cuerpo.data.color_attributes.get('Color');m=matriz(cuerpo)
    respaldo=cuerpo.data.color_attributes.get('Color_antes_acabado_2')
    if respaldo is None:
        respaldo=cuerpo.data.color_attributes.new(name='Color_antes_acabado_2',type='FLOAT_COLOR',domain='POINT')
        for a,b in zip(color.data,respaldo.data):b.color=a.color
    piel=Vector(rgb(c['piel']));crema=Vector(rgb(c['vientre']));placa=Vector(rgb(c['placas']))
    for v,a,b in zip(cuerpo.data.vertices,color.data,respaldo.data):
        p=m@v.co;x,y,z=p;altura=altura_original(z,d);tono=Vector(b.color[:3])
        if altura>3.40 and y<-.23:
            limite=3.74+.21*suave(.06,.31,abs(x))
            claro=(1-suave(limite-.015,limite+.015,altura))*(1-suave(-.48,-.24,y))
            tono=(piel*(.97+.025*math.sin(x*14+z*18))).lerp(crema,claro)
        hombro=suave(.50,.66,abs(x))*suave(2.73,2.97,altura)*(1-suave(3.26,3.36,altura))
        rodilla=math.exp(-((altura-.98)/.15)**4)*suave(.33,.48,abs(x))*(1-suave(.78,.88,abs(x)))
        tono=tono.lerp(placa,min(1,max(hombro,rodilla))*.90)
        a.color=(*tono,1)
    cuerpo.data.color_attributes.active_color=color
    cuerpo.data.color_attributes.render_color_index=list(cuerpo.data.color_attributes).index(color)
    for o in objetos:
        if o.name.startswith('Equipo_Hebilla circular pecho'):
            original(o);mb=matriz(o);inversa=mb.inverted()
            for v in o.data.vertices:
                q=mb@v.co;q.y-=.065;v.co=inversa@q
    for material in bpy.data.materials:
        if not material.use_nodes:continue
        p=material.node_tree.nodes.get('Principled BSDF')
        if not p:continue
        tonos={'Escama Portavoz 0':c['piel'],'Escama Portavoz 1':c['escama_luz'],'Escama Portavoz 2':c['escama_sombra'],'Escama Portavoz 3':c['vientre'],'Escama Portavoz 4':c['placas'],'Membrana cefalica':c['membrana']}
        if material.name in tonos:p.inputs['Base Color'].default_value=(*rgb(tonos[material.name]),1)
        if material.name.startswith(('Piel','Escama','Membrana')):
            p.inputs['Roughness'].default_value=c['rugosidad_piel'];p.inputs['Specular IOR Level'].default_value=.28
        if material.name.startswith(('Iris','Pupila','Ojo')):
            p.inputs['Roughness'].default_value=c['rugosidad_ojo'];p.inputs['Specular IOR Level'].default_value=.30
    # Los reversos hundidos no son visibles; se conserva sólo el casquete exterior.
    if not escamas.get('casquetes_sin_reversos'):
        bm=bmesh.new();bm.from_mesh(escamas.data)
        bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.index%2==1],context='FACES_ONLY')
        bm.to_mesh(escamas.data);bm.free();escamas.data.update();escamas['casquetes_sin_reversos']=True
    vertices=[matriz(cuerpo)@v.co for v in cuerpo.data.vertices];caras=[tuple(p.vertices) for p in cuerpo.data.polygons]
    bvh=BVHTree.FromPolygons(vertices,caras,all_triangles=False)
    # Las placas mantienen su separación de la piel después de aplanar el hocico.
    cuerpo_original=cuerpo.data.attributes['Posicion_antes_acabado_2']
    bvh_original=BVHTree.FromPolygons([matriz(cuerpo)@a.vector for a in cuerpo_original.data],caras,all_triangles=False)
    me=matriz(escamas);inversa=me.inverted();fuente=escamas.data.attributes['Posicion_antes_acabado_2']
    for v,a in zip(escamas.data.vertices,fuente.data):
        p=me@a.vector;altura=altura_original(p.z,d)
        if not (3.45<altura<4.30 and p.y<-.25):continue
        previo,n,_,_=bvh_original.find_nearest(p)
        separacion=max(.002,min(.012,(p-previo).dot(n)))
        apoyo,n,_,distancia=bvh.find_nearest(me@v.co)
        if distancia<.10:v.co=inversa@(apoyo+n*separacion)
    escamas.data.update()
    me=matriz(escamas);normal_local=me.to_3x3().transposed();normales=[]
    for p in escamas.data.polygons:
        centro=sum((me@escamas.data.vertices[i].co for i in p.vertices),Vector())/len(p.vertices)
        apoyo,n,_,_=bvh.find_nearest(centro);geometrica=(me.to_3x3().inverted().transposed()@p.normal).normalized()
        if n is None:n=geometrica
        n=geometrica.lerp(n,c['suavizado_normales_escamas']).normalized()
        normales.extend([tuple((normal_local@n).normalized())]*len(p.loop_indices));p.use_smooth=True
    escamas.data.normals_split_custom_set(normales)

    def material(nombre,hexadecimal):
        o=bpy.data.materials.get(nombre) or bpy.data.materials.new(nombre);o.use_nodes=True;p=o.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*rgb(hexadecimal),1);p.inputs['Roughness'].default_value=.78;return o
    def pieza(nombre,vs,fs,mat,hueso):
        datos=bpy.data.meshes.new(nombre);datos.from_pydata(vs,[],fs);datos.update();o=bpy.data.objects.new('Acabado2_'+nombre,datos);bpy.context.scene.collection.objects.link(o);o.parent=raiz;o.data.materials.append(mat)
        g=o.vertex_groups.new(name=hueso);g.add(list(range(len(vs))),1,'REPLACE');mod=o.modifiers.new('Deformacion Portavoz','ARMATURE');mod.object=rig
        return o
    def proyectar(x,z):
        p,n,_,_=bvh.ray_cast(Vector((x,-3,d.alto(z))),Vector((0,1,0)),5)
        return None if p is None else p+n*.008
    mirada_portavoz.construir(raiz,rig,d,bvh,c,material,pieza)
    # Placas pequeñas con punta: definen cejas y pómulos sin ensanchar el cráneo.
    naranja=material('Placa facial naranja',c['escama_luz']);oscuro=material('Borde facial tostado','8e4928')
    for lado in [-1,1]:
        contorno=[(lado*.080,3.883),(lado*.091,3.899),(lado*.109,3.892),(lado*.099,3.878)]
        vs=[proyectar(x,z) for x,z in contorno]
        if all(v is not None for v in vs):pieza('Narina definida '+str(lado),vs,[(0,1,2,3)],oscuro,'Cabeza')
    for lado in [-1,1]:
        for i in range(3):
            x=lado*(.11+i*.055);z=4.10+i*.025
            contorno=[(x-lado*.045,z+.010),(x-lado*.027,z+.052),(x+lado*.040,z+.033),(x+lado*.061,z-.015),(x,z-.026)]
            vs=[proyectar(a,b) for a,b in contorno]
            if all(v is not None for v in vs):
                centro=sum(vs,Vector())/5;centro.y-=.014
                pieza('Ceja laminar '+str(lado)+' '+str(i),vs+[centro],[(j,(j+1)%5,5) for j in range(5)],naranja,'Cabeza')
    # Costura real del labio y tira de lino que aparecen en la lámina aprobada.
    puntos=[]
    expresion=c.get('expresion_seria',{})
    ancho=expresion.get('boca_ancho',.39)
    if expresion:
        centro_boca=proyectar(0,expresion['boca_centro_z'])
        # Las comisuras terminan en el hocico; un rayo lateral no debe alcanzar el cuello.
        for intento in range(16):
            extremo=proyectar(ancho*.5,expresion['boca_centro_z']-expresion['boca_caida_comisuras'])
            if extremo is not None and extremo.y<=centro_boca.y+expresion['boca_profundidad_maxima']:break
            ancho*=.95
    for i in range(33):
        x=(i/32-.5)*ancho
        altura=expresion.get('boca_centro_z',3.737)-expresion.get('boca_caida_comisuras',.015)*(abs(x)/(ancho*.5))**1.15
        p=proyectar(x,altura)
        if p is not None:puntos.append(p)
    if len(puntos)>2:
        vs=[]
        for p in puntos:vs.extend([p+Vector((0,-.001,-.004)),p+Vector((0,-.001,.004))])
        pieza('Linea del labio',vs,[(j*2,j*2+1,j*2+3,j*2+2) for j in range(len(puntos)-1)],oscuro,'Cabeza')
    vs=[]
    for fila in range(12):
        u=fila/11
        for col in range(5):
            v=(col-2)/2;x=-.22+u*.10+v*.065*(1-u*.30);z=1.95-u*(.65-.08*abs(v));y=-.73-.025*math.sin(v*6+u*8)
            vs.append(d.punto(Vector((x,y,z))))
    lino=pieza('Lazo de lino',vs,[(j*5+i,j*5+i+1,(j+1)*5+i+1,(j+1)*5+i) for j in range(11) for i in range(4)],material('Lino crudo','dac29a'),'Pelvis')
    for p in lino.data.polygons:p.use_smooth=True
    assert firma(rig,objetos)==contrato,'Se modificó el contrato del esqueleto o los pesos'
    ajustar_manos_portavoz.aplicar(raiz,rig,d)
    contrato=firma(rig,objetos)
    raiz['acabado_visual_revision']=c['revision'];raiz['contrato_rig_pesos']=contrato
    bpy.context.preferences.filepaths.save_version=0;bpy.ops.wm.save_as_mainfile(filepath=str(FUENTE))
    exportar(raiz,rig)
    ruta=FUENTE.with_suffix('.json');datos=json.loads(ruta.read_text(encoding='utf-8'));datos.update(revision_visual=c['revision'],acabado='Mirada almendrada bajo cejas afiladas, boca seria y planos faciales; hocico corto y rig conservados',contrato_rig_pesos=contrato)
    ruta.write_text(json.dumps(datos,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print('ACABADO_PORTAVOZ_OK',len(rig.data.bones),contrato,flush=True)


def exportar(raiz,rig):
    bpy.ops.object.select_all(action='DESELECT');raiz.select_set(True);rig.select_set(True);bpy.context.view_layer.objects.active=raiz
    for o in raiz.children_recursive:
        if o.type=='MESH' or o.name=='FocoRostro':o.select_set(True)
    opciones=dict(export_format='GLB',use_selection=True,export_animations=False,export_cameras=False,export_lights=False,export_apply=False,export_skins=True)
    # Godot usa COLOR_0. El respaldo de pintura solo pertenece al archivo editable.
    opciones.update(export_vertex_color='NAME',export_vertex_color_name='Color',export_all_vertex_colors=False)
    bpy.ops.export_scene.gltf(filepath=str(RAIZ/'personajes/modelos/klaimyr/portavoz_jugable.glb'),**opciones)
    rig.select_set(False)
    bpy.ops.export_scene.gltf(filepath=str(RAIZ/'personajes/modelos/klaimyr/catalogo/portavoz_klaimyr.glb'),**{**opciones,'export_apply':True,'export_skins':False})


if __name__=='__main__':
    bpy.ops.wm.open_mainfile(filepath=str(FUENTE));construir()
