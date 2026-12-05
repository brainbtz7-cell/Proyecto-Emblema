"""Expresión del diseño aprobado: ojos almendrados, arco supraocular y boca sobria."""
import bpy, math
from mathutils import Vector
from hocicos_klaimyr import altura_original, suave


def es_ojo(objeto):
    return objeto.name.startswith(('Ojo_','Iris_','Pupila_'))


def esculpir(p,direccion,configuracion):
    q=p.copy();c=configuracion.get('expresion_seria')
    if not c:return q
    x,y,z=q;altura=altura_original(z,direccion)
    anterior=1-suave(-.28,-.02,y)
    ceja=math.exp(-((abs(x)-.23)/.12)**4-((altura-4.065)/.065)**4)*anterior
    q.y+=c['retraer_ceja']*ceja
    # Adaptar la propia piel de la órbita anterior a la abertura estrecha, sin una placa superpuesta.
    orbital=math.exp(-((abs(x)-c['centro_ojo_x'])/.105)**4)*(1-suave(.075,.135,abs(altura-c['altura_orbita_original'])))*anterior
    nueva_altura=c['altura_ojo']+(altura-c['altura_orbita_original'])*c['compresion_orbita']
    q.z+=(direccion.alto(nueva_altura)-q.z)*orbital
    menton=suave(3.36,3.46,altura)*(1-suave(3.62,3.80,altura))*(1-suave(-.53,-.30,y))
    q.z+=c['acortar_menton']*menton
    return q


def construir(raiz,rig,direccion,bvh,configuracion,material,pieza):
    c=configuracion.get('expresion_seria')
    if not c:return
    for o in list(raiz.children_recursive):
        if o.type=='MESH' and es_ojo(o):bpy.data.objects.remove(o,do_unlink=True)
    orbita=material('Orbita profunda Portavoz',c['orbita'])
    iris=material('Ambar del Portavoz',c['iris'])
    negro=material('Pupila Portavoz','19120c')
    ceja=material('Arco supraocular Portavoz',c['ceja'])
    borde=material('Parpado inferior Portavoz','a45126')
    for m in [iris,negro]:
        p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Roughness'].default_value=.42;p.inputs['Specular IOR Level'].default_value=.22

    def superficie(lado,x,z,profundidad=0):
        p,n,_,_=bvh.ray_cast(Vector((lado*x,-3,direccion.alto(z))),Vector((0,1,0)),5)
        y=-.81+.50*x
        if p is not None:y=min(y,p.y-.004)
        return Vector((lado*x,y-profundidad,direccion.alto(z)))

    def lente(lado,nombre,ancho,alto,profundidad,mat):
        cont=[]
        for mitad in [1,-1]:
            for i in (range(17) if mitad==1 else range(1,16)):
                t=i/16 if mitad==1 else 1-i/16
                x=c['centro_ojo_x']+(t-.5)*ancho
                z=c['altura_ojo']+(x-c['centro_ojo_x'])*c['inclinacion_ojo']
                z+=mitad*alto*.5*math.sin(math.pi*t)**.8
                cont.append(superficie(lado,x,z,profundidad))
        centro=superficie(lado,c['centro_ojo_x'],c['altura_ojo'],profundidad+.008)
        o=pieza('Ojo nuevo',cont+[centro],[(i,(i+1)%len(cont),len(cont)) for i in range(len(cont))],mat,'Cabeza')
        o.name=nombre+'_'+str(lado)
        for p in o.data.polygons:p.use_smooth=True
        return o

    for lado in [-1,1]:
        lente(lado,'Ojo',c['ancho_ojo'],c['alto_ojo'],.004,orbita)
        lente(lado,'Iris',c['ancho_ojo']*.88,c['alto_ojo']*.75,.009,iris)
        # Pupila vertical recortada dentro de la abertura, sin un globo saliente.
        cx=c['centro_ojo_x'];z=c['altura_ojo'];h=c['alto_ojo']*.27
        cont=[superficie(lado,cx-.006,z-h,.024),superficie(lado,cx-.008,z,.027),superficie(lado,cx-.004,z+h,.024),superficie(lado,cx+.005,z+h*.65,.024),superficie(lado,cx+.007,z-h*.65,.024)]
        o=pieza('Pupila nueva',cont,[(0,1,2,3,4)],negro,'Cabeza');o.name='Pupila_'+str(lado)
        # Párpados con esquina interior baja y punta exterior alta, como en la lámina.
        contorno=[(.150,3.977),(.231,4.012),(.312,4.034),(.329,4.068),(.240,4.071),(.154,4.027)]
        vs=[superficie(lado,x,z,.025) for x,z in contorno]
        centro=sum(vs,Vector())/len(vs);centro.y-=.018
        pieza('Ceja afilada '+str(lado),vs+[centro],[(i,(i+1)%6,6) for i in range(6)],ceja,'Cabeza')
        vs=[]
        for i in range(17):
            t=i/16;x=cx+(t-.5)*c['ancho_ojo'];zz=z+(x-cx)*c['inclinacion_ojo']-c['alto_ojo']*.5*math.sin(math.pi*t)**.8
            vs.extend([superficie(lado,x,zz,.012),superficie(lado,x,zz-.009,.010)])
        pieza('Borde ocular inferior '+str(lado),vs,[(i*2,i*2+1,i*2+3,i*2+2) for i in range(16)],borde,'Cabeza')
    for o in raiz.children_recursive:
        if o.type=='MESH' and (es_ojo(o) or o.name.startswith(('Acabado2_Ceja afilada','Acabado2_Borde ocular','Acabado2_Encaje ocular'))):
            if sum(p.normal.y for p in o.data.polygons)>0:o.data.flip_normals();o.data.update()
        if o.type=='MESH' and es_ojo(o):
            assert all(abs(sum(g.weight for g in v.groups)-1)<1e-6 for v in o.data.vertices)
            assert o.vertex_groups[0].name=='Cabeza'
    raiz['ojos_revision']=4
