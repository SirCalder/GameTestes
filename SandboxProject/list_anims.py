import json

with open('assets/Pirate_Male.gltf', 'r') as f:
    data = json.load(f)
    for anim in data.get("animations", []):
        print(anim.get("name", "Unknown"))
