extends CharacterBody2D

@export var dialogue_id: String = "villager_start"
var player_in_range = false
var player = null

func _ready():
	pass
func _input(event):
	if event.is_action_pressed("interaction") and player_in_range:
		DialogueSystem.start_dialogue(dialogue_id)

func _on_interaction_area_body_entered(body: Node2D):
	if body.has_method("player"):
		player_in_range = true
		player = body

func _on_interaction_area_body_exited(body: Node2D):
	if body.has_method("player"):
		player_in_range = false
		player = null
