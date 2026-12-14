"""Build local, untracked GLB copies of the two artist-supplied game assets.

Run with Blender's bundled Python. Uses Blender's installed Draco bridge for
geometry decoding. Preserve original animation tracks and material bindings.
"""
import ctypes as c
import json
from pathlib import Path
import os
import struct
import sys
from zipfile import ZipFile


def decoder(blender):
    version = next(d for d in blender.iterdir() if (d / "scripts/addons_core/io_scene_gltf2").is_dir())
    path = version / "scripts/addons_core/io_scene_gltf2/bf_intern_draco_bridge.dll"
    with os.add_dll_directory(str(blender / "blender.shared")), os.add_dll_directory(str(blender)):
        dll = c.CDLL(str(path))
    handle, size, index = c.c_void_p, c.c_size_t, c.c_uint32
    for key, ret, params in [
        ("Create", handle, []), ("Release", None, [handle]), ("Decode", c.c_bool, [handle, handle, size]),
        ("ReadIndices", c.c_bool, [handle, size]), ("GetIndicesByteLength", size, [handle]),
        ("CopyIndices", None, [handle, handle]), ("GetIndexCount", index, [handle]),
        ("GetVertexCount", index, [handle]), ("ReadAttribute", c.c_bool, [handle, index, size, c.c_char_p]),
        ("GetAttributeByteLength", size, [handle, index]), ("CopyAttribute", None, [handle, index, handle]),
    ]:
        fn = getattr(dll, "decoder" + key)
        fn.restype = ret
        fn.argtypes = params
    return dll


def padded(data, pad=b"\0"):
    return data + pad * (-len(data) % 4)


def unpack(payload, dll, archive):
    size = struct.unpack_from("<I", payload, 12)[0]
    doc = json.loads(payload[20:20+size])
    blob = bytearray(payload[28+size:])
    acc = doc["accessors"]
    views = doc["bufferViews"]
    draco = "KHR_draco_mesh_compression"

    def store(item, data, count):
        item.update(bufferView=len(views), byteOffset=0, count=count)
        views.append(dict(buffer=0, byteLength=len(data), byteOffset=len(blob)))
        blob.extend(padded(data))

    for model in doc["meshes"]:
        for prim in model["primitives"]:
            ext = prim.get("extensions", {}).pop(draco, None)
            if not ext:
                continue
            if not prim["extensions"]:
                prim.pop("extensions")
            view = views[ext["bufferView"]]
            start = view.get("byteOffset", 0)
            data = bytes(blob[start:start+view["byteLength"]])
            ctx = dll.decoderCreate()
            try:
                if not dll.decoderDecode(ctx, data, len(data)):
                    raise ValueError("Invalid compressed mesh")
                item = acc[prim["indices"]]
                if not dll.decoderReadIndices(ctx, item["componentType"]):
                    raise ValueError("Invalid index data")
                result = c.create_string_buffer(dll.decoderGetIndicesByteLength(ctx))
                dll.decoderCopyIndices(ctx, result)
                store(item, result.raw, dll.decoderGetIndexCount(ctx))
                for name, slot in ext["attributes"].items():
                    item = acc[prim["attributes"][name]]
                    if not dll.decoderReadAttribute(ctx, slot, item["componentType"], item["type"].encode()):
                        raise ValueError("Invalid attribute " + name)
                    result = c.create_string_buffer(dll.decoderGetAttributeByteLength(ctx, slot))
                    dll.decoderCopyAttribute(ctx, slot, result)
                    store(item, result.raw, dll.decoderGetVertexCount(ctx))
            finally:
                dll.decoderRelease(ctx)
    # In the supplied A5 GLB several materials use a packed ORM image for
    # both color and roughness. Restore the matching artist color maps.
    images = doc["images"]
    textures = doc["textures"]

    def image_name(tex):
        return images[tex["source"]]["name"] if "source" in tex else ""

    colors = {image_name(tex): i for i, tex in enumerate(textures)}
    raw = {"a5_v018_anod_recv_col": "Receiver", "a5_v018_steel_bolt_col": "Bolt"}
    for mat in doc["materials"]:
        pbr = mat.get("pbrMetallicRoughness", {})
        color = pbr.get("baseColorTexture")
        if not color:
            continue
        name = image_name(textures[color["index"]])
        if not name.endswith("_orm"):
            continue
        name = name[:-3] + "col"
        if name not in colors:
            data = archive.read(f"A5_Rifle/textures/A5_{raw[name]}_BaseColor.png")
            images.append(dict(name=name, bufferView=len(views), mimeType="image/png"))
            views.append(dict(buffer=0, byteLength=len(data), byteOffset=len(blob)))
            blob.extend(padded(data))
            colors[name] = len(textures)
            textures.append(dict(source=len(images)-1))
        color["index"] = colors[name]

    # Drop redundant compressed slices while retaining all referenced data.
    keep = {a["bufferView"] for a in acc if "bufferView" in a}
    keep.update(a["bufferView"] for a in doc["images"])
    compact = bytearray()
    remap = {}
    for i in sorted(keep):
        v = views[i]
        pos = v.get("byteOffset", 0)
        remap[i] = len(remap)
        v["byteOffset"] = len(compact)
        compact.extend(padded(blob[pos:pos+v["byteLength"]]))
    doc["bufferViews"] = [views[i] for i in sorted(keep)]
    for item in acc + doc["images"]:
        if "bufferView" in item:
            item["bufferView"] = remap[item["bufferView"]]
    for key in ["extensionsRequired", "extensionsUsed"]:
        doc[key] = [k for k in doc.get(key, []) if k != draco]
        if not doc[key]:
            doc.pop(key)
    doc["buffers"][0]["byteLength"] = len(compact)
    meta = padded(json.dumps(doc, separators=(",", ":")).encode(), b" ")
    return (struct.pack("<4sIII4s", b"glTF", 2, 28+len(meta)+len(compact), len(meta), b"JSON")
            + meta + struct.pack("<I4s", len(compact), b"BIN\0") + compact)


if __name__ == "__main__":
    root = Path(__file__).resolve().parents[1]
    source = Path(sys.argv[2]) if len(sys.argv)>2 else root / "gd_game_assets/first_person/longarms/cuigames"
    output = root / "assets/first_person/longarms/cuigames"
    output.mkdir(exist_ok=True, parents=True)
    api = decoder(Path(sys.argv[1]))
    for key, pack in [("k74a","K74A_Rifle_Free_meters.zip"), ("a5","A5_Base.zip")]:
        with ZipFile(source / pack) as archive:
            entries = [p for p in archive.namelist() if p.lower().endswith(".glb")]
            if len(entries) != 1:
                raise ValueError("Expected one model for " + key)
            result = unpack(archive.read(entries[0]), api, archive)
            (output / (key + ".glb")).write_bytes(result)
            (output / (key + "_LICENSE.txt")).write_bytes(archive.read(entries[0].rsplit("/",1)[0]+"/LICENSE.txt"))
            print(key, len(result))
