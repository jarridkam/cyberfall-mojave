import json,math,os,struct,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import plans,houses
def triangles(kind):
    b=open(f'{plans.made}/{kind}.glb','rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); d=b[28+n:]
    def read(i):
        a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); k={'SCALAR':1,'VEC3':3}[a['type']]; f={5126:'f',5123:'H',5125:'I'}[a['componentType']]; s=v.get('byteStride',k*struct.calcsize(f)); return [struct.unpack_from('<'+f*k,d,o+s*q) for q in range(a['count'])]
    for m in j['meshes']:
        for p in m['primitives']:
            at=read(p['attributes']['POSITION']); ix=[q[0] for q in read(p['indices'])] if 'indices' in p else list(range(len(at))); name=j['materials'][p['material']]['name'] if 'material' in p else ''
            for i in range(0,len(ix),3): yield name,[at[q] for q in ix[i:i+3]]
def clipped(shape,axis,limit,side):
    out=[]
    for a,b in zip(shape,shape[1:]+shape[:1]):
        da,db=(a[axis]-limit)*side,(b[axis]-limit)*side
        if da>=0: out.append(a)
        if (da>0)!=(db>0) and da!=db: t=da/(da-db); out.append(tuple(a[k]+(b[k]-a[k])*t for k in range(3)))
    return out
def area(s):
    t=[0,0,0]
    for i in range(1,len(s)-1):
        u=[s[i][k]-s[0][k] for k in range(3)]; v=[s[i+1][k]-s[0][k] for k in range(3)]; c=(u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]); t=[t[k]+c[k]/2 for k in range(3)]
    return math.sqrt(sum(q*q for q in t))
def report(plan):
    level,height=float(plan.head.split()[3]),float(plan.head.split()[5]); xs=[x for _,c in plan.rooms for x,_ in c]; zs=[z for _,c in plan.rooms for _,z in c]; box=((min(xs)+0.05,1),(max(xs)-0.05,-1),(level+0.05,1),(level+height-0.05,-1),(min(zs)+0.05,1),(max(zs)-0.05,-1)); found={}
    for name,t in triangles(plan.kind):
        s=t
        for i,(limit,side) in enumerate(box):
            s=clipped(s,i//2,limit,side)
            if len(s)<3: break
        else:
            a=area(s)
            if a>1e-4: f=found.setdefault(name,[0,[1e9]*3,[-1e9]*3]); f[0]+=a; f[1]=[min(f[1][k],*(q[k] for q in s)) for k in range(3)]; f[2]=[max(f[2][k],*(q[k] for q in s)) for k in range(3)]
    return found,(min(xs),max(xs),min(zs),max(zs),level,height)
if __name__=='__main__':
    for n,p in houses.houses.items():
        f,b=report(p); print('==',n,p.kind,'rooms',b); [print('    %-18s %6.2f m2  x %.2f..%.2f  y %.2f..%.2f  z %.2f..%.2f'%(k,v[0],v[1][0],v[2][0],v[1][1],v[2][1],v[1][2],v[2][2])) for k,v in sorted(f.items(),key=lambda q:-q[1][0])[:6]]
