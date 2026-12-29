import math,os,re,shutil,subprocess,sys

build,project,scene=sys.argv[1:4]; fix='fix' in sys.argv; files=[a for a in sys.argv[4:] if a!='fix']; skip=('marker','flatten','scene','remove','patch','raise','prefab','cut')
probe=f'{project}/mods/standing_probe'; reach=170; path=lambda f:f'{project}/{f}.placements'
lines={f:open(path(f),encoding='utf-8',newline='').read().split('\n') for f in files}
things=[]
for f in files:
    here=False
    for i,l in enumerate(lines[f]):
        head=l.split(); here=(len(head)>1 and head[1]==scene) if head and head[0]=='scene' else here and not (head and head[0] in ('inside','prefab'))
        m=re.match(r'(\S+)(?:\s+(\S+))?\s+at\s+(\S+)\s+(\S+)(.*)$',l.strip())
        if not here or not m or m[1] in skip or m[1][0]=='#': continue
        a=re.search(r' above (\S+)',m[5]); h=float(a[1]) if a else 0.0
        if h<1.2: things.append((f,i,m[1],float(m[3]),float(m[4]),h))
spots={}
for k,t in enumerate(things): spots.setdefault((round((t[3]-1024)/reach),round((t[4]-1024)/reach)),[]).append(k)
os.makedirs(probe,exist_ok=True); stands={}; surface={}
script=lambda wanted:open(f'{probe}/standing.as','w',newline='\n').write('''int  frames = 0;
bool clears = true;

float surface(float x, float z, float ground)
{
    return 2.2 - world::free_distance(vector3(x, ground + 2.2, z), vector3(0, -1, 0), 6);
}

void look(int index, float x, float z, float above)
{
    float   ground = world::ground_below(vector3(x, 60, z));
    vector3 place  = vector3(x, ground + above, z);
    if (!clears)
    {
        log::print("SURFACE " + index + " " + surface(x, z, ground) + " " + surface(x + 0.2, z, ground) + " " + surface(x - 0.2, z, ground) + " " + surface(x, z + 0.2, ground) + " " + surface(x, z - 0.2, ground));
        return;
    }
    for (int count = 0; count < 5; ++count)
    {
        object thing = world::nearest(place, 0.5);
        if (!thing.exists) { return; }
        vector3 stands = thing.position;
        if (math::absolute(stands.x - x) < 0.02 && math::absolute(stands.z - z) < 0.02) { log::print("STANDS " + index + " " + (stands.y - ground)); }
        thing.remove();
    }
}

void all()
{
'''+'\n'.join(f'    look({k}, {t[3]}, {t[4]}, {t[5]});' for k,t in enumerate(things) if k in wanted)+'''
}

void on_update(float seconds)
{
    ++frames;
    if (frames == 50) { all(); }
    if (frames == 70) { clears = false; all(); }
}
''')
try:
    for (x,z),wanted in sorted(spots.items()):
        script(set(wanted)); text=subprocess.run([f'{build}/mojave.exe','capture',f'project={os.path.basename(project)}',f'scene={scene}',f'camera={1024+x*reach},{1024+z*reach},0,-60,6','hour=12','length=80'],cwd=build,stdin=subprocess.DEVNULL,capture_output=True,text=True,errors='replace',timeout=300).stdout
        stands.update({int(m[1]):float(m[2]) for m in re.finditer(r'STANDS (\d+) (\S+)',text)}); found={int(m[1]):[float(v) for v in m[2].split()] for m in re.finditer(r'SURFACE (\d+) (.+)',text)}; surface.update(found)
        if not found: sys.exit('nothing was measured:\n'+text[-2000:])
finally: shutil.rmtree(probe)
off={k:surface[k][0]-stands[k] for k in stands if k in surface}; on_top=[k for k in off if off[k]<-0.4]; faults=0
for k in on_top: off[k]=min((math.dist(things[k][3:5],things[o][3:5]),off[o]) for o in off if o not in on_top)[1]
for k,d in sorted(off.items(),key=lambda e:-abs(e[1])):
    f,i,name,x,z,h=things[k]; edge=max(surface[k])-min(surface[k])>0.1
    if abs(d)>0.015 or edge:
        faults+=1; print(f'{f}:{i+1} {name} at {x} {z}: {"sunk" if d>0 else "floating"} {abs(d)*100:.0f} cm'+(', on an edge' if edge else ''))
    if fix and abs(d)>0.005:
        new=f'{h+d:.3f}'.rstrip('0').rstrip('.'); l=lines[f][i]; end='\r' if l.endswith('\r') else ''; l=l.rstrip('\r')
        lines[f][i]=(re.sub(r' above \S+',f' above {new}',l) if ' above ' in l else f'{l} above {new}')+end
if fix: [open(path(f),'w',encoding='utf-8',newline='').write('\n'.join(lines[f])) for f in files]
print(f'{len(off)} of {len(things)} things measured, {faults} {"corrected" if fix else "do not stand on what is below them"}')
sys.exit(1 if faults and not fix else 0)
