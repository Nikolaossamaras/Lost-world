extends CharacterBody2D

func _ready() -> void:
	pass

func _on_door_deteck_area_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		if global.current_scene != "taverna" and global.current_scene!="guild":
			$AnimatedSprite2D.play("open")
			global.target_scene = "taverna"
			global.current_scene = "taverna"
			get_tree().call_deferred("change_scene_to_file", "res://taverna.tscn")
			
		elif global.current_scene == "taverna":
			$AnimatedSprite2D.play("open")
			global.target_scene = "city"
			global.current_scene = "city"
			global.left_taverna = true
			get_tree().call_deferred("change_scene_to_file", "res://city.tscn")
			
		elif global.current_scene == "guild":
			$AnimatedSprite2D.play("open")
			global.target_scene = "city"
			global.current_scene = "city"
			global.left_guild = true
			get_tree().call_deferred("change_scene_to_file", "res://city.tscn")
	
	


@warning_ignore("unused_parameter")
func _on_door_deteck_area_body_exited(body: Node2D) -> void:
	pass # Replace with function body.
