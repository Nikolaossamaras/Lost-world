extends CharacterBody2D
var player = null
var rewards_open = false

func _ready() -> void:
	$RewardsUI.visible = false
	$RewardsUI.process_mode = Node.PROCESS_MODE_ALWAYS
	$RewardsUI/Panel/CloseButton.pressed.connect(close_rewards)


func _on_detect_area_for_reward_body_entered(body: Node2D) -> void:
	if body.has_method("player"):
		print("A player has entered the area")
		player = body

func _on_detect_area_for_reward_body_exited(body: Node2D) -> void:
	if body.has_method("player"):
		print("A player has exited the area")
		player = null

func _input(event):
	if event.is_action_pressed("interaction"):
		if rewards_open:
			close_rewards()
		elif player != null:
			open_rewards()

func open_rewards():
	rewards_open = true
	$RewardsUI.visible = true
	get_tree().paused = true

func close_rewards():
	rewards_open = false
	$RewardsUI.visible = false
	get_tree().paused = false

func _on_yes_pressed() -> void:
	if global.completed_quest:
		print("you got a reward")
		give_reward()
		close_rewards()
	else:
		print("The quest wasn't completed")
		global.show_notification("Quest not completed!")
		
func give_reward():
	if global.active_quest == "Goblins":
		global.coins += 50
		global.add_xp(200)  # ADD THIS LINE
		global.show_notification("Quest Reward: 50 coins + 200 XP!")
	elif global.active_quest == "Slimes":
		global.coins += 40
		global.add_xp(300)  # ADD THIS LINE
		global.show_notification("Quest Reward: 40 coins + 300 XP!")
	elif global.active_quest == "Orcs":
		global.coins += 75
		global.add_xp(400)  # ADD THIS LINE
		global.show_notification("Quest Reward: 75 coins + 400 XP!")
	elif global.active_quest == "Vampires":
		global.coins += 150
		global.add_xp(500)  # ADD THIS LINE
		global.show_notification("Quest Reward: 150 coins + 500 XP!")
	
	# Reset quest
	global.active_quest = ""
	global.quest_progress = 0
	global.quest_target = 0
	global.completed_quest = false
	
func _on_no_pressed() -> void:
	close_rewards()
