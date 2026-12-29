import json,math,os,re,struct
made=os.environ['MADE']; other=os.environ['OTHER'].split(';')
def bounds(name,known={}):
    name='cantina_lamp' if name.startswith('club_lamp') else 'plain_lamp' if name=='office_lamp' else name
    if name in known: return known[name]
    for folder in [made]+other:
        path=f'{folder}/{name}.glb'
        if os.path.exists(path): break
    else: raise SystemExit(f'no model {name}')
    b=open(path,'rb').read(); j=json.loads(b[20:20+struct.unpack('<I',b[12:16])[0]]); low=[1e9]*3; high=[-1e9]*3
    for m in j['meshes']:
        for p in m['primitives']:
            a=j['accessors'][p['attributes']['POSITION']]
            for i in range(3): low[i]=min(low[i],a['min'][i]); high[i]=max(high[i],a['max'][i])
    known[name]=(low,high); return known[name]
def turned(name,x,z,yaw,scale=1.0):
    low,high=[[v*scale for v in side] for side in bounds(name)]; a=math.radians(yaw); c,s=math.cos(a),math.sin(a)
    corners=[(x+u*c+v*s,z+v*c-u*s) for u in(low[0],high[0]) for v in(low[2],high[2])]
    return min(p[0] for p in corners),min(p[1] for p in corners),max(p[0] for p in corners),max(p[1] for p in corners)
def openings(kind):
    doors=[]; windows=[]
    for l in open(f'{made}/{kind}.openings',encoding='utf-8'):
        t=l.split()
        if t and t[0] in('opening','shut'):
            (doors if t[3]=='doorway' else windows).append(dict(storey=int(t[1]),of=t[2],x=float(t[5]),z=float(t[6]),yaw=int(t[8]),width=float(t[12]),text=' '.join(t[3:]),shut=t[0]=='shut'))
    return doors,windows,[l.split() for l in open(f'{made}/{kind}.openings',encoding='utf-8') if l.startswith('storey')]
def leaf_place(x,z,yaw,width,inward):
    a=math.radians(yaw); h=width/2-0.005; return x-math.cos(a)*h-math.sin(a)*inward, z+math.sin(a)*h-math.cos(a)*inward
def leaf_for(door):
    if door['of']=='house_door': return 'house_leaf_green'
    return min(((abs(door['width']-0.016-w),n) for w,n in((0.954,'shop_leaf_slim'),(1.154,'shop_leaf_narrow'),(1.204,'shop_leaf_market'),(1.384,'shop_leaf_wide'),(1.464,'shop_leaf_club'))))[1]
class plan:
    def __init__(self,kind,open_doors,finishes,cut=True):
        doors,windows,storeys=openings(kind); self.kind=kind; self.rooms=[]; self.things=[]; self.gaps=[]; self.lines=[]; self.faults=[]
        level,height=float(storeys[0][3]),float(storeys[0][5])-0.012
        self.head=f'    storey ground level {storeys[0][3]} height {height:.2f} floor cyberfall:{finishes[0]} walls cyberfall:{finishes[1]} ceiling cyberfall:{finishes[2]}'
        cuts=[]
        for x,z,name,*which in open_doors:
            m=[d for d in doors if d['storey']==1 and abs(d['x']-x)<0.05 and abs(d['z']-z)<0.05]; assert len(m)==1,(kind,x,z,m); m=m[0]
            lx,lz=leaf_place(m['x'],m['z'],m['yaw'],m['width'],0.10); self.lines.append(f'{which[0] if which else leaf_for(m)} {name} at {lx:.3f} {lz:.3f} yaw {m["yaw"]}'); self.gaps.append((m['x'],m['z'],m['yaw'],m['width'],name)); cuts.append(m['text'])
        self.windows=[w for w in windows if w['storey']==1 and w['of']!='food_stall']; self.settings=kind+' '+' '.join(cuts+[w['text'] for w in self.windows]) if cut else None
    def room(self,name,x0,z0,x1,z1,**f): self.shape(name,[(x0,z0),(x1,z0),(x1,z1),(x0,z1)],**f)
    def shape(self,name,corners,**f):
        self.rooms.append((name,corners)); self.lines.append(f'room {name} '+' '.join(f'{x:g} {z:g}' for x,z in corners)+''.join(f' {k} cyberfall:{v}' for k,v in f.items()))
    def gap(self,x,z,width=1.1,height=2.2,leaf=None,name=None,more=''):
        along=0 if any(abs(p[1]-z)<0.1 and abs(q[1]-z)<0.1 and min(p[0],q[0])-0.01<=x<=max(p[0],q[0])+0.01 for _,c in self.rooms for p,q in zip(c,c[1:]+c[:1])) else 90
        if leaf: width,height=1.08,1.97
        self.gaps.append((x,z,along,width,name or f'opening {x} {z}')); self.lines.append(f'opening at {x:g} {z:g} width {width:g} height {height:g}')
        if leaf:
            lx,lz=leaf_place(x,z,along,width,0.02); self.lines.append(f'{leaf} {name} at {lx:.3f} {lz:.3f} yaw {along}{more}')
    def add(self,text):
        for l in text.strip('\n').split('\n'):
            l=l.strip()
            if not l: continue
            self.lines.append(l)
            if l.startswith('marker'): continue
            t=l.split(); thing=t[0]; at=t.index('at'); numbers=dict(yaw=0.0,above=0.0,scale=1.0)
            for i,w in enumerate(t):
                if w in numbers and i>at: numbers[w]=float(t[i+1])
            if ':' in thing: continue
            self.things.append((thing,l,float(t[at+1]),float(t[at+2]),numbers['yaw'],numbers['above'],numbers['scale']))
    def check(self):
        def inside(x,z,c):
            hit=False
            for (ax,az),(bx,bz) in zip(c,c[1:]+c[:1]):
                if (az>z)!=(bz>z) and x<(bx-ax)*(z-az)/(bz-az)+ax: hit=not hit
            return hit
        say=self.faults.append; boxes=[]
        for thing,line,x,z,yaw,above,scale in self.things:
            b=turned(thing,x,z,yaw,scale); low,high=bounds(thing); boxes.append((thing,line,b,above+low[1]*scale,above+high[1]*scale,above))
        for thing,line,b,y0,y1,above in boxes:
            homes=[n for n,c in self.rooms if inside((b[0]+b[2])/2,(b[1]+b[3])/2,c)]
            if not homes: say(f'in no room: {line}'); continue
            c=dict(self.rooms)[homes[0]]
            if not all(inside(px,pz,c) for px in(b[0]+0.025,b[2]-0.025) for pz in(b[1]+0.025,b[3]-0.025)) and thing!='bar_poster' and b[2]-b[0]>0.05 and b[3]-b[1]>0.05: say(f'through a wall: {line}  {[round(v,2) for v in b]}')
            if above>0.05 and y1<3.3 and thing not in('bar_poster','bottle_shelf') and not thing.endswith('_sign') and not any(o[1]!=line and o[4]-0.05<=above<=o[4]+0.05 and o[2][0]<(b[0]+b[2])/2<o[2][2] and o[2][1]<(b[1]+b[3])/2<o[2][3] or o[0] in('gun_case','tech_desk','dispatch_desk') and o[2][0]<(b[0]+b[2])/2<o[2][2] and o[2][1]<(b[1]+b[3])/2<o[2][3] for o in boxes): say(f'on nothing: {line}')
            if 0.3<above<1.5 and y1-y0>1.0 and not thing.endswith('_sign'): say(f'too tall to stand on something: {line}')
            if above<0.05:
                for gx,gz,along,width,name in self.gaps:
                    across=(gx-width/2,gz-0.95,gx+width/2,gz+0.95) if along%180==0 else (gx-0.95,gz-width/2,gx+0.95,gz+width/2)
                    if b[0]<across[2]-0.03 and across[0]<b[2]-0.03 and b[1]<across[3]-0.03 and across[1]<b[3]-0.03: say(f'blocks {name}: {line}')
        for i,p in enumerate(boxes):
            for q in boxes[i+1:]:
                if p[2][0]<q[2][2]-0.02 and q[2][0]<p[2][2]-0.02 and p[2][1]<q[2][3]-0.02 and q[2][1]<p[2][3]-0.02 and p[3]<q[4]-0.03 and q[3]<p[4]-0.03 and not(p[0] in('tech_desk','dispatch_desk','gun_case') and q[5]>0.5 or q[0] in('tech_desk','dispatch_desk','gun_case') and p[5]>0.5): say(f'overlap: {p[1]}  |  {q[1]}')
        for w in self.windows+[dict(x=g[0],z=g[1],yaw=g[2],width=g[3],of=g[4]) for g in self.gaps]:
            flat=w['yaw']%180==0
            for n,c in self.rooms:
                for (ax,az),(bx,bz) in zip(c,c[1:]+c[:1]):
                    for ex,ez in((ax,az),(bx,bz)):
                        if (abs(ez-w['z'])<0.45 and abs(ex-w['x'])<w['width']/2+0.02) if flat else (abs(ex-w['x'])<0.45 and abs(ez-w['z'])<w['width']/2+0.02): say(f'wall of {n} ends in {w["of"]} at {w["x"]} {w["z"]}')
        return sorted(set(self.faults))
    def text(self,indent='        '):
        known=('room','opening','hatch','marker'); return [self.head]+[indent+(l if l.split()[0] in known or ':' in l.split()[0] else 'cyberfall:'+l) for l in self.lines]
def lamp(kind,*places): return '\n'.join(f'{kind} at {x} {z} above {4.07 if kind.startswith(("plain","office")) else 3.35}' for x,z in places)
