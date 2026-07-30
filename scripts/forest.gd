extends Node2D

func _ready() -> void:
	global.current_scene = "forest" 


func _process(delta: float) -> void:
	change_scenes()


func change_scenes():
	if global.transition_scene:
		if global.current_scene == "forest":
			get_tree().change_scene_to_file("res://scenes/world.tscn")
			global.left_forest = true
			global.finish_changescenes()


func _on_exit_forest_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		global.transition_scene = true


func _on_exit_forest_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		global.transition_scene = false
