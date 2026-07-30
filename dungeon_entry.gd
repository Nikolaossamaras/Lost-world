extends Node2D


func _on_exit_world_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		if global.current_scene == "dungeon_entry":
			get_tree().change_scene_to_file("res://scenes/world.tscn")
			global.left_dungeon_entry = true
			global.finish_changescenes()


func _ready():
	global.current_scene = "dungeon_entry"

	if global.left_dungeon:
		$"y-sort/player".position.x = global.dungeon_exit_posx
		$"y-sort/player".position.y = global.dungeon_exit_posy
		global.left_dungeon = false
		
		
func _on_entry_cave_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		if global.current_scene == "dungeon_entry":
			global.current_scene = "dungeon"
			global.left_dungeon_entry = true
			get_tree().change_scene_to_file("res://dungeon.tscn")
			global.finish_changescenes()
