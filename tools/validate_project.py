#!/usr/bin/env python3
"""Cheap structural checks that run before the Godot export in CI."""
import json
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REQUIRED = [
    "project.godot",
    "export_presets.cfg",
    "icon.svg",
    "scenes/main/main.tscn",
    "scenes/main/main.gd",
    "assets/models/rocket.glb",
    "assets/CREDITS.md",
    "docs/SPEC.md",
    ".github/workflows/android.yml",
]


def fail(message):
    print(f"validate_project: FAIL: {message}")
    sys.exit(1)


for rel in REQUIRED:
    if not (ROOT / rel).is_file():
        fail(f"missing {rel}")

project = (ROOT / "project.godot").read_text()
for needle in ('config/name="MISSILE.EXE"', "main.tscn", "landscape"):
    if needle not in project:
        fail(f"project.godot missing {needle!r}")

presets = (ROOT / "export_presets.cfg").read_text()
for needle in ('name="Android"', "com.indocodexai.missileexe", "arm64-v8a=true"):
    if needle not in presets:
        fail(f"export_presets.cfg missing {needle!r}")

glb = (ROOT / "assets/models/rocket.glb").read_bytes()
if len(glb) < 20 or glb[:4] != b"glTF":
    fail("rocket.glb is not a GLB file")
version, total = struct.unpack("<II", glb[4:12])
if version != 2 or total != len(glb):
    fail(f"rocket.glb header mismatch: version={version} total={total} size={len(glb)}")
json_len, json_type = struct.unpack("<II", glb[12:20])
if json_type != 0x4E4F534A:
    fail("rocket.glb first chunk is not JSON")
gltf = json.loads(glb[20 : 20 + json_len])
if not gltf.get("meshes") or not gltf.get("materials"):
    fail("rocket.glb has no meshes/materials")

workflow = (ROOT / ".github/workflows/android.yml").read_text()
for needle in ("setup-godot", "--export-debug Android", "upload-artifact"):
    if needle not in workflow:
        fail(f"workflow missing {needle!r}")
if "BEGIN" in workflow and "PRIVATE KEY" in workflow:
    fail("workflow appears to contain a private key")

print(
    "validate_project: OK "
    f"({len(REQUIRED)} files, rocket.glb {len(glb)} bytes, "
    f"{len(gltf['meshes'])} meshes, {len(gltf['materials'])} materials)"
)
