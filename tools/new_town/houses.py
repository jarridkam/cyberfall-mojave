from plans import plan,lamp
C='room_concrete'; TILE='room_floor_tiles'; WOOD='room_floor_boards'; WHITE='room_stucco'; PLASTER='room_plaster'; RED='room_red_walls'; BLUE='room_blue_walls'; BRICK='room_brick'; DARK='room_dark_ceiling'
def poster(*places): return '\n'.join(f'bar_poster at {x} {z} yaw {yaw} above 1.55' for x,z,yaw in places)
def row(thing,start,step,count,axis,rest,name=None,first=1): return '\n'.join(f'{thing} {name+"_"+str(first+i)+" " if name else ""}at '+(f'{start[0]+i*step:.2f} {start[1]:.2f}' if axis=='x' else f'{start[0]:.2f} {start[1]+i*step:.2f}')+f' {rest}' for i in range(count))
def desks(x,z,screens=True): return f'''
    tech_desk at {x} {z+0.35} yaw 0
    tech_chair at {x} {z+1.07} yaw 180
    tech_desk at {x} {z-0.35} yaw 180
    tech_chair at {x} {z-1.07} yaw 0
    desk_monitor at {x-0.30:.2f} {z+0.30:.2f} yaw 0 above 0.74
    desk_monitor at {x+0.30:.2f} {z-0.30:.2f} yaw 180 above 0.74
    tower_computer at {x+0.45:.2f} {z+0.35:.2f} yaw 0 above 0.74
    small_computer at {x-0.45:.2f} {z-0.35:.2f} yaw 180 above 0.74'''
houses={}

def police():
    q=plan('ribbed_offices',[(10.99,8.061,'front_door'),(6,-8.071,'yard_door')],(TILE,BLUE,WHITE)); W=(-11.749,-7.749,11.749,7.749)
    q.room('lobby',3.0,0.075,11.749,7.749); q.room('office',-11.749,0.075,2.85,7.749,floor=C,walls=WHITE); q.room('hall',-11.749,-3.9,11.749,-0.075,walls=WHITE)
    for i,(a,b) in enumerate(((-11.749,-8.4),(-8.25,-4.9),(-4.75,-1.4))): q.room(f'cell_{i+1}',a,-7.749,b,-4.05,floor=C,walls=C,ceiling=C)
    q.room('armoury',-1.25,-7.749,4.4,-4.05,floor=C,walls=C); q.room('passage',4.55,-7.749,7.4,-4.05,floor=C,walls=C); q.room('staff',7.55,-7.749,11.749,-4.05,walls=PLASTER)
    q.gap(3.75,0.0,1.1); q.gap(2.925,1.6,1.1); q.gap(-9.0,0.0,1.4)
    for i,x in enumerate((-10.07,-6.57,-3.07)): q.gap(x,-3.975,leaf='house_leaf_red',name=f'cell_door_{i+1}')
    q.gap(3.4,-3.975,leaf='house_leaf_red',name='armoury_door',more=' lock.level 55 lock.locked true'); q.gap(6.0,-3.975,1.6,2.4); q.gap(9.65,-3.975,1.1)
    q.add(f'''
    eighties_bar desk_1 at 5.60 3.10 yaw 0
    eighties_bar desk_2 at 8.00 3.10 yaw 0
    marker desk at 6.80 2.20 yaw 180
    small_computer desk_computer at 5.30 3.05 yaw 180 above 1.07
    eighties_phone at 7.60 3.05 yaw 160 above 1.07
    olive_radio at 8.50 3.05 yaw 180 above 1.07
    velvet_sofa at 11.25 2.90 yaw 270
    snack_machine at 8.90 0.32 yaw 0
    cold_drink_machine at 10.00 0.32 yaw 0
    ranch_chair at 3.30 4.90 yaw 90
    ranch_chair at 3.30 5.50 yaw 90
    ranch_chair at 3.30 6.10 yaw 90
    ranch_chair at 3.30 6.70 yaw 90
    mesa_news_box at 7.60 7.45 yaw 180
    {poster((3.01,3.6,90),(3.01,4.4,90),(6.4,0.08,0),(7.2,0.08,0),(11.74,4.4,270))}
    {lamp('office_lamp',(5.8,1.6),(6.2,5.4),(9.8,5.2))}
    {desks(-8.4,3.9)}
    {desks(-5.0,3.9)}
    {desks(-1.6,3.9)}
    {row('staff_lockers',(-7.3,0.32),0.74,4,'x','yaw 0')}
    ranch_bookshelf at -3.90 0.25 yaw 0
    ranch_bookshelf at -3.24 0.25 yaw 0
    ranch_bookshelf at -2.58 0.25 yaw 0
    dispatch_desk at -11.38 6.20 yaw 90
    clerk_chair at -10.55 6.20 yaw 270
    dispatch_desk at -11.38 4.50 yaw 90
    clerk_chair at -10.55 4.50 yaw 270
    server_rack at 1.30 7.37 yaw 180
    server_rack at 0.60 7.37 yaw 180
    {poster((-6.0,7.74,180),(-5.2,7.74,180),(-4.4,7.74,180),(2.84,3.9,270),(-11.74,2.6,90))}
    {lamp('office_lamp',(-9.6,2.4),(-4.6,2.4),(0.4,2.6),(-7.0,6.4),(-1.6,6.4))}
    staff_lockers at -6.00 -0.36 yaw 180
    staff_lockers at -5.26 -0.36 yaw 180
    staff_lockers at -4.52 -0.36 yaw 180
    low_bench at -2.00 -0.45 yaw 180
    low_bench at 0.80 -0.45 yaw 180
    kiosk at 7.00 -0.36 yaw 180
    {poster((-0.6,-0.08,180),(2.4,-0.08,180),(8.2,-0.08,180),(-11.74,-2.0,90))}
    {lamp('office_lamp',(-9.0,-2.0),(-3.4,-2.0),(2.2,-2.0),(8.0,-2.0))}
    ''')
    for i,a in enumerate((-11.749,-8.25,-4.75)): q.add(f'''
    motel_bed cot_{i+1} at {a+0.80:.2f} -6.65 yaw 0
    motel_toilet at {a+3.00:.2f} -7.37 yaw 0
    {lamp('office_lamp',(round(a+1.9,2),-5.3))}''')
    q.add(f'''
    {row('staff_lockers',(-0.86,-7.50),0.74,5,'x','yaw 0','arms')}
    store_rack at -1.02 -6.30 yaw 90
    store_rack at -1.02 -5.50 yaw 90
    gun_case at 1.30 -5.75 yaw 0
    gun_case at 0.36 -5.75 yaw 0
    border_carbine at 1.20 -5.74 yaw 8 above 1.015
    slab_pistol at 0.30 -5.74 yaw 60 above 1.015
    ammo_box at 3.95 -7.55 yaw 0
    ammo_box at 4.18 -7.10 yaw 90
    {lamp('office_lamp',(1.6,-5.0))}
    blue_crate at 4.95 -7.35 yaw 6
    red_crate at 4.95 -6.65 yaw -8
    {lamp('office_lamp',(6.0,-5.8))}
    nineties_fridge at 7.98 -7.37 yaw 0
    flat_kitchen at 8.62 -7.42 yaw 0
    flat_kitchen at 9.08 -7.42 yaw 0
    ranch_table at 10.70 -6.30
    ranch_chair at 10.70 -7.05 yaw 0
    ranch_chair at 10.70 -5.55 yaw 180
    coffee_cup at 10.60 -6.20 above 0.76
    taco_box at 10.90 -6.45 yaw 20 above 0.76
    {lamp('office_lamp',(9.6,-5.9))}
    ''')
    return q
houses['ribbed_offices']=police()

def neon_spur():
    q=plan('cocktail_bar',[(1.205,8.061,'front_door'),(-6.061,5.025,'side_door'),(1.190,-8.061,'yard_door')],(WOOD,RED,DARK))
    q.room('bar',-5.749,-1.0,5.749,7.749); q.room('dance',-5.749,-7.749,5.749,-1.15,floor='club_floor',walls='club_walls'); q.gap(-0.60,-1.075,5.0,3.4)
    q.add(f'''
    eighties_bar counter_1 at 3.90 5.30 yaw 270
    eighties_bar counter_2 at 3.90 2.90 yaw 270
    {row('cantina_back_bar',(5.49,1.95),1.05,5,'z','yaw 270','shelf')}
    marker behind_bar at 4.70 4.10 yaw 90
    {row('cantina_bar_stool',(3.00,2.10),0.90,5,'z','yaw 90','drink')}
    standing_bottle at 3.95 2.40 above 1.07
    coffee_cup at 3.85 3.40 above 1.07
    standing_bottle at 3.92 4.70 above 1.07
    cantina_booth booth_1 at -4.90 -0.55 yaw 0
    ranch_table at -4.90 0.40
    cantina_booth booth_2 at -4.90 1.45 yaw 180
    cantina_booth booth_3 at -2.60 2.20 yaw 0
    ranch_table at -2.60 3.15
    cantina_booth booth_4 at -2.60 4.20 yaw 180
    standing_bottle at -4.80 0.45 above 0.76
    smokes at -2.45 3.05 yaw 30 above 0.76
    velvet_sofa at -0.70 7.20 yaw 180
    glass_coffee_table at -0.70 6.20
    fallen_can at -0.60 6.25 yaw 30 above 0.41
    eighties_lamp at -2.00 7.40
    {poster((-5.74,2.6,90),(-5.74,3.4,90),(5.74,0.2,270),(5.74,-0.5,270))}
    {lamp('cantina_lamp',(3.4,2.9),(3.4,5.3),(-2.6,3.15),(-4.6,0.45))}
    neon_spur_sign at -5.74 -4.45 yaw 90 above 1.10
    server_rack at -5.35 -7.36 yaw 0
    server_rack at 5.35 -7.36 yaw 0
    server_rack at 5.35 -1.56 yaw 180
    tech_desk stage at 4.20 -4.45 yaw 270
    nineties_stereo at 4.25 -4.80 yaw 270 above 0.74
    teal_deck at 4.20 -4.20 yaw 270 above 0.74
    marker music at 5.00 -4.45 yaw 90
    velvet_sofa at -3.60 -7.22 yaw 0
    velvet_sofa at 3.40 -7.22 yaw 0
    {lamp('club_lamp_pink',(-3.0,-4.4),(2.2,-6.0))}
    {lamp('club_lamp_blue',(0.0,-2.6),(0.0,-6.4))}
    ''')
    return q
houses['cocktail_bar']=neon_spur()

def static_cactus():
    q=plan('skull_tower',[(8.95,10.061,'front_door'),(-14.071,0,'side_door'),(12,-10.071,'yard_door')],(C,BRICK,DARK))
    q.room('foyer',5.9,3.2,13.749,9.749,floor=TILE,walls=RED); q.room('bar',-4.0,-3.5,5.75,9.749,floor=WOOD); q.room('dance',-13.749,-3.5,-4.15,9.749,floor='club_floor_green',walls='club_walls')
    q.room('office',5.9,-3.5,13.749,3.05,floor=WOOD,walls=PLASTER,ceiling=WHITE); q.room('store',5.9,-9.749,13.749,-3.65,ceiling=C); q.room('lounge',-13.749,-9.749,5.75,-3.65,floor=WOOD,walls=RED)
    q.gap(5.825,6.5,2.4,2.8); q.gap(-4.075,4.6,7.0,3.5); q.gap(4.8,-3.575,1.3,2.4); q.gap(12.4,3.125,leaf='house_leaf_red',name='office_door'); q.gap(12.4,-3.575,1.2); q.gap(5.825,-6.6,1.1); q.gap(-11.4,-3.575,1.6,2.4)
    q.add(f'''
    nineties_desk till at 11.60 6.60 yaw 270
    clerk_chair at 12.50 6.60 yaw 270
    staff_lockers at 13.48 5.20 yaw 270
    staff_lockers at 13.48 4.46 yaw 270
    velvet_sofa at 6.95 3.72 yaw 0
    velvet_sofa at 9.00 3.72 yaw 0
    potted_plant at 11.60 6.95 above 0.73
    mesa_news_box at 6.30 9.45 yaw 180
    {poster((8.0,3.21,0),(10.3,3.21,0),(11.0,3.21,0),(5.91,4.4,90),(5.91,8.6,90))}
    {lamp('cantina_lamp',(7.6,6.4),(11.4,5.4))}
    eighties_bar counter_1 at -2.60 -1.10 yaw 0
    eighties_bar counter_2 at -0.20 -1.10 yaw 0
    eighties_bar counter_3 at 2.20 -1.10 yaw 0
    {row('cantina_back_bar',(-3.45,-3.24),1.05,7,'x','yaw 0','shelf')}
    marker behind_bar at -0.20 -2.10 yaw 180
    {row('cantina_bar_stool',(-3.20,-0.20),1.0,7,'x','yaw 180','drink')}
    standing_bottle at -2.10 -1.05 above 1.07
    coffee_cup at 0.60 -1.00 above 1.07
    standing_bottle at 1.70 -1.05 above 1.07
    cantina_pool_table pool at 3.40 2.90 yaw 90
    cantina_booth booth_1 at -3.10 9.10 yaw 90
    ranch_table at -2.10 9.10
    cantina_booth booth_2 at -1.10 9.10 yaw 270
    cantina_booth booth_3 at 0.30 9.10 yaw 90
    ranch_table at 1.30 9.10
    cantina_booth booth_4 at 2.30 9.10 yaw 270
    standing_bottle at -2.00 9.20 above 0.76
    taco_box at 1.40 9.00 yaw 30 above 0.76
    nineties_desk at 5.40 9.10 yaw 270
    nineties_stereo hall_stereo at 5.40 9.10 yaw 270 above 0.73
    {poster((5.74,1.0,270),(5.74,1.8,270),(5.74,0.2,270))}
    {lamp('cantina_lamp',(-1.6,-0.6),(1.8,-0.6),(-1.8,8.0),(3.4,2.9),(2.2,7.6))}
    static_cactus_sign at -13.74 5.60 yaw 90 above 1.10
    tech_desk stage at -8.20 -2.70 yaw 0
    nineties_stereo at -8.55 -2.72 yaw 0 above 0.74
    coal_deck at -7.95 -2.70 yaw 0 above 0.74
    marker music at -8.20 -3.10 yaw 180
    server_rack at -9.90 -3.10 yaw 0
    server_rack at -6.50 -3.10 yaw 0
    server_rack at -13.40 9.36 yaw 180
    server_rack at -4.55 9.36 yaw 180
    {row('velvet_sofa',(-11.9,9.22),2.1,3,'x','yaw 180')}
    {lamp('club_lamp_pink',(-11.6,2.4),(-6.6,6.6))}
    {lamp('club_lamp_blue',(-11.6,7.0),(-6.6,1.6))}
    velvet_sofa at -9.20 -9.20 yaw 0
    glass_coffee_table at -9.20 -8.20
    velvet_sofa at -6.00 -9.20 yaw 0
    glass_coffee_table at -6.00 -8.20
    velvet_sofa at -2.80 -9.20 yaw 0
    glass_coffee_table at -2.80 -8.20
    velvet_sofa at 0.40 -9.20 yaw 0
    glass_coffee_table at 0.40 -8.20
    ranch_armchair at -13.25 -8.55 yaw 90
    ranch_armchair at -13.20 -6.80 yaw 100
    ranch_table at -12.20 -7.85
    snack_machine snacks at -7.60 -4.00 yaw 180
    cold_drink_machine drinks at -6.40 -4.00 yaw 180
    cantina_pool_table at -1.80 -5.80 yaw 0
    eighties_lamp at -13.40 -9.40
    eighties_lamp at 2.00 -9.40
    {poster((-4.6,-3.66,180),(-3.8,-3.66,180),(0.6,-3.66,180),(-13.74,-5.2,90))}
    {lamp('cantina_lamp',(-12.0,-7.2),(-7.6,-7.4),(-1.8,-5.9),(2.6,-7.4))}
    tech_desk at 8.60 -3.08 yaw 0
    clerk_chair at 8.60 -2.20 yaw 180
    desk_monitor at 8.30 -3.10 yaw 0 above 0.74
    eighties_phone at 9.10 -3.05 yaw 10 above 0.74
    staff_lockers safe at 6.15 -2.40 yaw 90 lock.level 45 lock.locked true
    ranch_bookshelf at 6.07 -0.60 yaw 90
    ranch_bookshelf at 6.07 0.06 yaw 90
    ranch_bookshelf at 6.07 0.72 yaw 90
    velvet_sofa at 13.25 -0.30 yaw 270
    glass_coffee_table at 12.20 -0.30 yaw 90
    {poster((9.4,3.04,180),(8.6,3.04,180),(13.74,1.4,270))}
    {lamp('plain_lamp',(9.4,0.0))}
    {row('store_rack',(6.30,-9.52),0.95,4,'x','yaw 0')}
    store_rack at 6.12 -4.40 yaw 90
    blue_crate at 13.30 -6.40 yaw 8
    red_crate at 13.30 -7.20 yaw -6
    blue_crate at 13.30 -8.00 yaw 3
    {lamp('plain_lamp',(9.6,-6.6))}
    ''')
    return q
houses['skull_tower']=static_cactus()

def market():
    q=plan('market_tower',[(-3.08,8.061,'front_door'),(-8.061,0.92,'avenue_door'),(3.08,-8.061,'back_door')],(TILE,WHITE,WHITE)); e=7.745
    q.shape('hall',[(-e,-e),(e,-e),(e,3.76),(3.8,3.76),(3.8,e),(-e,e)]); q.room('store',3.95,3.91,e,e,floor=C,walls=C); q.gap(5.8,3.835,1.2)
    q.add(f'''
    gun_counter till_1 at -5.60 5.60 yaw 90
    gun_counter till_2 at -5.60 3.60 yaw 90
    marker counter at -6.40 5.60 yaw 270
    small_computer at -5.65 5.85 yaw 90 above 0.97
    small_computer at -5.65 3.85 yaw 90 above 0.97
    {row('nineties_fridge',(0.30,7.30),0.80,4,'x','yaw 180','cold')}
    {row('shop_shelves',(-3.83,-4.40),1.28,5,'z','yaw 270','shelf',1)}
    {row('shop_shelves',(-3.37,-4.40),1.28,5,'z','yaw 90','shelf',6)}
    {row('shop_shelves',(-0.83,-4.40),1.28,6,'z','yaw 270','shelf',11)}
    {row('shop_shelves',(-0.37,-4.40),1.28,6,'z','yaw 90','shelf',17)}
    {row('shop_shelves',(2.17,-4.40),1.28,6,'z','yaw 270','shelf',23)}
    {row('shop_shelves',(2.63,-4.40),1.28,6,'z','yaw 90','shelf',29)}
    snack_machine snacks at -6.90 -7.40 yaw 0
    {row('shop_shelves',(7.50,0.60),1.28,1,'z','yaw 270','shelf',35)}
    red_crate at -6.90 -3.60 yaw 4
    blue_crate at -6.90 -4.30 yaw -6
    red_crate at -6.90 -4.26 yaw 12 above 0.22
    cantina_booth rest_1 at 6.60 -6.90 yaw 0
    ranch_table at 6.60 -5.90
    cantina_booth rest_2 at 6.60 -4.85 yaw 180
    milk_carton at 6.70 -5.80 above 0.76
    {poster((3.79,5.0,270),(3.79,6.6,270))}
    {lamp('office_lamp',(-5.6,5.2),(-5.6,-1.8),(-2.1,3.6),(-2.1,-2.0),(0.9,-2.0),(0.9,3.4),(4.9,-2.0),(4.9,1.6),(-2.1,-6.4),(4.0,-6.4))}
    store_rack at 4.18 6.80 yaw 90
    store_rack at 4.18 5.90 yaw 90
    blue_crate at 7.30 7.30 yaw 5
    red_crate at 6.60 7.30 yaw -5
    blue_crate at 6.62 7.32 yaw 9 above 0.22
    {lamp('office_lamp',(5.8,5.8))}
    ''')
    return q
houses['market_tower']=market()

def flat_right(name,number,flip,kind):
    s=-1 if flip else 1; y=lambda yaw: (180-yaw)%360 if flip else yaw; z=lambda v: f'{s*v:.2f}'
    base=[('stove','ranch_stove',2.70,7.38,180),('kitchen','flat_kitchen',3.42,7.43,180),('kitchen','flat_kitchen',3.88,7.43,180),('cold','nineties_fridge',4.54,7.36,180),('table','ranch_table',4.30,4.60,0),('chair','ranch_chair',4.30,3.86,0),('chair','ranch_chair',4.30,5.34,180),
          ('bed','motel_bed' if kind else 'ranch_bed',8.62,6.90,270),('bed','motel_bed' if kind else 'ranch_bed',8.62,4.40,270),('wardrobe','motel_wardrobe',9.45,1.90,270),('sofa','velvet_sofa' if kind else 'ranch_armchair',6.30,0.66,0),('low','glass_coffee_table',6.30,1.75,0),('lamp','eighties_lamp',7.60,0.36,0),('shelf','ranch_bookshelf',2.33,5.90,90)]
    out=[]; beds=iter((number,number+1))
    for what,thing,x,v,yaw in base: out.append(f'{thing} {"bed_"+str(next(beds))+" " if what=="bed" else ""}at {x} {z(v)} yaw {y(yaw)}')
    out+=[f'potted_plant at 6.30 {z(1.75)} above 0.41',f'coffee_cup at 4.20 {z(4.7)} above 0.76',f'bar_poster at 9.74 {z(3.1)} yaw 270 above 1.55',lamp('cantina_lamp',(4.3,z(4.6)),(7.2,z(2.9)))]
    return '\n'.join(out)
def left(text):
    out=[]
    for l in text.split('\n'):
        t=l.split()
        if not t: continue
        i=t.index('at'); t[i+1]=f'{-float(t[i+1]):g}'
        if 'yaw' in t: k=t.index('yaw'); t[k+1]=f'{(-float(t[k+1]))%360:g}'
        out.append(' '.join(t))
    return '\n'.join(out)
def copper():
    q=plan('copper_tower_block',[(0,8.071,'front_door'),(0,-8.071,'yard_door')],(TILE,PLASTER,WHITE)); a,b=9.747,7.747
    q.room('hall',-2.0,-b,2.0,b); q.room('flat_1',2.15,0.075,a,b,floor=WOOD,walls=BLUE); q.room('flat_2',2.15,-b,a,-0.075,floor=WOOD,walls=PLASTER); q.room('flat_3',-a,0.075,-2.15,b,floor=WOOD,walls=RED); q.room('flat_4',-a,-b,-2.15,-0.075,floor=WOOD,walls=WHITE)
    for i,(x,z) in enumerate(((2.075,1.6),(2.075,-1.6),(-2.075,1.6),(-2.075,-1.6))): q.gap(x,z,leaf='house_leaf_green',name=f'flat_door_{i+1}')
    q.add(flat_right('flat_1',1,False,True)); q.add(flat_right('flat_2',3,True,False)); q.add(left(flat_right('flat_3',5,False,False))); q.add(left(flat_right('flat_4',7,True,True)))
    q.add(f'''
    staff_lockers post_1 at 1.72 5.60 yaw 270
    staff_lockers post_2 at 1.72 4.86 yaw 270
    velvet_sofa at -1.48 5.00 yaw 90
    snack_machine snacks at -1.70 -4.60 yaw 90
    cold_drink_machine drinks at -1.70 -5.80 yaw 90
    mesa_news_box at 1.70 7.00 yaw 270
    kiosk at 1.72 -5.00 yaw 270
    {poster((-1.99,3.2,90),(1.99,3.4,270),(1.99,-3.4,270),(-1.99,-3.2,90))}
    {lamp('office_lamp',(0.0,4.6),(0.0,0.0),(0.0,-4.6))}
    ''')
    return q
houses['copper_tower_block']=copper()

def mirador():
    q=plan('mirror_tower',[(8.99,10.061,'front_door'),(10.061,-0.995,'avenue_door'),(-4,-10.071,'yard_door')],('corpo_floor','corpo_walls','corpo_walls')); e=9.749
    q.room('lobby',-2.0,-4.0,e,e); q.room('office',-e,2.0,-2.15,e,floor=WOOD,walls=WHITE,ceiling=WHITE); q.room('meeting',-e,-4.0,-2.15,1.85,floor=WOOD,walls='corpo_walls'); q.room('records',-e,-e,-2.15,-4.15,floor=C,walls=C,ceiling=C); q.room('lifts',-2.0,-e,e,-4.15)
    q.gap(-2.075,7.4,1.2,2.4); q.gap(-2.075,-2.2,1.6,2.4); q.gap(3.9,-4.075,2.6,2.9); q.gap(-8.4,-4.075,1.1); 
    q.add(f'''
    eighties_bar desk_1 at 0.60 3.10 yaw 90
    eighties_bar desk_2 at 0.60 5.50 yaw 90
    marker counter at -0.40 4.30 yaw 270
    small_computer at 0.55 3.40 yaw 90 above 1.07
    eighties_phone at 0.60 4.60 yaw 90 above 1.07
    potted_plant at 0.60 6.30 above 1.07
    mirador_sign at -1.99 4.30 yaw 90 above 1.60
    velvet_sofa at 5.40 2.60 yaw 90
    velvet_sofa at 7.60 2.60 yaw 270
    glass_coffee_table at 6.50 2.60 yaw 90
    velvet_sofa at 5.40 5.20 yaw 90
    velvet_sofa at 7.60 5.20 yaw 270
    glass_coffee_table at 6.50 5.20 yaw 90
    potted_plant at 6.50 2.60 above 0.41
    potted_plant at 6.50 5.20 above 0.41
    eighties_lamp at 5.40 3.90
    eighties_lamp at 7.60 3.90
    kiosk rates at 8.10 -3.70 yaw 0
    kiosk at 7.20 -3.70 yaw 0
    cream_terminal at 0.60 2.45 yaw 270 above 1.07
    {lamp('office_lamp',(2.0,1.4),(2.2,6.6),(6.5,3.9),(6.5,-1.6),(8.4,8.4),(1.0,-2.0))}
    {desks(-7.6,5.4)}
    {desks(-4.6,5.4)}
    {row('ranch_bookshelf',(-9.30,9.57),0.66,4,'x','yaw 180')}
    staff_lockers at -9.50 3.16 yaw 90
    staff_lockers at -9.50 2.40 yaw 90
    {poster((-6.2,2.01,0),(-5.4,2.01,0),(-9.74,5.4,90))}
    {lamp('office_lamp',(-7.4,3.4),(-4.4,3.4),(-6.0,7.6))}
    ranch_table at -7.10 -0.60
    ranch_table at -6.10 -0.60
    ranch_table at -5.10 -0.60
    {row('clerk_chair',(-7.10,-1.55),1.0,3,'x','yaw 0')}
    {row('clerk_chair',(-7.10,0.35),1.0,3,'x','yaw 180')}
    coffee_cup at -7.00 -0.50 above 0.76
    teal_deck at -6.10 -0.60 yaw 0 above 0.76
    motel_television at -9.40 -0.60 yaw 90
    {lamp('cantina_lamp',(-6.1,-0.6),(-3.6,-2.6))}
    {row('store_rack',(-9.35,-9.52),0.85,5,'x','yaw 0')}
    {row('staff_lockers',(-2.42,-8.60),0.74,5,'z','yaw 270','vault')}
    store_rack at -9.52 -5.60 yaw 90
    store_rack at -9.52 -6.50 yaw 90
    {lamp('office_lamp',(-7.0,-6.8),(-3.8,-6.8))}
    snack_machine snacks at -1.65 -6.00 yaw 90
    cold_drink_machine drinks at -1.65 -7.20 yaw 90
    velvet_sofa at 9.24 -6.00 yaw 270
    potted_plant at 1.00 -9.40 above 0
    traffic_cabinet at 3.00 -9.42 yaw 0
    traffic_cabinet at 4.80 -9.42 yaw 0
    {poster((9.74,-7.6,270),(-1.99,-8.6,90))}
    {lamp('office_lamp',(1.0,-7.0),(6.6,-7.0))}
    ''')
    return q
houses['mirror_tower']=mirador()

def titan():
    q=plan('black_mirror_tower',[(10.99,10.061,'front_door'),(12.061,-0.995,'side_door'),(-6,-10.071,'yard_door')],('corpo_floor','corpo_walls','corpo_walls')); a,b=11.749,9.749
    q.room('lobby',0.0,-2.4,a,b); q.room('refit',-a,1.0,-0.15,b,floor=TILE,walls=WHITE,ceiling=WHITE); q.room('workshop',-a,-b,-0.15,0.85,floor=C,walls=C,ceiling=C); q.room('lifts',0.0,-b,a,-2.55)
    q.gap(-0.075,7.8,1.6,2.4); q.gap(4.0,-2.475,2.6,2.9); q.gap(-9.6,0.925,1.2); q.gap(-0.075,-5.6,1.2)
    q.add(f'''
    eighties_bar desk_1 at 2.80 3.20 yaw 90
    eighties_bar desk_2 at 2.80 5.60 yaw 90
    marker counter at 1.70 4.40 yaw 270
    small_computer at 2.75 3.60 yaw 90 above 1.07
    eighties_phone at 2.80 5.00 yaw 90 above 1.07
    titan_tech_sign at 0.01 3.60 yaw 90 above 1.50
    velvet_sofa at 7.00 2.20 yaw 90
    velvet_sofa at 9.40 2.20 yaw 270
    glass_coffee_table at 8.20 2.20 yaw 90
    velvet_sofa at 7.00 4.80 yaw 90
    velvet_sofa at 9.40 4.80 yaw 270
    glass_coffee_table at 8.20 4.80 yaw 90
    potted_plant at 8.20 2.20 above 0.41
    field_handheld at 8.20 4.90 yaw 30 above 0.41
    gun_case show_1 at 5.40 9.30 yaw 180
    gun_case show_2 at 6.34 9.30 yaw 180
    kiosk at 9.60 -2.10 yaw 0
    kiosk at 8.70 -2.10 yaw 0
    {lamp('office_lamp',(3.6,1.2),(3.6,6.8),(8.2,3.4),(8.2,-0.8),(9.8,8.4))}
    motel_bed chair_1 at -10.66 7.60 yaw 90
    motel_bed chair_2 at -10.66 4.60 yaw 90
    server_rack at -11.35 9.36 yaw 180
    tech_desk at -7.40 9.38 yaw 180
    tech_chair at -7.40 8.62 yaw 0
    desk_monitor at -7.10 9.42 yaw 180 above 0.74
    tower_computer at -7.90 9.38 yaw 180 above 0.74
    motel_basin at -5.60 9.42 yaw 180
    staff_lockers at -4.40 9.48 yaw 180
    staff_lockers at -3.66 9.48 yaw 180
    eighties_bar refit_desk at -3.40 5.20 yaw 90
    marker refit_counter at -4.40 5.20 yaw 270
    cream_terminal at -3.40 5.80 yaw 90 above 1.07
    velvet_sofa at -1.20 1.55 yaw 0
    velvet_sofa at -3.30 1.55 yaw 0
    {poster((-5.0,1.01,0),(-5.8,1.01,0),(-11.74,6.1,90),(-0.16,4.0,270),(-0.16,3.2,270))}
    {lamp('office_lamp',(-9.0,6.2),(-9.0,2.8),(-5.4,7.4),(-2.2,3.6))}
    {desks(-7.4,-3.4)}
    {desks(-4.0,-3.4)}
    {row('store_rack',(-11.52,-8.60),0.95,5,'z','yaw 90')}
    server_rack at -0.60 -9.36 yaw 0
    server_rack at -1.30 -9.36 yaw 0
    server_rack at -2.00 -9.36 yaw 0
    blue_crate at -10.90 -0.20 yaw 6
    red_crate at -11.40 -0.70 yaw -9
    nineties_desk at -4.00 0.50 yaw 180
    orange_radio at -4.00 0.50 yaw 180 above 0.73
    {lamp('office_lamp',(-9.0,-1.6),(-5.6,-1.6),(-8.2,-7.0),(-3.0,-6.6))}
    snack_machine snacks at 11.44 -5.00 yaw 270
    cold_drink_machine drinks at 11.44 -6.20 yaw 270
    velvet_sofa at 5.60 -9.22 yaw 0
    velvet_sofa at 8.00 -9.22 yaw 0
    eighties_lamp at 6.80 -9.40
    traffic_cabinet at 1.20 -9.42 yaw 0
    {poster((3.4,-9.74,0),(11.74,-8.0,270))}
    {lamp('office_lamp',(3.6,-6.0),(8.4,-6.0))}
    ''')
    return q
houses['black_mirror_tower']=titan()

def mimir():
    q=plan('glass_tower',[(2,8.071,'front_door'),(-2,8.071,'front_door_2'),(2,-8.071,'yard_door')],('corpo_floor','corpo_walls','corpo_walls')); a,b=11.746,7.746
    q.room('lobby',-5.0,-1.4,5.0,b); q.room('grid',5.15,-b,a,b,floor=C,walls=BLUE); q.room('servers',-a,-b,-5.15,b,floor='room_tread_plate',walls=C,ceiling=C); q.room('office',-5.0,-b,5.0,-1.55,floor=WOOD,walls=WHITE,ceiling=WHITE)
    q.gap(5.075,3.6,2.4,2.8); q.gap(-5.075,3.6,1.2); q.gap(0.0,-1.475,1.4,2.4); q.gap(-5.075,-4.6,1.2)
    seats=[]
    for i,(x,z) in enumerate(((7.2,-5.6),(7.2,-2.6),(7.2,0.4),(10.0,-5.6),(10.0,-2.6),(10.0,0.4))): seats.append(f'''
    ranch_armchair wave_{i+1} at {x} {z} yaw 180 seat.front 0 seat.side 1.05
    nineties_desk at {x} {z-1.10:.2f} yaw 0
    {"teal" if i%2 else "coal"}_deck at {x-0.25:.2f} {z-1.05:.2f} yaw 0 above 0.73
    {"teal" if i%2 else "cream"}_terminal at {x+0.22:.2f} {z-1.10:.2f} yaw 0 above 0.73''')
    q.add(f'''
    eighties_bar desk at 0.00 1.40 yaw 0
    marker counter at 0.00 0.30 yaw 180
    small_computer at -0.60 1.35 yaw 180 above 1.07
    eighties_phone at 0.60 1.40 yaw 160 above 1.07
    mimir_sign at -4.99 0.80 yaw 90 scale 0.85 above 2.20
    velvet_sofa at 3.70 0.80 yaw 270
    glass_coffee_table at 2.60 0.80 yaw 90
    teal_deck at 2.60 0.80 yaw 30 above 0.41
    kiosk at 4.70 6.60 yaw 270
    kiosk at 4.70 5.80 yaw 270
    kiosk at -4.70 1.20 yaw 90
    kiosk at -4.70 0.40 yaw 90
    {lamp('office_lamp',(0.0,3.4),(-3.2,2.4),(3.2,5.6),(-1.6,6.4))}
    {"".join(seats)}
    server_rack at 5.55 7.36 yaw 180
    server_rack at 6.25 7.36 yaw 180
    snack_machine snacks at 8.40 7.40 yaw 180
    cold_drink_machine drinks at 9.60 7.40 yaw 180
    velvet_sofa at 11.24 4.80 yaw 270
    {poster((11.74,2.6,270),(11.74,1.8,270),(5.16,-1.2,90),(5.16,-4.2,90),(5.16,1.2,90))}
    {lamp('cantina_lamp',(8.6,-4.6),(8.6,-1.2),(7.4,4.6))}
    {row('server_rack',(-10.90,-7.00),0.66,6,'x','yaw 0')}
    {row('server_rack',(-10.90,-2.60),0.66,6,'x','yaw 0')}
    {row('server_rack',(-10.90,1.20),0.66,6,'x','yaw 0')}
    {row('server_rack',(-10.90,5.00),0.66,6,'x','yaw 0')}
    {lamp('office_lamp',(-9.0,-4.4),(-9.0,-0.6),(-9.0,3.4),(-6.2,1.0))}
    {desks(-2.4,-4.9)}
    dispatch_desk at 4.64 -4.00 yaw 270
    clerk_chair at 3.80 -4.00 yaw 90
    ranch_bookshelf at -4.60 -7.57 yaw 0
    ranch_bookshelf at -3.94 -7.57 yaw 0
    staff_lockers at -0.60 -7.50 yaw 0
    staff_lockers at 0.14 -7.50 yaw 0
    {poster((-2.6,-1.56,180),(-1.8,-1.56,180),(4.99,-6.0,270))}
    {lamp('office_lamp',(-2.4,-3.2),(2.4,-4.6))}
    ''')
    return q
houses['glass_tower']=mimir()

def tailor():
    q=plan('terracotta_house',[(0,6.071,'front_door'),(4,-6.071,'yard_door')],(WOOD,PLASTER,WHITE),cut=False); e=5.749
    q.room('shop',-e,-1.95,e,e); q.room('workroom',-e,-e,e,-2.1,floor=TILE,walls=WHITE); q.gap(3.9,-2.025,1.1)
    q.add(f'''
    eighties_bar till at -3.40 0.60 yaw 0
    marker counter at -3.40 -0.60 yaw 180
    staff_lockers safe at -5.20 -1.70 yaw 0 lock.level 40 lock.locked true
    small_computer at -4.10 0.55 yaw 180 above 1.07
    human_player:southwest_drifter_hat at -2.90 0.60 yaw 200 above 1.07
    {row('shop_shelves',(5.52,0.40),1.28,4,'z','yaw 270','shelf')}
    gun_case show_1 at 0.60 2.30 yaw 270
    gun_case show_2 at 0.60 3.24 yaw 270
    gun_case show_3 at 1.14 2.30 yaw 90
    gun_case show_4 at 1.14 3.24 yaw 90
    human_player:southwest_drifter_hat at 0.62 2.30 yaw 30 above 1.02
    human_player:southwest_drifter_boots at 1.12 3.20 yaw 60 above 1.02
    motel_wardrobe at -5.42 3.00 yaw 90
    velvet_sofa at -5.24 4.75 yaw 90
    glass_coffee_table at -4.20 4.75 yaw 90
    potted_plant at -4.20 4.75 above 0.41
    eighties_lamp at -3.00 5.45
    motel_dresser at 1.20 -1.70 yaw 0
    {poster((-0.6,-1.94,0),(-1.4,-1.94,0),(-5.74,1.6,90),(5.74,-0.8,270))}
    {lamp('plain_lamp',(-3.0,0.2),(-3.0,3.6),(2.8,3.0),(2.8,-0.2))}
    nineties_desk bench_1 at -4.60 -5.38 yaw 0
    nineties_desk bench_2 at -3.40 -5.38 yaw 0
    clerk_chair at -4.00 -4.50 yaw 180
    orange_radio at -3.40 -5.42 yaw 0 above 0.73
    ranch_table at -0.60 -4.00
    ranch_table at 0.38 -4.00
    {row('store_rack',(-1.60,-5.52),0.85,4,'x','yaw 0')}
    motel_wardrobe at -5.42 -3.20 yaw 90
    {lamp('plain_lamp',(-3.4,-3.8),(1.4,-3.8))}
    ''')
    return q
houses['tailor']=tailor()

def pawnbroker():
    q=plan('terracotta_house',[(0,6.071,'front_door'),(4,-6.071,'yard_door')],(WOOD,BRICK,DARK),cut=False); e=5.749
    q.room('shop',-e,-1.95,e,e); q.room('store',-e,-e,e,-2.1,floor=C,walls=C,ceiling=C); q.gap(3.9,-2.025,1.1)
    q.add(f'''
    gun_counter till at -4.00 0.60 yaw 0
    gun_case case_1 at -2.93 0.60 yaw 0
    gun_case case_2 at -1.99 0.60 yaw 0
    gun_case case_3 at -1.05 0.60 yaw 0
    marker counter at -3.00 -0.60 yaw 180
    staff_lockers safe at -5.20 -1.70 yaw 0 lock.level 55 lock.locked true
    cream_terminal till_terminal at -4.20 0.60 yaw 180 above 0.97
    mesa_snub at -2.93 0.62 yaw 70 above 1.015
    cartridge_knife at -1.99 0.60 yaw 100 above 1.015
    {row('store_rack',(5.53,0.20),0.85,6,'z','yaw 270','shelf')}
    nineties_desk at -5.40 2.40 yaw 90
    nineties_desk at -5.40 3.60 yaw 90
    eighties_television at -5.42 2.20 yaw 90 above 0.73
    orange_radio at -5.44 3.30 yaw 90 above 0.73
    nineties_stereo at -5.44 4.00 yaw 90 above 0.73
    tech_desk at 1.20 2.60 yaw 270
    tech_desk at 1.90 2.60 yaw 90
    small_computer at 1.20 2.20 yaw 270 above 0.74
    tower_computer at 1.20 3.00 yaw 270 above 0.74
    coal_deck at 1.90 2.20 yaw 90 above 0.74
    olive_radio at 1.92 2.90 yaw 90 above 0.74
    ranch_armchair at -4.90 5.10 yaw 150
    eighties_lamp at -3.80 5.40
    house_altar at 1.40 -1.74 yaw 0
    server_rack at 2.40 -1.56 yaw 0
    {poster((-2.6,-1.94,0),(-1.8,-1.94,0),(-1.0,-1.94,0),(5.74,-1.2,270),(-5.74,1.4,90))}
    {lamp('cantina_lamp',(-2.8,0.9),(1.55,2.6),(-4.0,3.8),(4.2,1.2))}
    {row('store_rack',(-5.30,-5.52),0.85,6,'x','yaw 0')}
    store_rack at -5.52 -4.30 yaw 90
    blue_crate at -5.30 -2.60 yaw 8
    red_crate at -4.60 -2.50 yaw -12
    snack_machine at -2.60 -2.62 yaw 180
    traffic_cabinet at -0.90 -2.45 yaw 180
    {lamp('plain_lamp',(-3.0,-3.9),(2.0,-3.9))}
    ''')
    return q
houses['pawnbroker']=pawnbroker()

def boarding():
    q=plan('brick_lofts',[(-4,8.071,'front_door'),(8.99,8.061,'common_door'),(-4,-8.071,'yard_door'),(4,-8.071,'store_door')],(TILE,PLASTER,WHITE),cut=False); a,b=9.747,7.747
    q.room('hall',-5.6,-b,-1.6,b); bands=((-b,-4.0),(-3.85,-0.1),(0.05,3.8),(3.95,b)); walls=(BLUE,PLASTER,RED,WHITE)
    for i,(z0,z1) in enumerate(bands):
        q.room(f'room_{i+1}',-a,z0,-5.75,z1,floor=WOOD,walls=walls[i])
    q.room('room_5',-1.45,-3.3,2.45,0.85,floor=WOOD,walls=RED); q.room('room_6',-1.45,-b,2.45,-3.45,floor=WOOD,walls=BLUE)
    q.room('common',-1.45,1.0,a,b,floor=WOOD,walls=WHITE); q.room('kitchen',2.6,-3.3,a,0.85); q.room('store',2.6,-b,a,-3.45,floor=C,walls=C,ceiling=C)
    for i,(z0,z1) in enumerate(bands):
        q.gap(-5.675,round(z0+2.55,2),leaf='house_leaf_green',name=f'room_door_{i+1}')
        q.add(f'''
        motel_bed bed_{i+1} at -8.62 {z0+0.80:.2f} yaw 90
        motel_wardrobe at -8.85 {z1-0.36:.2f} yaw 180
        nineties_desk at -6.50 {z0+0.36:.2f} yaw 0
        eighties_lamp at -9.48 {z0+1.85:.2f}
        bar_poster at -9.74 {z0+0.80:.2f} yaw 90 above 1.55
        {lamp('cantina_lamp',(-7.4,round((z0+z1)/2,2)))}''')
    for i,z in((5,-1.2),(6,-5.6)):
        z0,z1=((-3.3,0.85),(-b,-3.45))[i-5]
        q.gap(-1.525,round(z0+2.8,2),leaf='house_leaf_green',name=f'room_door_{i}')
        q.add(f'''
        ranch_bed bed_{i} at 1.34 {z0+0.88:.2f} yaw 270
        motel_wardrobe at 1.60 {z1-0.36:.2f} yaw 180
        nineties_desk at -0.80 {z0+0.36:.2f} yaw 0
        {lamp('cantina_lamp',(0.5,round((z0+z1)/2+0.3,2)))}''')
    q.gap(-1.525,4.4,1.6,2.4); q.gap(6.2,0.925,2.4,2.6); q.gap(8.8,-3.375,1.1)
    q.add(f'''
    staff_lockers post_1 at -5.32 4.70 yaw 90
    staff_lockers post_2 at -1.88 6.70 yaw 270
    velvet_sofa at -5.08 0.80 yaw 90
    kiosk at -1.86 1.60 yaw 270
    snack_machine snacks at -1.92 -6.60 yaw 270
    {poster((-1.61,2.4,270),(-1.61,0.4,270),(-5.59,3.9,90))}
    {lamp('plain_lamp',(-3.6,5.2),(-3.6,0.4),(-3.6,-4.8))}
    {row('ranch_table',(1.00,2.60),2.2,3,'x','')}
    {row('ranch_chair',(1.00,1.85),2.2,2,'x','yaw 0')}
    {row('ranch_chair',(1.00,3.35),2.2,3,'x','yaw 180')}
    {row('ranch_table',(1.00,5.80),2.2,3,'x','')}
    {row('ranch_chair',(1.00,5.05),2.2,3,'x','yaw 0')}
    {row('ranch_chair',(1.00,6.55),2.2,3,'x','yaw 180')}
    coffee_cup at 1.10 2.70 above 0.76
    taco_box at 3.10 5.70 yaw 20 above 0.76
    soda_can at 5.50 5.90 above 0.76
    velvet_sofa at 9.24 3.00 yaw 270
    nineties_desk at 8.25 1.38 yaw 0
    eighties_television at 8.25 1.36 yaw 0 above 0.73
    house_altar at -1.24 7.10 yaw 90
    {poster((-1.44,2.4,90),(-1.44,3.0,90),(0.6,7.74,180),(2.0,1.01,0))}
    {lamp('cantina_lamp',(1.0,2.6),(3.2,5.8),(5.4,2.6),(7.8,5.0))}
    ranch_stove at 3.20 -2.96 yaw 0
    {row('flat_kitchen',(3.94,-2.99),0.46,5,'x','yaw 0')}
    nineties_fridge at 6.42 -2.93 yaw 0
    nineties_fridge at 7.22 -2.93 yaw 0
    ranch_table at 3.20 -0.40
    cold_drink_machine drinks at 2.94 -1.60 yaw 90
    {lamp('plain_lamp',(5.2,-1.0),(8.4,-1.0))}
    {row('store_rack',(5.40,-7.52),0.90,5,'x','yaw 0')}
    store_rack at 2.84 -5.00 yaw 90
    blue_crate at 9.30 -5.00 yaw 5
    red_crate at 9.30 -5.80 yaw -8
    {lamp('plain_lamp',(6.0,-5.6))}
    ''')
    return q
houses['boarding']=boarding()

def clinic():
    q=plan('adobe_inn',[(2,8.071,'front_door'),(6.99,8.061,'glass_door'),(-6,-8.071,'yard_door')],(TILE,WHITE,WHITE),cut=False); e=7.747
    q.room('waiting',0.5,1.2,e,e); q.room('treatment',-e,1.2,0.35,e,walls=BLUE); q.room('ward',-3.2,-e,e,1.05,walls=PLASTER); q.room('store',-e,-e,-3.35,1.05,floor=C,walls=C)
    q.gap(0.425,5.6,1.2,2.4); q.gap(4.8,1.125,1.4,2.4); q.gap(-5.6,1.125,1.1); q.gap(-3.275,-2.0,1.2)
    q.add(f'''
    eighties_bar till at 1.95 3.50 yaw 90
    marker counter at 1.00 3.50 yaw 270
    small_computer at 1.90 3.90 yaw 90 above 1.07
    eighties_phone at 1.95 3.00 yaw 90 above 1.07
    velvet_sofa at 7.24 2.60 yaw 270
    ranch_chair at 7.46 4.00 yaw 270
    glass_coffee_table at 6.10 2.60 yaw 90
    potted_plant at 6.10 2.60 above 0.41
    snack_machine snacks at 2.50 1.45 yaw 0
    {poster((3.4,1.21,0),(0.51,2.0,90),(0.51,7.2,90))}
    {lamp('office_lamp',(2.6,4.6),(5.8,3.0),(5.4,6.4))}
    motel_bed table at -4.60 5.60 yaw 0
    server_rack at -6.10 7.36 yaw 180
    tech_desk at -2.20 7.38 yaw 180
    clerk_chair at -2.20 6.50 yaw 0
    desk_monitor at -1.90 7.42 yaw 180 above 0.74
    tower_computer at -2.65 7.38 yaw 180 above 0.74
    motel_basin at -7.38 3.20 yaw 90
    staff_lockers at -7.50 4.60 yaw 90
    staff_lockers safe at -7.50 5.34 yaw 90 lock.level 35 lock.locked true
    motel_dresser at -2.40 1.50 yaw 0
    {poster((-0.6,1.21,0),(-7.74,6.6,90))}
    {lamp('office_lamp',(-4.6,4.4),(-1.6,4.4),(-4.6,6.8))}
    motel_bed bed_1 at -1.90 -6.62 yaw 0
    motel_bed bed_2 at 0.70 -6.62 yaw 0
    motel_bed bed_3 at 3.30 -6.62 yaw 0
    motel_bed bed_4 at 5.90 -6.62 yaw 0
    server_rack at -0.60 -7.36 yaw 0
    server_rack at 2.00 -7.36 yaw 0
    server_rack at 4.60 -7.36 yaw 0
    eighties_television at 2.02 0.62 yaw 180 above 0.73
    nineties_desk at 2.00 0.70 yaw 180
    motel_basin at -0.40 0.72 yaw 180
    ranch_armchair at 7.20 -3.60 yaw 270
    {poster((-3.19,-4.4,90),(7.74,-5.0,270),(1.0,1.04,180))}
    {lamp('office_lamp',(-0.8,-4.4),(4.4,-4.4),(-0.8,-0.8),(4.4,-0.8))}
    {row('store_rack',(-7.52,-4.40),0.90,5,'z','yaw 90')}
    staff_lockers at -3.62 -5.60 yaw 270
    staff_lockers at -3.62 -4.86 yaw 270
    blue_crate at -3.75 0.60 yaw 6
    {lamp('office_lamp',(-5.4,-1.2),(-5.4,-5.6))}
    ''')
    return q
houses['clinic']=clinic()
if __name__=='__main__':
    for n,q in houses.items():
        f=q.check(); print('==',n,len(q.lines),'lines',len(f),'faults')
        for l in f: print('  ',l)
