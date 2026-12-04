"""Biblioteca original para la muestra de Junco. Blender --background --python este_archivo.

Metros reales; frente -Y en Blender / +Z en Godot. Semilla fija y materiales PBR.
No descarga ni transforma modelos ajenos. La referencia guía composición y oficios.
"""
import bpy, math, random, pathlib, json, hashlib
from mathutils import Vector

RAIZ = pathlib.Path(__file__).resolve().parents[2]
SALIDA = RAIZ / 'mundo/junco_muestra/modelos'
FUENTE = RAIZ / 'arte_fuente/junco_muestra'
SALIDA.mkdir(parents=True, exist_ok=True)
FUENTE.mkdir(parents=True, exist_ok=True)
random.seed(3122026)
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)

def color(h):
    c=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return tuple(v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4 for v in c)

def material(nombre, h, textura=None, metal=0):
    m=bpy.data.materials.new(nombre); m.diffuse_color=(*color(h),1)
    m.use_nodes=True; n=m.node_tree.nodes.get('Principled BSDF')
    n.inputs['Base Color'].default_value=m.diffuse_color
    n.inputs['Roughness'].default_value=.84; n.inputs['Metallic'].default_value=metal
    if textura:
        for sufijo, entrada in [('color','Base Color'),('normal','Normal')]:
            ruta=RAIZ/'mundo/junco_muestra/texturas'/f'{textura}_{sufijo}.png'
            if not ruta.exists():continue
            tex=m.node_tree.nodes.new('ShaderNodeTexImage');tex.image=bpy.data.images.load(str(ruta),check_existing=True)
            if sufijo=='normal':
                tex.image.colorspace_settings.name='Non-Color'
                normal=m.node_tree.nodes.new('ShaderNodeNormalMap');normal.inputs['Strength'].default_value=.65
                m.node_tree.links.new(tex.outputs['Color'],normal.inputs['Color']);m.node_tree.links.new(normal.outputs['Normal'],n.inputs[entrada])
            else:m.node_tree.links.new(tex.outputs['Color'],n.inputs[entrada])
    return m

M = [material('Madera_salina','807052','madera'), material('Madera_corte','a68a59'),
     material('Paja_dorada','c6a867','paja'),material('Paja_sombra','897040'),
     material('Junco_tejido','9c8d5d','junco'),material('Soga_lino','b6a17a'),
     material('Tela_cruda','c3b58f'),material('Ceramica_tierra','8f634b'),
     material('Hierro_oscuro','514e43',metal=.6),material('Corteza','63563b','madera'),
     material('Hoja_salvia','526d3d'),material('Hoja_oliva','7b8447'),material('Hoja_profunda','3a5434'),
     material('Junco_verde','818851'),material('Espadana','5c4b32'),material('Roca_costera','85877d','piedra'),material('Ventana_sombra','2c3028')]

class Malla:
    def __init__(self): self.v=[]; self.f=[]; self.mi=[]; self.uv=[]
    def cara(self, puntos, mat, uvs=None):
        base=len(self.v);self.v.extend(puntos);self.f.append(tuple(range(base,base+len(puntos))))
        self.mi.append(mat);self.uv.append(uvs or [(p[0],p[2]) for p in puntos])
    def caja(self,c,d,mat):
        x,y,z=c;a,b,h=[v/2 for v in d]
        v=[(x+i*a,y+j*b,z+k*h) for k in [-1,1] for j in [-1,1] for i in [-1,1]]
        for f in [(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)]:self.cara([v[i] for i in f],mat)
    def palo(self,a,b,r,mat,r2=None,lados=9):
        a,b=Vector(a),Vector(b);e=(b-a).normalized();u=e.cross(Vector((0,1,0)))
        if u.length<.01:u=e.cross(Vector((1,0,0)))
        u.normalize();v=e.cross(u);r2=r if r2 is None else r2
        anillos=[[p+(u*math.cos(i*math.tau/lados)+v*math.sin(i*math.tau/lados))*rad for i in range(lados)] for p,rad in [(a,r),(b,r2)]]
        for i in range(lados):
            j=(i+1)%lados
            self.cara([anillos[0][i],anillos[0][j],anillos[1][j],anillos[1][i]],mat,[(i/lados,0),(j/lados,0),(j/lados,(b-a).length),(i/lados,(b-a).length)])
        self.cara(list(reversed(anillos[0])),mat);self.cara(anillos[1],mat)
    def cinta(self,a,b,ancho,mat):
        a,b=Vector(a),Vector(b);u=Vector((b.y-a.y,a.x-b.x,0)).normalized()*ancho
        medio=a.lerp(b,.56)+Vector((0,0,ancho*.8))
        self.cara([a-u*.4,medio-u,b,medio+u,a+u*.4],mat)
        self.cara([a+u*.4,medio+u,b,medio-u,a-u*.4],mat)
    def objeto(self,nombre,padre=None):
        m=bpy.data.meshes.new(nombre);m.from_pydata(self.v,[],self.f);m.update()
        for mat in M:m.materials.append(mat)
        uv=m.uv_layers.new(name='UVMap')
        for i,p in enumerate(m.polygons):
            p.material_index=self.mi[i]
            for j,l in enumerate(p.loop_indices):uv.data[l].uv=self.uv[i][j]
        o=bpy.data.objects.new(nombre,m);bpy.context.collection.objects.link(o);o.parent=padre
        return o

def raiz(n):
    o=bpy.data.objects.new(n,None);bpy.context.collection.objects.link(o);return o

def soga(m,p,r=.14):
    x,y,z=p
    for k in range(4):
        for i in range(12):
            a=i*math.tau/12;b=(i+1)*math.tau/12
            m.palo((x+r*math.cos(a),y+r*math.sin(a),z+k*.033),(x+r*math.cos(b),y+r*math.sin(b),z+k*.033),.014,5,lados=5)

def techo(padre,w,d,base,alto,nombre='Techo'):
    m=Malla();hx=w*.5;hy=d*.5;fin=hx-hy*.63
    def punto(x,y):
        pendiente=max(abs(y)/hy,max(0,(abs(x)-fin)/(hx-fin)))
        return (x,y,base+alto*(1-pendiente)+.045*math.sin(x*3.2+y*4.9))
    # Cuatro faldones; tiras y haces de paja construyen el borde y la superficie.
    caras=[((-hx,-hy),(hx,-hy),(fin,0),(-fin,0)),((hx,hy),(-hx,hy),(-fin,0),(fin,0)),((-hx,hy),(-hx,-hy),(-fin,0),(-fin,0)),((hx,-hy),(hx,hy),(fin,0),(fin,0))]
    for c in caras:
        A,B,C,D=[Vector((x,y,0)) for x,y in c]
        for fila in range(7):
            f0=fila/7;f1=min(1,(fila+1.32)/7)
            a=A.lerp(D,f0);b=B.lerp(C,f0);c1=A.lerp(D,f1);d1=B.lerp(C,f1)
            cantidad=max(8,int((b-a).length*11))
            for k in range(cantidad):
                t0=k/cantidad;t1=(k+1)/cantidad
                pts=[]
                for v,t in [(a,t0),(a,t1),(c1,t1),(c1,t0)]:
                    u=v.lerp(b if v==a else d1,t)
                    x,y,z=punto(u.x,u.y);pts.append((x,y,z+.03*(7-fila)))
                # Tejido bajo los tallos: evita agujeros y siluetas de lámina.
                m.cara(pts,2,[(t0*w,f0*2),(t1*w,f0*2),(t1*w,f1*2),(t0*w,f1*2)])
                for j in range(3):
                    t=(k+random.random())/cantidad
                    inicio=A.lerp(D,f1).lerp(B.lerp(C,f1),t)
                    finp=A.lerp(D,max(0,f0-random.uniform(.018,.075))).lerp(B.lerp(C,max(0,f0-.03)),t)
                    a3=Vector(punto(inicio.x,inicio.y))+Vector((0,0,.12+(7-fila)*.018))
                    b3=Vector(punto(finp.x,finp.y))+Vector((0,0,random.uniform(.03,.12)))
                    if fila==0:b3.z-=random.uniform(.03,.20)
                    m.cinta(a3,b3,random.uniform(.018,.038),random.choices([2,3,1],[.79,.15,.06])[0])
    # Espesor oscuro del alero y cumbrera de madera, atada con soga.
    for s in [-1,1]:
        m.palo((-hx,s*hy,base-.08),(hx,s*hy,base-.08),.12,3)
    m.palo((-fin-.6,0,base+alto+.20),(fin+.6,0,base+alto+.20),.13,0)
    for x in range(-int(fin),int(fin)+1,2):soga(m,(x,0,base+alto+.10),.17)
    return m.objeto(nombre,padre)

def vasija(m,p,r=.30,h=.65,mat=7):
    x,y,z=p; perfil=[(0,.64),(.08,.9),(.23,1.06),(.62,1),(.84,.6),(.95,.48),(1,.50)]
    for i in range(len(perfil)-1):
        for j in range(16):
            puntos=[]
            for k,t in [(i,j),(i,j+1),(i+1,j+1),(i+1,j)]:
                a=t*math.tau/16;zz,rr=perfil[k];puntos.append((x+math.cos(a)*r*rr,y+math.sin(a)*r*rr,z+zz*h))
            m.cara(puntos,mat)
    m.palo((x,y,z+h-.04),(x,y,z+h-.03),r*.40,3,lados=16)

def cesto(m,p,r=.32,h=.48):
    x,y,z=p
    for i in range(22):
        a=i*math.tau/22;m.palo((x+math.cos(a)*r*.7,y+math.sin(a)*r*.7,z),(x+math.cos(a)*r,y+math.sin(a)*r,z+h),.018,4,lados=5)
    for k in range(11):
        zz=h*k/10;rr=r*(.7+.3*k/10)
        for i in range(22):
            a=i*math.tau/22;b=(i+1)*math.tau/22
            m.palo((x+math.cos(a)*rr,y+math.sin(a)*rr,z+zz),(x+math.cos(b)*rr,y+math.sin(b)*rr,z+zz),.018,5,lados=4)

def barril(m,p,r=.35,h=.8):
    x,y,z=p
    for j in range(16):
        a=j*math.tau/16;b=(j+.94)*math.tau/16
        for k in range(5):
            puntos=[]
            for altura,angulo in [(k/5,a),(k/5,b),((k+1)/5,b),((k+1)/5,a)]:
                rr=r*(.83+.17*math.sin(altura*math.pi));puntos.append((x+rr*math.cos(angulo),y+rr*math.sin(angulo),z+altura*h))
            m.cara(puntos,0)
    for altura in [.13,.77]:
        rr=r*(.83+.17*math.sin(altura*math.pi))+.015
        for j in range(16):
            a=j*math.tau/16;b=(j+1)*math.tau/16
            m.palo((x+rr*math.cos(a),y+rr*math.sin(a),z+altura*h),(x+rr*math.cos(b),y+rr*math.sin(b),z+altura*h),.025,8,lados=5)
    m.palo((x,y,z+h-.04),(x,y,z+h),r*.82,0,lados=16)

def casa(nombre,w,d,principal=False,uso='vivienda'):
    root=raiz(nombre);m=Malla();piso=.82;alero=piso+2.85
    # Entablado y pilotes visibles, no un bloque macizo.
    for i in range(int((w+.8)/.22)):
        x=-(w+.8)/2+i*.22;m.caja((x,-1.05,piso-.09),(.205,d+2.7,.16),0)
    for x in [-w/2,0,w/2]:
        for y in [-d/2-2,d/2]:
            m.palo((x,y,-.12),(x,y,piso+.02),.14,0)
    for y in [-d/2-.7,d/2-.15]:
        m.palo((-w/2,y,.14),(w/2,y,.65),.065,0)
    for x in [-w/2,w/2]:
        for y in [-d/2,d/2]:
            m.palo((x,y,piso),(x,y,alero+.16),.12,0)
            soga(m,(x,y,alero-.15))
        for y in [-d/2-.12,d/2]:m.palo((-w/2,y,piso+.1),(w/2,y,piso+.1),.1,0)
        m.palo((x,-d/2,alero),(x,d/2,alero),.105,0)
    # Tres paredes; frente central abierto de verdad y laterales tejidos.
    m.caja((0,d/2,piso+1.4),(w,.12,2.8),4)
    for s in [-1,1]:
        m.caja((s*w/2,0,piso+1.4),(.12,d,2.8),4)
        m.caja((s*(w/4+.65),-d/2,piso+1.4),(w/2-1.3,.12,2.8),4)
        for y in range(int(d*6)+1):m.palo((s*w/2+.02,-d/2+y/6,piso+.12),(s*w/2+.02,-d/2+y/6,alero-.1),.018,1,lados=5)
        for x in range(max(1,int((w/2-1.3)*7))):
            xx=s*(1.35+x/7);m.palo((xx,-d/2-.08,piso+.1),(xx,-d/2-.08,alero),.025,1,lados=5)
    for z in [piso+.18,piso+1.3,alero-.08]:
        m.palo((-w/2,-d/2-.12,z),(-1.36,-d/2-.12,z),.065,0)
        m.palo((1.36,-d/2-.12,z),(w/2,-d/2-.12,z),.065,0)
        m.palo((-w/2,d/2,z),(w/2,d/2,z),.065,0)
        for x in [-w/2,w/2]:m.palo((x,-d/2,z),(x,d/2,z),.065,0)
    for x in [-1.4,1.4]:m.palo((x,-d/2,piso),(x,-d/2,alero),.1,0)
    m.palo((-1.4,-d/2,alero-.2),(1.4,-d/2,alero-.2),.10,0)
    # Galería, dos barandales y escalera central de 5 peldaños bajos.
    for x in [-w/2,w/2]:
        m.palo((x,-d/2-2.1,.1),(x,-d/2-2.1,alero-.22),.11,0)
        m.palo((x,-d/2-2.1,piso+1),(x,-d/2,piso+1),.06,0)
    for s in [-1,1]:m.palo((s*1.65,-d/2-2.2,piso+1),(s*w/2,-d/2-2.2,piso+1),.065,0)
    for i in range(5):
        m.caja((0,-d/2-2.1-(5-i)*.33,(i+1)*piso/5-.065),(2.65,.37,.13),0)
    for s in [-1,1]:m.palo((s*1.35,-d/2-3.75,.1),(s*1.35,-d/2-2.15,piso+.05),.07,0)
    m.objeto('Estructura',root)
    techo(root,w+2,d+2,alero,2.25 if principal else 1.75)
    # Cubierta de galería independiente, también de paja, con poca pendiente.
    gal=Malla()
    for i in range(int((w+1)*22)):
        x=-(w+1)/2+i/22
        gal.cinta((x,-d/2+.25,alero+.2),(x,-d/2-2.7,alero-.55),.033,2 if i%6 else 3)
    gal.objeto('CubiertaGaleria',root)
    # Mostrador, estantes, postigos y objetos de oficio sin recompensas nuevas.
    m=Malla()
    if principal and uso!='servicio':
        m.caja((0,-d/2+.55,piso+.82),(2.5,.75,.10),0)
        for x in [-1.1,1.1]:m.caja((x,-d/2+.55,piso+.4),(.12,.7,.8),0)
        for i in range(7):vasija(m,(-1.05+i*.34,-d/2+.5,piso+.88),.12,.28+random.random()*.12)
        for i in range(5):
            cesto(m,(-w/2+.65+i*.65,-d/2-1.0,piso),.24,.45)
            vasija(m,(w/2-.7-i*.48,-d/2-1.05,piso),.2,.5)
    elif uso!='servicio':
        # Puerta cerrada decorativa: colisión coincide con ella.
        for x in range(10):m.caja((-1.15+x*.25,-d/2-.07,piso+1.25),(.235,.09,2.5),0)
        m.palo((-1.22,-d/2-.15,piso+.5),(1.22,-d/2-.15,piso+2.1),.055,1)
        cesto(m,(-w/2+.7,-d/2-1,piso));vasija(m,(w/2-.7,-d/2-1,piso))
    m.objeto('Utileria',root)
    m=Malla()
    for s in [-1,1]:
        # Postigos y marco profundo, sobre la pared lateral; no puertas falsas.
        x=s*(w/2+.085);z=piso+1.5
        m.caja((x,0,z),(.05,1.15,1.05),16)
        for yy in [-.66,.66]:m.palo((x,yy,z-.62),(x,yy,z+.62),.06,0)
        for zz in [z-.62,z+.62]:m.palo((x,-.69,zz),(x,.69,zz),.06,0)
        m.palo((x,0,z-.56),(x,0,z+.55),.035,1)
        m.caja((x+s*.10,.90,z),(.08,.40,1.10),0)
    m.objeto('Postigos',root)
    if principal and uso!='servicio':
        # Anexo de trabajo: rompe la simetría y da a la casa una silueta propia.
        m=Malla()
        for x in [w/2+.35,w/2+3.1]:
            for y in [-d/2+.2,d/2-.2]:m.palo((x,y,0),(x,y,2.65 if x>w/2+1 else 3.4),.085,0)
        for y in [-d/2,d/2]:m.palo((w/2,y,3.45),(w/2+3.3,y,2.55),.07,0)
        for k in range(100):
            y=-d/2+k*d/100
            m.cinta((w/2-.15,y,3.55),(w/2+3.4,y,2.55),.04,2 if k%5 else 3)
        for i in range(4):
            cesto(m,(w/2+.65+i*.6,-d/2+.5,0),.26,.55)
            vasija(m,(w/2+.65+i*.6,d/2-.6,0),.26,.6)
        barril(m,(w/2+1,-.5,0));barril(m,(w/2+2.15,.6,0),.3,.65)
        m.objeto('AnexoDeTrabajo',root)
    return root

def arbol():
    root=raiz('ArbolCostero');m=Malla()
    ramas=[]
    for i in range(7):
        a=i*math.tau/7; m.palo((math.cos(a)*.9,math.sin(a)*.9,0),(.07,0,.8),.07,9,.13)
    m.palo((0,0,0),(.18,.05,2.7),.24,9,.14)
    for i in range(19):
        a=i*2.399;altura=2.1+i*.105;r=1.15 if i<12 else .9
        p=(math.cos(a)*r,math.sin(a)*r,altura+.8);m.palo((.12,.04,altura-.5),p,.07,9,.025)
        ramas.append(p)
    for p in ramas:
        for i in range(115):
            a=random.random()*math.tau;r=random.random()**.45*1.0
            q=Vector(p)+Vector((math.cos(a)*r,math.sin(a)*r,random.uniform(-.45,.55)))
            d=Vector((math.cos(a+1.2),math.sin(a+1.2),random.uniform(-.6,.6)))*random.uniform(.17,.30)
            m.cinta(q-d,q+d,random.uniform(.055,.095),random.choice([10,10,11,12]))
    m.objeto('CopaYTronco',root);return root

def mata():
    root=raiz('Matorral');m=Malla()
    for i in range(27):
        a=i*2.399;r=random.uniform(.12,.7);p=Vector((math.cos(a)*r,math.sin(a)*r,random.uniform(.5,1.05)))
        m.palo((0,0,0),p,.013,9,.007,lados=5)
        for j in range(20):
            q=p*random.uniform(.5,1)+Vector((random.uniform(-.3,.3),random.uniform(-.3,.3),random.uniform(-.1,.25)))
            d=Vector((random.uniform(-.13,.13),random.uniform(-.13,.13),.06))
            m.cinta(q-d,q+d,.045,random.choice([10,11,12]))
    m.objeto('Hojas',root);return root

def juncos():
    root=raiz('Juncal');m=Malla()
    for i in range(38):
        a=random.random()*math.tau;r=random.random()**.5*.7;x,y=math.cos(a)*r,math.sin(a)*r;h=random.uniform(.6,1.6)
        m.palo((x,y,0),(x+.09,y,h),.014,13,.007,lados=5)
        if i%3==0:m.palo((x+.09,y,h-.28),(x+.09,y,h+.07),.044,14,lados=7)
        for k in [-1,1]:m.cinta((x,y,.05),(x+k*.34,y+.12,h*.72),.027,13)
    m.objeto('Tallos',root);return root

def roca():
    root=raiz('Roca');bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=1)
    o=bpy.context.object;o.name='Piedra';o.parent=root;o.data.materials.append(M[15])
    for v in o.data.vertices:
        v.co*=random.uniform(.86,1.15);v.co.z=max(-.2,v.co.z*.64)
    uv=o.data.uv_layers.new()
    for p in o.data.polygons:
        for l in p.loop_indices:
            v=o.data.vertices[o.data.loops[l].vertex_index].co;uv.data[l].uv=(v.x*.7+v.y*.3,v.z*.8)
    bevel=o.modifiers.new('Aristas_lavadas','BEVEL');bevel.width=.055;bevel.segments=2
    bpy.context.view_layer.objects.active=o;bpy.ops.object.modifier_apply(modifier=bevel.name)
    for poligono in o.data.polygons:poligono.use_smooth=True
    return root

def cerca():
    root=raiz('Valla');m=Malla()
    for x in [-1,1]:
        m.palo((x,0,-.12),(x+.03,0,1.25),.065,0);soga(m,(x,0,.85),.085)
    for z in [.38,.93]:m.palo((-1.12,0,z),(1.12,0,z+.06),.045,0)
    for i in range(9):m.palo((-1+i*.25,0,.15),(-.96+i*.25,.02,1.04+random.uniform(-.08,.1)),.018,4,lados=5)
    m.objeto('Entramado',root);return root

def utileria():
    root=raiz('Cargas');m=Malla()
    for x,y,r,h in [(-.5,0,.35,.65),(.35,.2,.27,.5),(.1,-.5,.21,.45)]:cesto(m,(x,y,0),r,h)
    vasija(m,(.65,-.4,0),.25,.62)
    barril(m,(-.8,.75,0),.32,.75)
    m.objeto('CestosYVasija',root);return root

def muelle():
    root=raiz('Muelle');m=Malla()
    for i in range(42):m.caja((i*.24-5,0,.25),(.225,2.8,.18),0)
    for x in [-5,-2.5,0,2.5,5]:
        for y in [-1.55,1.55]:
            m.palo((x,y,-1.6),(x,y,1.05),.14,0);soga(m,(x,y,.67),.17)
    for y in [-1.1,1.1]:m.palo((-5,y,.05),(5,y,.05),.11,0)
    m.objeto('TablonesYPilotes',root);return root

def red():
    root=raiz('SecaderoDeRed');m=Malla()
    for x in [-2.5,2.5]:m.palo((x,0,-.12),(x,0,2.5),.08,0);soga(m,(x,0,2.1),.11)
    m.palo((-2.6,0,2.3),(2.6,0,2.3),.055,0)
    def p(u,v):return (u*5-2.5,.10*math.sin(u*math.pi)*math.sin(v*4),.45+v*1.72-.35*math.sin(u*math.pi))
    for i in range(25):
        for j in range(10):m.palo(p(i/24,j/10),p(i/24,(j+1)/10),.009,5,lados=4)
    for j in range(11):
        for i in range(24):m.palo(p(i/24,j/10),p((i+1)/24,j/10),.009,5,lados=4)
    cesto(m,(1.5,-.4,0),.3,.5);m.objeto('RedReparada',root);return root

def bote():
    root=raiz('BarcaCostera');m=Malla()
    for s in [-1,1]:
        for i in range(18):
            for j in range(5):
                pts=[]
                for k,t in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)]:
                    u=k/18;v=t/5;x=(u-.5)*6;r=math.sin(u*math.pi)**.6
                    pts.append((x,s*r*(.20+.8*v),.06+v*.72+.3*(1-r)))
                if s<0:pts.reverse()
                m.cara(pts,0 if j%2 else 1)
    for x in [-1.6,-.7,.3,1.25]:m.caja((x,0,.57),(.28,1.55,.09),0)
    m.palo((0,0,.1),(0,0,3.1),.045,0)
    for x in [-2.7,2.7]:m.palo((x,0,.9),(0,0,3.1),.012,5,lados=5)
    m.objeto('CascoYRemos',root);return root

def mesa():
    root=raiz('MesaDeTaberna');m=Malla()
    m.palo((0,0,.68),(0,0,.78),.66,0,lados=24)
    for x in [-.36,.36]:
        for y in [-.36,.36]:m.palo((x,y,0),(x,y,.7),.035,0)
    for x,y in [(-1,0),(1,0),(0,1)]:
        m.palo((x,y,.42),(x,y,.50),.22,1,lados=14)
        for dx,dy in [(-.11,-.11),(.11,-.11),(0,.13)]:m.palo((x+dx,y+dy,0),(x+dx,y+dy,.42),.028,0)
    vasija(m,(.1,.1,.78),.1,.22)
    m.objeto('MesaYTaburetes',root);return root

def exportar_biblioteca():
    objetos=[casa('CasaPrincipal',12,6,True),casa('CasaPequena',6.3,4.5),arbol(),mata(),juncos(),roca(),cerca(),utileria(),casa('CasaTaberna',12,8,True,'servicio'),casa('CasaHerreria',6.3,5.1,False,'servicio'),muelle(),red(),bote(),mesa()]
    for root in objetos:
        bpy.ops.object.select_all(action='DESELECT');root.select_set(True)
        for o in root.children_recursive:o.select_set(True)
        bpy.context.view_layer.objects.active=root
        bpy.ops.export_scene.gltf(filepath=str(SALIDA/f'{root.name}.glb'),use_selection=True,export_format='GLB',export_yup=True,export_apply=True,export_cameras=False,export_lights=False)
        print('EXPORTADO_JUNCO',root.name,flush=True)
    bpy.ops.file.pack_all()
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(FUENTE/'Biblioteca_Junco.blend'))
    procedencia={'autor':'Geometría y texturas originales de Proyecto Emblema, generadores incluidos. Sin modelos externos.',
     'referencias':[],'unidades':'metros','semilla':3122026,'alcance':'Estilo aprobado para Junco: muestra de Etapa 1 y tres sectores integrados a la aventura. Sin modelos externos ni arte final.',
     'modelos':[o.name for o in objetos]}
    for nombre in ['Puerto Junco · Etapa 1.png','Puerto Junco · Etapa 2.png','PUERTO JUNCO · ETAPA 3.png']:
        p=pathlib.Path('C:/Users/Emi/Downloads')/nombre
        if p.exists():procedencia['referencias'].append({'archivo':nombre,'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'uso':'Referencia de composición aportada por el creador; no empaquetada en el juego.'})
    (FUENTE/'procedencia.json').write_text(json.dumps(procedencia,ensure_ascii=False,indent=2),encoding='utf8')

if __name__ == "__main__":
    exportar_biblioteca()
