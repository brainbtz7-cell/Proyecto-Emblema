"""Planos faciales del Portavoz sobre su malla existente; no altera otros perfiles."""
from mathutils import Vector
from hocicos_klaimyr import altura_original, suave


def interpolar(tabla,altura):
    if altura<=tabla[0][0]:return tabla[0][1]
    for (a,x),(b,y) in zip(tabla,tabla[1:]):
        if altura<=b:return x+(y-x)*(altura-a)/(b-a)
    return tabla[-1][1]


def transformar(p,direccion,configuracion):
    q=Vector(p);c=configuracion.get('rostro_angular')
    if not c:return q
    x,y,z=q;altura=altura_original(z,direccion)
    # Máscara anterior: no alcanza la melena, el cuello ni los puntos de agarre.
    peso=suave(3.37,3.46,altura)*(1-suave(4.26,4.38,altura))*(1-suave(-.25,.03,y))
    peso*=max(suave(3.62,3.84,altura),1-suave(-.60,-.40,y))
    peso*=c['intensidad']
    if peso<=0:return q
    ancho=interpolar(c['ancho_por_altura'],altura)
    frente=interpolar(c['frente_por_altura'],altura)
    ax=abs(x)
    # Intersección de frente y bisel: reemplaza la sección abombada por tres planos.
    limite_y=max(frente+c['pendiente_frente']*ax,frente-c['origen_bisel']+c['pendiente_bisel']*ax)
    q.x=x*(1-peso)+(1 if x>=0 else -1)*min(ax,ancho)*peso
    q.y=y+(max(y,limite_y)-y)*peso
    menton=(1-suave(.04,.14,ax))*suave(3.37,3.46,altura)*(1-suave(3.56,3.64,altura))
    q.z-=c['punta_menton']*menton*peso
    return q
