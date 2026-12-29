import math,sys
out=sys.argv[1]
H=dict(cantina=('yellow_cantina',1047.60,1045.25,180),a_spec=('terracotta_house',1064.70,1045.25,180),lofts=('brick_lofts',1086.65,1047.55,180),inn=('adobe_inn',1116.40,1047.55,180),
       ochre=('ochre_flats',1049.40,1098.75,0),headtrip=('terracotta_house',1068.60,1099.00,0),motel=('blue_motel',1090.10,1098.60,0))
def world(h,x,z):
    k,cx,cz,y=H[h]; a=math.radians(y); return cx+x*math.cos(a)+z*math.sin(a), cz+z*math.cos(a)-x*math.sin(a)
L=['scene cyberfall:new_town','','flatten ground at 1024 1024 radius 330 fade 90 height 40','',
 'cyberfall:avenue across_3 through 484 1024 814 1024 1234 1024 1564 1024','cyberfall:avenue down_3 through 1024 514 1024 844 1024 1204 1024 1534',
 'cyberfall:street across_2 through 814 934 1234 934','cyberfall:street across_4 through 814 1114 1234 1114','cyberfall:street down_2 through 914 844 914 1204','cyberfall:street down_4 through 1134 844 1134 1204',
 'cyberfall:alley back_alley through 1024 1072.1 1134 1072.1','',
 'cyberfall:town_paving north_paving around 1037.95 1037.95 1126.25 1037.95 1126.25 1068.1 1037.95 1068.1 from -0.4 to 0.27',
 'cyberfall:town_paving south_paving around 1037.95 1076.1 1076.3 1076.1 1076.3 1091.2 1104.0 1091.2 1104.0 1106.25 1037.95 1106.25 from -0.4 to 0.27',
 'cyberfall:town_lot motel_lot around 1076.3 1076.1 1126.25 1076.1 1126.25 1106.25 1104.0 1106.25 1104.0 1091.2 1076.3 1091.2 from -0.4 to 0.15','']
for n,(k,x,z,y) in H.items(): L.append(f'cyberfall:{k} {n} at {x:.2f} {z:.2f} yaw {y} above 0.27')
L.append('')
def on(h,thing,name,x,z,up,turn=0):
    X,Z=world(h,x,z); L.append(f'cyberfall:{thing} {name} at {X:.2f} {Z:.2f} yaw {(H[h][3]+turn)%360} above {up}')
on('cantina','asteroid_blues_sign','cantina_sign',2.0,6.30,3.05)
on('a_spec','a_spec_sign','gun_sign',0.0,6.30,2.95)
L.append('')
def put(thing,x,z,yaw,up=0.27,name=''): L.append(f'cyberfall:{thing} {name+" " if name else ""}at {x} {z} yaw {yaw} above {up}')
# the avenue in front of the bar and the shops
for t in [('mast_signal',1037.2,1034.6,0),('traffic_cabinet',1037.35,1041.6,270),('correo_box',1040.6,1034.5,180),('mesa_news_box',1041.5,1034.5,180),('hooded_phone',1048.3,1034.6,0),('hooded_phone',1049.3,1034.6,0),
          ('plaza_bench',1057.4,1035.0,0),('bronze_bin',1059.0,1034.7,0),('yellow_hydrant',1068.6,1034.3,0),('plaza_bench',1075.2,1035.0,0),('bronze_bin',1076.9,1034.7,0),('street_kiosk',1099.7,1037.3,180),('tram_stop',1104.0,1035.2,180),
          ('bronze_bin',1106.2,1034.7,0),('street_sign',1124.4,1034.5,0),('corner_signal',1129.0,1034.6,90),('yellow_hydrant',1129.6,1050.0,90),('green_bin',1129.7,1062.0,270)]: put(*t)
for x in (1046,1053,1065,1072,1081,1088,1095): put('twin_meter',x,1034.05,0)
L.append('')
# the little square between the lofts and the inn
for t in [('plaza_lamp',1102.6,1047.0,0),('plaza_bench',1100.6,1050.5,90),('plaza_bench',1104.6,1050.5,270),('bronze_bin',1100.4,1053.0,0),('snack_machine',1106.3,1056.2,270),('low_bench',1102.6,1055.2,0),('plaza_lamp',1102.6,1061.0,0)]: put(*t)
L.append('')
# yards and alley behind the houses
for t in [('green_bin',1041.2,1053.6,0),('green_bin',1041.9,1053.6,0),('blue_crate',1050.2,1053.5,12),('red_crate',1050.9,1053.4,-8),('ranch_road_lamp',1057.2,1062.0,0),('green_bin',1064.0,1053.6,0),('water_van',1068.6,1060.6,88,0.29),
          ('low_bench',1043.6,1053.3,0),('green_bin',1083.4,1058.3,0),('green_bin',1084.1,1058.3,0),('blue_crate',1090.4,1058.4,20),('ranch_road_lamp',1093.6,1063.6,0),('work_pickup',1096.8,1061.4,176,0.29),('red_crate',1113.0,1058.3,6),('ranch_road_lamp',1120.6,1062.0,0),
          ('mesa_wagon',1115.4,1063.4,92,0.29)]: put(*t)
for t in [('road_works',1111.5,1073.3,90,0.0),('tall_cone',1109.0,1071.4,0,0.0),('tall_cone',1114.0,1071.4,0,0.0),('market_bag',1064.8,1053.5,30,0.27),('old_papers',1059.4,1070.6,40,0.02),('street_litter',1088.0,1070.2,110,0.02),('fallen_can',1052.7,1053.8,20,0.27)]: put(*t)
L.append('')
# the street of the motel
for t in [('ranch_road_lamp',1072.4,1079.6,0),('green_bin',1044.0,1090.4,0),('green_bin',1044.7,1090.4,0),('low_bench',1053.6,1090.2,180),('blue_crate',1072.7,1090.6,14),('desert_post_box',1079.0,1109.4,180),('mesa_news_box',1080.0,1109.4,180),
          ('plaza_bench',1062.0,1109.2,180),('bronze_bin',1063.6,1109.5,0),('yellow_hydrant',1104.8,1109.4,0),('corner_signal',1037.0,1109.6,180),('hooded_phone',1103.0,1107.0,0)]: put(*t)
for x in (1106.4,1111.0,1120.4,1125.0): put('neon_bollard',x,1106.7,0,0.27)
L.append('')
# the motel's lot
for t in [('ranch_road_lamp',1078.4,1078.2,0,0.15),('ranch_road_lamp',1102.6,1078.2,0,0.15),('plaza_lamp',1124.8,1092.0,0,0.15),('desert_cabrio',1081.4,1083.6,182,0.17),('coyote_coupe',1089.6,1083.4,179,0.17),('rancho_pickup',1097.4,1083.8,181,0.17),
          ('mint_lowrider',1121.6,1080.6,268,0.17),('night_cab',1121.8,1084.6,272,0.17),('sundown_lowrider',1108.8,1098.0,91,0.17),('dune_buggy',1108.4,1102.0,88,0.17),('chrome_wedge',1121.4,1100.4,269,0.17)]: put(*t)
L.append('')
# parked along the streets
for t in [('taxi',1050.0,1032.35,90,0.02),('chrome_wedge',1068.0,1032.35,91,0.02),('mint_lowrider',1085.0,1032.4,89,0.02),('patrol_car',1096.0,1032.3,90,0.02),('coyote_coupe',1032.35,1052.0,0,0.02),('pickup',1032.4,1060.5,1,0.02),('desert_cabrio',1032.3,1088.0,359,0.02),('van',1032.35,1097.0,0,0.02),
          ('wedge',1128.3,1090.0,180,0.02),('lowrider',1070.0,1111.7,270,0.02)]: put(*t)
L.append('')
L+=['marker let_out at 1011.6 1040.3 yaw 90','marker corner_1 at 1036.2 1036.4 yaw 45','marker corner_2 at 1128.2 1036.4 yaw 45','marker corner_3 at 1128.2 1108.2 yaw 45','marker corner_4 at 1036.2 1108.2 yaw 45','marker square at 1102.6 1052.4 yaw 180','marker yard at 1086.0 1080.0 yaw 180','']
def person(kind,name,x,z,yaw,rest): L.append(f'cyberfall:{kind} {name} at {x} {z} yaw {yaw} above 0.27 {rest}')
T='cyberfall:new_town/'
def day(r,home,work,leisure,stroll=None): return f'day.routine cyberfall:{r} day.home {T}{home} day.work {T}{work} day.leisure {T}{leisure}'+(f' day.stroll {T}{stroll}' if stroll else '')
person('town_barkeep','keeper',1052.0,1036.6,180,day('barkeeper','cantina/bed_1','cantina/behind_bar','cantina/drink_1'))
person('gun_dealer','gun_seller',1064.7,1036.6,180,day('worker','cantina/bed_2','a_spec/counter','cantina/drink_2')+f' trade.stock cyberfall:gun_goods trade.store {T}a_spec/safe trade.money 400')
person('shopkeeper_woman','grocer',1078.0,1036.6,180,day('worker','cantina/bed_3','lofts/counter','cantina/drink_3')+f' trade.stock cyberfall:general_goods trade.store {T}lofts/shelf_1 trade.money 250')
person('walker_woman','regular',1057.0,1036.6,180,day('wanderer','cantina/bed_4','corner_1','cantina/drink_4','square'))
person('town_innkeeper','innkeeper',1114.0,1036.6,180,day('worker','inn/bed_1','inn/counter','inn/bed_1'))
person('town_tinkerer','tinkerer',1058.0,1108.2,0,day('worker','inn/bed_2','ochre/counter','cantina/drink_5'))
person('town_dreamer','dreamer',1068.6,1108.2,0,day('worker','motel/bed_1','headtrip/counter','cantina/drink_6'))
person('town_motel_clerk','clerk',1088.0,1108.2,0,day('worker','motel/bed_2','motel/counter','square'))
person('town_miner','guest_1',1086.0,1088.0,0,day('wanderer','motel/bed_4','corner_3','headtrip/dream_1','corner_4'))
person('town_driver','guest_2',1090.0,1088.0,0,day('wanderer','motel/bed_5','corner_2','headtrip/dream_2','yard'))
open(f'{out}/block.placements','w',newline='\n').write('\n'.join(L)+'\n'); print(len(L))
