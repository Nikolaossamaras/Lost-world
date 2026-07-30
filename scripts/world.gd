extends Node2D

func _ready() -> void:
	global.current_scene = "world"  # ADD THIS LINE
	if global.game_first_loading == true:
		$player.position.x = global.player_start_posx
		$player.position.y = global.player_start_posy
		global.game_first_loading = false
	elif global.left_city:
		$player.position.x = global.player_exit_city_posx
		$player.position.y = global.player_exit_city_posy
		global.left_city = false
	elif global.left_forest:
		$player.position.x = global.player_exit_forest_posx
		$player.position.y = global.player_exit_forest_posy
		global.left_forest = false
	elif global.left_deep_forest:
		$player.position.x = global.deep_forest_exit_posx
		$player.position.y = global.deep_forest_exit_posy
		global.left_deep_forest = false
	
	elif global.left_dungeon_entry:
		$player.position.x = global.player_exit_dungeon_entry_posx
		$player.position.y = global.player_exit_dungeon_entry_posy
		global.left_dungeon_entry = false
		
func _on_city_transtion_point_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		global.target_scene = "city"
		global.current_scene = "city"
		get_tree().call_deferred("change_scene_to_file", "res://city.tscn")





func _on_forest_transport_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		global.target_scene = "forest"
		global.current_scene = "forest"
		get_tree().call_deferred("change_scene_to_file", "res://forest.tscn")


func _on_deep_forest_transport_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		global.target_scene = "deep_forest"
		global.current_scene = "deep_forest"
		get_tree().call_deferred("change_scene_to_file", "res://deep_forest.tscn")


func _on_dungeon_transport_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		global.target_scene = "dungeon_entry"
		global.current_scene = "dungeon_entry"
		get_tree().call_deferred("change_scene_to_file", "res://dungeon_entry.tscn")
