import math,re,sys
made=sys.argv[1]; out=sys.argv[2]
def openings(house):
    doors=[]; windows=[]; hollows=[]
    for l in open(f'{made}/{house}.openings',encoding='utf-8'):
        t=l.split()
        if not t: continue
        if t[0]=='between': hollows.append((int(t[1]),' '.join(t[3:])))
        if t[0] in('opening','shut'):
            d=dict(storey=int(t[1]),of=t[2],kind=t[3],x=float(t[5]),z=float(t[6]),yaw=int(t[8]),level=float(t[10]),width=float(t[12]),height=float(t[14]),text=' '.join(t[3:]),shut=t[0]=='shut')
            (doors if d['kind']=='doorway' else windows).append(d)
    return doors,windows,hollows
def leaf(door,name,which):
    a=math.radians(door['yaw']); ax,az=math.cos(a),-math.sin(a); nx,nz=math.sin(a),math.cos(a); h=door['width']/2-0.005
    return f"        cyberfall:{which} {name} at {door['x']-ax*h-nx*0.10:.3f} {door['z']-az*h-nz*0.10:.3f} yaw {door['yaw']}"
class house:
    def __init__(self,kind,open_doors,storeys_with_rooms=1,leaves={}):
        self.kind=kind; d,w,h=openings(kind); self.lines=[]; self.doors=[]
        self.level=[l for l in open(f'{made}/{kind}.openings',encoding='utf-8') if l.startswith('storey')]
        cut=[]
        for i,(x,z,name) in enumerate(open_doors):
            m=[o for o in d if abs(o['x']-x)<0.6 and abs(o['z']-z)<0.6]
            assert len(m)==1,(kind,x,z,m); m=m[0]; cut.append(m['text']); self.doors.append((m,name,leaves.get(name) or ('house_leaf_green' if m['of']=='house_door' else 'shop_leaf_wide' if m['width']>1.3 else 'motel_leaf' if kind=='blue_motel' else 'shop_leaf_narrow')))
        cut+=[o['text'] for o in w if o['storey']<=storeys_with_rooms and o['of']!='food_stall']
        cut+=[self.inside(storeys_with_rooms)] if kind=='yellow_cantina' else []
        self.settings=kind+' '+' '.join(cut)
    def inside(self,storeys):
        first=self.level[0].split(); last=self.level[storeys-1].split(); corners=[abs(float(v)) for v in first[first.index('room')+1:]]
        return f"hollow at 0 0 level {float(first[3])+0.01:.3f} width {2*min(corners[0::2])-0.004:.3f} depth {2*min(corners[1::2])-0.004:.3f} height {float(last[3])+float(last[5])-float(first[3])-0.02:.3f}"
    def storey(self,n,name,floor,walls,ceiling):
        t=self.level[n-1].split(); h=float(t[5])-0.012
        self.lines.append(f'    storey {name} level {t[3]} height {h:.2f} floor cyberfall:{floor} walls cyberfall:{walls} ceiling cyberfall:{ceiling}')
        if n==1: self.lines+=[leaf(*d) for d in [(m,name_,which) for m,name_,which in self.doors]]
    def add(self,text): self.lines+=['        '+l.strip() for l in text.strip('\n').split('\n') if l.strip()]
def room(name,x0,z0,x1,z1,floor=None,walls=None,ceiling=None):
    return f'room {name} {x0} {z0} {x1} {z0} {x1} {z1} {x0} {z1}'+''.join(f' {k} cyberfall:{v}' for k,v in(('floor',floor),('walls',walls),('ceiling',ceiling)) if v)
def lamp(which,x,z,top): return f'cyberfall:{which} at {x} {z} above {top}'
PEND=0.84; TUBE=0.11
houses=[]

# the bar on the corner, with flats above
c=house('yellow_cantina',[(2,6.07,'front_door'),(8.07,0,'side_door'),(-6,6.07,'stair_door'),(-6,-6.07,'yard_door'),(6,-6.07,'kitchen_door')],3,{'front_door':'house_leaf_red','side_door':'house_leaf_red'})
c.storey(1,'ground','room_floor_boards','room_brick','room_dark_ceiling')
c.add(f'''
{room('bar',-3.85,-1.95,7.749,5.749)}
{room('kitchen',-3.85,-5.749,7.749,-2.1,'room_floor_tiles','room_stucco','room_stucco')}
{room('stairs',-7.749,-5.749,-4.0,5.749,'room_floor_tiles','room_plaster','room_stucco')}
opening at -3.925 3.9
opening at 6.6 -2.025
cyberfall:eighties_bar counter_1 at -1.05 0.35 yaw 0
cyberfall:eighties_bar counter_2 at 1.40 0.35 yaw 0
cyberfall:eighties_bar counter_3 at 3.85 0.35 yaw 0
cyberfall:cantina_back_bar shelf_1 at -2.05 -1.66 yaw 0
cyberfall:cantina_back_bar shelf_2 at -1.00 -1.66 yaw 0
cyberfall:cantina_back_bar shelf_3 at 0.05 -1.66 yaw 0
cyberfall:cantina_back_bar shelf_4 at 1.10 -1.66 yaw 0
cyberfall:cantina_back_bar shelf_5 at 2.15 -1.66 yaw 0
cyberfall:cantina_back_bar shelf_6 at 3.20 -1.66 yaw 0
marker behind_bar at 1.40 -0.55 yaw 180
cyberfall:cantina_bar_stool drink_1 at -1.75 1.25 yaw 180
cyberfall:cantina_bar_stool drink_2 at -0.80 1.25 yaw 180
cyberfall:cantina_bar_stool drink_3 at 0.70 1.25 yaw 180
cyberfall:cantina_bar_stool drink_4 at 1.65 1.25 yaw 180
cyberfall:cantina_bar_stool drink_5 at 3.15 1.25 yaw 180
cyberfall:cantina_bar_stool drink_6 at 4.10 1.25 yaw 180
cyberfall:cantina_pool_table pool at -1.35 3.75 yaw 0
cyberfall:cantina_booth booth_1 at 4.70 5.40 yaw 180
cyberfall:cantina_booth booth_2 at 4.70 3.30 yaw 0
cyberfall:ranch_table table_1 at 4.70 4.35 yaw 0
cyberfall:nineties_stereo music at 7.35 -1.40 yaw 270 above 0.76
cyberfall:nineties_desk at 7.35 -1.20 yaw 270
cyberfall:bar_poster at -3.84 1.60 yaw 90 above 1.55
cyberfall:bar_poster at 7.74 2.40 yaw 270 above 1.55
cyberfall:standing_bottle at -0.55 0.42 above 1.07
cyberfall:coffee_cup at 2.10 0.45 above 1.07
cyberfall:standing_bottle at 4.55 4.45 above 0.76
cyberfall:smokes at 4.95 4.20 yaw 40 above 0.76
{lamp('cantina_lamp',-1.35,3.75,3.35)}
{lamp('cantina_lamp',0.20,0.90,3.35)}
{lamp('cantina_lamp',3.00,0.90,3.35)}
{lamp('cantina_lamp',4.70,4.35,3.35)}
{lamp('cantina_lamp',1.40,-0.80,3.35)}
{lamp('cantina_lamp',6.70,1.00,3.35)}
cyberfall:ranch_stove stove at -0.80 -5.38 yaw 0
cyberfall:flat_kitchen at 0.00 -5.42 yaw 0
cyberfall:flat_kitchen at 0.46 -5.42 yaw 0
cyberfall:flat_kitchen at 0.92 -5.42 yaw 0
cyberfall:nineties_fridge kitchen_fridge at -1.80 -5.36 yaw 0
cyberfall:store_rack kitchen_rack at -3.58 -4.20 yaw 90
cyberfall:red_crate at -3.40 -2.70 yaw 12
cyberfall:blue_crate at -2.70 -2.55 yaw -20
{lamp('plain_lamp',-1.00,-3.90,4.07)}
{lamp('plain_lamp',4.50,-3.90,4.07)}
cyberfall:steel_stairs_1 at -7.09 0.90
hatch at -7.07 -2.80 width 1.3 depth 3.38
cyberfall:twin_locker_none at 0 0
{lamp('plain_lamp',-5.20,2.60,4.07)}
{lamp('plain_lamp',-5.20,-3.20,4.07)}
''')
c.lines=[l for l in c.lines if 'twin_locker_none' not in l]
def flat(n,x0,z0,x1,z1,bed,kind,flip):
    "a flat of 11.6 x 5.7 m: sleeping at one end, kitchen at the other"
    far=z1 if flip else z0; s=-1 if flip else 1; wy=180 if flip else 0; mid=(z0+z1)/2
    p=lambda d: f'{far+s*d:.2f}'
    t=[]
    if kind=='ranch':
        t+=[f'cyberfall:ranch_bed {bed} at {x1-1.05:.2f} {p(1.15)} yaw {wy}',f'cyberfall:ranch_bookshelf at {x1-2.40:.2f} {p(0.20)} yaw {wy}',f'cyberfall:ranch_armchair at {x1-4.10:.2f} {p(0.75)} yaw {wy}',
            f'cyberfall:ranch_table at {x0+3.00:.2f} {mid:.2f}',f'cyberfall:ranch_chair at {x0+3.00:.2f} {mid-0.72:.2f} yaw 0',f'cyberfall:ranch_chair at {x0+3.00:.2f} {mid+0.72:.2f} yaw 180',
            f'cyberfall:house_altar at {x1-5.60:.2f} {p(0.24)} yaw {wy}']
    if kind=='motel':
        t+=[f'cyberfall:motel_bed {bed} at {x1-1.00:.2f} {p(1.12)} yaw {wy}',f'cyberfall:motel_wardrobe at {x1-2.90:.2f} {p(0.32)} yaw {wy}',f'cyberfall:velvet_sofa at {x1-5.20:.2f} {p(0.56)} yaw {wy}',
            f'cyberfall:glass_coffee_table at {x1-5.20:.2f} {p(1.60)}',f'cyberfall:ranch_table at {x0+2.90:.2f} {mid:.2f}',f'cyberfall:ranch_chair at {x0+2.90:.2f} {mid+0.72:.2f} yaw 180']
    if kind=='tech':
        t+=[f'cyberfall:motel_bed {bed} at {x1-1.00:.2f} {p(1.12)} yaw {wy}',f'cyberfall:tech_desk at {x1-3.10:.2f} {p(0.42)} yaw {wy}',f'cyberfall:tech_chair at {x1-3.10:.2f} {p(1.15)} yaw {wy+180}',
            f'cyberfall:desk_monitor at {x1-3.10:.2f} {p(0.34)} yaw {wy} above 0.74',f'cyberfall:velvet_sofa at {x1-5.60:.2f} {p(0.56)} yaw {wy}',f'cyberfall:eighties_television at {x0+2.60:.2f} {mid:.2f} yaw 90']
    t+=[f'cyberfall:ranch_stove at {x0+0.62:.2f} {p(0.38)} yaw {wy}',f'cyberfall:flat_kitchen at {x0+1.36:.2f} {p(0.32)} yaw {wy}',f'cyberfall:flat_kitchen at {x0+1.82:.2f} {p(0.32)} yaw {wy}',f'cyberfall:nineties_fridge at {x0+2.46:.2f} {p(0.38)} yaw {wy}',
        lamp('cantina_lamp',f'{x0+3.0:.2f}',f'{mid:.2f}',1.84),lamp('cantina_lamp',f'{x1-3.2:.2f}',f'{mid:.2f}',1.84)]
    return '\n'.join(t)
for n,(up,kinds,walls) in enumerate([(True,('motel','ranch'),('room_blue_walls','room_plaster')),(False,('tech','ranch'),('room_plaster','room_red_walls'))]):
    s=n+2; c.storey(s,f'floor_{n+1}','room_floor_boards','room_stucco','room_stucco')
    c.add(f'''
    {room(f'landing_{n+1}',-7.749,-5.749,-4.0,5.749,'room_floor_tiles')}
    {room(f'flat_{2*n+1}',-3.85,0.075,7.749,5.749,None,walls[0])}
    {room(f'flat_{2*n+2}',-3.85,-5.749,7.749,-0.075,None,walls[1])}
    opening at -3.925 1.00 width 1.08 height 1.97
    opening at -3.925 -1.00 width 1.08 height 1.97
    cyberfall:house_leaf_green flat_door_{2*n+1} at -3.945 1.535 yaw 90
    cyberfall:house_leaf_green flat_door_{2*n+2} at -3.945 -0.465 yaw 90
    {flat(n,-3.85,0.075,7.749,5.749,f'bed_{2*n+1}',kinds[0],True)}
    {flat(n,-3.85,-5.749,7.749,-0.075,f'bed_{2*n+2}',kinds[1],False)}
    {lamp('plain_lamp',-5.2,-2.0,2.57)}
    {lamp('plain_lamp',-5.2,3.0,2.57)}
    ''')
    if up: c.add('cyberfall:steel_stairs_2 at -7.09 4.75\nhatch at -7.07 2.50 width 1.3 depth 3.70')
houses.append((c,None))

# the gun shop
g=house('terracotta_house',[(0,6.07,'front_door'),(4,-6.07,'yard_door')],1,{'front_door':'house_leaf_red'})
g.storey(1,'ground','room_floor_boards','room_concrete','room_stucco')
g.add(f'''
{room('shop',-5.749,-1.95,5.749,5.749)}
{room('store',-5.749,-5.749,5.749,-2.1,'room_floor_tiles')}
opening at 3.90 -2.025
cyberfall:gun_counter till at -3.60 0.60 yaw 0
cyberfall:gun_case at -2.55 0.60 yaw 0
cyberfall:gun_case at -1.62 0.60 yaw 0
cyberfall:gun_case at -0.69 0.60 yaw 0
marker counter at -2.60 -0.70 yaw 180
cyberfall:staff_lockers safe at -5.20 -1.66 yaw 0
cyberfall:bottle_shelf at -3.20 -1.94 yaw 0 above 1.50
cyberfall:bottle_shelf at -2.00 -1.94 yaw 0 above 1.50
cyberfall:shop_shelves shelf_1 at 5.52 2.20 yaw 270
cyberfall:shop_shelves shelf_2 at 5.52 3.48 yaw 270
cyberfall:shop_shelves shelf_3 at 5.52 4.76 yaw 270
cyberfall:store_rack at -5.54 3.20 yaw 90
cyberfall:store_rack at -5.54 4.10 yaw 90
cyberfall:ammo_box at -5.50 1.80 yaw 90
cyberfall:bar_poster at -5.74 2.30 yaw 90 above 1.55
cyberfall:eighties_phone at -4.00 0.60 yaw 10 above 0.97
cyberfall:gun_case island_1 at 1.55 2.05 yaw 270
cyberfall:gun_case island_2 at 1.55 2.99 yaw 270
cyberfall:gun_case island_3 at 2.09 2.05 yaw 90
cyberfall:gun_case island_4 at 2.09 2.99 yaw 90
cyberfall:border_carbine at 1.62 1.90 yaw 8 above 1.015
cyberfall:gila_shotgun at 1.60 2.85 yaw -6 above 1.015
cyberfall:coral_smg at 2.06 1.85 yaw 20 above 1.015
cyberfall:salt_flat_rifle at 2.04 2.95 yaw 4 above 1.015
cyberfall:saguaro_magnum at -2.60 0.62 yaw 60 above 1.015
cyberfall:mesa_snub at -1.60 0.60 yaw 110 above 1.015
cyberfall:slab_pistol at -0.70 0.62 yaw 80 above 1.015
cyberfall:ranch_armchair at -4.90 5.10 yaw 150
cyberfall:mesa_news_box at -3.70 5.45 yaw 180
cyberfall:bar_poster at 2.60 -1.94 yaw 0 above 1.55
cyberfall:bar_poster at 1.90 -1.94 yaw 0 above 1.55
cyberfall:bar_poster at 1.20 -1.94 yaw 0 above 1.55
cyberfall:bar_poster at 5.74 0.90 yaw 270 above 1.55
cyberfall:bar_poster at -5.74 0.40 yaw 90 above 1.55
cyberfall:server_rack at 5.10 -1.56 yaw 0
{lamp('plain_lamp',-2.60,-0.20,4.07)}
{lamp('plain_lamp',-2.60,3.00,4.07)}
{lamp('plain_lamp',2.60,3.00,4.07)}
cyberfall:store_rack at -5.54 -4.80 yaw 90
cyberfall:store_rack at -4.60 -5.53 yaw 0
cyberfall:store_rack at -3.70 -5.53 yaw 0
cyberfall:blue_crate at -2.40 -5.30 yaw 8
cyberfall:red_crate at -1.60 -5.10 yaw -14
cyberfall:nineties_desk at 0.60 -5.38 yaw 0
cyberfall:clerk_chair at 0.60 -4.55 yaw 190
{lamp('plain_lamp',-1.00,-3.90,4.07)}
''')
houses.append((g,None))

# the brain dance lounge next door to nothing, another house of the same kind
h=house('terracotta_house',[(0,6.07,'front_door'),(4,-6.07,'yard_door')],1,{'front_door':'house_leaf_green'})
h.storey(1,'ground','room_floor_tiles','room_red_walls','room_dark_ceiling')
h.add(f'''
{room('lounge',-5.749,-1.95,5.749,5.749)}
{room('machines',-5.749,-5.749,5.749,-2.1,'room_concrete','room_concrete')}
opening at 3.90 -2.025
cyberfall:nineties_desk till at -3.80 0.70 yaw 0
cyberfall:small_computer at -4.05 0.62 yaw 180 above 0.73
marker counter at -3.80 -0.55 yaw 180
cyberfall:velvet_sofa dream_1 at -4.95 3.30 yaw 90
cyberfall:velvet_sofa dream_2 at 5.20 3.90 yaw 270
cyberfall:velvet_sofa dream_3 at 5.20 1.20 yaw 270
cyberfall:glass_coffee_table at -3.90 3.30 yaw 90
cyberfall:glass_coffee_table at 4.15 3.90 yaw 90
cyberfall:teal_deck at 4.15 3.75 yaw 250 above 0.41
cyberfall:coal_deck at -3.90 3.45 yaw 70 above 0.41
cyberfall:nineties_desk at 5.38 -0.90 yaw 270
cyberfall:eighties_television at 5.42 -0.90 yaw 270 above 0.73
cyberfall:ranch_armchair dream_4 at -1.60 4.45 yaw 90
cyberfall:ranch_armchair dream_5 at 1.60 4.45 yaw 270
cyberfall:nineties_desk at 0.00 4.45 yaw 90
cyberfall:teal_terminal at 0.00 4.72 yaw 270 above 0.73
cyberfall:coal_deck at 0.00 4.20 yaw 90 above 0.73
cyberfall:ranch_armchair dream_6 at -1.60 2.75 yaw 90
cyberfall:ranch_armchair dream_7 at 1.60 2.75 yaw 270
cyberfall:nineties_desk at 0.00 2.75 yaw 90
cyberfall:cream_terminal at 0.00 3.02 yaw 270 above 0.73
cyberfall:teal_deck at 0.00 2.50 yaw 90 above 0.73
cyberfall:snack_machine snacks at -1.30 -1.60 yaw 0
cyberfall:cold_drink_machine drinks at -0.10 -1.60 yaw 0
cyberfall:bar_poster at 1.30 -1.94 yaw 0 above 1.55
cyberfall:bar_poster at 2.10 -1.94 yaw 0 above 1.55
cyberfall:bar_poster at -5.74 1.80 yaw 90 above 1.55
cyberfall:bar_poster at 5.74 2.55 yaw 270 above 1.55
cyberfall:server_rack at 0.80 -5.35 yaw 0
cyberfall:server_rack at 1.50 -5.35 yaw 0
cyberfall:store_rack at -5.54 -3.00 yaw 90
cyberfall:eighties_lamp at -5.35 5.35
cyberfall:eighties_lamp at 5.35 5.35
cyberfall:eighties_lamp at -5.35 -1.55
cyberfall:potted_plant at 4.15 4.25 above 0.41
{lamp('cantina_lamp',-3.80,1.10,3.35)}
{lamp('cantina_lamp',0.60,2.40,3.35)}
cyberfall:server_rack at -5.00 -5.35 yaw 0
cyberfall:server_rack at -4.30 -5.35 yaw 0
cyberfall:server_rack at -3.60 -5.35 yaw 0
cyberfall:tech_desk at -1.60 -5.35 yaw 0
cyberfall:tech_chair at -1.60 -4.60 yaw 180
cyberfall:tower_computer at -1.10 -5.35 above 0.74
cyberfall:desk_monitor at -1.70 -5.40 above 0.74
{lamp('plain_lamp',-3.00,-3.80,4.07)}
''')
houses.append((h,'headtrip'))

# the lofts: hall and corner shop
b=house('brick_lofts',[(-4,8.07,'front_door'),(8.99,8.06,'shop_door'),(-4,-8.07,'yard_door'),(4,-8.07,'store_door')],1)
b.storey(1,'ground','room_floor_tiles','room_plaster','room_stucco')
b.add(f'''
{room('hall',-9.749,-2.10,-1.60,7.749)}
{room('office',-9.749,-7.749,-1.60,-2.25,'room_floor_boards','room_stucco')}
opening at -7.40 -2.175
{room('shop',-1.45,-2.95,9.749,7.749,None,'room_stucco')}
{room('store',-1.45,-7.749,9.749,-3.10,'room_concrete','room_concrete')}
opening at 7.60 -3.025
cyberfall:gun_counter till at 5.60 5.90 yaw 90
marker counter at 4.80 5.90 yaw 270
cyberfall:cold_drink_machine cooler_1 at -0.80 7.45 yaw 180
cyberfall:shop_shelves shelf_1 at -1.22 5.00 yaw 90
cyberfall:shop_shelves shelf_2 at -1.22 3.72 yaw 90
cyberfall:shop_shelves shelf_3 at -1.22 2.44 yaw 90
cyberfall:shop_shelves shelf_4 at -1.22 1.16 yaw 90
cyberfall:shop_shelves shelf_5 at 1.20 3.40 yaw 270
cyberfall:shop_shelves shelf_6 at 1.20 2.12 yaw 270
cyberfall:shop_shelves shelf_7 at 1.20 0.84 yaw 270
cyberfall:shop_shelves shelf_8 at 1.66 3.40 yaw 90
cyberfall:shop_shelves shelf_9 at 1.66 2.12 yaw 90
cyberfall:shop_shelves shelf_10 at 1.66 0.84 yaw 90
cyberfall:nineties_fridge cold_1 at 0.60 -2.58 yaw 0
cyberfall:nineties_fridge cold_2 at 1.40 -2.58 yaw 0
cyberfall:nineties_fridge cold_3 at 2.20 -2.58 yaw 0
cyberfall:nineties_fridge cold_4 at 3.00 -2.58 yaw 0
cyberfall:shop_shelves shelf_11 at 4.60 -2.72 yaw 0
cyberfall:shop_shelves shelf_12 at 5.88 -2.72 yaw 0
cyberfall:shop_shelves shelf_13 at 3.70 3.40 yaw 270
cyberfall:shop_shelves shelf_14 at 3.70 2.12 yaw 270
cyberfall:shop_shelves shelf_15 at 3.70 0.84 yaw 270
cyberfall:shop_shelves shelf_16 at 4.16 3.40 yaw 90
cyberfall:shop_shelves shelf_17 at 4.16 2.12 yaw 90
cyberfall:shop_shelves shelf_18 at 4.16 0.84 yaw 90
cyberfall:snack_machine at 0.50 7.45 yaw 180
cyberfall:gun_counter at 5.60 4.70 yaw 90
cyberfall:red_crate at 9.30 1.90 yaw 90
cyberfall:blue_crate at 9.30 2.60 yaw 84
{lamp('plain_lamp',0.00,2.40,4.07)}
{lamp('plain_lamp',3.40,2.40,4.07)}
{lamp('plain_lamp',7.20,2.40,4.07)}
{lamp('plain_lamp',3.40,6.00,4.07)}
{lamp('plain_lamp',7.20,6.00,4.07)}
{lamp('plain_lamp',3.40,-1.20,4.07)}
cyberfall:store_rack at -1.24 -5.00 yaw 90
cyberfall:store_rack at -1.24 -5.95 yaw 90
cyberfall:store_rack at 0.30 -7.53 yaw 0
cyberfall:store_rack at 1.25 -7.53 yaw 0
cyberfall:store_rack at 2.20 -7.53 yaw 0
cyberfall:blue_crate at 6.40 -7.20 yaw 5
cyberfall:red_crate at 7.10 -7.10 yaw -9
cyberfall:blue_crate at 6.75 -7.15 yaw 12 above 0.32
{lamp('plain_lamp',1.40,-5.40,4.07)}
{lamp('plain_lamp',6.40,-5.40,4.07)}
cyberfall:staff_lockers post_1 at -2.00 5.60 yaw 270
cyberfall:staff_lockers post_2 at -2.00 4.86 yaw 270
cyberfall:staff_lockers post_3 at -2.00 4.12 yaw 270
cyberfall:velvet_sofa at -9.20 5.00 yaw 90
cyberfall:glass_coffee_table at -8.20 5.00 yaw 90
cyberfall:potted_plant at -8.20 5.00 above 0.41
cyberfall:eighties_lamp at -9.35 6.90
cyberfall:snack_machine snacks at -9.45 2.00 yaw 90
cyberfall:cold_drink_machine drinks at -9.45 0.70 yaw 90
cyberfall:velvet_sofa at -9.20 -0.90 yaw 90
cyberfall:mesa_news_box at -2.90 7.45 yaw 180
cyberfall:bar_poster at -9.74 3.40 yaw 90 above 1.55
cyberfall:bar_poster at -1.61 2.20 yaw 270 above 1.55
cyberfall:bar_poster at -1.61 2.90 yaw 270 above 1.55
cyberfall:traffic_cabinet at -2.60 -1.75 yaw 0
cyberfall:ranch_fan at -5.60 2.30 above 3.65
cyberfall:nineties_desk at -5.60 -5.00 yaw 180
cyberfall:nineties_desk at -4.45 -5.00 yaw 180
cyberfall:clerk_chair at -5.60 -5.80 yaw 0
cyberfall:clerk_chair at -4.45 -5.80 yaw 0
cyberfall:small_computer at -5.25 -5.05 yaw 0 above 0.73
cyberfall:desk_monitor at -5.65 -5.05 yaw 180 above 0.73
cyberfall:eighties_phone at -4.10 -5.00 yaw 200 above 0.73
cyberfall:ranch_bookshelf at -9.55 -3.40 yaw 90
cyberfall:ranch_bookshelf at -9.55 -4.06 yaw 90
cyberfall:ranch_bookshelf at -9.55 -4.72 yaw 90
cyberfall:staff_lockers at -1.86 -3.20 yaw 270
cyberfall:staff_lockers at -1.86 -3.94 yaw 270
cyberfall:ranch_armchair at -9.10 -6.90 yaw 60
cyberfall:eighties_lamp at -9.40 -7.45
cyberfall:pink_phone at -2.05 0.60 yaw 270
{lamp('plain_lamp',-5.60,4.60,4.07)}
{lamp('plain_lamp',-5.60,0.00,4.07)}
{lamp('plain_lamp',-5.60,-4.80,4.07)}
''')
houses.append((b,None))

# the inn
a=house('adobe_inn',[(2,8.07,'front_door'),(6.99,8.06,'tavern_door'),(-6,-8.07,'yard_door')],1,{'front_door':'house_leaf_red'})
a.storey(1,'ground','room_floor_tiles','room_stucco','room_stucco')
a.add(f'''
{room('lobby',-7.749,-0.95,3.90,7.749)}
{room('tavern',4.05,-0.95,7.749,7.749,'room_floor_boards','room_brick')}
{room('back',-7.749,-7.749,7.749,-1.10,'room_floor_boards','room_plaster')}
opening at 3.975 1.40 width 1.6 height 2.4
opening at -4.20 -1.025
cyberfall:eighties_bar desk at -1.40 1.30 yaw 0
cyberfall:eighties_phone at -2.10 1.35 above 1.07
cyberfall:small_computer at -0.60 1.25 yaw 180 above 1.07
marker counter at -1.40 0.30 yaw 180
cyberfall:ranch_bookshelf at -2.60 -0.76 yaw 0
cyberfall:ranch_bookshelf at -1.94 -0.76 yaw 0
cyberfall:house_altar at 0.40 -0.74 yaw 0
cyberfall:ranch_armchair at -7.10 5.60 yaw 100
cyberfall:ranch_armchair at -7.10 3.90 yaw 80
cyberfall:ranch_table at -5.70 4.75 yaw 0
cyberfall:mesa_news_none at 0 0
cyberfall:potted_plant at -5.70 4.75 above 0.76
cyberfall:eighties_lamp at -7.30 7.25
cyberfall:nineties_desk at 3.55 5.60 yaw 270
cyberfall:cream_terminal at 3.55 5.60 yaw 270 above 0.73
cyberfall:cantina_pool_table pool at -5.30 1.60 yaw 90
cyberfall:ranch_armchair at -3.90 6.90 yaw 200
cyberfall:ranch_armchair at -2.60 6.90 yaw 160
cyberfall:ranch_table at -3.25 5.50 yaw 0
cyberfall:coffee_cup at -3.10 5.40 above 0.76
cyberfall:velvet_sofa at -0.80 7.20 yaw 180
cyberfall:eighties_lamp at 0.60 7.30
cyberfall:mesa_news_box at 3.55 7.10 yaw 270
cyberfall:nineties_desk at 2.90 -0.60 yaw 0
cyberfall:eighties_television at 2.90 -0.62 yaw 0 above 0.73
cyberfall:bar_poster at -7.74 1.60 yaw 90 above 1.55
cyberfall:bar_poster at -0.60 -0.94 yaw 0 above 1.55
cyberfall:bar_poster at 3.89 3.60 yaw 270 above 1.55
cyberfall:ranch_fan at 1.20 2.60 above 3.65
{lamp('cantina_lamp',-1.40,1.90,3.35)}
{lamp('cantina_lamp',-5.60,4.70,3.35)}
{lamp('cantina_lamp',1.60,5.20,3.35)}
cyberfall:cantina_booth booth_1 at 7.30 5.20 yaw 270
cyberfall:ranch_table table_1 at 6.30 5.20
cyberfall:cantina_stool at 5.35 5.20 yaw 90
cyberfall:cantina_booth booth_2 at 7.30 2.60 yaw 270
cyberfall:ranch_table table_2 at 6.30 2.60
cyberfall:cantina_stool at 5.35 2.60 yaw 90
cyberfall:ranch_table table_3 at 4.70 3.90
cyberfall:bar_poster at 7.74 3.90 yaw 270 above 1.55
cyberfall:cantina_back_bar at 5.20 -0.64 yaw 0
cyberfall:cantina_back_bar at 6.25 -0.64 yaw 0
cyberfall:coffee_cup at 6.20 5.05 above 0.76
cyberfall:taco_box at 6.40 2.75 yaw 20 above 0.76
{lamp('cantina_lamp',6.30,5.20,3.35)}
{lamp('cantina_lamp',6.30,2.60,3.35)}
cyberfall:ranch_bed bed_1 at -0.40 -6.60 yaw 0
cyberfall:ranch_bed bed_2 at 2.60 -6.60 yaw 0
cyberfall:ranch_bed bed_3 at 5.60 -6.60 yaw 0
cyberfall:motel_wardrobe at 1.10 -7.40 yaw 0
cyberfall:motel_wardrobe at 4.10 -7.40 yaw 0
cyberfall:ranch_stove at -7.35 -3.40 yaw 90
cyberfall:flat_kitchen at -7.40 -2.70 yaw 90
cyberfall:flat_kitchen at -7.40 -2.24 yaw 90
cyberfall:ranch_table at -4.60 -4.40
cyberfall:ranch_chair at -4.60 -5.12 yaw 0
cyberfall:ranch_chair at -4.60 -3.68 yaw 180
{lamp('cantina_lamp',-4.60,-4.40,3.35)}
{lamp('cantina_lamp',2.60,-4.20,3.35)}
''')
a.lines=[l for l in a.lines if '_none' not in l]
houses.append((a,None))

# ochre flats: hall and a workshop for computers
o=house('ochre_flats',[(-4,6.07,'front_door'),(8.99,6.06,'shop_door'),(4,-6.07,'yard_door')],1)
o.storey(1,'ground','room_floor_tiles','room_plaster','room_stucco')
o.add(f'''
{room('hall',-9.749,-0.60,-1.60,5.749)}
{room('caretaker',-9.749,-5.749,-1.60,-0.75,'room_floor_boards','room_blue_walls')}
opening at -7.40 -0.675
{room('workshop',-1.45,-1.95,9.749,5.749,None,'room_concrete')}
{room('store',-1.45,-5.749,9.749,-2.10,'room_concrete','room_concrete')}
opening at 7.00 -2.025
cyberfall:gun_counter till at 5.60 3.60 yaw 90
marker counter at 4.80 3.60 yaw 270
cyberfall:tech_desk bench_1 at 0.20 -1.55 yaw 0
cyberfall:tech_desk bench_2 at 1.90 -1.55 yaw 0
cyberfall:tech_desk bench_3 at 3.60 -1.55 yaw 0
cyberfall:tech_chair at 0.20 -0.80 yaw 180
cyberfall:tech_chair at 3.60 -0.80 yaw 180
cyberfall:tower_computer at 0.60 -1.55 above 0.74
cyberfall:small_computer at 1.60 -1.55 above 0.74
cyberfall:desk_monitor at 0.05 -1.60 above 0.74
cyberfall:desk_monitor at 3.70 -1.60 above 0.74
cyberfall:orange_radio at 2.30 -1.55 above 0.74
cyberfall:store_rack at -1.24 1.20 yaw 90
cyberfall:store_rack at -1.24 2.15 yaw 90
cyberfall:store_rack at -1.24 3.10 yaw 90
cyberfall:server_rack at 9.40 -1.55 yaw 0
cyberfall:nineties_desk at 9.38 1.20 yaw 270
cyberfall:eighties_television at 9.42 1.20 yaw 270 above 0.73
cyberfall:nineties_desk at -0.60 5.38 yaw 180
cyberfall:teal_terminal at -0.60 5.38 yaw 180 above 0.73
cyberfall:tech_desk island_1 at 1.90 2.60 yaw 270
cyberfall:tech_desk island_2 at 2.60 2.60 yaw 90
cyberfall:tower_computer at 1.90 2.20 yaw 270 above 0.74
cyberfall:small_computer at 1.90 2.90 yaw 270 above 0.74
cyberfall:olive_radio at 2.60 2.30 yaw 90 above 0.74
cyberfall:orange_radio at 2.60 3.00 yaw 90 above 0.74
cyberfall:gun_case at 5.60 2.50 yaw 90
cyberfall:gun_case at 5.60 1.56 yaw 90
cyberfall:street_kiosk at 9.40 3.00 yaw 270
cyberfall:server_rack at 8.60 -1.55 yaw 0
cyberfall:server_rack at 5.40 -1.55 yaw 0
{lamp('plain_lamp',1.60,1.40,4.07)}
{lamp('plain_lamp',6.40,1.40,4.07)}
{lamp('plain_lamp',1.60,4.20,4.07)}
{lamp('plain_lamp',7.60,4.20,4.07)}
cyberfall:store_rack at 0.30 -5.53 yaw 0
cyberfall:store_rack at 1.25 -5.53 yaw 0
cyberfall:blue_crate at 7.60 -5.30 yaw 5
cyberfall:red_crate at 8.30 -5.20 yaw -9
{lamp('plain_lamp',4.00,-3.90,4.07)}
cyberfall:staff_lockers post_1 at -2.00 3.90 yaw 270
cyberfall:staff_lockers post_2 at -2.00 3.16 yaw 270
cyberfall:snack_machine snacks at -9.45 2.00 yaw 90
cyberfall:cold_drink_machine drinks at -9.45 3.30 yaw 90
cyberfall:velvet_sofa at -4.20 -0.12 yaw 0
cyberfall:mesa_news_box at -2.90 5.45 yaw 180
cyberfall:bar_poster at -1.61 1.00 yaw 270 above 1.55
cyberfall:bar_poster at -9.74 4.60 yaw 90 above 1.55
cyberfall:bar_poster at -5.80 -0.59 yaw 0 above 1.55
cyberfall:ranch_bed bed_1 at -8.60 -4.50 yaw 0
cyberfall:motel_wardrobe at -6.60 -5.43 yaw 0
cyberfall:velvet_sofa at -2.15 -3.20 yaw 270
cyberfall:nineties_desk at -4.90 -5.38 yaw 0
cyberfall:eighties_television at -4.90 -5.40 yaw 0 above 0.73
cyberfall:ranch_table at -3.60 -1.70
cyberfall:ranch_chair at -4.32 -1.70 yaw 90
cyberfall:flat_kitchen at -2.40 -5.43 yaw 0
cyberfall:flat_kitchen at -1.94 -5.43 yaw 0
cyberfall:nineties_fridge at -3.10 -5.37 yaw 0
{lamp('plain_lamp',-5.60,3.00,4.07)}
{lamp('cantina_lamp',-5.60,-3.20,3.35)}
''')
houses.append((o,None))

# the motel: six rooms towards the yard, reception towards the street
doors=[(-8.92,-6.06),(-4.92,-6.06),(-0.92,-6.06),(3.08,-6.06),(7.08,-6.06),(11.08,-6.06)]
m=house('blue_motel',[(-2,6.07,'front_door')]+[(x,z,f'room_door_{k+1}') for k,(x,z) in enumerate(doors)],1,{'front_door':'house_leaf_red'})
m.storey(1,'ground','room_floor_tiles','room_blue_walls','room_stucco')
walls=['room_red_walls','room_blue_walls','room_plaster']
t=[room('reception',-7.90,0.075,3.90,5.749,None,'room_stucco'),
   'cyberfall:eighties_bar desk at 0.60 1.90 yaw 0','marker counter at 0.60 0.90 yaw 180','cyberfall:eighties_phone at 0.00 1.95 above 1.07','cyberfall:small_computer at 1.30 1.85 yaw 180 above 1.07',
   'cyberfall:velvet_sofa at -7.30 2.60 yaw 90','cyberfall:glass_coffee_table at -6.30 2.60 yaw 90','cyberfall:potted_plant at -6.30 2.60 above 0.41','cyberfall:eighties_lamp at -7.45 0.60',
   'cyberfall:cold_drink_machine drinks at -4.60 0.40 yaw 0','cyberfall:snack_machine snacks at -3.30 0.40 yaw 0','cyberfall:staff_lockers keys at 3.45 0.60 yaw 270',
   lamp('plain_lamp',-5.40,3.00,4.07),lamp('plain_lamp',0.60,3.40,4.07)]
for k,(x,z) in enumerate(doors):
    x0=max(-11.749,-11.925+4*k-0.0); x1=min(11.749,x0+3.85) if k else -8.075
    x0=[-11.749,-7.925,-3.925,0.075,4.075,8.075][k]; x1=[-8.075,-4.075,-0.075,3.925,7.925,11.749][k]
    t+=[room(f'room_{k+1}',x0,-5.749,x1,-1.85,'room_floor_boards',walls[k%3]),room(f'bath_{k+1}',x0,-1.70,x1,-0.075,None,'room_stucco'),
        f'opening at {x1-0.75:.2f} -1.775 width 0.9 height 2.0',
        f'cyberfall:motel_bed bed_{k+1} at {x0+1.05:.2f} -3.15 yaw 90',f'cyberfall:motel_dresser at {x1-0.24:.2f} -3.55 yaw 270',f'cyberfall:motel_fridge at {x0+0.60:.2f} -2.18 yaw 180',
        f'cyberfall:motel_toilet at {x0+0.60:.2f} -0.46 yaw 180',f'cyberfall:motel_basin at {x0+1.75:.2f} -0.36 yaw 180',
        lamp('cantina_lamp',f'{(x0+x1)/2:.2f}','-3.90',3.35),lamp('plain_lamp',f'{(x0+x1)/2:.2f}','-0.90',4.07)]
m.add('\n'.join(t))
houses.append((m,None))

settings={}
text=['scene cyberfall:new_town','']
for q,only in houses:
    settings[q.kind]=q.settings
    text+=[f'inside cyberfall:new_town/{only} anew' if only else f'inside cyberfall:{q.kind}']+q.lines+['']
open(f'{out}/rooms.placements','w',newline='\n').write('\n'.join(text))
own={'yellow_cantina':('cantina',[(1,'flat_1',2.0,3.0),(1,'flat_2',2.0,-3.0),(2,'flat_3',2.0,3.0),(2,'flat_4',2.0,-3.0)]),'brick_lofts':('lofts',[(0,'grocery',5.0,1.0)]),'ochre_flats':('ochre',[(0,'workshop',5.0,1.0)])}
text=['scene cyberfall:new_town','']
for q,only in houses:
    if q.kind not in own or only: continue
    name,places=own[q.kind]; storeys=[l for l in q.lines if l.strip().startswith('storey ')]
    text.append(f'inside cyberfall:new_town/{name}')
    for n,l in enumerate(storeys):
        here=[p for p in places if p[0]==n]
        if here: text.append(l); text+=[f'        cyberfall:new_{w} at {x} {z}' for _,w,x,z in here]
    text.append('')
open(f'{out}/owners.placements','w',newline='\n').write('\n'.join(text))
leaves=['house_leaf_green shift 0.532 0 0','house_leaf_red shift 0.532 0 0','shop_leaf_wide shift 0.692 0 0','shop_leaf_narrow shift 0.577 0 0','motel_leaf shift 0.577 0 0']
open(f'{out}/import.settings','w',newline='\n').write('\n'.join(list(settings.values())+leaves)+'\n')
print(len(text),'lines')
