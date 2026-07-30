extends CharacterBody2D

var player_in_range = false
var coffin_opened = false

func _ready():
	$InteractionArea.body_entered.connect(_on_interaction_area_body_entered)
	$InteractionArea.body_exited.connect(_on_interaction_area_body_exited)
	$AnimatedSprite2D.play("closed")
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event):
	if event.is_action_pressed("interaction") and player_in_range and not coffin_opened:
		if not global.vampire_defeated:
			open_coffin()

func _on_interaction_area_body_entered(body: Node2D):
	if body.has_method("player"):
		player_in_range = true
		print("Player near coffin")

func _on_interaction_area_body_exited(body: Node2D):
	if body.has_method("player"):
		player_in_range = false
		print("Player left coffin")

func open_coffin():
	coffin_opened = true
	print("Opening coffin...")
	
	global.in_cutscene = true
	get_tree().paused = true
	
	# Play coffin open animation
	$AnimatedSprite2D.play("open")
	await $AnimatedSprite2D.animation_finished
	print("Coffin opened!")
	
	# Get vampire and cutscene player from parent scene
	var vampire = get_parent().get_node("vampi")
	var cutscene_player = get_parent().get_node("vampire_entrance")
	
	if vampire and cutscene_player:
		cutscene_player.play("vampire_entry")
		await cutscene_player.animation_finished
		print("Cutscene finished!")
		
		vampire.activate()
	
	global.in_cutscene = false
	get_tree().paused = false
	
	print("Vampire has appeared!")
