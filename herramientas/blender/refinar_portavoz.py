"""Acabado del Portavoz a partir de su referencia frontal; no afecta otros perfiles."""
import bpy, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree


def suave(a,b,v):
    t=max(0,min(1,(v-a)/(b-a)))
    return t*t*(3-2*t)


def pigmento(p,direccion):
    x,y,z=p
    base=Vector(direccion.color('piel',(.60,.18,.035)))
    variacion=.94+.08*math.sin(x*18+z*21)*math.sin(y*19-z*13)
    base*=variacion
    crema=0
    if 1.94<z<3.33 and y<-.29:
        crema=suave(.54,.32,abs(x))*suave(-.26,-.40,y)
    if z>3.32 and y<-.25:
        crema=max(crema,suave(3.88,3.72,z)*suave(-.25,-.52,y))
        crema=max(crema,suave(.18,.35,abs(x))*suave(4.03,3.86,z)*suave(-.28,-.55,y))
    tono=base.lerp(Vector(direccion.color('vientre',(.8,.58,.32))),crema)
    if 3.53<z<3.94 and y<-.65:
        original_z=3.53+(z-3.53)/.82
        nivel=3.758-.035*(abs(x/.945)/.43)**1.2
        linea=math.exp(-((original_z-nivel)/.012)**2)*suave(-.65,-.82,y)*.72
        tono=tono.lerp(Vector(direccion.color('cresta_borde',(.12,.04,.02))),linea)
    return (*tono,1)


def construir(ctx):
    d=ctx['DIRECCION'];p=ctx['PERFIL']
    if not p.get('acabado_portavoz'):return
    anatomia,ropa=ctx['ANATOMIA'],ctx['ROPA'];cuerpo=ctx['cuerpo']
    bvh=BVHTree.FromObject(cuerpo,bpy.context.evaluated_depsgraph_get())
    sup=ctx['superficie'];mat=ctx['material'];curva=ctx['curva']
    colores=[d.color('piel',(.60,.2,.04)),d.color('escama_luz',(.72,.29,.07)),d.color('escama_sombra',(.42,.12,.03)),d.color('vientre',(.8,.58,.3)),d.color('placas_oscuras',(.105,.085,.07))]
    materiales=[mat('Escama Portavoz '+str(i),c,.75) for i,c in enumerate(colores)]
    vertices=[];caras=[];indices=[];cantidad=0
    def escama(centro,normal,ancho,alto,indice,relieve=.012):
        nonlocal cantidad
        normal=normal.normalized()
        vertical=Vector((0,0,1));vertical-=normal*vertical.dot(normal)
        if vertical.length<.1:vertical=Vector((0,1,0));vertical-=normal*vertical.dot(normal)
        vertical.normalize();horizontal=vertical.cross(normal).normalized()
        contorno=[(-.48,.17),(-.32,.48),(.30,.48),(.49,.16),(.29,-.30),(0,-.61),(-.29,-.30)]
        borde=[]
        for x,z in contorno:
            q=centro+horizontal*x*ancho+vertical*z*alto
            apoyo,n,_,distancia=bvh.find_nearest(q)
            # Descartar placas que cruzarían una articulación o el hueco entre las piernas.
            if apoyo is None or distancia>.045 or n.dot(normal)<.75:return
            borde.append(tuple(apoyo+n*.003))
        inicio=len(vertices)
        vertices.extend(borde)
        vertices.append(tuple(centro+normal*relieve))
        vertices.append(tuple(centro-normal*.003))
        for i in range(7):
            tri=(inicio+i,inicio+(i+1)%7,inicio+7)
            v0,v1,v2=[Vector(vertices[j]) for j in tri]
            if (v1-v0).cross(v2-v0).dot(normal)<0:tri=tuple(reversed(tri))
            reverso=(inicio+(i+1)%7,inicio+i,inicio+8)
            v0,v1,v2=[Vector(vertices[j]) for j in reverso]
            if (v1-v0).cross(v2-v0).dot(normal)>0:reverso=tuple(reversed(reverso))
            caras.extend([tri,reverso])
            indices.extend([indice,indice])
        cantidad+=1
    def anillo(centro,radio,ancho,alto,fila,oscuro=False,eje=None):
        eje=Vector((0,0,1)) if eje is None else eje.normalized()
        u=eje.cross(Vector((0,1,0)))
        if u.length<.1:u=eje.cross(Vector((1,0,0)))
        u.normalize();v=eje.cross(u).normalized()
        for j in range(10):
            a=math.tau*(j+(fila%2)*.5)/10;n=u*math.cos(a)+v*math.sin(a)
            inicio=centro+n*radio
            q,normal,_,distancia=bvh.ray_cast(inicio,-n,radio*1.65)
            if q is None or (q-centro).length>radio*.92:continue
            tono=4 if oscuro else (fila*13+j*7)%3
            escama(q,normal,ancho,alto,tono)
    # Filas escalonadas en el torso, con placas claras en el vientre.
    for atras in [False,True]:
        for fila in range(14):
            z=2.06+fila*.091
            for col in range(13):
                x=(col-6+(fila%2)*.5)*.105
                if abs(x)>.62:continue
                origen=Vector((x,3 if atras else -3,d.alto(z)))
                q,n,_,_=bvh.ray_cast(origen,Vector((0,-1 if atras else 1,0)),5)
                if q is None:continue
                indice=3 if not atras and abs(x)<.40 else (col+fila*2)%3
                escama(q,n,.125,.135,indice)
    for lado in [-1,1]:
        for fila in range(16):
            z=1.76+fila*.105;x=lado*(1.19-(z-1.76)*.31)*p['brazos_pos']
            anillo(Vector((x,-.06,d.alto(z))),.62,.16,.15,fila,z>2.84)
        for fila in range(14):
            z=.26+fila*.112;x=lado*(.70-(z-.26)*.105)*p['piernas_sep']
            anillo(Vector((x,.01,d.alto(z))),.70,.19,.17,fila,.83<z<1.12)
    # El ancho final del cráneo difiere del hocico: proyectar cada región por separado.
    centros_cara=[]
    for fila in range(8):
        z=4.025+fila*.032
        for col in range(12):
            x=(col-5.5+(fila%2)*.5)*.050
            if z>4.15 and abs(x)>.22:continue
            centros_cara.append((x,z,.060,.048,(col+fila)%3))
    for fila in range(4):
        for col in range(5):
            centros_cara.append(((col-2+(fila%2)*.3)*.044,3.785+fila*.029,.051,.041,(fila+col)%3))
    for fila in range(3):
        for col in range(9):
            x=(col-4+(fila%2)*.4)*.047
            if abs(x)<.11:continue
            centros_cara.append((x,3.59+fila*.027,.054,.040,3))
    for x,z,ancho,alto,indice in centros_cara:
        q,n,_,_=bvh.ray_cast(Vector((x,-3,d.alto(z))),Vector((0,1,0)),4)
        if q is None or n.y>-.2:continue
        escama(q,n,ancho,alto,indice,.0045)
    puntos=[d.punto(d.cola(Vector(q)),True) for q in ctx['puntos_cola']]
    for segmento in range(1,len(puntos)-1):
        a,b=puntos[segmento:segmento+2]
        for fila in range(5):
            t=fila/5;centro=a.lerp(b,t)
            anillo(centro,.63-segmento*.067,.15,.16,fila+segmento,eje=b-a)
    datos=bpy.data.meshes.new('Escamas Portavoz');datos.from_pydata(vertices,[],caras);datos.update()
    objeto=bpy.data.objects.new('Escamas superpuestas',datos);bpy.context.scene.collection.objects.link(objeto)
    for m in materiales:datos.materials.append(m)
    for cara,indice in zip(datos.polygons,indices):cara.material_index=indice
    anatomia.append(objeto)
    # Sustituir los cuernos redondos por hojas afiladas en dos capas radiales.
    for o in list(anatomia):
        if o.name.startswith(('Corona cefalica','Cresta barrida')):
            anatomia.remove(o);bpy.data.objects.remove(o,do_unlink=True)
    membrana=mat('Membrana cefalica',d.color('cresta_membrana',(.55,.13,.025)),.8)
    nervadura=mat('Borde y nervios cefalicos',d.color('cresta_borde',(.15,.04,.014)),.8)
    borde=[];raices=[]
    angulo_max=p.get('melena_angulo',110)
    def caida(q,a,intensidad=1):
        q=q.copy();q.z-=p.get('melena_caida',0)*suave(75,angulo_max,abs(math.degrees(a)))*intensidad
        return q
    for i in range(81):
        a=math.radians(-angulo_max+angulo_max*2*i/80)
        t=(i%10)/10
        radio=.80-.22*math.sin(math.pi*t)**.65
        radial=Vector((math.sin(a)*1.32,0,math.cos(a)*.72))
        centro=Vector((0,.13,4.02))
        borde.append(caida(centro+radial*radio+Vector((0,.11,0)),a))
        raices.append(centro+radial*.27)
    vertices_mem=[]
    for fila in range(6):
        t=fila/5
        for raiz,punta in zip(raices,borde):
            q=raiz.lerp(punta,t);q.y-=.025*math.sin(t*math.pi)
            vertices_mem.append(tuple(d.punto(q,True)))
    caras_mem=[(j*81+i,j*81+i+1,(j+1)*81+i+1,(j+1)*81+i) for j in range(5) for i in range(80)]
    anatomia.append(sup('Corona membranosa dentada',vertices_mem,caras_mem,membrana,.024,0))
    anatomia.append(curva('Borde dentado cefalico',[d.punto(q,True) for q in borde],.009,nervadura))
    for i in range(0,81,10):
        puntos=[d.punto(raices[i].lerp(borde[i],t)+Vector((0,-.016,0)),True) for t in [0,.4,.75,1]]
        anatomia.append(curva('Nervadura cefalica '+str(i),puntos,.012,nervadura))
    for capa in range(1,3):
        total=9 if capa==1 else 7
        for i in range(total):
            a=math.radians(-angulo_max+angulo_max*2*i/(total-1))
            radial=Vector((math.sin(a)*1.32,0,math.cos(a)*.72));tangente=Vector((math.cos(a),0,-math.sin(a)))
            centro=Vector((0,.10-capa*.09,4.02));raiz=centro+radial*(.23+capa*.015)
            largo=(.34 if capa==1 else .22)*(1+.08*math.sin(i*2.4));ancho=.16 if capa==1 else .12
            punta=raiz+radial*largo+Vector((0,.15,0))
            contorno=[raiz-tangente*ancho*.32,raiz+radial*largo*.44-tangente*ancho*.75,punta,raiz+radial*largo*.65+tangente*ancho*.48,raiz+radial*largo*.22+tangente*ancho*.65]
            cresta=[d.punto(caida(q,a,.75),True) for q in contorno];cresta.append(d.punto(caida(raiz+radial*largo*.42+Vector((0,-.09,0)),a,.75),True))
            o=sup('Cresta laminar '+str(capa)+'_'+str(i),[tuple(q) for q in cresta],[(j,(j+1)%5,5) for j in range(5)],materiales[(i+capa)%3],.025,0)
            anatomia.append(o)
    # Nervaduras oscuras, como las de la aleta ilustrada.
    for o in anatomia:
        if 'radio_' in o.name:
            o.data.materials.clear();o.data.materials.append(materiales[2])
    # Tela dividida y bordes irregulares en lugar de un único paño rectangular.
    for o in list(ropa):
        if o.name in ['Pano frontal','Hebilla tahalí','Hebilla del cinturon','Aguja de hebilla'] or o.name.startswith(('Venda de ','Broche del chaleco')):
            ropa.remove(o);bpy.data.objects.remove(o,do_unlink=True)
    for nombre,x,z,radio in [('pecho',-.40,3.12,.10),('cintura',.22,2.045,.12)]:
        centro,normal,_,_=bvh.ray_cast(Vector((x,-3,d.alto(z))),Vector((0,1,0)),4)
        if centro is not None:
            puntos=[]
            for i in range(33):
                a=math.tau*i/32;q=centro+Vector((math.cos(a)*radio,-.070,math.sin(a)*radio))
                puntos.append(q)
            ropa.append(curva('Hebilla circular '+nombre,puntos,.018,ctx['METAL']))
    for lado in [-1,1]:
        verts=[]
        for fila in range(10):
            t=fila/9
            for col in range(7):
                u=(col-3)/3;x=lado*.14+u*.23*(1-.30*t)+lado*t*.09
                z=1.98-t*(.91-.10*abs(u)+.07*math.sin(col*2.3+lado))
                y=-.66-.035*math.sin(u*8+t*3)
                verts.append(tuple(d.punto(Vector((x,y,z)))))
        caras_p=[(j*7+i,j*7+i+1,(j+1)*7+i+1,(j+1)*7+i) for j in range(9) for i in range(6)]
        ropa.append(sup('Pano dividido '+str(lado),verts,caras_p,ctx['TELA'],.025,1))
    for lado in [-1,1]:
        for tipo,cx,cy,inicio,radio in [('muneca',lado*1.17*p['brazos_pos'],-.14,1.83,.18*p['brazos_grosor']),('tobillo',lado*.68*p['piernas_sep'],-.02,.32,.22*p['piernas_grosor'])]:
            verts=[]
            for i in range(85):
                a=math.tau*3*i/84
                for delta in [-.040,.040]:
                    z=inicio+.28*i/84+delta
                    verts.append(tuple(d.punto(Vector((cx+radio*math.cos(a),cy+radio*math.sin(a),z)))))
            ropa.append(sup('Venda tejida '+tipo+' '+str(lado),verts,[(i*2,i*2+1,i*2+3,i*2+2) for i in range(84)],ctx['CREMA'],.014,1))
    cuerpo['acabado']='Escamas laminares, cresta radial y rostro del diseño frontal del Portavoz'
    cuerpo['escamas_superpuestas']=cantidad
    print('PORTAVOZ_REFINADO',cantidad,'escamas; cresta laminar doble; telas y vendas',flush=True)
