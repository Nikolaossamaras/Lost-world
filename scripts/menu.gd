extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Camera2D.make_current()


# Called every frame. 'delta' is the elapsed time since the previous frame.
@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	pass


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")


func _on_load_pressed() -> void:
	global.load_game()
