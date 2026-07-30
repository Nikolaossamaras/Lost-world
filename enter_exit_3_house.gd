extends CharacterBody2D


	


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		if global.current_scene=="3_rd_house":
			global.left_3_rd_house = true
			global.current_scene = "city"
			get_tree().call_deferred("change_scene_to_file", "res://city.tscn")
		elif global.current_scene == "city":
			global.current_scene = "3_rd_house"
			get_tree().call_deferred("change_scene_to_file", "res://3_rd_house.tscn")
			
