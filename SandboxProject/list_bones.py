import json
with open('assets/Pirate_Male.gltf', 'r') as f:
    data = json.load(f)
    for node in data.get("nodes", []):
        if "name" in node:
            print(node["name"])
