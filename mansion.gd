extends Node2D

func _ready():
	global.current_scene = "mansion"

	$ysort/player.position.x = global.mansion_spawn_x
	$ysort/player.position.y = global.mansion_spawn_y
