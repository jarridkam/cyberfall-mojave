import math,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import plans,houses
out,settings=sys.argv[1],sys.argv[2]
T='cyberfall:new_town/'
walls=dict(ribbed_offices=(12,8),cocktail_bar=(6,8),skull_tower=(14,10),market_tower=(8,8),copper_tower_block=(10,8),mirror_tower=(10,10),black_mirror_tower=(12,10),glass_tower=(12,8),yellow_cantina=(8,6),terracotta_house=(6,6),brick_lofts=(10,8),adobe_inn=(8,8))
H=dict(oasis_pd=('ribbed_offices',1000.80,1051.30,90),neon_spur=('cocktail_bar',969.40,1047.20,180),tailor=('terracotta_house',954.00,1045.25,180),matts_bar=('yellow_cantina',931.10,1045.25,180),static_cactus=('skull_tower',994.70,1095.00,0),
       market=('market_tower',1047.30,1000.80,0),boarding=('brick_lofts',1068.90,1000.85,0),pawnbroker=('terracotta_house',1088.20,1002.85,0),clinic=('adobe_inn',1116.95,1000.75,0),copper=('copper_tower_block',1114.90,951.10,180),
       mirador=('mirror_tower',998.70,998.80,0),titan=('black_mirror_tower',935.10,998.80,0),mimir=('glass_tower',935.10,951.00,180))
L=['scene cyberfall:new_town','','cyberfall:alley west_alley through 914 1072.1 1024 1072.1','cyberfall:alley north_alley through 1024 975.9 1134 975.9','cyberfall:alley far_alley through 914 975.9 1024 975.9','']
placed=[]
def ground(kind,name,x0,z0,x1,z1,to): L.append(f'cyberfall:{kind} {name} around {x0} {z0} {x1} {z0} {x1} {z1} {x0} {z1} from -0.4 to {to}')
def paving(name,*box): ground('town_paving',name,*box,0.27)
def lot(name,*box): ground('town_lot',name,*box,0.15)
paving('west_paving',921.75,1037.95,977.4,1068.1); lot('police_lot',977.4,1037.95,991.9,1068.1); paving('police_paving',991.9,1037.95,1010.05,1068.1)
lot('water_lot',921.75,1076.1,976.0,1106.25); paving('cactus_paving',976.0,1076.1,1010.05,1106.25)
paving('market_paving',1037.95,979.9,1126.25,1010.05); lot('power_lot',1037.95,941.75,1101.5,971.9); paving('copper_paving',1101.5,941.75,1126.25,971.9)
paving('tower_paving',921.75,979.9,1010.05,1010.05); paving('mimir_paving',921.75,941.75,950.0,971.9); lot('tower_lot',950.0,941.75,983.0,971.9); paving('park_paving',983.0,941.75,1010.05,971.9)
L.append('')
for name,(kind,x,z,yaw) in H.items(): L.append(f'cyberfall:{kind} {name} at {x:.2f} {z:.2f} yaw {yaw} above 0.27')
L.append('')
def world(house,x,z):
    _,cx,cz,yaw=H[house]; a=math.radians(yaw); return cx+x*math.cos(a)+z*math.sin(a),cz+z*math.cos(a)-x*math.sin(a)
def on(house,thing,name,x,z,up,turn=0):
    X,Z=world(house,x,z); L.append(f'cyberfall:{thing} {name} at {X:.2f} {Z:.2f} yaw {(H[house][3]+turn)%360} above {up}')
def put(thing,x,z,yaw,up=0.27,name='',more=''):
    placed.append((thing,x,z,yaw,up)); L.append(f'cyberfall:{thing} {name+" " if name else ""}at {x} {z} yaw {yaw} above {up}{more}')
def several(*things): [put(*t) for t in things]; L.append('')
on('oasis_pd','oasis_pd_sign','police_sign',7.2,8.30,3.05)
on('neon_spur','neon_spur_sign','spur_sign',1.2,8.30,3.05)
on('tailor','tailor_sign','tailors_sign',0.0,6.30,2.95)
on('matts_bar','matts_bar_sign','matts_sign',2.0,6.30,3.05)
on('static_cactus','static_cactus_sign','cactus_sign',8.95,10.30,3.05)
on('market','slice_sign','slices_sign',-3.08,8.30,3.05)
on('market','slice_sign','slices_sign_2',-8.30,0.92,3.05,270)
on('pawnbroker','pawn_sign','pawns_sign',0.0,6.30,2.95)
on('mirador','mirador_sign','miradors_sign',6.0,10.30,3.05)
on('titan','titan_tech_sign','titans_sign',8.0,10.30,3.05)
on('mimir','mimir_sign','mimirs_sign',0.0,8.30,3.05)
on('mirador','mirador_crown','miradors_crown',0.0,10.45,42.0)
on('titan','titan_crown','titans_crown',0.0,10.45,42.0)
on('mimir','mimir_crown','mimirs_crown',0.0,8.45,38.5)
L.append(f'cyberfall:headtrip_sign headtrips_sign at 1068.60 1105.30 yaw 0 above 2.95'); L.append('')
several(('mast_signal',1034.6,1010.8,90),('mast_signal',1010.8,1013.4,180),('mast_signal',1013.4,1037.2,270),('corner_signal',919.0,1013.4,270),('corner_signal',1011.0,938.4,0),('corner_signal',918.6,1109.6,180),('corner_signal',1129.4,938.4,90))
# avenue in front of the police, the bars and the tailor
several(('traffic_cabinet',1010.65,1062.4,90),('twin_meter',1013.95,1048.0,90),('twin_meter',1013.95,1055.0,90),('ranch_road_lamp',1010.9,1070.0,0),('mesa_news_box',1007.4,1034.5,180),('desert_post_box',1006.2,1034.5,180),('yellow_hydrant',998.0,1034.3,0),('plaza_bench',986.0,1035.0,0),('bronze_bin',987.6,1034.7,0),
        ('hooded_phone',979.6,1034.6,0),('hooded_phone',978.6,1034.6,0),('plaza_bench',963.0,1035.0,0),('bronze_bin',964.6,1034.7,0),('tram_stop',944.0,1035.2,180),('bronze_bin',946.4,1034.7,0),('street_sign',922.4,1034.5,0),('correo_box',935.0,1034.5,180),('yellow_hydrant',918.4,1050.0,270),('green_bin',918.3,1062.0,90))
several(*[('twin_meter',x,1034.05,0) for x in (1002,994,974,967,957,951,939,930)])
several(('neon_bollard',1010.6,1044.0,0),('neon_bollard',1010.6,1046.0,0),('neon_bollard',1010.6,1048.0,0))
# police lot
several(('patrol_car',984.4,1043.4,91,0.17,'patrol_1'),('patrol_car',984.5,1047.4,89,0.17,'patrol_2'),('patrol_car',984.4,1055.4,90,0.17),('chrome_wedge',984.7,1062.6,91,0.17),('ranch_road_lamp',979.0,1051.4,0,0.15),('ranch_road_lamp',990.6,1066.4,0,0.15),('tall_cone',979.2,1066.6,0,0.15),('tall_cone',980.4,1066.9,0,0.15))
# little square between the tailor and Matt's Bar
several(('plaza_lamp',943.6,1046.0,0),('plaza_bench',941.6,1042.4,90),('plaza_bench',945.4,1049.0,270),('cold_drink_machine',946.6,1041.2,270),('low_bench',943.6,1052.4,0))
# yards behind them
several(('green_bin',1006.6,1066.6,0),('green_bin',1005.8,1066.6,0),('green_bin',966.0,1057.4,0),('green_bin',965.2,1057.4,0),('red_crate',971.6,1057.2,8),('blue_crate',972.4,1057.0,-10),('ranch_road_lamp',959.6,1063.0,0),('mesa_wagon',952.6,1061.4,92,0.29),('blue_crate',957.0,1053.4,12),('green_bin',931.0,1053.6,0),('green_bin',930.2,1053.6,0),
        ('rancho_pickup',932.0,1062.4,88,0.29),('ranch_road_lamp',940.4,1063.0,0),('low_bench',926.6,1053.4,0),('market_bag',936.2,1053.6,20,0.27),('street_litter',968.0,1070.2,80,0.02),('old_papers',945.0,1070.4,30,0.02),('fallen_can',961.0,1070.8,30,0.02))
# Static Cactus and its street
several(('ranch_road_lamp',978.0,1078.4,0),('neon_bollard',1000.8,1106.0,0),('neon_bollard',1002.0,1107.0,0),('neon_bollard',1005.4,1107.0,0),('neon_bollard',1006.6,1106.0,0),('plaza_bench',990.0,1109.2,180),('bronze_bin',991.6,1109.5,0),('hooded_phone',984.0,1108.6,180),('yellow_hydrant',977.0,1109.4,0),('mesa_news_box',995.4,1109.4,180),
        ('green_bin',1000.6,1082.4,0),('green_bin',1001.4,1082.4,0),('red_crate',996.0,1082.6,10),('blue_crate',995.2,1082.5,-6),('coal_deck',1008.8,1078.0,0,0.27),('twin_meter',1011.0,1090.0,90),('twin_meter',1011.0,1097.0,90),('snack_machine',979.4,1100.0,270))
# Saguaro's yard
several(('saguaro_tower',936.0,1091.6,0,0.15,'water_tower'),('tank_yard',953.0,1080.0,0,0.15),('tank_yard',961.6,1080.0,0,0.15),('pump_yard',970.6,1080.0,0,0.15),('boiler_yard',952.4,1088.6,0,0.15),('cactus_works',960.4,1088.6,0,0.15),('water_van',952.2,1097.4,91,0.17),('water_van',952.2,1101.4,89,0.17),('ranch_road_lamp',966.0,1090.0,0,0.15),('ranch_road_lamp',948.0,1104.8,0,0.15),
        ('work_pickup',969.6,1097.6,181,0.17),('blue_crate',964.4,1086.2,4,0.15),('blue_crate',964.5,1086.8,-9,0.15),('road_works',971.6,1088.6,0,0.15),('tall_cone',923.4,1078.0,0,0.15),('tall_cone',975.0,1104.6,0,0.15))
L.append('cyberfall:saguaro_sign saguaros_sign at 948.0 1105.60 yaw 0 above 0.15'); L.append('')
# market, boarding house, pawnbroker and clinic along the avenue
several(('traffic_cabinet',1037.35,1006.0,270),('twin_meter',1034.05,993.0,270),('twin_meter',1034.05,986.0,270),('mesa_news_box',1041.0,1013.5,0),('correo_box',1042.2,1013.5,0),('yellow_hydrant',1052.0,1013.7,0),('plaza_bench',1058.6,1013.0,180),('bronze_bin',1060.2,1013.3,0),('hooded_phone',1074.0,1013.4,180),('street_kiosk',1080.8,1010.7,0),
        ('plaza_bench',1091.0,1013.0,180),('tram_stop',1101.6,1012.8,0),('bronze_bin',1104.0,1013.3,0),('yellow_hydrant',1112.6,1013.7,0),('street_sign',1125.0,1013.5,0),('corner_signal',1129.4,1013.4,0),('yellow_hydrant',1129.6,998.0,90),('green_bin',1129.7,986.0,270))
several(*[('twin_meter',x,1013.95,0) for x in (1048,1055,1064,1071,1085,1095,1108,1118)])
L.append('cyberfall:vending_2 broken_machine at 1076.0 1040.62 yaw 180 above 0.27 fault.broken true fault.level 15 fault.parts 1'); L.append('')
several(('plaza_lamp',1101.4,1001.4,0),('plaza_bench',1099.0,998.0,90),('plaza_bench',1103.8,998.0,270),('snack_machine',1096.6,1004.6,90),('low_bench',1101.4,992.4,0),('plaza_lamp',1101.4,986.0,0),('bronze_bin',1105.4,1004.6,0))
several(('green_bin',1043.0,990.0,0),('green_bin',1043.8,990.0,0),('red_crate',1047.4,990.2,12),('ranch_road_lamp',1056.4,984.6,0),('van',1050.0,983.2,91,0.29),('green_bin',1069.6,990.6,0),('blue_crate',1077.0,990.8,8),('ranch_road_lamp',1081.6,984.6,0),('coyote_coupe',1070.6,983.4,89,0.29),
        ('blue_crate',1086.0,995.0,-8),('green_bin',1084.6,994.8,0),('mint_lowrider',1090.0,984.4,92,0.29),('green_bin',1113.0,990.4,0),('green_bin',1113.8,990.4,0),('mesa_wagon',1119.4,984.0,268,0.29),('ranch_road_lamp',1110.6,984.6,0),('market_bag',1058.2,990.0,30,0.27),('old_papers',1062.0,974.4,20,0.02),('street_litter',1098.0,977.0,100,0.02),
        ('road_works',1079.0,976.8,90,0.0),('tall_cone',1076.4,975.0,0,0.0),('tall_cone',1081.6,975.0,0,0.0))
# Solar Flare's yard, the parking lot and the copper tower
several(('tank_yard',1044.0,969.8,180,0.15),('boiler_yard',1052.4,969.0,180,0.15),('pump_yard',1060.0,969.8,180,0.15),('boiler_yard',1043.4,958.0,90,0.15),('cactus_works',1050.6,958.6,0,0.15),('work_pickup',1059.8,956.0,182,0.17),('hauler',1050.6,947.0,90,0.17),('ranch_road_lamp',1064.6,962.0,0,0.15),('ranch_road_lamp',1040.0,944.6,0,0.15),
        ('blue_crate',1055.2,960.8,14,0.15),('red_crate',1055.3,961.5,-4,0.15),('road_works',1064.4,952.0,0,0.15),('tall_cone',1066.4,944.0,0,0.15),('tall_cone',1066.4,970.0,0,0.15))
several(('city_car',1072.4,966.2,180,0.17),('pickup',1077.4,966.0,181,0.17),('desert_cabrio',1082.6,966.2,179,0.17),('lowrider',1092.8,966.0,180,0.17),('wedge',1097.8,966.2,182,0.17),('dune_buggy',1072.6,947.6,1,0.17),('sundown_lowrider',1082.4,947.8,0,0.17),('taxi',1087.6,947.6,359,0.17),('ranch_road_lamp',1069.0,957.0,0,0.15),('ranch_road_lamp',1100.4,957.0,0,0.15),
        ('plaza_lamp',1085.0,957.0,0,0.15))
several(('green_bin',1121.4,961.6,0),('green_bin',1122.2,961.6,0),('green_bin',1123.0,961.6,0),('low_bench',1108.6,961.6,180),('ranch_road_lamp',1118.4,968.6,0),('red_crate',1104.6,961.2,6),('plaza_bench',1108.0,938.8,0),('bronze_bin',1109.6,938.5,0),('desert_post_box',1120.2,938.6,0),('mesa_news_box',1121.2,938.6,0),('yellow_hydrant',1100.0,938.6,0),
        ('hooded_phone',1096.0,938.9,0),('yellow_hydrant',1052.0,938.6,0),('street_sign',1040.0,938.6,0),('corner_signal',1037.0,938.4,270),('plaza_bench',1076.0,938.8,0),('bronze_bin',1077.6,938.5,0))
# the towers' plaza
several(('ranch_table',958.0,1001.0,0),('ranch_chair',958.0,999.9,0),('ranch_chair',958.0,1002.1,180),('ranch_table',963.4,1003.6,0),('ranch_chair',962.3,1003.6,90),('ranch_chair',964.5,1003.6,270),('ranch_table',968.8,1001.0,0),('ranch_chair',968.8,999.9,0),('ranch_chair',968.8,1002.1,180),('ranch_table',974.2,1003.6,0),('ranch_chair',973.1,1003.6,90),('ranch_chair',975.3,1003.6,270),
        ('taco_box',958.1,1000.9,30,1.05),('soda_can',957.8,1001.2,0,1.05),('coffee_cup',968.9,1001.1,0,1.05),('van',961.0,994.6,90,0.29,'food_van_1'),('van',971.4,994.6,90,0.29,'food_van_2'),('street_kiosk',979.6,996.0,270),('plaza_lamp',953.6,1003.8,0),('plaza_lamp',966.2,998.4,0),('plaza_lamp',980.6,1003.8,0),('plaza_bench',954.2,998.6,90),('plaza_bench',980.6,1000.4,270),
        ('bronze_bin',954.4,1000.6,0),('bronze_bin',977.0,998.4,0),('cold_drink_machine',952.0,992.0,90),('snack_machine',952.0,990.4,90))
several(('low_bench',960.0,986.0,0),('low_bench',972.0,986.0,0),('plaza_lamp',966.0,985.0,0),('green_bin',984.0,981.4,0),('green_bin',983.2,981.4,0),('blue_crate',991.0,987.2,5),('green_bin',931.6,986.6,0),('green_bin',932.4,986.6,0),('ranch_road_lamp',944.0,983.0,0),('ranch_road_lamp',1000.0,983.0,0),('street_litter',970.0,977.2,60,0.02))
several(('traffic_cabinet',1010.65,1005.6,90),('twin_meter',1013.95,992.0,90),('twin_meter',1013.95,985.0,90),('correo_box',1005.6,1013.5,0),('yellow_hydrant',996.0,1013.7,0),('plaza_bench',990.0,1013.0,180),('bronze_bin',991.6,1013.3,0),('hooded_phone',984.0,1013.4,180),('hooded_phone',985.0,1013.4,180),('tram_stop',966.0,1012.8,0),('bronze_bin',968.4,1013.3,0),
        ('street_sign',952.0,1013.5,0),('mesa_news_box',950.6,1013.5,0),('plaza_bench',940.0,1013.0,180),('yellow_hydrant',930.0,1013.7,0),('green_bin',918.3,986.0,90),('yellow_hydrant',918.4,1000.0,270))
several(*[('twin_meter',x,1013.95,0) for x in (1001,994,978,959,945,935,925)])
several(*[('neon_bollard',x,1010.4,0) for x in (955,959,963,970,974,978)])
# the towers' lot and the little park at the corner
several(('chrome_wedge',953.8,947.6,1,0.17),('night_cab',958.8,947.6,0,0.17),('coyote_coupe',963.8,947.6,359,0.17),('chrome_wedge',973.8,947.6,0,0.17),('night_cab',953.8,966.2,180,0.17),('wedge',963.8,966.2,181,0.17),('desert_cabrio',968.8,966.2,179,0.17),('ranch_road_lamp',951.0,957.0,0,0.15),('ranch_road_lamp',981.8,957.0,0,0.15),('plaza_lamp',966.4,957.0,0,0.15))
several(('plaza_lamp',990.0,949.0,0),('plaza_lamp',1003.0,949.0,0),('plaza_lamp',990.0,964.6,0),('plaza_lamp',1003.0,964.6,0),('plaza_bench',996.5,948.0,0),('plaza_bench',996.5,965.6,180),('plaza_bench',988.0,956.8,90),('plaza_bench',1005.0,956.8,270),('street_kiosk',996.5,956.2,180),('street_kiosk',996.5,957.5,0),('bronze_bin',998.2,947.7,0),('bronze_bin',994.8,965.9,0),
        ('house_altar',1008.6,944.0,270))
several(('green_bin',944.0,961.6,0),('green_bin',944.8,961.6,0),('ranch_road_lamp',936.0,968.6,0),('plaza_bench',941.6,938.8,0),('bronze_bin',943.2,938.5,0),('street_sign',924.0,938.6,0),('yellow_hydrant',958.0,938.6,0),('hooded_phone',986.0,938.9,0),('corner_signal',918.6,938.4,270),('desert_post_box',991.0,938.6,0))
# parked along the streets
several(('taxi',1003.0,1032.35,90,0.02),('sundown_lowrider',969.0,1032.35,91,0.02),('city_car',954.0,1032.3,89,0.02),('pickup',925.6,1032.35,90,0.02),('patrol_car',1015.65,1051.0,180,0.02),('mesa_wagon',1015.6,1094.0,181,0.02),('dune_buggy',1015.7,1086.0,180,0.02),
        ('night_cab',1056.0,1015.65,270,0.02),('mint_lowrider',1066.0,1015.6,271,0.02),('desert_cabrio',1090.0,1015.65,269,0.02),('coyote_coupe',1116.0,1015.65,270,0.02),('lowrider',1032.35,992.0,0,0.02),('city_car',1032.35,957.0,1,0.02),
        ('chrome_wedge',992.0,1015.65,270,0.02),('taxi',975.0,1015.6,271,0.02),('wedge',938.0,1015.65,270,0.02),('night_cab',1015.65,990.0,180,0.02),('van',1015.65,957.0,181,0.02),
        ('rancho_pickup',919.7,1088.0,0,0.02),('lowrider',919.7,1000.0,1,0.02),('pickup',980.0,936.3,90,0.02),('sundown_lowrider',1064.0,936.3,91,0.02),('mesa_wagon',1115.0,936.3,89,0.02),('van',986.0,1111.7,270,0.02))
L+=['cyberfall:new_water yard_area at 949 1091 radius 22','cyberfall:new_power power_area at 1052 957 radius 16','cyberfall:new_plaza plaza_area at 966.5 998 radius 14','','marker corner_5 at 1011.6 1036.0 yaw 45','marker corner_6 at 919.6 1036.0 yaw 45','marker corner_7 at 1011.6 1011.8 yaw 45','marker corner_8 at 919.6 1011.8 yaw 45','marker corner_9 at 1036.4 1011.8 yaw 45','marker corner_10 at 1128.4 1011.8 yaw 45','marker plaza at 966.2 1005.8 yaw 180','marker plaza_2 at 971.4 1006.6 yaw 180','marker park at 996.5 951.6 yaw 0','marker square_2 at 1101.4 1006.4 yaw 180','marker square_3 at 943.6 1039.4 yaw 180','marker lot at 1078.0 957.0 yaw 180','']
def person(kind,name,x,z,yaw,rest=''): L.append(f'cyberfall:{kind} {name} at {x} {z} yaw {yaw} above 0.27'+(' '+rest if rest else ''))
def day(routine,home,work,leisure,stroll=None): return f'day.routine cyberfall:{routine} day.home {T}{home} day.work {T}{work} day.leisure {T}{leisure}'+(f' day.stroll {T}{stroll}' if stroll else '')
def sells(stock,store,money,more=''): return f' trade.stock cyberfall:{stock} trade.store {T}{store} trade.money {money}{more}'
person('sergeant','officer_1',1010.6,1037.0,45); person('officer','officer_2',996.0,1036.4,180); L.append('cyberfall:night_rider night_rider at 1004 1296 yaw 30'); L.append('')
person('town_matt','matt',933.0,1036.4,180,day('barkeeper','matts_bar/bed_1','matts_bar/behind_bar','matts_bar/drink_1'))
person('tailor','tailor_man',954.0,1036.4,180,day('worker','matts_bar/bed_2','tailor/counter','matts_bar/drink_2')+sells('clothes_goods','tailor/safe',300))
person('town_spur_keeper','spur_keeper',968.0,1036.4,180,day('barkeeper','matts_bar/bed_3','neon_spur/behind_bar','neon_spur/drink_1'))
person('town_musician','spur_player',971.0,1036.4,180,day('barkeeper','matts_bar/bed_4','neon_spur/music','neon_spur/drink_2'))
person('town_cactus_keeper','cactus_keeper',1003.6,1108.0,0,day('barkeeper','boarding/bed_1','static_cactus/behind_bar','static_cactus/drink_1'))
person('town_singer','cactus_player',999.0,1108.0,0,day('barkeeper','boarding/bed_2','static_cactus/music','static_cactus/drink_2'))
person('market_clerk','market_woman',1044.2,1011.6,0,day('worker','boarding/bed_3','market/counter','static_cactus/drink_3')+sells('market_goods','market/shelf_1',250))
person('fence','pawn_man',1088.2,1011.6,0,day('worker','boarding/bed_4','pawnbroker/counter','neon_spur/drink_3')+sells('odd_goods','pawnbroker/safe',350,' trade.fence true trade.pays 0.4 trade.asks 1.4'))
person('nurse','nurse_1',1118.0,1011.6,0,day('worker','copper/bed_1','clinic/counter','plaza')+sells('clinic_goods','clinic/safe',150))
person('town_office_woman','mirador_clerk',1006.0,1011.6,0,day('worker','copper/bed_2','mirador/counter','neon_spur/drink_4'))
person('town_office_man','titan_clerk',945.0,1011.6,0,day('worker','copper/bed_3','titan/counter','matts_bar/drink_3'))
person('town_doctor','titan_doctor',941.0,1011.6,0,day('worker','copper/bed_4','titan/refit_counter','plaza_2'))
person('town_engineer','mimir_clerk',935.0,939.6,180,day('worker','copper/bed_5','mimir/counter','matts_bar/drink_4'))
person('walker_man','lodger_1',1064.0,1011.6,0,day('wanderer','boarding/bed_5','corner_9','static_cactus/drink_4','plaza'))
person('town_courier','lodger_2',1070.0,1011.6,0,day('wanderer','boarding/bed_6','square_2','neon_spur/drink_5','corner_5'))
person('town_smuggler','tenant_1',1112.0,939.6,180,day('wanderer','copper/bed_6','lot','static_cactus/drink_5','park'))
person('town_rancher','tenant_2',1116.0,939.6,180,day('wanderer','copper/bed_7','corner_7','static_cactus/drink_6','square_3'))
person('town_diver','tenant_3',1120.0,939.6,180,day('wanderer','copper/bed_8','corner_8','mimir/wave_1','corner_6'))
R=['scene cyberfall:new_town','']
def rooms(head,plan): R.append(head); R.extend(plan.text()); R.append('')
for name in ('ribbed_offices','cocktail_bar','skull_tower','market_tower','copper_tower_block','mirror_tower','black_mirror_tower','glass_tower'): rooms(f'inside cyberfall:{name}',houses.houses[name])
for name in ('tailor','pawnbroker','boarding','clinic'): rooms(f'inside {T}{name} anew',houses.houses[name])
R+=[f'inside {T}a_spec','    storey ground level 0.140 height 4.20 floor cyberfall:room_floor_boards walls cyberfall:room_concrete ceiling cyberfall:room_stucco',f'        cyberfall:small_computer till_computer at -3.85 0.62 yaw 180 above 1.00 computer.files cyberfall:gun_shop_files computer.level 30 computer.opens {T}a_spec/safe',f'        patch safe lock.level 45 lock.locked true','']
S=[p.settings for p in houses.houses.values() if p.settings]+['shop_leaf_slim shift 0.477 0 0','shop_leaf_market shift 0.602 0 0','shop_leaf_club shift 0.732 0 0']
def faults():
    boxes=[(t,x,z,yaw,up,plans.turned(t,x,z,yaw),plans.bounds(t)) for t,x,z,yaw,up in placed]; tall=[]
    for name,(kind,cx,cz,yaw) in list(H.items()):
        w,d=walls[kind]; w,d=(d,w) if yaw%180 else (w,d); tall.append((name,(cx-w-0.1,cz-d-0.1,cx+w+0.1,cz+d+0.1)))
    meet=lambda p,q,room=0.0: p[0]<q[2]-room and q[0]<p[2]-room and p[1]<q[3]-room and q[1]<p[3]-room
    for t,x,z,yaw,up,b,size in boxes:
        for name,w in tall:
            if meet(b,w,0.03): yield f'{t} at {x} {z} stands in {name}'
    for name,(kind,*_) in H.items():
        plan=houses.houses.get(name) or houses.houses.get(kind)
        for x,z,along,width,door in (plan.gaps if plan else []):
            if not door.endswith(('door','door_2')) or abs(x)<walls[kind][0]-0.2 and abs(z)<walls[kind][1]-0.2: continue
            a=math.radians(along); X,Z=world(name,x+math.sin(a)*1.0,z+math.cos(a)*1.0)
            for t,tx,tz,tyaw,up,b,size in boxes:
                if meet(b,(X-0.8,Z-0.8,X+0.8,Z+0.8)): yield f'{t} at {tx} {tz} blocks {name}/{door}'
    for i,p in enumerate(boxes):
        for q in boxes[i+1:]:
            if meet(p[5],q[5],0.03) and p[4]+p[6][0][1]<q[4]+q[6][1][1]-0.05 and q[4]+q[6][0][1]<p[4]+p[6][1][1]-0.05 and 'mast_signal' not in (p[0],q[0]): yield f'{p[0]} at {p[1]} {p[2]} meets {q[0]} at {q[1]} {q[2]}'
found=list(faults()); print(len(L),'lines',len(R),'room lines',len(found),'faults'); [print('  ',f) for f in found]
for path,lines in ((f'{out}/more_blocks.placements',L),(f'{out}/more_rooms.placements',R),(settings,S)): os.makedirs(os.path.dirname(path),exist_ok=True); open(path,'w',newline='\n').write('\n'.join(lines).rstrip('\n')+'\n')
