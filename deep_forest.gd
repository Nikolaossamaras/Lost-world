extends Node2D

func _ready():

	global.current_scene = "deep_forest"
	# Check if coming from mansion
	if global.deep_forest_spawn_x != 0:
		$ysort/player.position.x = global.deep_forest_spawn_x
		$ysort/player.position.y = global.deep_forest_spawn_y


func _on_transition_world_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		print("player entered transition")
		if global.current_scene == "deep_forest":
			global.current_scene = "world"
			global.left_deep_forest = true
			get_tree().call_deferred("change_scene_to_file", "res://scenes/world.tscn")
				
