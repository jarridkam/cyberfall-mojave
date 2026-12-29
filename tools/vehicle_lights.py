import pathlib
import re
import sys

project = pathlib.Path(sys.argv[1])
marks = re.compile(r'# (front|back) lamp at (\S+) (\S+) (\S+)')


def lamps_of(text):
    places = {'front': [], 'back': []}
    for side, across, up, ahead in marks.findall(text):
        places[side].append((abs(float(across)), float(up), float(ahead)))
    return places


def lamp(name, like, place, raised=0.0, narrower=0.0):
    across, up, ahead = place
    apart = max(across - narrower, 0.0) * 2.0
    lines = [f'    lamp {name}', f'        like     = base:{like}', f'        offset_y = {up + raised:.3f}', f'        offset_z = {ahead + (0.04 if ahead > 0.0 else -0.04):.3f}']
    return '\n'.join(lines + ([f'        pair     = {apart:.3f}'] if apart > 0.02 else [])) + '\n'


blocks = []
for path in sorted((project / 'made').glob('*.records')):
    text = path.read_text(encoding='utf-8')
    places = lamps_of(text)
    if not places['front'] or not places['back']:
        continue
    name = re.search(r'^record (\S+) prototype', text, re.M).group(1)
    blocks.append(f'patch {name}\n' + '\n'.join([
        lamp('headlights', 'low_beam', places['front'][0]),
        lamp('tail_lamps', 'tail_lamp', places['back'][0]),
        lamp('brake_lamps', 'brake_lamp', places['back'][0]),
        lamp('reversing_lamps', 'reversing_lamp', places['back'][0], -0.1, 0.1),
    ]))
(project / 'vehicle_lights.records').write_text('\n'.join(blocks), encoding='utf-8', newline='\n')
print(len(blocks), 'cars')
