extends SceneTree

func _init():
    var scene = preload("res://assets/Pirate_Male.gltf")
    var instance = scene.instantiate()
    var anim_player = instance.get_node("AnimationPlayer")
    if anim_player:
        print("Animations found:")
        for anim in anim_player.get_animation_list():
            print("- ", anim)
    else:
        print("No AnimationPlayer found.")
    quit()
