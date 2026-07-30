extends Node2D

func _ready():
	global.current_scene = "dungeon"

	
	if global.left_dungeon_entry:
		$"y-sort/player".position.x = global.dungeon_spawn_posx
		$"y-sort/player".position.y = global.dungeon_spawn_posy
		global.left_dungeon_entry = false

func _on_exit_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		if global.current_scene == "dungeon":
			get_tree().change_scene_to_file("res://dungeon_entry.tscn")
			global.left_dungeon = true
			global.finish_changescenes()
