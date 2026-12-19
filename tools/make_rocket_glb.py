#!/usr/bin/env python3
"""Generate assets/models/rocket.glb (glTF 2.0 binary, Y-up, nose +Y).

Stdlib-only so CI and any laptop can regenerate the placeholder rocket
without extra installs. Shape mirrors assets-src/sculta/rocket.sculta;
once Sculta runs in CI it becomes the generator and this stays as fallback.
"""
import json
import math
import struct
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets" / "models" / "rocket.glb"

MATERIALS = [
    ("hull", (0.91, 1.0, 0.97, 1.0), None, 0.15, 0.45),
    ("nose", (1.0, 0.48, 0.10, 1.0), None, 0.10, 0.50),
    ("dark", (0.07, 0.19, 0.23, 1.0), None, 0.30, 0.60),
    ("glass", (0.10, 0.84, 0.94, 1.0), (0.02, 0.29, 0.36), 0.30, 0.15),
    ("fin", (0.10, 0.94, 0.78, 1.0), (0.04, 0.36, 0.29), 0.10, 0.50),
    ("flame", (1.0, 0.69, 0.13, 1.0), (0.48, 0.29, 0.0), 0.0, 0.40),
]
MAT = {name: i for i, (name, *_rest) in enumerate(MATERIALS)}


def tri(tris, a, b, c):
    tris.append((a, b, c))


def quad(tris, a, b, c, d):
    tri(tris, a, b, c)
    tri(tris, a, c, d)


def cylinder(r_bottom, r_top, y0, y1, segs=18):
    tris = []
    for i in range(segs):
        a0 = 2 * math.pi * i / segs
        a1 = 2 * math.pi * (i + 1) / segs
        b0 = (r_bottom * math.cos(a0), y0, r_bottom * math.sin(a0))
        b1 = (r_bottom * math.cos(a1), y0, r_bottom * math.sin(a1))
        t0 = (r_top * math.cos(a0), y1, r_top * math.sin(a0))
        t1 = (r_top * math.cos(a1), y1, r_top * math.sin(a1))
        quad(tris, b0, b1, t1, t0)
        if r_top > 0.001:
            tri(tris, (0, y1, 0), t0, t1)
        if r_bottom > 0.001:
            tri(tris, (0, y0, 0), b1, b0)
    return tris


def box(cx, cy, cz, sx, sy, sz):
    x0, x1 = cx - sx / 2, cx + sx / 2
    y0, y1 = cy - sy / 2, cy + sy / 2
    z0, z1 = cz - sz / 2, cz + sz / 2
    tris = []
    quad(tris, (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1))  # +z
    quad(tris, (x1, y0, z0), (x0, y0, z0), (x0, y1, z0), (x1, y1, z0))  # -z
    quad(tris, (x1, y0, z1), (x1, y0, z0), (x1, y1, z0), (x1, y1, z1))  # +x
    quad(tris, (x0, y0, z0), (x0, y0, z1), (x0, y1, z1), (x0, y1, z0))  # -x
    quad(tris, (x0, y1, z1), (x1, y1, z1), (x1, y1, z0), (x0, y1, z0))  # +y
    quad(tris, (x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1))  # -y
    return tris


def sphere(cx, cy, cz, r, segs=14, rings=10):
    tris = []
    for j in range(rings):
        p0 = math.pi * j / rings
        p1 = math.pi * (j + 1) / rings
        for i in range(segs):
            t0 = 2 * math.pi * i / segs
            t1 = 2 * math.pi * (i + 1) / segs

            def pt(p, t):
                return (
                    cx + r * math.sin(p) * math.cos(t),
                    cy + r * math.cos(p),
                    cz + r * math.sin(p) * math.sin(t),
                )

            quad(tris, pt(p0, t0), pt(p0, t1), pt(p1, t1), pt(p1, t0))
    return tris


PARTS = [
    ("body", cylinder(0.34, 0.34, 0.0, 1.5), MAT["hull"]),
    ("nose", cylinder(0.34, 0.0, 1.5, 2.12), MAT["nose"]),
    ("stripe", cylinder(0.355, 0.355, 1.35, 1.49), MAT["nose"]),
    ("collar", cylinder(0.37, 0.37, 0.0, 0.16), MAT["dark"]),
    ("flame", cylinder(0.0, 0.26, -0.42, 0.0, segs=14), MAT["flame"]),
    ("window", sphere(0, 1.12, 0.28, 0.16), MAT["glass"]),
    ("fin_top", box(0, 0.32, -0.48, 0.08, 0.66, 0.62), MAT["fin"]),
    ("fin_left", box(-0.48, 0.32, 0, 0.62, 0.66, 0.08), MAT["fin"]),
    ("fin_right", box(0.48, 0.32, 0, 0.62, 0.66, 0.08), MAT["fin"]),
]


def normal(a, b, c):
    ux, uy, uz = (b[0] - a[0], b[1] - a[1], b[2] - a[2])
    vx, vy, vz = (c[0] - a[0], c[1] - a[1], c[2] - a[2])
    nx, ny, nz = (uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx)
    length = math.sqrt(nx * nx + ny * ny + nz * nz) or 1.0
    return (nx / length, ny / length, nz / length)


def build_glb():
    positions, normals = [], []
    meshes, nodes, accessors, buffer_views = [], [], [], []
    offset = 0

    def add_view(data, target):
        nonlocal offset
        buffer_views.append(
            {"buffer": 0, "byteOffset": offset, "byteLength": len(data), "target": target}
        )
        offset += len(data)
        return len(buffer_views) - 1, data

    bin_chunks = []
    for name, tris, mat_index in PARTS:
        verts, norms = [], []
        for a, b, c in tris:
            n = normal(a, b, c)
            for v in (a, b, c):
                verts.extend(v)
                norms.extend(n)
        pos_bytes = struct.pack("<%df" % len(verts), *verts)
        norm_bytes = struct.pack("<%df" % len(norms), *norms)
        xs, ys, zs = verts[0::3], verts[1::3], verts[2::3]
        pos_view, chunk = add_view(pos_bytes, 34962)
        bin_chunks.append(chunk)
        accessors.append(
            {
                "bufferView": pos_view,
                "componentType": 5126,
                "count": len(verts) // 3,
                "type": "VEC3",
                "min": [min(xs), min(ys), min(zs)],
                "max": [max(xs), max(ys), max(zs)],
            }
        )
        pos_accessor = len(accessors) - 1
        norm_view, chunk = add_view(norm_bytes, 34962)
        bin_chunks.append(chunk)
        accessors.append(
            {
                "bufferView": norm_view,
                "componentType": 5126,
                "count": len(norms) // 3,
                "type": "VEC3",
            }
        )
        meshes.append(
            {
                "name": name,
                "primitives": [
                    {
                        "attributes": {
                            "POSITION": pos_accessor,
                            "NORMAL": len(accessors) - 1,
                        },
                        "material": mat_index,
                    }
                ],
            }
        )
        nodes.append({"name": name, "mesh": len(meshes) - 1})

    materials = []
    for name, color, emissive, metallic, roughness in MATERIALS:
        mat = {
            "name": name,
            "pbrMetallicRoughness": {
                "baseColorFactor": list(color),
                "metallicFactor": metallic,
                "roughnessFactor": roughness,
            },
        }
        if emissive:
            mat["emissiveFactor"] = list(emissive)
        materials.append(mat)

    bin_data = b"".join(bin_chunks)
    gltf = {
        "asset": {"version": "2.0", "generator": "missile-exe make_rocket_glb.py"},
        "scene": 0,
        "scenes": [{"name": "rocket", "nodes": list(range(len(nodes)))}],
        "nodes": nodes,
        "meshes": meshes,
        "materials": materials,
        "accessors": accessors,
        "bufferViews": buffer_views,
        "buffers": [{"byteLength": len(bin_data)}],
    }
    json_data = json.dumps(gltf, separators=(",", ":")).encode()
    json_data += b" " * ((4 - len(json_data) % 4) % 4)
    bin_data += b"\x00" * ((4 - len(bin_data) % 4) % 4)
    total = 12 + 8 + len(json_data) + 8 + len(bin_data)
    glb = struct.pack("<III", 0x46546C67, 2, total)
    glb += struct.pack("<II", len(json_data), 0x4E4F534A) + json_data
    glb += struct.pack("<II", len(bin_data), 0x004E4942) + bin_data
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_bytes(glb)
    print(f"wrote {OUT} ({len(glb)} bytes, {len(PARTS)} parts)")


if __name__ == "__main__":
    build_glb()
