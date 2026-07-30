extends Area2D

# Spawn positions
@export var mansion_spawn_x = 55
@export var mansion_spawn_y = 160
@export var deep_forest_spawn_x = 200
@export var deep_forest_spawn_y = 200

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D):
	if body.has_method("player"):
		if global.current_scene == "deep_forest":
			# Check if player has garlic
			if global.has_item("Garlic"):
				# Teleport to mansion
				global.current_scene = "mansion"
				global.mansion_spawn_x = mansion_spawn_x
				global.mansion_spawn_y = mansion_spawn_y
				get_tree().call_deferred("change_scene_to_file", "res://mansion.tscn")
			else:
				# Player doesn't have garlic
				global.show_notification("You're not ready yet... You need Garlic!")
				print("Player needs Garlic to enter mansion")
		elif global.current_scene == "mansion":
			if global.vampire_defeated:
				global.current_scene = "deep_forest"
				global.deep_forest_spawn_x = 815
				global.deep_forest_spawn_y = 312
				get_tree().call_deferred("change_scene_to_file", "res://deep_forest.tscn")
