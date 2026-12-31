#!/usr/bin/env python3
"""Packs the scripts in src/ into PocketCoast.rbxlx, which Roblox Studio opens."""
from pathlib import Path
import xml.etree.ElementTree as ET

root_dir = Path(__file__).resolve().parent.parent
src = root_dir / "src"
count = 0

def item(parent, cls, name):
    global count
    count += 1
    node = ET.SubElement(parent, "Item", {"class": cls, "referent": f"R{count}"})
    props = ET.SubElement(node, "Properties")
    ET.SubElement(props, "string", name="Name").text = name
    return node

def script(parent, cls, name, path):
    node = item(parent, cls, name)
    ET.SubElement(node.find("Properties"), "ProtectedString", name="Source").text = path.read_text()

place = ET.Element("roblox", version="4")
workspace = item(place, "Workspace", "Workspace")
ET.SubElement(workspace.find("Properties"), "bool", name="StreamingEnabled").text = "false"
players = item(place, "Players", "Players")
# No avatars in this game: you are the car.
ET.SubElement(players.find("Properties"), "bool", name="CharacterAutoLoads").text = "false"
shared = item(item(place, "ReplicatedStorage", "ReplicatedStorage"), "Folder", "Shared")
for path in sorted((src / "shared").glob("*.luau")):
    script(shared, "ModuleScript", path.stem, path)
server = item(place, "ServerScriptService", "ServerScriptService")
for path in sorted((src / "server").glob("*.server.luau")):
    script(server, "Script", path.name.split(".")[0], path)
starter = item(place, "StarterPlayer", "StarterPlayer")
scripts = item(starter, "StarterPlayerScripts", "StarterPlayerScripts")
for path in sorted((src / "client").glob("*.client.luau")):
    script(scripts, "LocalScript", path.name.split(".")[0], path)
out = root_dir / "PocketCoast.rbxlx"
ET.ElementTree(place).write(out, encoding="utf-8")
ET.parse(out)
print("wrote", out)
