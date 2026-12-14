"""Rebuild the local UE00 import fixture. Run in the Taipei editor's Python environment.

SourceAssets is a local mirror. Never reference these private packages from a shared map.
"""
from pathlib import Path
import unreal as ue

LIB = ue.EditorAssetLibrary
TOOLS = ue.AssetToolsHelpers.get_asset_tools()
MAT = ue.MaterialEditingLibrary
OUT = "/Game/Taipei/PrivateLibrary/UE00"
ROOT = Path(ue.Paths.convert_relative_path_to_full(ue.Paths.project_dir())) / "SourceAssets" / "assets"
PBR = ROOT / "materials" / "taiwan" / "garbagecans_a"
FBX = ROOT / "street" / "fixtures" / "tw_recycling_bins.fbx"


def import_file(path, kind):
    if not path.is_file():
        raise FileNotFoundError(path)
    task = ue.AssetImportTask()
    task.filename = path.as_posix()
    task.destination_path = OUT
    task.automated = True
    task.replace_existing = True
    if kind == ue.StaticMesh:
        cfg = ue.FbxImportUI()
        cfg.set_editor_property("automated_import_should_detect_type", False)
        cfg.set_editor_property("mesh_type_to_import", ue.FBXImportType.FBXIT_STATIC_MESH)
        cfg.set_editor_property("import_as_skeletal", False)
        cfg.set_editor_property("import_animations", False)
        cfg.set_editor_property("import_materials", False)
        cfg.set_editor_property("import_textures", False)
        cfg.static_mesh_import_data.set_editor_property("combine_meshes", True)
        cfg.static_mesh_import_data.set_editor_property("auto_generate_collision", True)
        task.options = cfg
    task.save = True
    TOOLS.import_asset_tasks([task])
    results = [obj for obj in task.get_objects() if isinstance(obj, kind)]
    if len(results) != 1:
        raise RuntimeError(f"Expected one {kind} from {path}, found {results}")
    ue.log(f"UE00 Imported {results[0].get_path_name()}")
    return results[0]


def create_material():
    name = "M_TaipeiRecycling"
    path = f"{OUT}/{name}"
    if LIB.does_asset_exist(path):
        mat = LIB.load_asset(path)
        MAT.delete_all_material_expressions(mat)
    else:
        mat = TOOLS.create_asset(name, OUT, ue.Material, ue.MaterialFactoryNew())
    for i, (channel, prop) in enumerate([
        ("color", ue.MaterialProperty.MP_BASE_COLOR),
        ("metallic", ue.MaterialProperty.MP_METALLIC),
        ("roughness", ue.MaterialProperty.MP_ROUGHNESS),
        ("normal", ue.MaterialProperty.MP_NORMAL),
    ]):
        tex = import_file(PBR / (channel + ".png"), ue.Texture2D)
        sampler = ue.MaterialSamplerType.SAMPLERTYPE_COLOR
        if channel == "normal":
            tex.set_editor_property("compression_settings", ue.TextureCompressionSettings.TC_NORMALMAP)
            tex.set_editor_property("flip_green_channel", True)
            sampler = ue.MaterialSamplerType.SAMPLERTYPE_NORMAL
        elif channel != "color":
            tex.set_editor_property("compression_settings", ue.TextureCompressionSettings.TC_MASKS)
            sampler = ue.MaterialSamplerType.SAMPLERTYPE_MASKS
        tex.set_editor_property("srgb", channel == "color")
        LIB.save_loaded_asset(tex, False)
        node = MAT.create_material_expression(mat, ue.MaterialExpressionTextureSample, -510, i * 310 - 320)
        node.set_editor_property("texture", tex)
        node.set_editor_property("sampler_type", sampler)
        output = "RGB" if channel in ("color", "normal") else "R"
        if not MAT.connect_material_property(node, output, prop):
            raise RuntimeError("Failed connection for " + channel)
    # Saving the expression graph also works without a renderer. Cooking compiles shaders.
    LIB.save_loaded_asset(mat, False)
    return mat


def main():
    mesh = import_file(FBX, ue.StaticMesh)
    bounds = mesh.get_bounds()
    ue.log(f"UE00 Imported bounds {bounds}")
    material = create_material()
    for slot in range(len(mesh.get_editor_property("static_materials"))):
        mesh.set_material(slot, material)
    # The editor-only mesh subsystem isn't registered during a Python commandlet.
    shapes = mesh.get_editor_property("body_setup").get_editor_property("agg_geom")
    count = sum(len(shapes.get_editor_property(name)) for name in
                ("box_elems", "convex_elems", "sphere_elems", "sphyl_elems"))
    if count < 1 or mesh.get_material(0) != material:
        raise RuntimeError("Missing collision or material")
    LIB.save_loaded_asset(mesh, False)
    ue.log(f"UE00 PASS mesh={mesh.get_path_name()} collision={count} bounds={bounds}")


main()
