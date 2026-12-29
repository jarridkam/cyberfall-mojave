import json
import math
import struct
import sys
from pathlib import Path

import numpy

project_folder = Path(__file__).resolve().parents[1]
source_hand = project_folder.parents[1] / "workbench" / "humans" / "body" / "human.hand"
made_folder = project_folder / "meshes" / "made"
target_folder = project_folder / "meshes" / "hands"
finger_names = ("index", "middle", "ring", "pinky", "thumb")
pose_names = ("fist", "grip", "trigger")
hand_size = 1.155
component_types = {5126: "<f4", 5125: "<u4", 5123: "<u2", 5121: "u1"}
component_counts = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def read_glb(path):
    data = path.read_bytes()
    text_size = struct.unpack_from("<I", data, 12)[0]
    document = json.loads(data[20:20 + text_size])
    binary = data[28 + text_size:]

    def values_of(index):
        accessor = document["accessors"][index]
        view = document["bufferViews"][accessor["bufferView"]]
        width = component_counts[accessor["type"]]
        return numpy.frombuffer(binary, component_types[accessor["componentType"]], accessor["count"] * width, view.get("byteOffset", 0) + accessor.get("byteOffset", 0)).reshape(-1, width)

    return document, values_of


def read_hand():
    hand = {"joints": [], "names": [], "points": [], "weights": [], "corners": [], "sheet": [], "faces": [], "poses": {}, "bar": None}
    for line in source_hand.read_text().splitlines():
        words = line.split()
        if words[0] == "joint":
            hand["names"].append(words[1])
            hand["joints"].append([float(word) for word in words[3:6]])
        elif words[0] == "bar":
            hand["bar"] = numpy.array([float(word) for word in words[1:4]])
        elif words[0] == "pose":
            hand["poses"][words[1]] = numpy.array([float(word) for word in words[2:]]).reshape(5, 6)
        elif words[0] == "point":
            hand["points"].append([float(word) for word in words[1:4]])
            hand["weights"].append([(int(words[index]), float(words[index + 1])) for index in range(7, len(words) - 1, 2)][:4])
        elif words[0] == "corner":
            hand["corners"].append(int(words[1]))
            hand["sheet"].append([float(word) for word in words[2:4]])
        elif words[0] == "face":
            hand["faces"].append([int(word) for word in words[1:4]])
    for name in ("joints", "points", "corners", "sheet", "faces"):
        hand[name] = numpy.array(hand[name])
    return hand


def unit(vector):
    return vector / numpy.linalg.norm(vector)


def turned_about(middle, axis, degrees):
    x, y, z = axis
    sine, cosine = math.sin(math.radians(degrees)), math.cos(math.radians(degrees))
    cross = numpy.array([[0, -z, y], [z, 0, -x], [-y, x, 0]])
    turn = numpy.eye(3) * cosine + cross * sine + numpy.outer(axis, axis) * (1 - cosine)
    made = numpy.eye(4)
    made[:3, :3] = turn
    made[:3, 3] = middle - turn @ middle
    return made


def chain_of(hand, finger):
    return [hand["names"].index(name) for name in (f"{finger}_01_l", f"{finger}_02_l", f"{finger}_03_l", f"{finger}_end")]


def bent_joints(hand, turns):
    made = [numpy.eye(4) for _ in hand["names"]]
    joints = hand["joints"]
    for number, finger in enumerate(finger_names):
        chain = chain_of(hand, finger)
        pad = unit(numpy.array([-0.65, -0.75, 0.0])) if finger == "thumb" else numpy.array([-1.0, 0.0, 0.0])
        root = joints[chain[0]]
        now = turned_about(root, (0, 1, 0), turns[number][5]) @ turned_about(root, (0, 0, 1), turns[number][4]) @ turned_about(root, (1, 0, 0), turns[number][3])
        for part in range(3):
            along = unit(joints[chain[part + 1]] - joints[chain[part]])
            now = now @ turned_about(joints[chain[part]], unit(numpy.cross(along, pad)), turns[number][part])
            made[chain[part]] = now
        made[chain[3]] = now
    return made


def opened_points(hand, prefix):
    found, best = numpy.zeros((len(hand["points"]), 3)), numpy.zeros(len(hand["points"]))
    for pose in pose_names:
        document, values_of = read_glb(made_folder / f"{prefix}_{'fist_left' if pose == 'fist' else pose + '_right'}.glb")
        primitive = document["meshes"][0]["primitives"][0]
        corners = values_of(primitive["attributes"]["POSITION"]) * 100.0 * (numpy.array([1, 1, 1]) if pose == "fist" else numpy.array([-1, 1, 1])) + hand["bar"]
        joints = bent_joints(hand, hand["poses"][pose])
        for corner, point in enumerate(hand["corners"]):
            blend = sum(joints[joint] * share for joint, share in hand["weights"][point])
            size = abs(numpy.linalg.det(blend[:3, :3]))
            if size > best[point]:
                best[point] = size
                found[point] = numpy.linalg.solve(blend[:3, :3], corners[corner] - blend[:3, 3])
    return found


def frame_of(place, along, side):
    ahead = unit(along)
    left = unit(numpy.cross(ahead, side))
    made = numpy.eye(4)
    made[:3, :3] = numpy.column_stack((left, numpy.cross(ahead, left), ahead))
    made[:3, 3] = place
    return made


def joint_frames(names, places, ends):
    side = places[names.index("index_01_l")] - places[names.index("pinky_01_l")]
    made = {}
    for finger in finger_names:
        joints = [names.index(f"{finger}_0{part}_l") for part in (1, 2, 3)]
        for part, joint in enumerate(joints):
            along = places[joints[part + 1]] - places[joint] if part < 2 else ends[finger] - places[joint] if finger in ends else places[joint] - places[joints[1]]
            made[f"{finger}_0{part + 1}_l"] = frame_of(places[joint], along, side)
    wrist = places[names.index("hand_l")]
    made["hand_l"] = frame_of(wrist, places[names.index("middle_01_l")] - wrist, side)
    made["lowerarm_l"] = frame_of(places[names.index("lowerarm_l")], wrist - places[names.index("lowerarm_l")], side)
    return made


def write_glb(path, document, arrays):
    binary = b""
    document["bufferViews"], document["accessors"] = [], []
    for values, kind, component in arrays:
        binary += b"\0" * (-len(binary) % 4)
        document["bufferViews"].append({"buffer": 0, "byteOffset": len(binary), "byteLength": values.nbytes})
        accessor = {"bufferView": len(document["bufferViews"]) - 1, "componentType": component, "count": len(values) if values.ndim > 1 else values.size, "type": kind}
        if len(document["accessors"]) == 0:
            accessor |= {"min": values.min(axis=0).tolist(), "max": values.max(axis=0).tolist()}
        document["accessors"].append(accessor)
        binary += values.tobytes()
    binary += b"\0" * (-len(binary) % 4)
    document["buffers"] = [{"byteLength": len(binary)}]
    text = json.dumps(document, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    path.write_bytes(struct.pack("<III", 0x46546C67, 2, 28 + len(text) + len(binary)) + struct.pack("<II", len(text), 0x4E4F534A) + text + struct.pack("<II", len(binary), 0x004E4942) + binary)


def write_hands(hand, prefix, picture, name):
    skeleton, values_of = read_glb(made_folder / "human_bare_feet.glb")
    skin = skeleton["skins"][0]
    names = [skeleton["nodes"][node]["name"] for node in skin["joints"]]
    inverse_binds = values_of(skin["inverseBindMatrices"]).copy()
    places = numpy.array([numpy.linalg.inv(matrix.reshape(4, 4).T)[:3, 3] for matrix in inverse_binds.astype(float)])
    opened = opened_points(hand, prefix)
    ends = {finger: hand["joints"][hand["names"].index(f"{finger}_end")] for finger in finger_names}
    source_frames = joint_frames(hand["names"], hand["joints"], {finger: 2 * hand["joints"][hand["names"].index(f"{finger}_03_l")] - hand["joints"][hand["names"].index(f"{finger}_02_l")] for finger in ends})
    target_frames = joint_frames(names, places, {})
    size = numpy.diag([hand_size * 0.01] * 3 + [1.0])
    carried = {joint: target_frames[joint] @ size @ numpy.linalg.inv(source_frames[joint]) for joint in target_frames}
    carried |= {f"{finger}_end": carried[f"{finger}_03_l"] for finger in finger_names}
    points = numpy.array([sum((carried[hand["names"][joint]] @ numpy.append(opened[point], 1.0))[:3] * share for joint, share in hand["weights"][point]) for point in range(len(opened))])
    normals = numpy.zeros_like(points)
    for face in hand["faces"]:
        own = hand["corners"][face]
        for point in own:
            normals[point] += numpy.cross(points[own[1]] - points[own[0]], points[own[2]] - points[own[0]])
    normals /= numpy.linalg.norm(normals, axis=1, keepdims=True)
    corners = hand["corners"]
    shapes, turns, joints, weights, faces = [], [], [], [], []
    for side, mirror in (("l", 1.0), ("r", -1.0)):
        flip = numpy.array([mirror, 1.0, 1.0])
        shapes.append(points[corners] * flip)
        turns.append(normals[corners] * flip)
        joint_table = numpy.zeros((len(corners), 4), numpy.uint8)
        weight_table = numpy.zeros((len(corners), 4), numpy.float32)
        for corner, point in enumerate(corners):
            merged = {}
            for joint, share in hand["weights"][point]:
                own_name = hand["names"][joint].replace("_end", "_03_l")
                merged[own_name] = merged.get(own_name, 0.0) + share
            for column, (own_name, share) in enumerate(merged.items()):
                joint_table[corner, column] = names.index(own_name[:-1] + side)
                weight_table[corner, column] = share
        joints.append(joint_table)
        weights.append(weight_table / weight_table.sum(axis=1, keepdims=True))
        faces.append((hand["faces"] if mirror > 0 else hand["faces"][:, [0, 2, 1]]) + (0 if mirror > 0 else len(corners)))
    document = {
        "asset": {"version": "2.0", "generator": "skinned_hands.py"},
        "scene": 0,
        "scenes": skeleton["scenes"],
        "nodes": skeleton["nodes"],
        "meshes": [{"primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2, "JOINTS_0": 3, "WEIGHTS_0": 4}, "indices": 5, "material": 0}]}],
        "materials": [{"name": picture.removesuffix(".jpg"), "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "baseColorFactor": [1, 1, 1, 1], "metallicFactor": 0, "roughnessFactor": 0.95}}],
        "textures": [{"source": 0}],
        "images": [{"uri": f"../made/{picture}"}],
        "skins": [skin | {"inverseBindMatrices": 6}],
    }
    write_glb(target_folder / f"{name}.glb", document,
    [
        (numpy.concatenate(shapes).astype("<f4"), "VEC3", 5126),
        (numpy.concatenate(turns).astype("<f4"), "VEC3", 5126),
        (numpy.concatenate([hand["sheet"]] * 2).astype("<f4"), "VEC2", 5126),
        (numpy.concatenate(joints), "VEC4", 5121),
        (numpy.concatenate(weights).astype("<f4"), "VEC4", 5126),
        (numpy.concatenate(faces).astype("<u4").reshape(-1), "SCALAR", 5125),
        (inverse_binds.astype("<f4"), "MAT4", 5126),
    ])
    print(f"{name}: {2 * len(corners)} vertices, {2 * len(hand['faces'])} triangles, opened hand differs from its source by {numpy.abs(opened - hand['points']).max():.3f} cm at most")


target_folder.mkdir(exist_ok=True)
wanted = read_hand()
write_hands(wanted, "human_bare", "human_bare_hand.jpg", "worn_hands_bare")
write_hands(wanted, "human_player_southwest_drifter", "human_player_southwest_drifter_hand.jpg", "worn_hands_southwest_gloves")
